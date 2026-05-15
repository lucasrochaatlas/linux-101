# Lesson 10: Advanced Shell & Automation

## Learning Objectives
- Write robust shell scripts with proper error handling
- Use conditionals, loops, and functions effectively
- Schedule recurring tasks with cron
- Process data in parallel with `xargs` and `parallel`
- Build a comprehensive system automation script

## Key Concepts

### Shell Scripting Best Practices

Always start scripts with a proper header:

```bash
#!/bin/bash
# script-name.sh — Short description of what this script does
# Usage: ./script-name.sh [options] <argument>
set -euo pipefail
# -e: exit on error
# -u: treat unset variables as errors
# -o pipefail: pipe fails if any command in it fails
```

### Conditionals

```bash
# if/elif/else
if [ "$STATUS" = "running" ]; then
  echo "Service is up"
elif [ "$STATUS" = "stopped" ]; then
  echo "Service is down"
else
  echo "Unknown status: $STATUS"
fi

# [[ ]] — preferred for string comparisons (bash-specific)
if [[ "$NAME" == "admin" ]]; then
  echo "Admin user"
fi

# File test operators
if [[ -f "/etc/app.conf" ]]; then    # -f: regular file
  echo "Config exists"
fi

# Test operators
# -f FILE   regular file exists
# -d DIR    directory exists
# -e PATH   path exists (any type)
# -r FILE   file is readable
# -x FILE   file is executable
# -z STR    string is empty
# -n STR    string is non-empty
# -eq       numeric equal
# -ne       numeric not equal
# -lt / -gt numeric less/greater than

# Inline conditional (ternary-like)
[[ -f /tmp/lockfile ]] && echo "Lock exists" || echo "No lock"
```

### Loops

```bash
# for loop — iterate a list
for server in web-01 web-02 db-01; do
  echo "Checking $server..."
  ping -c 1 -W 1 "$server" > /dev/null 2>&1 && echo "$server: UP" || echo "$server: DOWN"
done

# for loop — iterate files
for logfile in /var/log/*.log; do
  lines=$(wc -l < "$logfile")
  echo "$logfile: $lines lines"
done

# for loop — C-style
for ((i=1; i<=5; i++)); do
  echo "Iteration $i"
done

# while loop
RETRIES=0
MAX=3
while [[ $RETRIES -lt $MAX ]]; do
  curl -sf "https://example.com/health" && break
  ((RETRIES++))
  echo "Attempt $RETRIES failed, retrying..."
  sleep 2
done

# Read lines from a file
while IFS= read -r line; do
  echo "Processing: $line"
done < /etc/hosts

# Infinite loop with break
while true; do
  if [[ -f /tmp/stop ]]; then
    echo "Stop file found, exiting"
    break
  fi
  echo "Still running..."
  sleep 5
done
```

### Functions

```bash
# Define a function
log() {
  local level="$1"
  local message="$2"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $message"
}

# Function with return value
check_service() {
  local service="$1"
  if systemctl is-active --quiet "$service" 2>/dev/null; then
    return 0  # success
  else
    return 1  # failure
  fi
}

# Call functions
log "INFO" "Script started"
if check_service "ssh"; then
  log "INFO" "SSH is running"
else
  log "ERROR" "SSH is not running"
fi

# Local variables (do not pollute global scope)
calculate_disk_pct() {
  local mount="$1"
  local used
  used=$(df "$mount" | awk 'NR==2 {print $5}' | tr -d '%')
  echo "$used"
}
DISK_PCT=$(calculate_disk_pct "/")
echo "Root disk: ${DISK_PCT}% used"
```

### Error Handling

```bash
#!/bin/bash
set -euo pipefail

# Trap errors with a handler
handle_error() {
  local exit_code=$?
  local line_number=$1
  echo "ERROR: Command failed at line $line_number with exit code $exit_code"
  cleanup
  exit 1
}
trap 'handle_error $LINENO' ERR

# Cleanup on exit
cleanup() {
  echo "Cleaning up..."
  rm -f /tmp/myscript.lock
}
trap cleanup EXIT

# Create lock file to prevent concurrent runs
LOCKFILE="/tmp/myscript.lock"
if [[ -f "$LOCKFILE" ]]; then
  echo "Script already running (lock file exists: $LOCKFILE)"
  exit 1
fi
touch "$LOCKFILE"

# Allow specific commands to fail
grep "pattern" file || true   # || true: ignore failure
```

