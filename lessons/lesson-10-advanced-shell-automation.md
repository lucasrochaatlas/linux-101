# Lesson 10: Advanced Shell Automation

## Learning Objectives
- Write robust shell scripts using `set -euo pipefail` and structured error handling
- Use conditionals, loops, and functions to build reusable automation components
- Manipulate strings and arrays natively in Bash without external tools
- Schedule recurring and one-time jobs with `cron` and `at`
- Run tasks in parallel with `xargs -P` and GNU parallel
- Build a complete system health-reporting script combining concepts from all 10 lessons

## Key Concepts

### Script Boilerplate and Safety Flags
Every production shell script should start with:

```bash
#!/usr/bin/env bash
# Description: What this script does
# Usage: ./script.sh [options]
set -euo pipefail
# -e  Exit immediately if a command exits with non-zero status
# -u  Treat unset variables as errors
# -o pipefail  A pipe fails if any command in the pipe fails
IFS=$'\n\t'  # Set safer word splitting (avoid splitting on spaces)
```

### Conditionals

```bash
# File tests
if [[ -f /etc/nginx/nginx.conf ]]; then echo "nginx config exists"; fi
if [[ -d /opt/myapp ]]; then echo "app directory exists"; fi
if [[ -r /etc/shadow ]]; then echo "can read shadow (you are root)"; fi
if [[ ! -s /var/log/app.log ]]; then echo "log is empty"; fi

# String tests
if [[ -z "$VAR" ]]; then echo "VAR is empty"; fi
if [[ -n "$VAR" ]]; then echo "VAR is set and non-empty"; fi
if [[ "$ENV" == "production" ]]; then echo "production mode"; fi
if [[ "$1" =~ ^[0-9]+$ ]]; then echo "argument is a number"; fi

# Numeric comparisons (use -eq, -lt, -gt, -le, -ge, -ne)
if [[ $DISK_PCT -gt 85 ]]; then echo "disk is over 85%"; fi
if [[ $EXIT_CODE -ne 0 ]]; then echo "command failed"; fi

# if/elif/else
check_service() {
    if systemctl is-active --quiet "$1"; then
        echo "$1 is running"
    elif systemctl is-enabled --quiet "$1"; then
        echo "$1 is enabled but not running"
    else
        echo "$1 is not installed or disabled"
    fi
}
```

### Loops

```bash
# for loop — iterate list
for service in nginx ssh cron; do
    systemctl is-active --quiet "$service" && echo "$service: UP" || echo "$service: DOWN"
done

# for loop — iterate files
for log_file in /var/log/*.log; do
    echo "$log_file: $(wc -l < "$log_file") lines"
done

# C-style for loop
for ((i=1; i<=10; i++)); do
    echo "Attempt $i"
done

# while loop
COUNT=0
while [[ $COUNT -lt 5 ]]; do
    echo "Count: $COUNT"
    ((COUNT++))
done

# Read lines from file or command output
while IFS= read -r line; do
    echo "Processing: $line"
done < /etc/hosts

# until loop (opposite of while)
until systemctl is-active --quiet nginx; do
    echo "Waiting for nginx..."
    sleep 2
done
echo "nginx is ready"
```

### Functions

```bash
# Basic function with local variables
log_message() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] [$level] $message"
}

# Function with return code
check_disk_space() {
    local mount_point="${1:-/}"
    local threshold="${2:-80}"
    local usage
    usage=$(df "$mount_point" | awk 'NR==2 {gsub(/%/,""); print $5}')
    if [[ $usage -gt $threshold ]]; then
        log_message "WARN" "Disk usage at ${usage}% on $mount_point (threshold: ${threshold}%)"
        return 1
    fi
    return 0
}

# Calling functions
if ! check_disk_space "/" 80; then
    log_message "ERROR" "Disk check failed — taking action"
fi
```

### Error Handling

