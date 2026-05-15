# Lesson 4: File Management & Search

## Learning Objectives
- Find files by name, type, size, age, and permissions using `find`
- Compress and archive files with `tar`, `gzip`, and `zip`
- Analyze disk usage with `du` and `df`
- Transfer files efficiently with `rsync` and `scp`
- Build a complete log archival workflow

## Key Concepts

### find — The Power Search Tool

`find` searches the filesystem recursively with rich filtering options.

```bash
find /path -name "*.log"            # By filename pattern
find /path -iname "*.LOG"           # Case-insensitive name
find /path -type f                  # Files only
find /path -type d                  # Directories only
find /path -type l                  # Symlinks only
find /path -size +100M              # Larger than 100 MB
find /path -size -1k                # Smaller than 1 KB
find /path -mtime -7                # Modified in last 7 days
find /path -mtime +30               # Modified more than 30 days ago
find /path -newer reference.txt     # Newer than a reference file
find /path -perm 644                # Exact permissions
find /path -perm /u+x               # User has execute bit
find /path -user alice              # Owned by user alice
find /path -group devops            # Owned by group devops
find /path -maxdepth 2              # Limit search depth
find /path -empty                   # Empty files/directories

# Execute a command for each result
find /tmp -name "*.tmp" -exec rm {} \;
find . -name "*.py" -exec grep -l "import os" {} \;

# With xargs (faster for many files)
find /tmp -name "*.tmp" | xargs rm -f
find . -name "*.md" | xargs wc -l
```

### Locating Files Quickly

```bash
locate filename         # Fast DB-based search
sudo updatedb           # Update the locate database
which python3           # Find executable in PATH
whereis python3         # Find binary, source, and man page
type ls                 # Show how 'ls' is interpreted (alias/builtin/file)
```

### Archiving and Compression

**tar** (Tape ARchive) — bundles files:

```bash
# Create archive
tar -cvf archive.tar files/         # Create verbose
tar -czvf archive.tar.gz files/     # Create + gzip compress
tar -cjvf archive.tar.bz2 files/    # Create + bzip2 compress
tar -cJvf archive.tar.xz files/     # Create + xz compress (best ratio)

# Extract archive
tar -xvf archive.tar                # Extract
tar -xzvf archive.tar.gz            # Extract gzip
tar -xvf archive.tar -C /dest/      # Extract to specific dir

# List contents without extracting
tar -tvf archive.tar.gz

# Extract specific file
tar -xzvf archive.tar.gz path/to/file.txt
```

**gzip/bzip2/xz** — compress single files:

```bash
gzip file.txt           # Creates file.txt.gz, removes original
gzip -k file.txt        # Keep original
gunzip file.txt.gz      # Decompress
gzip -l file.txt.gz     # Show compression ratio

bzip2 file.txt          # Better compression than gzip
xz file.txt             # Best compression, slower
```

**zip** — Windows-compatible:

```bash
zip archive.zip file1 file2     # Zip files
zip -r archive.zip directory/   # Zip directory recursively
unzip archive.zip               # Extract
unzip -l archive.zip            # List contents
unzip archive.zip -d /dest/     # Extract to directory
```

### Disk Usage

```bash
df -h                   # Disk free (human-readable, all mounts)
df -h /                 # Disk free for root partition
df -i                   # Inode usage

du -sh /var/log         # Size of directory (summary)
du -sh *                # Size of each item in current dir
du -h --max-depth=1 /   # One-level depth summary
du -h /var/log | sort -rh | head -10  # Largest items first
```

### rsync — Efficient File Sync

```bash
rsync -av src/ dest/                    # Sync locally (archive + verbose)
rsync -avz src/ user@host:/remote/      # Sync to remote with compression
rsync -avz --delete src/ dest/          # Mirror (delete extra files)
rsync -avzn src/ dest/                  # Dry run (preview only)
rsync -avz --exclude="*.log" src/ dest/ # Exclude patterns
rsync -avz --progress src/ dest/        # Show transfer progress
```

### scp — Secure Copy

```bash
scp file.txt user@host:/remote/path/    # Upload file
scp user@host:/remote/file.txt ./       # Download file
scp -r directory/ user@host:/remote/    # Upload directory
scp -P 2222 file.txt user@host:/path/   # Custom SSH port
```

## Exercise 1: Finding Files with find

