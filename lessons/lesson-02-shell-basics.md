# Lesson 2: Shell Basics

## Learning Objectives
- Understand what a shell is and how Bash works
- Use variables, quoting, and parameter expansion effectively
- Customize your shell environment with aliases and `.bashrc`
- Master pipes and redirections to chain and control data flow
- Write a basic shell script

## Key Concepts

### What is a Shell?

A shell is a command-line interpreter that reads your input and executes programs. **Bash** (Bourne Again SHell) is the most common shell on Linux.

```bash
echo $SHELL        # Your current shell
cat /etc/shells    # All installed shells
bash --version     # Bash version
```

### Interactive vs Non-interactive Shells

- **Interactive**: You type commands and see output (your terminal session)
- **Non-interactive**: Scripts running in the background — no user input

### Variables

```bash
# Assign a variable (no spaces around =)
NAME="Alice"
AGE=30

# Use a variable with $
echo "Hello, $NAME. You are $AGE years old."

# Curly braces (use when needed to avoid ambiguity)
echo "File: ${NAME}_report.txt"

# Default value if variable is unset
echo ${GREETING:-"Hello, World"}

# Read-only variable
readonly PI=3.14159

# Unset a variable
unset AGE
```

### Quoting

```bash
# Double quotes: variables ARE expanded
NAME="Alice"
echo "Hello, $NAME"     # → Hello, Alice

# Single quotes: variables are NOT expanded
echo 'Hello, $NAME'     # → Hello, $NAME

# Backslash: escape a single character
echo "Price: \$5.00"    # → Price: $5.00
```

### Special Variables

| Variable | Meaning |
|----------|---------|
| `$0`     | Name of the script/shell |
| `$1`–`$9`| Positional arguments |
| `$#`     | Number of arguments |
| `$@`     | All arguments (as separate words) |
| `$*`     | All arguments (as one string) |
| `$?`     | Exit status of last command (0 = success) |
| `$$`     | PID of the current shell |
| `$!`     | PID of last background process |

### Command Substitution

```bash
# Use output of a command as a value
TODAY=$(date +%Y-%m-%d)
echo "Today is $TODAY"

# Count files
FILE_COUNT=$(ls ~/linux-101-lab | wc -l)
echo "Lab has $FILE_COUNT items"

# Nested (use $() not backticks for clarity)
UPTIME=$(uptime -p)
echo "Server has been up: $UPTIME"
```

### Pipes and Redirections

```bash
# Pipe: send stdout of cmd1 as stdin of cmd2
ls -la | grep ".txt"
cat /etc/passwd | grep "bash" | cut -d: -f1

# Redirect stdout to a file (overwrite)
echo "log entry" > /tmp/test.log

# Redirect stdout to a file (append)
echo "another entry" >> /tmp/test.log

# Redirect stderr to a file
ls /nonexistent 2> /tmp/errors.log

# Redirect both stdout and stderr
./script.sh > /tmp/output.log 2>&1

# Discard output (send to null device)
ls /nonexistent 2>/dev/null

# Redirect stdin from a file
sort < unsorted.txt

# Here-doc: pass multiline text to a command
cat <<EOF
Line 1
Line 2
Line 3
EOF

# Here-string: pass a string as stdin
grep "root" <<< "root:x:0:0:root:/root:/bin/bash"
```

## Exercise 1: Variables and Expansion

```bash
cd ~/linux-101-lab
mkdir -p lesson-02
cd lesson-02

# Basic assignment
PROJECT="myapp"
VERSION="1.0.0"
ENV="production"

# Combine variables
ARTIFACT="${PROJECT}-${VERSION}-${ENV}.tar.gz"
echo "Artifact name: $ARTIFACT"

# Arithmetic
CPU_CORES=$(nproc)
echo "This machine has $CPU_CORES CPU cores"

# String length
echo "Project name has ${#PROJECT} characters"

# Uppercase/lowercase (bash 4+)
echo ${PROJECT^^}   # MYAPP
echo ${PROJECT,,}   # myapp (if it were uppercase)

# Check exit code
ls /tmp > /dev/null 2>&1
echo "Exit code: $?"   # 0 = success

ls /nonexistent > /dev/null 2>&1
echo "Exit code: $?"   # non-zero = failure
```