### Arrays

```bash
# Indexed array
servers=("web-01" "web-02" "db-01" "cache-01")

# Access elements
echo "${servers[0]}"         # First element: web-01
echo "${servers[-1]}"        # Last element: cache-01
echo "${#servers[@]}"        # Length: 4
echo "${servers[@]}"         # All elements

# Iterate
for server in "${servers[@]}"; do
  echo "Server: $server"
done

# Add element
servers+=("worker-01")

# Associative array (bash 4+)
declare -A SERVICES
SERVICES["web"]="nginx"
SERVICES["db"]="postgresql"
SERVICES["cache"]="redis"

for role in "${!SERVICES[@]}"; do
  echo "$role runs ${SERVICES[$role]}"
done
```

### xargs — Process Input in Parallel

```bash
# Run a command for each input line
cat hosts.txt | xargs -I{} ping -c 1 {}

# Parallel execution (-P = number of parallel jobs)
cat hosts.txt | xargs -P 4 -I{} ping -c 1 {}

# Find and process
find . -name "*.log" | xargs -P 2 gzip

# Limit items per invocation (-n)
echo "a b c d e" | xargs -n 2 echo
# Output:
# a b
# c d
# e

# Handle filenames with spaces (use null delimiter)
find . -name "*.txt" -print0 | xargs -0 wc -l
```

### tee — Split Output

```bash
# Write to file AND display on screen simultaneously
./deploy.sh | tee deploy.log

# Append mode
./script.sh | tee -a master.log

# Feed to multiple commands
cat access.log | tee >(grep ERROR > errors.log) >(grep WARN > warnings.log) > /dev/null
```

### Cron — Scheduled Jobs

```bash
# Edit crontab
crontab -e

# List crontab
crontab -l

# Cron syntax:
# ┌─────────── minute (0-59)
# │ ┌───────── hour (0-23)
# │ │ ┌─────── day of month (1-31)
# │ │ │ ┌───── month (1-12)
# │ │ │ │ ┌─── day of week (0-7, 0=Sunday)
# │ │ │ │ │
# * * * * * command
```

**Common cron schedules:**

```
*/5 * * * *        Every 5 minutes
0 * * * *          Every hour (at :00)
0 9 * * 1-5        Every weekday at 9am
0 2 * * *          Every day at 2am
0 0 1 * *          First day of every month at midnight
@reboot            At system startup
@daily             Once a day (= 0 0 * * *)
@weekly            Once a week
@monthly           Once a month
```

```bash
# Add cron job via command line (appends to existing crontab)
(crontab -l 2>/dev/null; echo "*/5 * * * * /home/user/scripts/health-check.sh >> /var/log/health.log 2>&1") | crontab -

# Remove a cron job
crontab -l | grep -v "health-check.sh" | crontab -
```

## Exercise 1: Functions and Error Handling