```bash
# Set up practice data
mkdir -p ~/linux-101-lab/lesson-04
cd ~/linux-101-lab/lesson-04

# Create files with different characteristics
touch file1.txt file2.txt file3.log config.yaml data.csv
mkdir -p subdir/nested
touch subdir/sub.txt subdir/nested/deep.log

# Create files with specific sizes (if available)
dd if=/dev/urandom bs=1k count=100 of=bigfile.bin 2>/dev/null  # 100KB
dd if=/dev/urandom bs=1k count=10 of=smallfile.bin 2>/dev/null # 10KB

# Basic find operations
echo "=== All files ==="
find . -type f

echo "=== .txt files only ==="
find . -name "*.txt"

echo "=== Files larger than 50KB ==="
find . -size +50k -type f

echo "=== Recently modified (last minute) ==="
find . -mmin -5 -type f

echo "=== Find and show sizes ==="
find . -type f | xargs ls -lh 2>/dev/null
```

## Exercise 2: Searching for Important Files

```bash
# Find all config files in /etc (read-only, no changes)
echo "=== Config files changed in last 7 days ==="
find /etc -name "*.conf" -mtime -7 2>/dev/null | head -10

# Find large log files
echo "=== Log files > 1MB ==="
find /var/log -name "*.log" -size +1M 2>/dev/null

# Find files by permissions
echo "=== World-writable files (security check) ==="
find /tmp -perm -o+w -type f 2>/dev/null | head -10

# Find empty directories
echo "=== Empty directories ==="
find ~/linux-101-lab/lesson-04 -type d -empty

# Find and delete temp files
find ~/linux-101-lab/lesson-04 -name "*.tmp" -delete
echo "Temp files cleaned"
```

## Exercise 3: Archiving with tar

```bash
cd ~/linux-101-lab

# Create an archive of the lesson-04 directory
tar -czvf lesson-04-backup.tar.gz lesson-04/
ls -lh lesson-04-backup.tar.gz

# List contents without extracting
tar -tzvf lesson-04-backup.tar.gz

# Extract to a new location
mkdir -p restore-test
tar -xzvf lesson-04-backup.tar.gz -C restore-test/
ls restore-test/lesson-04/

# Create a timestamped backup
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
tar -czvf "backup-${TIMESTAMP}.tar.gz" lesson-04/ logs/
ls -lh backup-*.tar.gz

# Compress with best ratio (xz)
tar -cJvf lesson-04.tar.xz lesson-04/
ls -lh lesson-04-backup.tar.gz lesson-04.tar.xz

# Cleanup
rm -rf restore-test backup-*.tar.gz lesson-04.tar.xz
```

## Exercise 4: Disk Usage Analysis

```bash
# Check overall disk usage
echo "=== Filesystem Usage ==="
df -h

echo ""
echo "=== Inode Usage ==="
df -i | grep -v "tmpfs"

# Analyze your home directory
echo ""
echo "=== Top 10 largest items in home ==="
du -sh ~/* 2>/dev/null | sort -rh | head -10

# Analyze log directory (if accessible)
echo ""
echo "=== Log directory usage ==="
du -sh ~/linux-101-lab/logs/ 2>/dev/null

# Find files consuming the most space
echo ""
echo "=== Largest files in lab ==="
find ~/linux-101-lab -type f | xargs ls -ls 2>/dev/null | sort -rn | head -10

# Check if disk is running low (alert if >80% used)
USED=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
if [ "$USED" -gt 80 ]; then
  echo "WARNING: Disk is ${USED}% full!"
else
  echo "Disk is ${USED}% full — OK"
fi
```

## Exercise 5: rsync for Backups and Sync

```bash
cd ~/linux-101-lab

# Create source and destination directories
mkdir -p sync-source/{docs,scripts,data}
echo "doc1 content" > sync-source/docs/doc1.txt
echo "script content" > sync-source/scripts/deploy.sh
echo "data content" > sync-source/data/config.yaml
mkdir -p sync-dest/

# Basic local sync
rsync -av sync-source/ sync-dest/
echo "=== After first sync ==="
ls -la sync-dest/

# Add a new file and sync again
echo "new document" > sync-source/docs/doc2.txt
rsync -av sync-source/ sync-dest/
echo "=== After adding file ==="
ls sync-dest/docs/

# Dry run — preview what would change
touch sync-source/scripts/cleanup.sh
rsync -avn sync-source/ sync-dest/
echo "^ Above is dry run only — no files changed"

# Sync with deletion (true mirror)
rm sync-source/docs/doc1.txt
rsync -av --delete sync-source/ sync-dest/
echo "=== After mirror with delete ==="
ls sync-dest/docs/

# Cleanup
rm -rf sync-source sync-dest lesson-04-backup.tar.gz
```