## Exercise 2: Shell History and Shortcuts

```bash
# Show command history
history | tail -20

# Run last command again
!!

# Run command number 42 from history
!42

# Search history interactively (press Ctrl+R then type)
# Ctrl+R → type "grep" → cycles through previous grep commands

# Show last argument of previous command
echo !$

# Configure history size
echo $HISTSIZE        # Current limit (usually 1000 or 2000)
echo $HISTFILESIZE    # Lines stored in ~/.bash_history

# Clear duplicate entries from history
history | awk '{print $2}' | sort | uniq -c | sort -rn | head -10
```

**Useful keyboard shortcuts:**

| Shortcut | Action |
|----------|--------|
| `Ctrl+R` | Reverse search history |
| `Ctrl+L` | Clear screen (like `clear`) |
| `Ctrl+C` | Kill current command |
| `Ctrl+Z` | Suspend current command |
| `Ctrl+A` | Move to beginning of line |
| `Ctrl+E` | Move to end of line |
| `Ctrl+W` | Delete word before cursor |
| `Alt+.`  | Insert last argument of previous command |

## Exercise 3: Aliases and Shell Customization

```bash
# Create a temporary alias (only lives in current session)
alias ll='ls -lah --color=auto'
alias la='ls -A'
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'

# Test the alias
ll ~/linux-101-lab

# View all active aliases
alias

# Remove an alias
unalias la

# Persist aliases in .bashrc
cat >> ~/.bashrc << 'EOF'

# Custom aliases
alias ll='ls -lah --color=auto'
alias la='ls -A'
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
alias cls='clear'
alias histg='history | grep'
EOF

# Reload .bashrc
source ~/.bashrc
```

### .bashrc vs .bash_profile

```
~/.bash_profile  → loaded for login shells (SSH, terminal login)
~/.bashrc        → loaded for interactive non-login shells (new terminal window)
~/.profile       → generic POSIX shell profile (used if .bash_profile absent)
```

**Best practice**: Put your customizations in `~/.bashrc` and source it from `~/.bash_profile`:

```bash
# Add to ~/.bash_profile if not already there
echo '[[ -f ~/.bashrc ]] && source ~/.bashrc' >> ~/.bash_profile
```

## Exercise 4: Pipes and Redirections

```bash
cd ~/linux-101-lab/lesson-02

# Create sample data
seq 1 20 > numbers.txt
cat numbers.txt

# Pipe: filter even numbers
cat numbers.txt | awk '$1 % 2 == 0'

# Chain multiple pipes
cat /etc/passwd | grep -v "^#" | cut -d: -f1 | sort | head -10

# Redirect stdout and stderr separately
ls /tmp /nonexistent > /tmp/stdout.log 2> /tmp/stderr.log
cat /tmp/stdout.log
cat /tmp/stderr.log

# Combine stdout and stderr into one file
ls /tmp /nonexistent > /tmp/combined.log 2>&1
cat /tmp/combined.log

# Append to a log file
for i in 1 2 3; do
  echo "$(date '+%Y-%m-%d %H:%M:%S') Processing item $i" >> process.log
  sleep 0.1
done
cat process.log

# tee: write to file AND display on screen
ls /tmp | tee /tmp/tmpfiles.log | wc -l

# Here-doc to create a file
cat > config.yaml << 'EOF'
server:
  host: localhost
  port: 8080
database:
  host: db.example.com
  name: myapp
EOF
cat config.yaml
```

## Exercise 5: Writing Your First Shell Script