```bash
# $? — exit code of last command
ls /nonexistent 2>/dev/null
if [[ $? -ne 0 ]]; then
    echo "directory not found"
fi

# Trap on EXIT — runs cleanup regardless of how script exits
LOCKFILE="/var/run/myscript.lock"

cleanup() {
    local exit_code=$?
    rm -f "$LOCKFILE"
    [[ $exit_code -ne 0 ]] && log_message "ERROR" "Script exited with code $exit_code"
}
trap cleanup EXIT

# Trap on ERR — runs on any command failure
trap 'log_message "ERROR" "Command failed at line $LINENO"' ERR

# Prevent duplicate execution with a lockfile
if [[ -f "$LOCKFILE" ]]; then
    echo "Script already running (PID: $(cat $LOCKFILE)). Exiting."
    exit 1
fi
echo $$ > "$LOCKFILE"
```

### Arrays and Associative Arrays

```bash
# Indexed array
services=("nginx" "ssh" "cron" "docker")
echo "${services[0]}"           # nginx
echo "${#services[@]}"          # 4 (length)
echo "${services[@]}"           # all elements
echo "${services[@]:1:2}"       # slice: ssh cron
services+=("postgresql")        # append

# Iterate
for svc in "${services[@]}"; do
    echo "$svc"
done

# Associative array (bash 4+)
declare -A service_ports
service_ports["nginx"]=80
service_ports["ssh"]=22
service_ports["postgresql"]=5432

for svc in "${!service_ports[@]}"; do
    echo "$svc listens on port ${service_ports[$svc]}"
done
```

### String Manipulation

```bash
path="/var/log/nginx/access.log"
filename="${path##*/}"        # access.log   (remove longest prefix up to /)
dirname="${path%/*}"          # /var/log/nginx  (remove shortest suffix from /)
extension="${filename##*.}"   # log
basename="${filename%.*}"     # access
length=${#path}               # 26

text="Hello World Production"
lower="${text,,}"             # hello world production (bash 4+)
upper="${text^^}"             # HELLO WORLD PRODUCTION
replaced="${text/World/Linux}"  # Hello Linux Production
removed="${text/ Production/}"  # Hello World

# Parameter defaults
NAME="${1:-anonymous}"         # use $1 or "anonymous" if unset/empty
HOST="${HOSTNAME:=localhost}"  # assign default if unset
```

### Environment Variables and .env Files

```bash
# Export for child processes
export APP_ENV="production"
export DB_HOST="db.internal"

# Print all environment variables
env | sort
printenv APP_ENV

# Load a .env file (simple version)
if [[ -f .env ]]; then
    set -a         # automatically export all assigned variables
    source .env
    set +a
fi

# Use envsubst to interpolate variables in template files
export APP_PORT=8080
envsubst < nginx.conf.template > /etc/nginx/sites-available/myapp
```

### xargs — Building Command Lines from Input

```bash
# Basic usage: process multiple items
echo "nginx ssh cron" | xargs -n1 systemctl status

# -I{} — named placeholder
cat server-list.txt | xargs -I{} ssh {} "uptime"

# -P — parallel execution (4 workers)
cat urls.txt | xargs -P 4 -I{} curl -sI {}

# -n — max args per command execution
echo "a b c d e f" | xargs -n2 echo
# Output: a b / c d / e f

# Read from file with null-delimited input (safe for filenames with spaces)
find /var/log -name "*.log" -print0 | xargs -0 -P 4 gzip -k
```

### tee — Split Output

```bash
# Write to file AND print to stdout simultaneously
./deploy.sh 2>&1 | tee deploy.log

# Append mode
./health-check.sh | tee -a /var/log/health-checks.log

# Write to multiple files
echo "status report" | tee report.txt /var/log/audit.log

# Use in a pipeline without breaking it
cat access.log | tee original-copy.log | grep "ERROR" | wc -l
```

### GNU Parallel

