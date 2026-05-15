# Lesson 4: File Management

## Learning Objectives
- Use `find` with complex expressions to locate files by name, type, size, age, and permissions
- Compress and archive files with `tar`, `gzip`, `bzip2`, `xz`, and `zip`
- Measure disk usage with `du` and `df` to identify space consumers
- Transfer files efficiently with `rsync` and `scp`
- Distinguish hard links from symbolic links and know when to use each
- Automate a realistic log-rotation and backup workflow

## Key Concepts

### find — Locate Files

`find` traverses directory trees and applies tests to each entry. Tests can be combined with `-and` (default), `-or`, and `!` (not).

```
find [path...] [expression]
```

Common tests:

| Test | Example | Meaning |
|------|---------|---------|
| `-name` | `-name "*.log"` | Filename glob (case-sensitive) |
| `-iname` | `-iname "*.LOG"` | Filename glob (case-insensitive) |
| `-type f` | `-type f` | Regular files only |
| `-type d` | `-type d` | Directories only |
| `-type l` | `-type l` | Symbolic links |
| `-size +10M` | `-size +10M` | Larger than 10 MB |
| `-mtime -7` | `-mtime -7` | Modified in last 7 days |
| `-mtime +30` | `-mtime +30` | Modified more than 30 days ago |
| `-newer file` | `-newer ref.txt` | Newer than `ref.txt` |
| `-perm 644` | `-perm 644` | Exactly permission 644 |
| `-perm /o+w` | `-perm /o+w` | World-writable (any bit) |
| `-maxdepth N` | `-maxdepth 2` | Don't descend past N levels |
| `-exec cmd {} \;` | `-exec rm {} \;` | Run cmd on each match |
| `-exec cmd {} +` | `-exec du -sh {} +` | Batch matches into one invocation |

### Compression Formats

| Tool | Extension | Speed | Ratio | Best for |
|------|-----------|-------|-------|---------|
| `gzip` | `.gz` | Fast | Good | Log files, general use |
| `bzip2` | `.bz2` | Medium | Better | Source code |
| `xz` | `.xz` | Slow | Best | Distribution archives |
| `zip` | `.zip` | Fast | OK | Cross-platform sharing |

### tar — Tape Archive

`tar` bundles files; compression is applied on top:

| Flag | Meaning |
|------|---------|
| `c` | Create archive |
| `x` | Extract archive |
| `t` | List contents |
| `v` | Verbose output |
| `f file` | Archive filename |
| `z` | gzip compression |
| `j` | bzip2 compression |
| `J` | xz compression |
| `-C dir` | Change to dir before extracting |
| `--exclude` | Exclude pattern |

### rsync — Efficient Sync

```
rsync [options] source destination
```

| Flag | Meaning |
|------|---------|
| `-a` | Archive mode: recursive, preserves permissions, timestamps, symlinks |
| `-v` | Verbose |
| `-z` | Compress during transfer |
| `--delete` | Delete files in dest that are absent in source |
| `--dry-run` | Preview what would happen without making changes |
| `--exclude` | Exclude pattern |
| `--progress` | Show per-file progress |
| `--bwlimit=KB` | Throttle bandwidth |

Remote syntax: `user@host:/path`

### Disk Usage

```bash
df -h             # filesystem disk space (human-readable)
du -sh dir/       # total size of a directory
du -h --max-depth=1 /var   # size of each immediate subdirectory
```

## Exercise 1: find Basics

```bash
mkdir -p ~/linux101/find-lab && cd ~/linux101/find-lab

# Create a realistic directory structure
mkdir -p app/{src,tests,scripts} data/{raw,processed} logs/{2024-01,2024-02,archive}
touch app/src/main.py app/src/utils.py app/tests/test_main.py
touch app/scripts/deploy.sh app/scripts/migrate.sh
touch data/raw/users.csv data/raw/orders.csv data/processed/report.csv
touch logs/2024-01/app.log logs/2024-01/error.log
touch logs/2024-02/app.log logs/2024-02/error.log
touch logs/archive/2023-12-app.log.gz

# Simulate different modification times
touch -d "45 days ago" logs/archive/2023-12-app.log.gz
touch -d "10 days ago" logs/2024-01/app.log logs/2024-01/error.log

# Find all Python files
find . -name "*.py"
# Expected output:
# ./app/src/main.py
# ./app/src/utils.py
# ./app/tests/test_main.py

# Find all directories only
find . -type d
# Expected output: all directory entries in the tree

# Find files modified in the last 15 days
find . -type f -mtime -15
# Expected output: files touched recently (2024-02 logs, csv files)

# Find files older than 30 days
find . -type f -mtime +30
# Expected output:
# ./logs/archive/2023-12-app.log.gz

# Find shell scripts and display permissions
find . -name "*.sh" -type f -exec ls -lh {} +
# Expected output:
# -rw-rw-r-- ... ./app/scripts/deploy.sh
# -rw-rw-r-- ... ./app/scripts/migrate.sh

# Make scripts executable then find by permission
chmod +x app/scripts/*.sh
find . -perm /u+x -type f
# Expected output:
# ./app/scripts/deploy.sh
# ./app/scripts/migrate.sh

# Limit depth — only immediate children of current dir
find . -maxdepth 1 -type d
# Expected output:
# .
# ./app
# ./data
# ./logs
```