## Exercise 6: Log Archival Workflow

```bash
cd ~/linux-101-lab

# Create old log files
mkdir -p logs/archive
touch -d "35 days ago" logs/old-app.log
touch -d "40 days ago" logs/old-access.log
touch -d "3 days ago"  logs/recent.log
echo "old log data" > logs/old-app.log
echo "old access data" > logs/old-access.log
echo "recent data" > logs/recent.log

echo "=== All log files ==="
find logs/ -name "*.log" | xargs ls -la

# Find logs older than 30 days
echo ""
echo "=== Logs older than 30 days ==="
find logs/ -name "*.log" -mtime +30 -type f

# Archive old logs
echo ""
echo "=== Archiving old logs ==="
find logs/ -name "*.log" -mtime +30 -type f | while read logfile; do
  echo "Archiving: $logfile"
  gzip -c "$logfile" > "logs/archive/$(basename $logfile)-$(date +%Y%m%d).gz"
  rm "$logfile"
done

echo "=== Archive contents ==="
ls -lh logs/archive/

echo "=== Remaining active logs ==="
ls -la logs/*.log 2>/dev/null || echo "No active logs remaining"

# Verify archive integrity
echo ""
echo "=== Verify archive ==="
for f in logs/archive/*.gz; do
  gzip -t "$f" && echo "$f: OK"
done
```

## Key Takeaways

1. **`find` is incredibly powerful** — combine `-type`, `-name`, `-size`, `-mtime`, and `-exec` for precise searches
2. **`tar -czvf` creates** an archive, **`tar -xzvf` extracts** it — remember `c` vs `x`
3. **`rsync --dry-run`** before destructive syncs to preview changes
4. **`du -sh *`** gives a quick overview of what's eating disk space
5. **`find ... -mtime +N`** means "modified more than N days ago" — useful for cleanup automation
6. **`gzip -t`** verifies archive integrity before deleting originals

## Best Practices Learned

- Always run `rsync -n` (dry run) before using `--delete`
- Keep timestamped backups: `tar -czvf backup-$(date +%Y%m%d).tar.gz`
- Verify compressed archives with `gzip -t` or `tar -t` before removing originals
- Use `-maxdepth` with `find` on large filesystems to limit scope
- Prefer `rsync` over `scp` for directory syncing — it's incremental
- Use `xargs -P 4` to run `find` results in parallel for faster processing

## Next Steps

In [Lesson 5](./lesson-05-networking-tools.md), we'll cover:
- Making HTTP requests with `curl`
- SSH key-based authentication and tunneling
- DNS troubleshooting with `dig`
- Network diagnostics with `ss`, `ping`, and `traceroute`

## Verification Checklist

- [ ] Used `find` with `-name`, `-type`, `-size`, and `-mtime`
- [ ] Used `find -exec` and `find | xargs`
- [ ] Created a `.tar.gz` archive and extracted it
- [ ] Listed archive contents without extracting
- [ ] Analyzed disk usage with `df -h` and `du -sh`
- [ ] Synced directories with `rsync -av`
- [ ] Performed a dry run with `rsync -avn`
- [ ] Built a log archival workflow

## Troubleshooting

**Issue**: `find: '/proc/...': Permission denied` spam
**Solution**: Suppress with `2>/dev/null`: `find / -name "*.conf" 2>/dev/null`

**Issue**: `tar: Error is not recoverable` when extracting
**Solution**: Test the archive first: `tar -tzvf archive.tar.gz`. If corrupt, try recovery tools.

**Issue**: `rsync` overwrites newer files with older ones
**Solution**: Add `--update` flag to skip files that are newer on the destination.

**Issue**: `gzip: file.gz already exists; do you wish to overwrite?`
**Solution**: Use `gzip -f` to force overwrite, or `gzip -k` to keep the original and create `.gz` without prompting.

**Issue**: `find -exec rm` fails on files with spaces in names
**Solution**: Use `find ... -print0 | xargs -0 rm` to handle filenames with spaces.