```bash
sudo apt install parallel

# Run a command for each line of input
cat server-list.txt | parallel "ssh {} 'df -h'"

# Parallel with placeholder
parallel -j4 "curl -sI {}" ::: url1 url2 url3 url4

# Parallel over a list
parallel -j8 gzip ::: /var/log/*.log

# Keep output in order (--keep-order)
cat input.txt | parallel --keep-order ./process.sh {}
```

### Cron — Scheduled Jobs

```bash
crontab -e         # edit current user's crontab
crontab -l         # list current crontab
sudo crontab -l    # list root's crontab
sudo crontab -u alice -l  # list alice's crontab
```

Cron syntax: `minute hour day-of-month month day-of-week command`

```
# m  h  dom  mon  dow   command
  0  *   *    *    *    /opt/scripts/hourly-check.sh
  0  2   *    *    *    /opt/scripts/daily-backup.sh >> /var/log/backup.log 2>&1
  0  2   *    *    0    /opt/scripts/weekly-report.sh
  0  3   1    *    *    /opt/scripts/monthly-cleanup.sh
 */5 *   *    *    *    /opt/scripts/health-check.sh   # every 5 minutes
  0  9   *    *    1-5  /opt/scripts/workday-report.sh # 9am Mon-Fri

# Shortcuts
@reboot     /opt/scripts/on-boot-setup.sh
@daily      /opt/scripts/daily-backup.sh
@weekly     /opt/scripts/weekly-report.sh
@monthly    /opt/scripts/monthly-cleanup.sh
```

### at — One-Time Scheduled Jobs

```bash
# Schedule a command for a specific time
echo "/opt/scripts/deploy.sh" | at 02:30
echo "reboot" | sudo at "tomorrow 03:00"
echo "/opt/scripts/backup.sh" | at "now + 2 hours"

# List pending jobs
atq

# Remove a job (by job number from atq)
atrm 3

# Run in 10 minutes
at now + 10 minutes << 'EOF'
/opt/scripts/snapshot.sh
EOF
```

### Practical Script Patterns

```bash
# Argument parsing
usage() {
    echo "Usage: $0 [-e environment] [-n] [-h]"
    echo "  -e  Environment (dev|staging|prod)  [default: dev]"
    echo "  -n  Dry run"
    echo "  -h  Show this help"
    exit 1
}

ENV="dev"
DRY_RUN=false

while getopts "e:nh" opt; do
    case $opt in
        e) ENV="$OPTARG" ;;
        n) DRY_RUN=true ;;
        h) usage ;;
        *) usage ;;
    esac
done
shift $((OPTIND - 1))

# Logging helper
readonly LOG_FILE="/var/log/myscript.log"
log() {
    local level="${1:-INFO}"
    shift
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $*" | tee -a "$LOG_FILE"
}
```

---

## Exercise 1: Script Safety and Error Handling

### Write a script that demonstrates set -euo pipefail

```bash
cat > ~/error-demo.sh << 'EOF'
#!/usr/bin/env bash
set -euo pipefail

log() { echo "[$(date '+%H:%M:%S')] $*"; }

trap 'log "ERROR: Script failed at line $LINENO (exit code: $?)"' ERR
trap 'log "Script exited (cleanup here)"' EXIT

log "Starting script"
log "HOME is: $HOME"
log "Creating test directory"
mkdir -p ~/automation-lab

log "Writing test file"
echo "Hello from script" > ~/automation-lab/test.txt

log "Done successfully"
EOF
chmod +x ~/error-demo.sh
~/error-demo.sh
```

**Expected output:**
```
[10:00:01] Starting script
[10:00:01] HOME is: /home/youruser
[10:00:01] Creating test directory
[10:00:01] Writing test file
[10:00:01] Done successfully
[10:00:01] Script exited (cleanup here)
```

### Trigger the error handler

```bash
cat > ~/error-trigger.sh << 'EOF'
#!/usr/bin/env bash
set -euo pipefail
trap 'echo "Caught error at line $LINENO"' ERR

echo "About to fail..."
ls /this/path/does/not/exist
echo "This line will never run"
EOF
chmod +x ~/error-trigger.sh
~/error-trigger.sh
echo "Exit code: $?"
```