## Exercise 2: find with -exec and xargs

```bash
cd ~/linux101/find-lab

# Add content to log files so sizes differ
for f in logs/2024-01/app.log logs/2024-02/app.log; do
  for i in $(seq 1 100); do
    echo "2024-01-${i} INFO request processed in ${i}ms" >> "$f"
  done
done

# Find files larger than 1KB and show their sizes
find . -type f -size +1k -exec du -sh {} +
# Expected output:
# 8.0K    ./logs/2024-01/app.log
# 8.0K    ./logs/2024-02/app.log

# Security check: find world-writable files
find . -type f -perm /o+w
# Expected output: (none if permissions are normal)

# Use -exec with sh -c to run a multi-command per result
find . -name "*.log" -mtime +5 -exec sh -c \
  'echo "Old: $1 ($(wc -l < "$1") lines)"' _ {} \;
# Expected output:
# Old: ./logs/2024-01/app.log (100 lines)
# Old: ./logs/2024-01/error.log (0 lines)

# xargs version — batches arguments for efficiency
find . -name "*.csv" -print0 | xargs -0 wc -l
# Expected output:
# 0 ./data/raw/users.csv
# 0 ./data/raw/orders.csv
# 0 ./data/processed/report.csv
# 0 total

# Find the 3 newest files overall
find . -type f -printf '%T@ %p\n' | sort -rn | head -3 | awk '{print $2}'
# Expected output: paths of 3 most recently modified files
```

## Exercise 3: Compression and Archives

```bash
cd ~/linux101/find-lab

# gzip a single file
cp logs/2024-01/app.log test-compress.log
gzip test-compress.log
ls -lh test-compress.log.gz
# Expected output:
# -rw-rw-r-- 1 ubuntu ubuntu 1.2K Jan 15 09:00 test-compress.log.gz

# gunzip: decompress
gunzip test-compress.log.gz
ls -lh test-compress.log
# Expected output:
# -rw-rw-r-- 1 ubuntu ubuntu 8.0K Jan 15 09:00 test-compress.log

# Compare gzip vs xz compression ratios on the same file
cp test-compress.log gzip-test.log
cp test-compress.log xz-test.log
gzip gzip-test.log
xz   xz-test.log
echo "gzip: $(du -sh gzip-test.log.gz | cut -f1)"
echo "xz:   $(du -sh xz-test.log.xz   | cut -f1)"
# Expected output (xz smaller but slower to create):
# gzip: 1.2K
# xz:   908

rm -f test-compress.log gzip-test.log.gz xz-test.log.xz

# tar: create a gzip-compressed archive of the logs directory
tar -czvf logs-backup.tar.gz logs/
# Expected output (file list):
# logs/
# logs/2024-01/
# logs/2024-01/app.log
# ...

ls -lh logs-backup.tar.gz
# Expected output:
# -rw-rw-r-- 1 ubuntu ubuntu 3.2K Jan 15 09:00 logs-backup.tar.gz

# List archive contents without extracting
tar -tzvf logs-backup.tar.gz
# Expected output: all files in the archive with sizes and dates

# Extract to a specific directory
mkdir -p restore-test
tar -xzvf logs-backup.tar.gz -C restore-test/
ls restore-test/logs/
# Expected output:
# 2024-01  2024-02  archive

# tar with exclude — skip __pycache__ and .pyc files
tar -czvf app-backup.tar.gz \
  --exclude='**/__pycache__' \
  --exclude='*.pyc' \
  --exclude='*.log' \
  app/
ls -lh app-backup.tar.gz

# zip for cross-platform sharing
zip -r app-src.zip app/src/
ls -lh app-src.zip
unzip -l app-src.zip
# Expected output:
# Archive:  app-src.zip
#   Length      Date    Time    Name
# ---------  ---------- -----   ----
#         0  01-15-2024 09:00   app/src/main.py
#         0  01-15-2024 09:00   app/src/utils.py
```

## Exercise 4: Disk Usage Analysis

