# Lesson 3: Text Processing Tools

## Learning Objectives
- Search and filter text with `grep` and regular expressions
- Edit text streams with `sed`
- Process structured data by fields with `awk`
- Use `cut`, `sort`, `uniq`, `wc`, `head`, and `tail` in pipelines
- Build a real-world log analysis pipeline

## Key Concepts

### Why Text Processing?

In Linux, almost everything is text — logs, configs, CSVs, API responses. These tools let you extract, transform, and analyze data without writing a program.

### grep — Search for Patterns

```bash
grep "pattern" file          # Basic search
grep -i "pattern" file       # Case-insensitive
grep -n "pattern" file       # Show line numbers
grep -v "pattern" file       # Invert (lines NOT matching)
grep -r "pattern" dir/       # Recursive search in directory
grep -l "pattern" dir/       # Only filenames that match
grep -c "pattern" file       # Count matching lines
grep -E "pattern" file       # Extended regex (ERE)
grep -A 3 "pattern" file     # 3 lines After match
grep -B 2 "pattern" file     # 2 lines Before match
grep -C 2 "pattern" file     # 2 lines Context (before+after)
grep -w "word" file          # Whole word match
grep -o "pattern" file       # Only print matched part
```

**Common regex patterns:**

| Pattern | Meaning |
|---------|---------|
| `.`     | Any single character |
| `*`     | Zero or more of previous |
| `+`     | One or more (ERE: `-E`) |
| `?`     | Zero or one (ERE) |
| `^`     | Start of line |
| `$`     | End of line |
| `[abc]` | Any of a, b, c |
| `[^abc]`| Not a, b, or c |
| `\b`    | Word boundary |
| `(a\|b)`| a or b (ERE) |

### sed — Stream Editor

```bash
sed 's/old/new/' file           # Replace first match per line
sed 's/old/new/g' file          # Replace all matches
sed 's/old/new/gi' file         # Case-insensitive
sed -n '5,10p' file             # Print lines 5-10
sed '3d' file                   # Delete line 3
sed '/pattern/d' file           # Delete lines matching pattern
sed -i 's/old/new/g' file       # Edit file in place
sed -i.bak 's/old/new/g' file   # Edit in place, keep .bak backup
sed -n '/start/,/end/p' file    # Print between two patterns
sed 's/^/PREFIX: /' file        # Add prefix to every line
sed 's/$/ SUFFIX/' file         # Add suffix to every line
```

### awk — Field Processing

awk processes text line by line, splitting each line into fields.

```bash
awk '{print $1}' file           # Print first field (space-separated)
awk -F: '{print $1}' file       # Use : as field separator
awk '{print $1, $3}' file       # Print fields 1 and 3
awk 'NR==5' file                # Print line 5 (NR = line number)
awk 'NR>=5 && NR<=10' file      # Print lines 5-10
awk '$3 > 100' file             # Print lines where field 3 > 100
awk '/pattern/ {print $2}' file # Only process matching lines
awk '{sum += $1} END {print sum}' file  # Sum of field 1
awk 'BEGIN {print "Header"} {print} END {print "Footer"}' file
awk -F, '{printf "%-20s %s\n", $1, $2}' file  # Formatted output
```

### cut — Extract Fields

```bash
cut -d: -f1 /etc/passwd         # Field 1, colon delimiter
cut -d, -f1,3 data.csv          # Fields 1 and 3, comma delimiter
cut -c1-10 file                 # Characters 1-10 of each line
```

### sort, uniq, wc

```bash
sort file                       # Alphabetical sort
sort -n file                    # Numeric sort
sort -r file                    # Reverse sort
sort -k2 file                   # Sort by field 2
sort -u file                    # Sort + remove duplicates
sort -t: -k3 -n /etc/passwd     # Sort /etc/passwd by UID

uniq file                       # Remove consecutive duplicates
uniq -c file                    # Count occurrences
uniq -d file                    # Only show duplicate lines
uniq -u file                    # Only show unique lines

wc -l file                      # Count lines
wc -w file                      # Count words
wc -c file                      # Count bytes
```

## Exercise 1: grep Fundamentals