**Expected output:**
```
About to fail...
ls: cannot access '/this/path/does/not/exist': No such file or directory
Caught error at line 5
Exit code: 2
```

---

## Exercise 2: Functions and Reusable Components

### Build a library of monitoring functions

```bash
cat > ~/automation-lab/lib.sh << 'EOF'
#!/usr/bin/env bash
# Shared library of monitoring helper functions

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

log_info()  { echo -e "${GREEN}[INFO]${NC}  $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*" >&2; }

get_disk_pct() {
    local mount="${1:-/}"
    df "$mount" | awk 'NR==2 {gsub(/%/,""); print $5}'
}

get_free_mem_mb() {
    awk '/MemAvailable/ {printf "%.0f", $2/1024}' /proc/meminfo
}

get_load_avg() {
    awk '{print $1}' /proc/loadavg
}

get_cpu_count() {
    nproc
}

service_status() {
    local svc="$1"
    if systemctl is-active --quiet "$svc" 2>/dev/null; then
        echo "running"
    else
        echo "stopped"
    fi
}

get_recent_errors() {
    local count="${1:-10}"
    journalctl -p err --since "1 hour ago" -n "$count" --no-pager 2>/dev/null \
        | tail -n "$count"
}
EOF
chmod +x ~/automation-lab/lib.sh
```

### Test the library

```bash
source ~/automation-lab/lib.sh

log_info "Testing library functions"
echo "Disk usage (/)    : $(get_disk_pct /)%"
echo "Free memory       : $(get_free_mem_mb) MB"
echo "Load average      : $(get_load_avg)"
echo "CPU count         : $(get_cpu_count)"
echo "SSH service       : $(service_status ssh)"
```

**Expected output:**
```
[INFO]  Testing library functions
Disk usage (/)    : 24%
Free memory       : 11876 MB
Load average      : 0.10
CPU count         : 8
SSH service       : running
```

---

## Exercise 3: Loops and Arrays

### Process a list of services with a status report

```bash
cat > ~/automation-lab/service-check.sh << 'EOF'
#!/usr/bin/env bash
set -euo pipefail
source ~/automation-lab/lib.sh

services=("ssh" "cron" "rsyslog" "nginx" "docker")
declare -A results

for svc in "${services[@]}"; do
    results["$svc"]=$(service_status "$svc")
done

echo ""
echo "=== Service Status Report ==="
printf "%-20s %s\n" "SERVICE" "STATUS"
printf "%-20s %s\n" "-------" "------"

for svc in "${services[@]}"; do
    status="${results[$svc]}"
    printf "%-20s " "$svc"
    if [[ "$status" == "running" ]]; then
        log_info "$status"
    else
        log_warn "$status"
    fi
done
EOF
chmod +x ~/automation-lab/service-check.sh
~/automation-lab/service-check.sh
```

**Expected output:**
```

=== Service Status Report ===
SERVICE              STATUS
-------              ------
ssh                  [INFO]  running
cron                 [INFO]  running
rsyslog              [INFO]  running
nginx                [WARN]  stopped
docker               [WARN]  stopped
```

---

## Exercise 4: String Manipulation

### Practice parameter expansions

```bash
cat > ~/automation-lab/string-demo.sh << 'EOF'
#!/usr/bin/env bash
set -euo pipefail

log_files=(
    "/var/log/nginx/access.log"
    "/var/log/myapp/app-2025-01-06.log"
)

echo "=== String Manipulation Demo ==="
for path in "${log_files[@]}"; do
    filename="${path##*/}"
    extension="${filename##*.}"
    base="${filename%.*}"
    directory="${path%/*}"

    echo ""
    echo "Full path  : $path"
    echo "Directory  : $directory"
    echo "Filename   : $filename"
    echo "Basename   : $base"
    echo "Extension  : $extension"
    echo "Length     : ${#path} chars"
done

VERSION="2.14.3-rc1"
MAJOR="${VERSION%%.*}"
MINOR="${VERSION#*.}"; MINOR="${MINOR%%.*}"
echo ""
echo "Version $VERSION -> Major: $MAJOR, Minor: $MINOR"

MESSAGE="Deploying app to ENVIRONMENT server"
echo "${MESSAGE/ENVIRONMENT/staging}"
EOF
chmod +x ~/automation-lab/string-demo.sh
~/automation-lab/string-demo.sh
```