```bash
# Check filesystem usage
df -h
# Expected output:
# Filesystem      Size  Used Avail Use% Mounted on
# /dev/sda1        50G   12G   36G  25% /
# tmpfs           7.8G  1.2M  7.8G   1% /dev/shm

# Find the biggest consumers in /var (1 level deep)
sudo du -h --max-depth=1 /var 2>/dev/null | sort -rh | head -10
# Expected output:
# 120M    /var
# 96M     /var/lib
# 12M     /var/log

# Find the 10 largest files under /var/log
sudo find /var/log -type f -exec du -sh {} + 2>/dev/null | sort -rh | head -10
# Expected output:
# 48M     /var/log/journal/...
# 1.2M    /var/log/syslog
# 240K    /var/log/auth.log

# Check inode usage — a server can run out of inodes before disk space
df -i
# Expected output:
# Filesystem      Inodes  IUsed   IFree IUse% Mounted on
# /dev/sda1      3276800 123456 3153344    4% /

# Size of the linux101 lab directory
du -sh ~/linux101/
# Expected output (approximate):
# 128K    /home/ubuntu/linux101/
```

## Exercise 5: rsync for Backups

```bash
cd ~/linux101/find-lab

# Basic local rsync — sync app/ to backup
mkdir -p backup/app-snapshot
rsync -av app/ backup/app-snapshot/
# Expected output:
# sending incremental file list
# ./
# scripts/
# scripts/deploy.sh
# scripts/migrate.sh
# src/
# src/main.py
# src/utils.py
# tests/
# tests/test_main.py
#
# sent 432 bytes  received 137 bytes  1138.00 bytes/sec

# Dry-run to preview log sync — no files copied
rsync -avz --dry-run logs/ backup/logs-snapshot/
# Expected output (prefixed with "(dry run)"):
# sending incremental file list
# 2024-01/
# 2024-01/app.log
# ...

# Actual sync
rsync -avz logs/ backup/logs-snapshot/
ls backup/logs-snapshot/
# Expected output:
# 2024-01  2024-02  archive

# --delete: true mirror — files absent in source are removed from dest
touch logs/2024-02/debug.log
rsync -av --delete logs/ backup/logs-snapshot/
# Output includes: 2024-02/debug.log

rm logs/2024-02/debug.log
rsync -av --delete logs/ backup/logs-snapshot/
# Output includes: deleting 2024-02/debug.log

# Exclude patterns
rsync -av --exclude='*.gz' --exclude='archive/' logs/ backup/logs-clean/
ls backup/logs-clean/
# Expected output: 2024-01  2024-02   (no archive directory)

# Remote rsync examples (replace with your server values):
# rsync -avz --delete ~/linux101/ user@backup-host:/backups/linux101/
# rsync -avz -e "ssh -p 2222" ~/linux101/ user@host:/backups/
```

## Exercise 6: Lab — Log Rotation and Backup Automation

Combine `find`, `tar`, `rsync`, and `du` to implement a realistic log-management workflow.

```bash
mkdir -p ~/linux101/log-rotation && cd ~/linux101/log-rotation

# Generate fake old log files
mkdir -p logs/current logs/archive
for i in $(seq 1 5); do
  logfile="logs/current/app-$(date -d "$((i*2)) days ago" +%Y-%m-%d).log"
  for j in $(seq 1 50); do
    echo "$(date -d "$((i*2)) days ago" '+%Y-%m-%d %H:%M:%S') INFO Request $j processed" >> "$logfile"
  done
  touch -d "$((i*2)) days ago" "$logfile"
done
echo "$(date '+%Y-%m-%d %H:%M:%S') INFO Today's entry" > logs/current/app-today.log

ls -lh logs/current/
# Expected output: 5 older files + today's file

# Create the log-rotation script
cat > rotate-logs.sh << 'SCRIPT'
#!/bin/bash
# rotate-logs.sh — archive logs older than N days, then clean originals
# Usage: ./rotate-logs.sh [log_dir] [backup_dir] [days]

set -euo pipefail

LOG_DIR="${1:-./logs/current}"
BACKUP_DIR="${2:-./logs/archive}"
DAYS_OLD="${3:-3}"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
ARCHIVE_NAME="logs-${TIMESTAMP}.tar.gz"

echo "=========================================="
echo "  Log Rotation — $(date)"
echo "=========================================="
echo "Log dir    : $LOG_DIR"
echo "Backup dir : $BACKUP_DIR"
echo "Older than : ${DAYS_OLD} days"
echo ""

OLD_LOGS=$(find "$LOG_DIR" -name "*.log" -type f -mtime +"$DAYS_OLD")

if [[ -z "$OLD_LOGS" ]]; then
  echo "No logs older than ${DAYS_OLD} days found. Nothing to do."
  exit 0
fi

FILE_COUNT=$(echo "$OLD_LOGS" | grep -c . || true)
echo "Found ${FILE_COUNT} log file(s) to archive:"
echo "$OLD_LOGS" | while read -r f; do
  printf "  %s (%s)\n" "$(basename "$f")" "$(du -sh "$f" | cut -f1)"
done
echo ""

echo "Creating archive: ${BACKUP_DIR}/${ARCHIVE_NAME}"
mkdir -p "$BACKUP_DIR"
echo "$OLD_LOGS" | xargs tar -czvf "${BACKUP_DIR}/${ARCHIVE_NAME}" 2>/dev/null
echo "Archive size: $(du -sh "${BACKUP_DIR}/${ARCHIVE_NAME}" | cut -f1)"
echo ""

echo "Verifying archive integrity..."
if tar -tzvf "${BACKUP_DIR}/${ARCHIVE_NAME}" > /dev/null 2>&1; then
  echo "Archive OK — removing original log files"
  echo "$OLD_LOGS" | xargs rm -f
  echo "Removed ${FILE_COUNT} file(s)"
else
  echo "ERROR: archive verification failed — originals NOT deleted" >&2
  exit 2
fi

echo ""
echo "--- Remaining logs in ${LOG_DIR} ---"
find "$LOG_DIR" -name "*.log" -type f -exec ls -lh {} +

echo ""
echo "Done. Disk usage:"
du -sh "$LOG_DIR" "$BACKUP_DIR"
SCRIPT

chmod +x rotate-logs.sh
./rotate-logs.sh logs/current logs/archive 3
# Expected output:
# ==========================================
#   Log Rotation — Mon Jan 15 09:30:00 UTC 2024
# ==========================================
# Log dir    : logs/current
# Backup dir : logs/archive
# Older than : 3 days
#
# Found 4 log file(s) to archive:
#   app-2024-01-05.log (4.0K)
#   ...
#
# Creating archive: logs/archive/logs-20240115-093000.tar.gz
# Archive size: 2.5K
#
# Verifying archive integrity...
# Archive OK — removing original log files
# Removed 4 file(s)
#
# --- Remaining logs ---
# -rw-rw-r-- 1 ubuntu ubuntu 42 Jan 15 09:30 logs/current/app-today.log
```