```bash
mkdir -p ~/linux-101-lab/lesson-10
cat > ~/linux-101-lab/lesson-10/lib.sh << 'EOF'
#!/bin/bash
# lib.sh - Shared library functions

# Logging
log_info()  { echo "[$(date '+%H:%M:%S')] INFO  $*"; }
log_warn()  { echo "[$(date '+%H:%M:%S')] WARN  $*" >&2; }
log_error() { echo "[$(date '+%H:%M:%S')] ERROR $*" >&2; }

# Check if a command exists
require_cmd() {
  local cmd="$1"
  if ! command -v "$cmd" &>/dev/null; then
    log_error "Required command not found: $cmd"
    return 1
  fi
  return 0
}

# Retry a command N times
retry() {
  local max="$1"
  shift
  local count=0
  until "$@"; do
    ((count++))
    if [[ $count -ge $max ]]; then
      log_error "Command failed after $max attempts: $*"
      return 1
    fi
    log_warn "Attempt $count/$max failed, retrying in 2s..."
    sleep 2
  done
}

# Check disk usage and alert
check_disk() {
  local mount="${1:-/}"
  local threshold="${2:-80}"
  local used
  used=$(df "$mount" | awk 'NR==2 {print $5}' | tr -d '%')
  if (( used > threshold )); then
    log_warn "Disk $mount is ${used}% full (threshold: ${threshold}%)"
    return 1
  fi
  log_info "Disk $mount is ${used}% full — OK"
  return 0
}
EOF

# Test the library
source ~/linux-101-lab/lesson-10/lib.sh
log_info "Testing library functions"
require_cmd curl && log_info "curl is available"
check_disk "/" 95
echo "Exit code: $?"
```

## Exercise 2: Loops and Arrays

```bash
cd ~/linux-101-lab/lesson-10

# Create a servers list
cat > servers.txt << 'EOF'
8.8.8.8
8.8.4.4
1.1.1.1
192.0.2.1
EOF

# Ping sweep with array
mapfile -t HOSTS < servers.txt

echo "=== Connectivity Check ==="
ONLINE=0
OFFLINE=0

for host in "${HOSTS[@]}"; do
  if ping -c 1 -W 2 "$host" > /dev/null 2>&1; then
    echo "✓ $host"
    ((ONLINE++))
  else
    echo "✗ $host (unreachable)"
    ((OFFLINE++))
  fi
done

echo ""
echo "Summary: $ONLINE online, $OFFLINE offline"
```

## Exercise 3: xargs for Parallel Processing

```bash
cd ~/linux-101-lab/lesson-10

# Create sample files
for i in $(seq 1 10); do
  dd if=/dev/urandom bs=1k count=$((RANDOM % 100 + 10)) of="file-$i.dat" 2>/dev/null
done

echo "=== Sequential processing ==="
time for f in file-*.dat; do
  md5sum "$f"
done > checksums-sequential.txt

echo ""
echo "=== Parallel processing (4 workers) ==="
time ls file-*.dat | xargs -P 4 md5sum > checksums-parallel.txt

echo ""
echo "Results match: $(diff -q checksums-sequential.txt <(sort checksums-parallel.txt) && echo 'YES' || echo 'NO - check order')"

# Compress all files in parallel
echo ""
echo "=== Parallel compression ==="
ls file-*.dat | xargs -P 4 gzip -k
ls *.gz | head -5
```

## Exercise 4: Setting Up Cron Jobs

```bash
# Create a script suitable for cron
cat > ~/linux-101-lab/scripts/daily-report.sh << 'EOF'
#!/bin/bash
# daily-report.sh — Daily system health snapshot
set -uo pipefail

REPORT_DIR="$HOME/linux-101-lab/reports"
REPORT_FILE="$REPORT_DIR/daily-$(date +%Y%m%d).txt"

mkdir -p "$REPORT_DIR"

{
  echo "=== Daily Report: $(date) ==="
  echo ""
  echo "--- Disk Usage ---"
  df -h /
  echo ""
  echo "--- Memory ---"
  free -h
  echo ""
  echo "--- System Load ---"
  uptime
  echo ""
  echo "--- Recent Errors ---"
  journalctl -p err --since "24 hours ago" --no-pager -q 2>/dev/null | tail -10 || echo "No errors (or journalctl unavailable)"
} > "$REPORT_FILE"

echo "Report written to: $REPORT_FILE"
EOF

chmod +x ~/linux-101-lab/scripts/daily-report.sh

# Test it manually
~/linux-101-lab/scripts/daily-report.sh
cat ~/linux-101-lab/reports/daily-$(date +%Y%m%d).txt

# Show how to add to cron (prints command only, does not modify crontab)
echo ""
echo "=== To schedule this daily at 8am, add to crontab ==="
echo "Run: crontab -e"
echo "Add: 0 8 * * * $HOME/linux-101-lab/scripts/daily-report.sh >> $HOME/linux-101-lab/logs/cron.log 2>&1"
```

