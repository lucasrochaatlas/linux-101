# Lesson 2: Shell Basics

## Learning Objectives
- Understand what a shell is and the difference between interactive and non-interactive sessions
- Declare and use variables with correct quoting and expansion syntax
- Read and use special shell variables (`$?`, `$$`, `$@`, `$#`, etc.)
- Configure shell history for efficient command recall
- Define aliases and persist them across sessions
- Redirect input/output and build command pipelines
- Write a practical bash script using here-docs, command substitution, and proper error handling

## Key Concepts

### What is a Shell?

A shell is a command interpreter — it reads input (from a terminal or a script), expands tokens, and executes commands. On Ubuntu/Debian the default shell is **Bash** (Bourne Again Shell).

- **Interactive login shell**: started when you `ssh` into a machine or open a virtual console. Reads `/etc/profile`, then `~/.bash_profile` or `~/.profile`.
- **Interactive non-login shell**: a new terminal tab/window. Reads `~/.bashrc`.
- **Non-interactive shell**: a script run via `bash script.sh`. Reads `$BASH_ENV` if set.

```
/etc/profile          → system-wide, login shells
~/.bash_profile       → user, login shells (sources ~/.bashrc if present)
~/.bashrc             → user, interactive non-login shells
~/.profile            → used by sh/dash; bash falls back here if .bash_profile absent
```

> **Rule of thumb**: put environment variables and PATH changes in `~/.bashrc` (and source it from `~/.bash_profile` for full coverage).

### Variables

```bash
NAME="Alice"         # assignment — no spaces around =
echo $NAME           # simple reference
echo "${NAME}s"      # unambiguous expansion: prints "Alices"
echo "${NAME:-Bob}"  # default: uses Bob if NAME is unset or empty
echo "${NAME:=Bob}"  # assign default: also sets NAME if empty
echo "${NAME:+set}"  # alternate: prints "set" only if NAME has a value
```

**Single vs double quotes:**

| Syntax | Expands Variables? | Expands Globs? |
|--------|-------------------|----------------|
| `'...'` | No  | No |
| `"..."` | Yes | No |
| `` `...` `` / `$(...)` | Yes — command substitution | N/A |

### Special Variables

| Variable | Meaning |
|----------|---------|
| `$0`  | Name of the script/shell |
| `$1`–`$9` | Positional parameters |
| `$#`  | Number of arguments |
| `$@`  | All arguments as separate words |
| `$*`  | All arguments as a single word |
| `$?`  | Exit code of the last command |
| `$$`  | PID of the current shell |
| `$!`  | PID of the last background command |
| `$_`  | Last argument of the previous command |

### Redirections

| Syntax | Effect |
|--------|--------|
| `cmd > file`  | Overwrite file with stdout |
| `cmd >> file` | Append stdout to file |
| `cmd < file`  | Read stdin from file |
| `cmd 2> file` | Redirect stderr to file |
| `cmd 2>&1`    | Redirect stderr to stdout |
| `cmd &> file` | Redirect both stdout and stderr |
| `cmd > /dev/null 2>&1` | Discard all output |

### Here-doc and Here-string

```bash
# Here-doc: multi-line stdin
cat << 'EOF'
This text is NOT expanded: $HOME
EOF

# Here-doc with expansion (no quotes around EOF)
cat << EOF
Your home is: $HOME
EOF

# Here-string: single-line stdin
grep "pattern" <<< "some string to search in"
```

### Pipes

```bash
command1 | command2 | command3
```

stdout of each command becomes stdin of the next. stderr does NOT flow through the pipe unless you redirect it: `2>&1 |`

## Exercise 1: Variables and Quoting