## Key Takeaways

1. **`find` is the right tool for file discovery** — never use `ls` piped to grep in production scripts; it breaks on spaces and special characters
2. **Always verify archives before deleting originals** — `tar -t` or `unzip -t` confirms integrity at zero cost
3. **`rsync --dry-run`** is free insurance — always preview destructive syncs before executing
4. **`du -h --max-depth=1`** quickly identifies disk space hogs without traversing the entire filesystem
5. **`xargs -0`** combined with `find -print0` safely handles filenames with spaces or newlines
6. **`-mtime +N`** means "last modified more than N*24 hours ago" — be careful: `-mtime +7` means >168 hours, not >7 calendar days

## Best Practices Learned

- Always test `find -exec rm` pipelines with `-exec echo` or `--dry-run` first
- Use `tar -czvf archive.tar.gz --exclude='*.pyc'` to skip unwanted files at archive time
- Prefer `rsync` over `scp` for directories — it only transfers changed bytes
- Store archives with datestamps in the filename (`logs-20240115.tar.gz`) for easy rotation
- Use `df -i` to check inode exhaustion — a server can run out of inodes before running out of space
- Compress log archives with `xz` for long-term storage; use `gzip` when you need fast access

## Next Steps

In [Lesson 5](./lesson-05-networking-tools.md) we'll learn:
- Interacting with HTTP APIs using `curl`
- Diagnosing network connectivity and DNS issues
- Setting up SSH key-based authentication and tunneling

## Verification Checklist

- [ ] Used `find` with `-name`, `-type`, `-mtime`, and `-size` tests
- [ ] Combined `find` with `-exec` and `xargs` to act on results
- [ ] Created a `.tar.gz` archive and verified its contents with `tar -t`
- [ ] Compressed a file with `gzip` and `xz` and compared sizes
- [ ] Used `rsync -av --dry-run` before running the actual sync
- [ ] Interpreted `df -h` and `du --max-depth=1` output
- [ ] Ran the full log-rotation lab script successfully

## Troubleshooting

**Issue**: `find -mtime +7` includes files modified exactly 7 days ago
**Solution**: `-mtime +7` means strictly greater than 7 days — use `-mtime +6` if you want to include day 7

**Issue**: `tar: file changed as we read it` warning
**Solution**: This happens when files are being written during archiving — use `--warning=no-file-changed` or quiesce the application first

**Issue**: `rsync` transfers all files even though nothing changed
**Solution**: Ensure source and destination are mounted with the same filesystem — FAT32/NTFS don't preserve Unix timestamps accurately

**Issue**: `find -exec rm {} \;` is very slow on thousands of files
**Solution**: Use `-exec rm {} +` or `find ... | xargs rm` — both batch arguments into fewer process invocations

**Issue**: `gunzip` reports "not in gzip format"
**Solution**: The file may have been corrupted or is a different format — run `file archive.gz` to confirm its actual type