**Expected output:**
```
=== String Manipulation Demo ===

Full path  : /var/log/nginx/access.log
Directory  : /var/log/nginx
Filename   : access.log
Basename   : access
Extension  : log
Length     : 25 chars

Full path  : /var/log/myapp/app-2025-01-06.log
Directory  : /var/log/myapp
Filename   : app-2025-01-06.log
Basename   : app-2025-01-06
Extension  : log
Length     : 38 chars

Version 2.14.3-rc1 -> Major: 2, Minor: 14
Deploying app to staging server
```

---

## Exercise 5: xargs and Parallel Execution

### Create sample files and process in parallel

```bash
mkdir -p ~/automation-lab/logs
for i in $(seq 1 8); do
    for j in $(seq 1 1000); do
        echo "2025-01-06T10:$((RANDOM % 60)):$((RANDOM % 60)) [INFO] Request $j processed"
    done > ~/automation-lab/logs/app-$i.log
done
echo "Created 8 log files"
ls -lh ~/automation-lab/logs/
```

### Count lines in all log files in parallel

```bash
time find ~/automation-lab/logs -name "*.log" | xargs -P 4 wc -l | tail -1
```

**Expected output:**
```
  8000 total
real    0m0.012s
```

### Process each file and report line counts

```bash
find ~/automation-lab/logs -name "*.log" -print0 \
    | xargs -0 -P 4 -I{} bash -c 'echo "$(wc -l < {}) lines: {}"' \
    | sort -n
```

**Expected output:**
```
1000 lines: /home/user/automation-lab/logs/app-1.log
1000 lines: /home/user/automation-lab/logs/app-2.log
1000 lines: /home/user/automation-lab/logs/app-3.log
1000 lines: /home/user/automation-lab/logs/app-4.log
1000 lines: /home/user/automation-lab/logs/app-5.log
1000 lines: /home/user/automation-lab/logs/app-6.log
1000 lines: /home/user/automation-lab/logs/app-7.log
1000 lines: /home/user/automation-lab/logs/app-8.log
```

---

## Exercise 6: Cron Job Setup

### Create a health-check script for cron

```bash
cat > ~/automation-lab/health-check.sh << 'EOF'
#!/usr/bin/env bash
set -euo pipefail
source ~/automation-lab/lib.sh

REPORT_FILE="/var/log/health-check.log"
DISK_THRESHOLD=80
MEM_THRESHOLD=500

{
    echo "=== Health Check: $(date '+%Y-%m-%d %H:%M:%S') ==="

    DISK_PCT=$(get_disk_pct "/")
    if [[ $DISK_PCT -gt $DISK_THRESHOLD ]]; then
        log_warn "Disk usage: ${DISK_PCT}% (threshold: ${DISK_THRESHOLD}%)"
    else
        log_info "Disk usage: ${DISK_PCT}% OK"
    fi

    FREE_MEM=$(get_free_mem_mb)
    if [[ $FREE_MEM -lt $MEM_THRESHOLD ]]; then
        log_warn "Low memory: ${FREE_MEM}MB available"
    else
        log_info "Memory: ${FREE_MEM}MB available OK"
    fi

    log_info "Load average: $(get_load_avg) ($(get_cpu_count) CPUs)"
    echo ""
} | sudo tee -a "$REPORT_FILE" 2>/dev/null || true
EOF
chmod +x ~/automation-lab/health-check.sh
~/automation-lab/health-check.sh
```