```bash
# Basic assignment and expansion
APP_NAME="mywebapp"
APP_VERSION="2.4.1"
APP_ENV="production"

echo "Deploying ${APP_NAME} v${APP_VERSION} to ${APP_ENV}"
# Expected output:
# Deploying mywebapp v2.4.1 to production

# Default values — useful in scripts that accept optional env vars
DB_HOST="${DB_HOST:-localhost}"
DB_PORT="${DB_PORT:-5432}"
echo "Connecting to ${DB_HOST}:${DB_PORT}"
# Expected output (if DB_HOST/DB_PORT are not set):
# Connecting to localhost:5432

# Single vs double quotes
echo "Home dir: $HOME"
# Expected output:
# Home dir: /home/ubuntu

echo 'Home dir: $HOME'
# Expected output (literal, no expansion):
# Home dir: $HOME

# Command substitution
TODAY=$(date +%Y-%m-%d)
KERNEL=$(uname -r)
echo "Date: $TODAY | Kernel: $KERNEL"
# Expected output:
# Date: 2024-01-15 | Kernel: 5.15.0-91-generic

# Arithmetic expansion
CORES=$(nproc)
WORKERS=$((CORES * 2))
echo "CPU cores: $CORES → workers: $WORKERS"
# Expected output (example on 4-core machine):
# CPU cores: 4 → workers: 8
```

## Exercise 2: Special Variables in a Script

```bash
# Create a demo script
cat > ~/linux101/show-args.sh << 'EOF'
#!/bin/bash
echo "Script name : $0"
echo "First arg   : $1"
echo "Second arg  : $2"
echo "All args    : $@"
echo "Arg count   : $#"
echo "Shell PID   : $$"

# Run a command and check its exit code
ls "$1" > /dev/null 2>&1
echo "Exit code of 'ls $1': $?"
EOF

chmod +x ~/linux101/show-args.sh
~/linux101/show-args.sh /etc /var /tmp
# Expected output:
# Script name : /home/ubuntu/linux101/show-args.sh
# First arg   : /etc
# Second arg  : /var
# All args    : /etc /var /tmp
# Arg count   : 3
# Shell PID   : 12345
# Exit code of 'ls /etc': 0

~/linux101/show-args.sh /does/not/exist
# Expected output:
# Exit code of 'ls /does/not/exist': 2
```

## Exercise 3: Shell History

```bash
# Show the last 15 history entries
history 15
# Expected output (your recent commands):
# 1001  ls -la
# 1002  cd ~/linux101
# ...

# Re-run the most recent command
!!

# Search history interactively (press Ctrl+R then type)
# Ctrl+R → type "docker" → cycles through matching commands

# Increase history size (add to ~/.bashrc for persistence)
echo 'export HISTSIZE=10000' >> ~/.bashrc
echo 'export HISTFILESIZE=20000' >> ~/.bashrc
echo 'export HISTCONTROL=ignoredups:erasedups' >> ~/.bashrc  # no duplicates
echo 'export HISTTIMEFORMAT="%F %T  "' >> ~/.bashrc          # timestamps

# Apply immediately
source ~/.bashrc

# Now history entries show timestamps
history 5
# Expected output:
# 1005  2024-01-15 09:12:01  history 15
# 1006  2024-01-15 09:12:05  source ~/.bashrc
# ...
```

## Exercise 4: Aliases

```bash
# Define temporary aliases (lost when shell closes)
alias ll='ls -lh --color=auto'
alias la='ls -lha --color=auto'
alias gs='git status'
alias gp='git pull'
alias k='kubectl'
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'

# Test them
ll /etc | head -5
# Expected output:
# total 1.1M
# -rw-r--r-- 1 root root  18K Jan  1 00:00 adduser.conf
# ...

# See all defined aliases
alias
# Expected output includes all defined aliases

# Remove an alias
unalias gs
alias gs 2>&1 || echo "alias 'gs' removed"
# Expected output:
# alias 'gs' removed

# Persist useful aliases in ~/.bashrc
cat >> ~/.bashrc << 'EOF'

# --- Custom aliases ---
alias ll='ls -lh --color=auto'
alias la='ls -lha --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias k='kubectl'
EOF

source ~/.bashrc
```

## Exercise 5: Redirections and Pipes