```bash
# Make sure your lab is set up
ls ~/linux-101-lab/logs/
# Should show: access.log, app.log, error.log

# If not set up, create sample data
mkdir -p ~/linux-101-lab/logs
cat > ~/linux-101-lab/logs/app.log << 'EOF'
2024-01-15 09:00:01 INFO  Starting application server
2024-01-15 09:00:02 INFO  Connecting to database
2024-01-15 09:00:05 INFO  Server listening on port 8080
2024-01-15 09:01:33 INFO  Request: GET /api/users
2024-01-15 09:01:34 INFO  Response: 200 OK (45ms)
2024-01-15 09:02:10 WARN  High memory usage: 78%
2024-01-15 09:03:55 ERROR Database connection timeout
2024-01-15 09:03:56 ERROR Retrying connection (1/3)
2024-01-15 09:03:57 ERROR Retrying connection (2/3)
2024-01-15 09:03:58 INFO  Database reconnected
2024-01-15 09:05:01 INFO  Request: POST /api/orders
2024-01-15 09:05:02 INFO  Response: 201 Created (120ms)
2024-01-15 09:10:44 WARN  Slow query detected: 2300ms
2024-01-15 09:15:00 INFO  Health check: OK
2024-01-15 09:20:15 ERROR Disk space low: 92% used
EOF

# Basic pattern search
grep "ERROR" ~/linux-101-lab/logs/app.log

# Count errors
grep -c "ERROR" ~/linux-101-lab/logs/app.log

# Case-insensitive
grep -i "warn" ~/linux-101-lab/logs/app.log

# Show line numbers
grep -n "database" ~/linux-101-lab/logs/app.log

# Context around errors
grep -A 2 -B 1 "ERROR" ~/linux-101-lab/logs/app.log

# Lines that do NOT contain INFO
grep -v "INFO" ~/linux-101-lab/logs/app.log
```

## Exercise 2: grep with Regular Expressions

```bash
LOG=~/linux-101-lab/logs/app.log

# Lines starting with 2024
grep "^2024" $LOG

# Lines ending with OK
grep "OK$" $LOG

# Extended regex: ERROR or WARN
grep -E "ERROR|WARN" $LOG

# Timestamps matching pattern (HH:MM:SS)
grep -oE "[0-9]{2}:[0-9]{2}:[0-9]{2}" $LOG

# Search recursively in log directory
grep -r "ERROR" ~/linux-101-lab/logs/

# Find which files contain the word "timeout"
grep -rl "timeout" ~/linux-101-lab/logs/

# Whole word match (won't match "ERRORS")
grep -w "ERROR" $LOG
```

## Exercise 3: sed for Text Transformation

```bash
LOG=~/linux-101-lab/logs/app.log

# Replace all occurrences of ERROR with [ERROR]
sed 's/ERROR/[ERROR]/g' $LOG

# Delete INFO lines
sed '/INFO/d' $LOG

# Print only lines 3-6
sed -n '3,6p' $LOG

# Add a prefix to every line
sed 's/^/APP | /' $LOG | head -5

# Extract just the time from each line
sed 's/^[0-9-]* \([0-9:]*\).*/\1/' $LOG | head -5

# Replace sensitive data (useful for log sanitization)
echo "user password=s3cr3t token=abc123" | sed 's/password=[^ ]*/password=REDACTED/g; s/token=[^ ]*/token=REDACTED/g'

# Multi-line: add a blank line after each ERROR
grep -n "ERROR" $LOG | sed 's/^[0-9]*//'
```

## Exercise 4: awk for Structured Data

```bash
# Create a CSV for awk practice
cat > ~/linux-101-lab/data/servers.csv << 'EOF'
hostname,ip,os,env,cpu_pct,mem_pct
web-01,10.0.1.1,Ubuntu 22.04,production,45,72
web-02,10.0.1.2,Ubuntu 22.04,production,60,85
db-01,10.0.2.1,Debian 12,production,80,91
cache-01,10.0.3.1,Ubuntu 22.04,staging,20,40
api-01,10.0.1.3,Ubuntu 22.04,production,55,65
worker-01,10.0.4.1,CentOS 8,staging,10,30
EOF

CSV=~/linux-101-lab/data/servers.csv

# Print just hostnames (field 1)
awk -F, '{print $1}' $CSV

# Skip header, print hostname and IP
awk -F, 'NR>1 {print $1, $2}' $CSV

# Print production servers only
awk -F, 'NR>1 && $4=="production" {print $1}' $CSV

# Print servers where CPU > 50%
awk -F, 'NR>1 && $5>50 {print $1, "CPU:", $5"%"}' $CSV

# Calculate average CPU usage
awk -F, 'NR>1 {sum+=$5; count++} END {printf "Avg CPU: %.1f%%\n", sum/count}' $CSV

# Formatted table output
awk -F, 'NR>1 {printf "%-12s %-15s %-10s CPU:%-5s MEM:%s\n", $1,$2,$4,$5,$6}' $CSV
```

## Exercise 5: Log Analysis Pipeline