**Expected output:**
```
=== Health Check: 2025-01-06 11:00:00 ===
[INFO]  Disk usage: 24% OK
[INFO]  Memory: 11876MB available OK
[INFO]  Load average: 0.10 (8 CPUs)

```

### Add it to cron

```bash
(crontab -l 2>/dev/null; echo "*/5 * * * * $HOME/automation-lab/health-check.sh") | crontab -
crontab -l
```

**Expected output:**
```
*/5 * * * * /home/youruser/automation-lab/health-check.sh
```

---

## Exercise 7: The Full System Health Report Script

### Build the complete automation script

```bash
cat > ~/automation-lab/system-health-report.sh << 'SCRIPT'
#!/usr/bin/env bash
# system-health-report.sh — Full system health report
# Combines concepts from Lessons 1-10
set -euo pipefail
IFS=$'\n\t'

REPORT_DIR="${HOME}/reports"
REPORT_FILE="${REPORT_DIR}/health-$(date +%Y%m%d-%H%M%S).txt"
DISK_WARN=70
DISK_CRIT=90
MEM_WARN_MB=500
SERVICES_TO_CHECK=("ssh" "cron" "rsyslog")
LOG_LINES_TO_SHOW=5

mkdir -p "$REPORT_DIR"
trap 'echo "[$(date +%H:%M:%S)] Report complete: $REPORT_FILE"' EXIT

section() { printf '\n=== %-55s ===\n\n' "$*"; }
ok()   { echo "  [OK]   $*"; }
warn() { echo "  [WARN] $*"; }
fail() { echo "  [FAIL] $*"; }

get_disk_pct()    { df "${1:-/}" | awk 'NR==2 {gsub(/%/,""); print $5}'; }
get_free_mem_mb() { awk '/MemAvailable/ {printf "%.0f", $2/1024}' /proc/meminfo; }
get_load_avg()    { awk '{print $1}' /proc/loadavg; }
get_cpu_count()   { nproc; }

{
echo "======================================================"
echo "        SYSTEM HEALTH REPORT"
echo "======================================================"
echo "  Host     : $(hostname -f 2>/dev/null || hostname)"
echo "  Generated: $(date '+%Y-%m-%d %H:%M:%S %Z')"
echo "  Kernel   : $(uname -r)"
echo "  Uptime   : $(uptime -p)"

section "DISK USAGE"
while IFS= read -r line; do
    mount=$(echo "$line" | awk '{print $6}')
    pct=$(echo "$line"   | awk '{gsub(/%/,""); print $5}')
    [[ "$mount" == "Mounted" || -z "$pct" ]] && continue
    if   [[ $pct -ge $DISK_CRIT ]]; then fail  "$(printf '%-20s %3d%%  CRITICAL' "$mount" "$pct")"
    elif [[ $pct -ge $DISK_WARN ]]; then warn  "$(printf '%-20s %3d%%  WARNING'  "$mount" "$pct")"
    else                                  ok    "$(printf '%-20s %3d%%'           "$mount" "$pct")"
    fi
done < <(df -h | grep -v tmpfs | grep -v udev)

section "MEMORY"
free -h | awk '
NR==1 { printf "  %-10s %7s %7s %7s %12s\n", "", $1, $2, $3, $6 }
NR==2 { printf "  %-10s %7s %7s %7s %12s\n", $1, $2, $3, $4, $7 }
NR==3 { printf "  %-10s %7s %7s %7s\n", $1, $2, $3, $4 }'
FREE_MEM=$(get_free_mem_mb)
echo ""
[[ $FREE_MEM -lt $MEM_WARN_MB ]] \
    && warn "Available: ${FREE_MEM}MB (below ${MEM_WARN_MB}MB threshold)" \
    || ok   "Available: ${FREE_MEM}MB"

section "CPU AND LOAD"
CPUS=$(get_cpu_count)
LOAD=$(get_load_avg)
echo "  CPUs     : $CPUS"
echo "  Load avg : $(cat /proc/loadavg)"
load_int=${LOAD%.*}
[[ $load_int -gt $CPUS ]] \
    && warn "Load $LOAD exceeds CPU count ($CPUS)" \
    || ok   "Load $LOAD within threshold ($CPUS CPUs)"

section "SERVICE STATUS"
for svc in "${SERVICES_TO_CHECK[@]}"; do
    if systemctl is-active --quiet "$svc" 2>/dev/null; then
        ok "$svc is running"
    else
        fail "$svc is NOT running"
    fi
done

section "RECENT ERRORS (last hour)"
ERRORS=$(journalctl -p err --since "1 hour ago" -n "$LOG_LINES_TO_SHOW" \
    --no-pager 2>/dev/null | grep -v "^-- " || true)
if [[ -z "$ERRORS" ]]; then
    ok "No errors in the past hour"
else
    echo "$ERRORS" | while IFS= read -r line; do warn "$line"; done
fi

section "TOP 5 PROCESSES BY CPU"
ps aux --sort=-%cpu | awk 'NR>1 && NR<=6 {printf "  %-10s %5s%% %5s%%  %s\n", $1, $3, $4, $11}'

section "TOP 5 PROCESSES BY MEMORY"
ps aux --sort=-%mem | awk 'NR>1 && NR<=6 {printf "  %-10s %5s%% %5s%%  %s\n", $1, $3, $4, $11}'

echo ""
echo "======================================================"
echo "  End of report — saved to: $REPORT_FILE"
echo "======================================================"
} | tee "$REPORT_FILE"
SCRIPT
chmod +x ~/automation-lab/system-health-report.sh
```