```bash
cd ~/linux-101-lab/lesson-02

# Create the script
cat > report.sh << 'EOF'
#!/bin/bash
# report.sh - Generate a simple system report
set -euo pipefail

REPORT_FILE="system-report-$(date +%Y%m%d-%H%M%S).txt"

echo "=== System Report ===" | tee "$REPORT_FILE"
echo "Generated: $(date)" | tee -a "$REPORT_FILE"
echo "" | tee -a "$REPORT_FILE"

echo "--- Host Info ---" | tee -a "$REPORT_FILE"
echo "Hostname: $(hostname)" | tee -a "$REPORT_FILE"
echo "OS: $(cat /etc/os-release | grep PRETTY_NAME | cut -d= -f2 | tr -d '"')" | tee -a "$REPORT_FILE"
echo "Uptime: $(uptime -p)" | tee -a "$REPORT_FILE"
echo "" | tee -a "$REPORT_FILE"

echo "--- Disk Usage ---" | tee -a "$REPORT_FILE"
df -h / | tee -a "$REPORT_FILE"
echo "" | tee -a "$REPORT_FILE"

echo "--- Memory ---" | tee -a "$REPORT_FILE"
free -h | tee -a "$REPORT_FILE"
echo "" | tee -a "$REPORT_FILE"

echo "--- Top 5 Processes by CPU ---" | tee -a "$REPORT_FILE"
ps aux --sort=-%cpu | head -6 | tee -a "$REPORT_FILE"

echo ""
echo "Report saved to: $REPORT_FILE"
EOF

# Make it executable
chmod +x report.sh

# Run it
./report.sh

# View the generated report
ls -la system-report-*.txt
cat system-report-*.txt | head -20
```

## Exercise 6: Debugging and Environment

```bash
# Show all environment variables
env | sort | head -20

# Show a specific variable
echo $PATH
printenv HOME

# Add a directory to PATH temporarily
export PATH="$HOME/.local/bin:$PATH"
echo $PATH

# Run script with debugging output (trace execution)
bash -x report.sh 2>&1 | head -30

# Check syntax without running
bash -n report.sh && echo "Script syntax OK"
```

## Key Takeaways

1. **Variables use `=` with no spaces** and are referenced with `$VAR` or `${VAR}`
2. **Double quotes expand variables**, single quotes do not
3. **`$?` is essential** for checking whether a command succeeded
4. **Pipes (`|`) chain commands**, redirections (`>`, `>>`, `2>`) manage file I/O
5. **`set -euo pipefail`** in scripts makes error handling safer
6. **`.bashrc`** is the right place for aliases, custom `PATH`, and functions

## Best Practices Learned

- Use `${VAR:-default}` to handle unset variables gracefully
- Always quote variables in scripts: `"$VAR"` not `$VAR`
- Use `2>/dev/null` to suppress error noise when expected
- Put `set -euo pipefail` at the top of every script
- Keep aliases in `~/.bashrc`, functions in a separate `~/.bash_functions` file
- Use `bash -n script.sh` to syntax-check before running

## Next Steps

In [Lesson 3](./lesson-03-text-processing.md), we'll master text processing with:
- `grep` for pattern matching
- `sed` for stream editing
- `awk` for field processing and reporting
- `sort`, `uniq`, `cut`, and `wc` for data pipelines

## Verification Checklist

- [ ] Used variables with assignment and expansion
- [ ] Tested single vs double quote behavior
- [ ] Used `$?` to check exit codes
- [ ] Created and used aliases
- [ ] Used pipes to chain at least 3 commands
- [ ] Redirected stdout, stderr, and combined both
- [ ] Created a working shell script with `#!/bin/bash`
- [ ] Made a script executable with `chmod +x`

## Troubleshooting

**Issue**: `command not found` after adding to PATH in `.bashrc`
**Solution**: Run `source ~/.bashrc` or open a new terminal to reload the config.

**Issue**: Script exits with `Permission denied`
**Solution**: Add execute permission: `chmod +x script.sh`

**Issue**: `syntax error near unexpected token` in a script
**Solution**: Check for Windows-style line endings (`\r\n`). Fix with: `dos2unix script.sh`

**Issue**: Variable is empty when it shouldn't be
**Solution**: Check quoting — `VAR = "value"` (spaces around `=`) is wrong. Use `VAR="value"`.

**Issue**: `set -e` makes script exit unexpectedly
**Solution**: Add `|| true` to commands that are allowed to fail: `grep "pattern" file || true`