## Exercise 5: The Final Automation Script

Build a comprehensive system health report that uses concepts from all 10 lessons:

```bash
cat > ~/linux-101-lab/scripts/syshealth.sh << 'SCRIPT'
#!/bin/bash
# syshealth.sh — Comprehensive system health report
# Usage: ./syshealth.sh [--output FILE] [--quiet]
set -euo pipefail

# ── Configuration ──────────────────────────────────────────────────────────────
OUTPUT_FILE=""
QUIET=false
DISK_THRESHOLD=80
MEM_THRESHOLD=85
LAB_DIR="$HOME/linux-101-lab"

# ── Parse arguments ─────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --output) OUTPUT_FILE="$2"; shift 2 ;;
    --quiet)  QUIET=true; shift ;;
    *)        echo "Unknown option: $1"; exit 1 ;;
  esac
done

# ── Logging ─────────────────────────────────────────────────────────────────
log() {
  local msg="$1"
  $QUIET || echo "$msg"
  [[ -n "$OUTPUT_FILE" ]] && echo "$msg" >> "$OUTPUT_FILE"
}

# ── Initialize output ────────────────────────────────────────────────────────
if [[ -n "$OUTPUT_FILE" ]]; then
  mkdir -p "$(dirname "$OUTPUT_FILE")"
  > "$OUTPUT_FILE"  # Clear file
fi

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
HOSTNAME=$(hostname)

log "╔══════════════════════════════════════╗"
log "║   System Health Report               ║"
log "╚══════════════════════════════════════╝"
log "Host:      $HOSTNAME"
log "Timestamp: $TIMESTAMP"
log ""

# ── 1. Disk Usage ────────────────────────────────────────────────────────────
log "── Disk Usage ──────────────────────────────"
DISK_USED=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
log "$(df -h / | tail -1)"
if (( DISK_USED >= DISK_THRESHOLD )); then
  log "⚠  WARNING: Disk at ${DISK_USED}% (threshold: ${DISK_THRESHOLD}%)"
fi

# Top 5 largest directories in /var/log
log ""
log "Top directories by size in /var/log:"
du -sh /var/log/*/ 2>/dev/null | sort -rh | head -5 | while read size dir; do
  log "  $size  $dir"
done

# ── 2. Memory ────────────────────────────────────────────────────────────────
log ""
log "── Memory ──────────────────────────────────"
log "$(free -h | grep -E 'Mem|Swap')"
MEM_PCT=$(free | awk '/^Mem:/ {printf "%.0f", $3/$2*100}')
if (( MEM_PCT >= MEM_THRESHOLD )); then
  log "⚠  WARNING: Memory at ${MEM_PCT}%"
fi

# ── 3. CPU Load ──────────────────────────────────────────────────────────────
log ""
log "── CPU Load ────────────────────────────────"
log "$(uptime)"
log "CPU cores: $(nproc)"

# ── 4. Top Processes ─────────────────────────────────────────────────────────
log ""
log "── Top 5 Processes by CPU ──────────────────"
ps aux --sort=-%cpu | awk 'NR==1 || NR<=6 {printf "%-10s %-6s %-6s %s\n", $1, $2, $3, $11}' | while read line; do
  log "  $line"
done

# ── 5. Network Connectivity ──────────────────────────────────────────────────
log ""
log "── Network ─────────────────────────────────"
for host in "8.8.8.8" "1.1.1.1"; do
  if ping -c 1 -W 2 "$host" > /dev/null 2>&1; then
    log "  ✓ $host reachable"
  else
    log "  ✗ $host UNREACHABLE"
  fi
done
log "Listening ports: $(ss -tuln | grep LISTEN | wc -l)"

# ── 6. Recent Log Errors ─────────────────────────────────────────────────────
log ""
log "── Recent Errors (last hour) ───────────────"
ERROR_COUNT=$(journalctl -p err --since "1 hour ago" --no-pager -q 2>/dev/null | wc -l || echo 0)
log "System errors in last hour: $ERROR_COUNT"
if [[ -f "$LAB_DIR/logs/app.log" ]]; then
  APP_ERRORS=$(grep -c "ERROR" "$LAB_DIR/logs/app.log" 2>/dev/null || echo 0)
  log "App log errors: $APP_ERRORS"
fi

# ── 7. Running Services ───────────────────────────────────────────────────────
log ""
log "── Key Services ────────────────────────────"
for svc in ssh cron; do
  if systemctl is-active --quiet "$svc" 2>/dev/null; then
    log "  ✓ $svc is running"
  else
    log "  ✗ $svc is NOT running (or systemd unavailable)"
  fi
done

log ""
log "══════════════════════════════════════════"
log "Report complete. $(date '+%H:%M:%S')"
SCRIPT

chmod +x ~/linux-101-lab/scripts/syshealth.sh

# Run it
~/linux-101-lab/scripts/syshealth.sh

# Run with output file
~/linux-101-lab/scripts/syshealth.sh --output ~/linux-101-lab/reports/syshealth-$(date +%Y%m%d).txt
echo "Report saved to: ~/linux-101-lab/reports/"
ls ~/linux-101-lab/reports/
```