### Run the full health report

```bash
~/automation-lab/system-health-report.sh
```

**Expected output:**
```
======================================================
        SYSTEM HEALTH REPORT
======================================================
  Host     : myhost.local
  Generated: 2025-01-06 11:15:00 UTC
  Kernel   : 5.15.0-91-generic
  Uptime   : up 2 hours, 15 minutes

=== DISK USAGE                                          ===

  [OK]   /                    24%
  [OK]   /boot                18%

=== MEMORY                                              ===

             total    used    free   available
  Mem:        15Gi   3.2Gi   8.1Gi      11.8Gi
  Swap:      2.0Gi      0B   2.0Gi

  [OK]   Available: 11876MB

=== CPU AND LOAD                                        ===

  CPUs     : 8
  Load avg : 0.10 0.12 0.08 2/312 9001
  [OK]   Load 0.10 within threshold (8 CPUs)

=== SERVICE STATUS                                      ===

  [OK]   ssh is running
  [OK]   cron is running
  [OK]   rsyslog is running

=== RECENT ERRORS (last hour)                           ===

  [OK]   No errors in the past hour

=== TOP 5 PROCESSES BY CPU                              ===

  root        0.3%  0.1%  /usr/sbin/sshd
  youruser    0.2%  0.4%  bash

=== TOP 5 PROCESSES BY MEMORY                          ===

  root        0.5%  1.2%  /usr/lib/snapd/snapd
  youruser    0.4%  0.3%  bash

======================================================
  End of report — saved to: /home/youruser/reports/health-20250106-111500.txt
======================================================
[11:15:01] Report complete: /home/youruser/reports/health-20250106-111500.txt
```

### Schedule the report daily at 8 AM

```bash
(crontab -l 2>/dev/null; echo "0 8 * * * $HOME/automation-lab/system-health-report.sh >> $HOME/reports/cron.log 2>&1") | crontab -
crontab -l
```

**Expected output:**
```
*/5 * * * * /home/youruser/automation-lab/health-check.sh
0 8 * * * /home/youruser/automation-lab/system-health-report.sh >> /home/youruser/reports/cron.log 2>&1
```

---

## Key Takeaways