```bash
mkdir -p ~/linux101/redirections && cd ~/linux101/redirections

# Overwrite a file with stdout
echo "first line" > output.txt
cat output.txt
# Expected output:
# first line

# Append
echo "second line" >> output.txt
cat output.txt
# Expected output:
# first line
# second line

# Redirect stderr only
ls /nonexistent 2> errors.txt
cat errors.txt
# Expected output:
# ls: cannot access '/nonexistent': No such file or directory

# Redirect both stdout and stderr to the same file
ls /etc /nonexistent &> combined.txt
cat combined.txt
# Expected output:
# ls: cannot access '/nonexistent': No such file or directory
# /etc:
# adduser.conf
# ...

# Discard all output
apt-get install -y nonexistentpackage > /dev/null 2>&1 || true

# Pipe: count lines in /etc
ls /etc | wc -l
# Expected output (approximate):
# 173

# Pipe chain: find the 5 largest files in /var/log
du -sh /var/log/* 2>/dev/null | sort -rh | head -5
# Expected output (example):
# 48M  /var/log/journal
# 1.2M /var/log/syslog
# 240K /var/log/auth.log

# Here-string: check if a string matches a pattern
grep -c "error" <<< "no errors found here"
# Expected output:
# 0

grep -c "error" <<< "error: disk full"
# Expected output:
# 1
```

## Exercise 6: Lab — Log Summary Report Script

Build a script that scans a directory of log files and prints a summary report.

```bash
mkdir -p ~/linux101/log-lab/logs
cd ~/linux101/log-lab

# Generate realistic fake log files
for i in 1 2 3; do
  cat > logs/app-2024-01-1${i}.log << EOF
2024-01-1${i} 08:00:01 INFO  [api]    GET /health 200
2024-01-1${i} 08:01:22 ERROR [db]     Connection timeout after 30s
2024-01-1${i} 08:02:05 INFO  [api]    POST /users 201
2024-01-1${i} 08:03:44 WARN  [cache]  Cache miss ratio 0.72
2024-01-1${i} 08:04:10 ERROR [api]    GET /orders/99 500 - Internal Server Error
2024-01-1${i} 08:05:30 INFO  [api]    GET /products 200
2024-01-1${i} 08:06:11 ERROR [worker] Job queue full, dropping task
EOF
done

# Create the report script
cat > summarize-logs.sh << 'SCRIPT'
#!/bin/bash
# summarize-logs.sh — generate a summary report from log files
# Usage: ./summarize-logs.sh <log_directory>

set -euo pipefail   # exit on error, undefined vars, pipe failures

LOG_DIR="${1:-./logs}"
REPORT_DATE=$(date +"%Y-%m-%d %H:%M:%S")
SEPARATOR="========================================"

# Validate directory exists
if [[ ! -d "$LOG_DIR" ]]; then
  echo "ERROR: directory '$LOG_DIR' not found" >&2
  exit 1
fi

LOG_FILES=$(find "$LOG_DIR" -name "*.log" -type f | sort)
FILE_COUNT=$(echo "$LOG_FILES" | grep -c . || true)

echo "$SEPARATOR"
echo "  LOG SUMMARY REPORT"
echo "  Generated: $REPORT_DATE"
echo "$SEPARATOR"
echo ""
echo "Log directory : $LOG_DIR"
echo "Files found   : $FILE_COUNT"
echo ""

TOTAL_LINES=0
TOTAL_ERRORS=0
TOTAL_WARNS=0

while IFS= read -r logfile; do
  [[ -z "$logfile" ]] && continue

  lines=$(wc -l < "$logfile")
  errors=$(grep -c " ERROR " "$logfile" || true)
  warns=$(grep -c " WARN "  "$logfile" || true)

  TOTAL_LINES=$((TOTAL_LINES + lines))
  TOTAL_ERRORS=$((TOTAL_ERRORS + errors))
  TOTAL_WARNS=$((TOTAL_WARNS + warns))

  printf "  %-35s  lines=%-4d  errors=%-3d  warnings=%d\n" \
    "$(basename "$logfile")" "$lines" "$errors" "$warns"
done <<< "$LOG_FILES"

echo ""
echo "--- Totals ---"
echo "  Total lines   : $TOTAL_LINES"
echo "  Total ERRORs  : $TOTAL_ERRORS"
echo "  Total WARNs   : $TOTAL_WARNS"
echo ""

# Print the unique error messages across all files
echo "--- Unique ERROR messages ---"
grep -h " ERROR " $LOG_DIR/*.log 2>/dev/null \
  | awk '{$1=$2=$3=""; print $0}' \
  | sort -u \
  | head -10 \
  | sed 's/^[[:space:]]*/  /'

echo ""
echo "$SEPARATOR"
SCRIPT

chmod +x summarize-logs.sh

# Run the script
./summarize-logs.sh logs
# Expected output:
# ========================================
#   LOG SUMMARY REPORT
#   Generated: 2024-01-15 09:30:00
# ========================================
#
# Log directory : logs
# Files found   : 3
#
#   app-2024-01-11.log                   lines=7     errors=3    warnings=1
#   app-2024-01-12.log                   lines=7     errors=3    warnings=1
#   app-2024-01-13.log                   lines=7     errors=3    warnings=1
#
# --- Totals ---
#   Total lines   : 21
#   Total ERRORs  : 9
#   Total WARNs   : 3
#
# --- Unique ERROR messages ---
#   [api]    GET /orders/99 500 - Internal Server Error
#   [db]     Connection timeout after 30s
#   [worker] Job queue full, dropping task

# Test with wrong directory
./summarize-logs.sh /nonexistent 2>&1 || true
# Expected output:
# ERROR: directory '/nonexistent' not found
```