## Key Takeaways

1. **`set -euo pipefail`** is your safety net — always use it in production scripts
2. **Functions keep scripts DRY** — extract repeated logic, use `local` variables
3. **`trap`** lets you handle errors and clean up on exit
4. **`xargs -P N`** runs tasks in parallel — dramatically speeds up bulk operations
5. **Cron syntax is**: `minute hour dom month dow command`
6. **Always test scripts** with `bash -n` (syntax check) and `bash -x` (trace) before production

## Best Practices Learned

- Write scripts defensively: validate input, check file existence before using
- Use `#!/usr/bin/env bash` instead of `#!/bin/bash` for portability
- Log with timestamps and levels (INFO/WARN/ERROR)
- Use a lockfile to prevent concurrent script execution
- Redirect cron output: `cmd >> /var/log/name.log 2>&1`
- Test cron scripts manually first, then schedule
- Comment complex logic — your future self will thank you

## Next Steps

Congratulations on completing the Linux 101 course! You now have a solid foundation in:
- Linux filesystem and navigation
- Shell scripting and automation
- Text processing pipelines
- File management and archiving
- Networking and connectivity
- Process and service management
- Package management
- Users and permissions
- System monitoring and logging

**Recommended next steps:**
- [DevOps 101](https://github.com/lucasrochaatlas/devops-101) — Infrastructure as Code, cloud tools
- Practice: automate your own workflows using the scripts you've built
- Explore: `zsh` and `fish` as alternatives to bash
- Deep dive: `awk` and `sed` for advanced text processing

## Verification Checklist

- [ ] Used `set -euo pipefail` in a script
- [ ] Created a function with local variables and return codes
- [ ] Used `trap` to handle errors and cleanup
- [ ] Wrote a `for` loop iterating over an array
- [ ] Used `while` loop with a break condition
- [ ] Used `xargs -P` for parallel processing
- [ ] Built a cron-ready script with proper logging
- [ ] Created and ran the `syshealth.sh` script

## Troubleshooting

**Issue**: Script fails silently due to `set -e`
**Solution**: Add `|| true` to commands that are allowed to fail, or use `if cmd; then ...; fi` pattern.

**Issue**: Cron job doesn't run
**Solution**: Check `crontab -l` to confirm it's saved. Check `/var/log/syslog` or `journalctl | grep cron`. Ensure script is executable and uses absolute paths.

**Issue**: `declare -A` associative arrays fail
**Solution**: Requires bash 4+. Check: `bash --version`. macOS ships bash 3 — install bash 5 via Homebrew.

**Issue**: `xargs` fails with "argument list too long"
**Solution**: Use `-n 100` to batch items: `cat list.txt | xargs -n 100 command`

**Issue**: `trap ERR` doesn't catch all errors
**Solution**: `set -e` must be active for `trap ERR` to fire. Functions need `set -E` to inherit the trap.