1. **`set -euo pipefail`** at the top of every script is non-negotiable for production automation — silent failures are far worse than loud ones
2. **Functions with local variables** prevent state leakage between components; build a `lib.sh` of reusable helpers early in any project
3. **`${var:-default}` and `${var:?error}`** make scripts self-documenting and safe against unset variables
4. **`trap cleanup EXIT`** ensures resources (lockfiles, temp files, background processes) are always released, even on errors
5. **`xargs -P`** and GNU parallel give easy parallelism — a 4-processor machine can cut sequential file processing time by 4×
6. **Cron is unforgiving with paths** — always use absolute paths in crontab entries and redirect output to a log file
7. **`tee`** is the right way to log script output while still displaying it — never choose between visibility and persistence

## Best Practices Learned

- Keep scripts idempotent — running them twice should be safe and produce the same result
- Use `shellcheck` to lint scripts before deploying: `sudo apt install shellcheck && shellcheck myscript.sh`
- Source shared libraries with `source` or `.` — never copy-paste the same functions into multiple scripts
- Rotate script-generated log files with `logrotate` — add a `/etc/logrotate.d/` config from day one
- Use `crontab -l | crontab -` pattern to add cron entries programmatically without duplicating lines
- Always test cron scripts manually as the cron user first — cron has a minimal `PATH` that differs from interactive shells
- Store secrets in environment variables or vault tools, never hardcoded in scripts

## Next Steps

Congratulations — you've completed the Linux 101 course! You now have foundational skills in:
- Navigating and managing the Linux filesystem (Lessons 1–5)
- Process management and systemd (Lesson 6)
- Package management (Lesson 7)
- Users, permissions, and security (Lesson 8)
- System monitoring and log analysis (Lesson 9)
- Shell automation and scheduling (Lesson 10)

Suggested next courses:
- **Networking** — TCP/IP, iptables, nftables, DNS, TLS/SSL
- **Containers** — Docker fundamentals, building images, docker-compose
- **DevOps-101** — Infrastructure as Code with Terraform, CI/CD pipelines

## Verification Checklist

- [ ] Wrote a script with `set -euo pipefail` and tested error behavior
- [ ] Used `trap` to implement cleanup on EXIT and ERR
- [ ] Built functions with `local` variables and return codes
- [ ] Used all conditional test operators: `-f`, `-d`, `-z`, `-n`, `-eq`, `-gt`
- [ ] Iterated over indexed and associative arrays
- [ ] Applied at least 5 different string parameter expansions (`##`, `%`, `#`, `/`, `,`)
- [ ] Processed files in parallel with `xargs -P`
- [ ] Added and verified a cron job with `crontab -e` and `crontab -l`
- [ ] Ran a one-time scheduled job with `at`
- [ ] Built and ran the full system health report script

## Troubleshooting

**Issue**: Script works interactively but fails in cron
**Solution**: Cron has a minimal PATH. Add `PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin` at the top of your crontab or use absolute paths for all commands.

**Issue**: `set -u` causes script to fail on empty array iteration
**Solution**: Use `${array[@]+"${array[@]}"}` to safely expand possibly-empty arrays, or check length first: `[[ ${#array[@]} -eq 0 ]] && return`

**Issue**: `trap ERR` triggers inside functions even when caller handles the error
**Solution**: Functions inherit traps from the calling shell. Use `set +e` around known-failing commands that you handle explicitly, then re-enable with `set -e`.

**Issue**: `xargs` fails with "Argument list too long"
**Solution**: Use `-n` to limit arguments per execution: `xargs -n 100 command` or split the input with `split` first.

**Issue**: Cron job runs but produces no output / silent failure
**Solution**: Redirect both stdout and stderr: `*/5 * * * * /path/to/script.sh >> /var/log/myscript.log 2>&1` and inspect the log file.

**Issue**: Script runs fine as user but fails with `sudo` in cron
**Solution**: `sudo` requires a TTY by default. Use `sudo -n command` (non-interactive) and ensure the sudoers `NOPASSWD` rule covers the specific command.