## Key Takeaways

1. **`.bashrc` vs `.bash_profile`**: put aliases and functions in `.bashrc`; it's sourced for every interactive shell. Source `.bashrc` from `.bash_profile` to cover login shells too.
2. **Always quote variables**: use `"${VAR}"` to prevent word-splitting and glob expansion bugs
3. **`$?` tells you if a command succeeded** — 0 means success, anything else is failure
4. **`set -euo pipefail`** at the top of every script stops silent failures from propagating
5. **Here-docs** are the cleanest way to write multi-line strings inline in a script
6. **Pipes compose small tools** into powerful one-liners — this is the Unix philosophy

## Best Practices Learned

- Always use `#!/bin/bash` (or `#!/usr/bin/env bash`) as the shebang line
- Add `set -euo pipefail` to production scripts to catch errors early
- Quote all variable expansions: `"$VAR"` not `$VAR`
- Use `${VAR:-default}` instead of relying on empty strings
- Store frequently used aliases in `~/.bashrc` under a clearly marked section
- Avoid parsing `ls` output — use `find` or shell globs in scripts
- Redirect stderr (`2>&1`) when you want to capture or discard error messages

## Next Steps

In [Lesson 3](./lesson-03-text-processing.md) we'll learn:
- Searching text with `grep` and regular expressions
- Transforming streams with `sed` and `awk`
- Building complex text-processing pipelines

## Verification Checklist

- [ ] Declared variables with and without default values
- [ ] Observed the difference between single and double quotes with `echo`
- [ ] Used `$?` to check the exit code of a command
- [ ] Used command substitution `$(...)` to capture output
- [ ] Configured `HISTSIZE` and `HISTTIMEFORMAT` in `~/.bashrc`
- [ ] Created at least 3 persistent aliases in `~/.bashrc`
- [ ] Used `>`, `>>`, `2>`, and `&>` redirections
- [ ] Wrote and ran the log summary script successfully

## Troubleshooting

**Issue**: Changes to `~/.bashrc` are not taking effect
**Solution**: Run `source ~/.bashrc` or `. ~/.bashrc` — changes only apply to new shells unless sourced

**Issue**: Script exits with "unbound variable" error after adding `set -u`
**Solution**: Use `${VAR:-}` to provide an empty default, or `${VAR:-somedefault}` for a real default

**Issue**: `set -e` causes the script to exit inside an `if` condition
**Solution**: Commands in `if`, `while`, and `||`/`&&` chains do not trigger `set -e` — this is by design. Use them for deliberate error handling

**Issue**: Alias not found inside a script
**Solution**: Aliases are only available in interactive shells. Use shell functions instead, or source your `.bashrc` explicitly

**Issue**: Heredoc content has unexpected leading whitespace
**Solution**: Use `<<-EOF` (with a dash) and indent with tabs only — bash strips leading tabs when using `<<-`