```bash
# Create a realistic access log
cat > ~/linux-101-lab/logs/access.log << 'EOF'
192.168.1.10 - - [15/Jan/2024:09:00:01 +0000] "GET /api/users HTTP/1.1" 200 1234
10.0.0.5 - - [15/Jan/2024:09:00:02 +0000] "POST /api/login HTTP/1.1" 200 512
192.168.1.15 - - [15/Jan/2024:09:00:05 +0000] "GET /api/products HTTP/1.1" 200 8920
10.0.0.7 - - [15/Jan/2024:09:01:10 +0000] "GET /api/missing HTTP/1.1" 404 128
192.168.1.10 - - [15/Jan/2024:09:01:15 +0000] "GET /api/users HTTP/1.1" 200 1234
192.168.1.20 - - [15/Jan/2024:09:02:00 +0000] "DELETE /api/users/5 HTTP/1.1" 500 64
10.0.0.5 - - [15/Jan/2024:09:02:10 +0000] "GET /api/users HTTP/1.1" 200 1234
192.168.1.10 - - [15/Jan/2024:09:03:00 +0000] "GET /api/orders HTTP/1.1" 200 4500
10.0.0.9 - - [15/Jan/2024:09:04:00 +0000] "GET /api/users HTTP/1.1" 401 80
192.168.1.15 - - [15/Jan/2024:09:05:00 +0000] "POST /api/products HTTP/1.1" 201 512
EOF

ACCESS=~/linux-101-lab/logs/access.log

# Top IPs by request count
echo "=== Top IPs ==="
awk '{print $1}' $ACCESS | sort | uniq -c | sort -rn | head -5

# HTTP status code distribution
echo "=== Status Codes ==="
awk '{print $9}' $ACCESS | sort | uniq -c | sort -rn

# Count 4xx and 5xx errors
echo "=== Client/Server Errors ==="
grep -E '" [45][0-9]{2} ' $ACCESS | wc -l

# Most requested endpoints
echo "=== Top Endpoints ==="
awk '{print $7}' $ACCESS | sort | uniq -c | sort -rn | head -5

# Total bytes transferred
echo "=== Total Bytes ==="
awk '{sum += $10} END {printf "Total: %d bytes (%.2f MB)\n", sum, sum/1024/1024}' $ACCESS

# Requests by HTTP method
echo "=== Methods ==="
awk '{print $6}' $ACCESS | tr -d '"' | sort | uniq -c | sort -rn
```

## Exercise 6: Combining All Tools

```bash
LOG=~/linux-101-lab/logs/app.log

# Complete pipeline: extract error messages, count unique types, sort
echo "=== Error Analysis ==="
grep "ERROR" $LOG \
  | sed 's/.*ERROR //' \
  | sort \
  | uniq -c \
  | sort -rn

# Word frequency in log messages
echo "=== Common Words ==="
cat $LOG \
  | tr '[:upper:]' '[:lower:]' \
  | tr -s ' ' '\n' \
  | grep -E '^[a-z]{4,}$' \
  | sort \
  | uniq -c \
  | sort -rn \
  | head -10

# Response time statistics from log
grep "Response" $LOG \
  | grep -oE "[0-9]+ms" \
  | sed 's/ms//' \
  | awk '{sum+=$1; count++; if($1>max) max=$1} END {printf "Avg: %.0fms, Max: %dms, Count: %d\n", sum/count, max, count}'
```

## Key Takeaways

1. **grep filters lines**, sed transforms them, awk processes fields
2. **Use `-E` for extended regex** in grep (enables `+`, `?`, `|`, `()`)
3. **awk's `-F` sets the field separator** — essential for CSV and log parsing
4. **`sort | uniq -c | sort -rn`** is a frequency analysis pattern used constantly
5. **Pipes chain these tools** into powerful one-liners
6. **sed `-i`** edits files in place — use `-i.bak` to keep a backup

## Best Practices Learned

- Always test `sed -i` without `-i` first to preview changes
- Use `grep -E` instead of `egrep` (more portable)
- Use `awk` for field-based parsing instead of complex `cut` chains
- Avoid using `cat file | grep` — prefer `grep pattern file` (UUOC)
- Build complex pipelines incrementally, testing each stage

## Next Steps

In [Lesson 4](./lesson-04-file-management.md), we'll cover:
- Powerful file searching with `find`
- Archiving and compression with `tar`, `gzip`, `zip`
- Disk usage analysis with `du` and `df`
- File transfer with `rsync` and `scp`

## Verification Checklist

- [ ] Searched files with grep using basic patterns
- [ ] Used grep with extended regex (`-E`) and context flags (`-A`, `-B`, `-C`)
- [ ] Replaced text with `sed s/old/new/g`
- [ ] Deleted lines with `sed /pattern/d`
- [ ] Extracted fields with `awk -F`
- [ ] Built a `sort | uniq -c | sort -rn` frequency pipeline
- [ ] Analyzed an access log to find top IPs and status codes

## Troubleshooting

**Issue**: `grep` returns no output but you know the pattern exists
**Solution**: Check case with `-i`. Also verify you're looking at the right file: `cat file | head`.

**Issue**: `sed` says `extra characters at the end of s command`
**Solution**: If your replacement contains `/`, use a different delimiter: `sed 's|/old/path|/new/path|g'`

**Issue**: `awk` prints wrong fields
**Solution**: Check your delimiter with `awk -F, '{print NF, $0}' file` — NF shows the field count.

**Issue**: `sort | uniq` not removing duplicates
**Solution**: `uniq` only removes *adjacent* duplicates — you must `sort` first.

**Issue**: `sed -i` deletes all file content
**Solution**: Test your sed expression first without `-i`. A broken regex with `-i` and no output will empty the file.
