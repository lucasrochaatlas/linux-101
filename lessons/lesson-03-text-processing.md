# Lesson 3: Text Processing

## Learning Objectives
- Search and filter text using `grep` with basic and extended regular expressions
- Transform text streams in-place and on-the-fly with `sed`
- Process structured columnar data and generate reports with `awk`
- Slice fields from delimited text with `cut` and sort/deduplicate output
- Count lines, words, and bytes with `wc`, and monitor live files with `tail -f`
- Chain multiple text-processing tools into powerful analysis pipelines

## Key Concepts

### The Unix Text-Processing Philosophy

Each tool does one thing well. Combine them with pipes (`|`) to build data pipelines:

```
raw log → grep (filter) → awk (extract fields) → sort → uniq -c → sort -rn → head
```

### grep — Search Text

```
grep [options] PATTERN [file...]
```

| Flag | Meaning |
|------|---------|
| `-r` | Recursive through directories |
| `-i` | Case-insensitive |
| `-n` | Show line numbers |
| `-v` | Invert match (print non-matching lines) |
| `-E` | Extended regex (ERE — enables `+`, `?`, `|`, `()`) |
| `-l` | Print only file names that match |
| `-c` | Print count of matching lines per file |
| `-A N` | N lines of context after match |
| `-B N` | N lines of context before match |
| `-C N` | N lines of context before and after |
| `-o` | Print only the matched portion |

### sed — Stream Editor

```
sed [options] 'address command' file
```

Common commands:

| Expression | Effect |
|-----------|--------|
| `s/old/new/` | Substitute first occurrence per line |
| `s/old/new/g` | Substitute all occurrences per line |
| `s/old/new/gi` | Substitute all, case-insensitive |
| `/pattern/d` | Delete matching lines |
| `/pattern/p` | Print matching lines (use with `-n`) |
| `2,5d` | Delete lines 2–5 |
| `-i` | Edit file in-place |
| `-i.bak` | Edit in-place, save backup as `.bak` |

### awk — Pattern-Action Processor

```
awk [options] 'pattern { action }' file
```

Key built-in variables:

| Variable | Meaning |
|----------|---------|
| `$0`  | Entire current line |
| `$1`–`$N` | Field N (split by `FS`) |
| `NR`  | Current record (line) number |
| `NF`  | Number of fields on current line |
| `FS`  | Input field separator (default: whitespace) |
| `OFS` | Output field separator |
| `RS`  | Input record separator (default: newline) |

### cut — Extract Fields

```bash
cut -d',' -f1,3   # fields 1 and 3 from CSV
cut -d':' -f1     # first field of colon-delimited input
cut -c1-10        # characters 1–10
```

### sort, uniq, wc

```bash
sort -n           # numeric sort
sort -rn          # reverse numeric
sort -t',' -k2    # sort by field 2, comma-separated
sort -u           # sort and remove duplicates

uniq -c           # prefix lines with occurrence count
uniq -d           # print only duplicate lines
uniq -u           # print only unique (non-repeated) lines

wc -l             # count lines
wc -w             # count words
wc -c             # count bytes
```

## Exercise 1: grep Essentials

```bash
# Create a sample log file for the exercises
mkdir -p ~/linux101/text-lab && cd ~/linux101/text-lab

cat > access.log << 'EOF'
192.168.1.10 - alice [15/Jan/2024:08:00:01 +0000] "GET /api/users HTTP/1.1" 200 1234
10.0.0.5 - bob [15/Jan/2024:08:00:03 +0000] "POST /api/login HTTP/1.1" 200 89
192.168.1.10 - alice [15/Jan/2024:08:00:05 +0000] "GET /api/users/42 HTTP/1.1" 404 45
10.0.0.8 - carol [15/Jan/2024:08:00:07 +0000] "DELETE /api/users/99 HTTP/1.1" 403 30
203.0.113.42 - - [15/Jan/2024:08:00:09 +0000] "GET /api/products HTTP/1.1" 200 5678
10.0.0.5 - bob [15/Jan/2024:08:00:11 +0000] "GET /api/orders HTTP/1.1" 500 102
192.168.1.10 - alice [15/Jan/2024:08:00:13 +0000] "POST /api/products HTTP/1.1" 201 200
203.0.113.42 - - [15/Jan/2024:08:00:15 +0000] "GET /admin/config HTTP/1.1" 401 55
10.0.0.8 - carol [15/Jan/2024:08:00:17 +0000] "GET /api/users HTTP/1.1" 200 1234
192.168.1.20 - dave [15/Jan/2024:08:00:19 +0000] "GET /api/users HTTP/1.1" 200 1234
EOF

# Find all 4xx and 5xx errors
grep -E '" [45][0-9]{2} ' access.log
# Expected output:
# 192.168.1.10 ... "GET /api/users/42 HTTP/1.1" 404 45
# 10.0.0.8 ...     "DELETE /api/users/99 HTTP/1.1" 403 30
# 10.0.0.5 ...     "GET /api/orders HTTP/1.1" 500 102
# 203.0.113.42 ... "GET /admin/config HTTP/1.1" 401 55

# Count errors
grep -cE '" [45][0-9]{2} ' access.log
# Expected output:
# 4

# Case-insensitive search
grep -i "alice" access.log
# Expected output: 3 lines containing alice

# Show line numbers for 500 errors
grep -n '" 500 ' access.log
# Expected output:
# 6:10.0.0.5 - bob ... "GET /api/orders HTTP/1.1" 500 102

# Show 2 lines of context around each 500 error
grep -C 2 '" 500 ' access.log
# Expected output: lines 4-8

# Find files recursively containing keyword
grep -rl "ERROR" .
# Expected output: file paths that contain ERROR

# Invert match — show lines that are NOT 200 OK
grep -v '" 200 ' access.log
# Expected output: lines with 201, 404, 403, 500, 401
```

## Exercise 2: sed Stream Editing

```bash
cd ~/linux101/text-lab

# Substitute HTTP/1.1 with HTTP/2 everywhere
sed 's/HTTP\/1.1/HTTP\/2/g' access.log | head -3
# Expected output:
# 192.168.1.10 ... "GET /api/users HTTP/2" 200 1234

# Delete lines containing 200 (successful requests)
sed '/" 200 /d' access.log
# Expected output: only lines with non-200 status

# Print only lines matching 500
sed -n '/" 500 /p' access.log
# Expected output:
# 10.0.0.5 - bob ... "GET /api/orders HTTP/1.1" 500 102

# Replace external IP with a readable label
sed 's/203\.0\.113\.42/external-client/g' access.log

# Extract just the date/time field using sed
sed 's/.*\[\(.*\)\].*/\1/' access.log
# Expected output:
# 15/Jan/2024:08:00:01 +0000
# 15/Jan/2024:08:00:03 +0000
# ...

# In-place edit with backup: anonymise usernames
cp access.log access.log.orig
sed -i.bak 's/ - [a-z][a-z]* \[/ - REDACTED [/g' access.log
head -3 access.log
# Expected output:
# 192.168.1.10 - REDACTED [15/Jan/2024:08:00:01 ...

# Restore original
cp access.log.orig access.log
```

## Exercise 3: awk for Structured Data

```bash
cd ~/linux101/text-lab

# Print IP address ($1) and HTTP status code ($9)
awk '{print $1, $9}' access.log
# Expected output:
# 192.168.1.10 200
# 10.0.0.5 200
# 192.168.1.10 404
# ...

# Sum response sizes and compute average
awk '{total += $10; count++} END {printf "Total bytes: %d\nAverage: %.0f\n", total, total/count}' access.log
# Expected output:
# Total bytes: 9961
# Average: 996

# Count requests per IP address
awk '{counts[$1]++} END {for (ip in counts) print counts[ip], ip}' access.log | sort -rn
# Expected output:
# 3 192.168.1.10
# 2 203.0.113.42
# 2 10.0.0.8
# 2 10.0.0.5
# 1 192.168.1.20

# Count HTTP status codes
awk '{codes[$9]++} END {for (code in codes) print codes[code], code}' access.log | sort -rn
# Expected output:
# 5 200
# 1 201
# 1 401
# 1 403
# 1 404
# 1 500

# Print lines where response size > 1000 bytes (with line numbers)
awk '$10 > 1000 {print NR": "$0}' access.log

# Parse /etc/passwd with custom field separator
awk -F':' '{printf "%-15s %s\n", $1, $7}' /etc/passwd | head -5
# Expected output:
# root            /bin/bash
# daemon          /usr/sbin/nologin
```

## Exercise 4: cut, sort, uniq

```bash
cd ~/linux101/text-lab

# cut: extract IP addresses (field 1, space-delimited)
cut -d' ' -f1 access.log
# Expected output:
# 192.168.1.10
# 10.0.0.5
# ...

# Extract HTTP method and path
awk '{print $6, $7}' access.log | tr -d '"'
# Expected output:
# GET /api/users
# POST /api/login
# ...

# Frequency count of IPs — the canonical pipeline
cut -d' ' -f1 access.log | sort | uniq -c | sort -rn
# Expected output:
#   3 192.168.1.10
#   2 10.0.0.5
#   2 10.0.0.8
#   2 203.0.113.42
#   1 192.168.1.20

# Show only IPs that appear more than once
cut -d' ' -f1 access.log | sort | uniq -d
# Expected output:
# 10.0.0.5
# 10.0.0.8
# 192.168.1.10
# 203.0.113.42

# Count lines, words, and bytes
wc -l access.log
# Expected output:
# 10 access.log

# Count distinct requested URLs
awk '{print $7}' access.log | tr -d '"' | sort -u | wc -l
# Expected output:
# 8
```

## Exercise 5: tr, head, tail

```bash
cd ~/linux101/text-lab

# tr: convert to uppercase
echo "hello world" | tr 'a-z' 'A-Z'
# Expected output:
# HELLO WORLD

# tr: delete characters — strip all digits
echo "IP: 192.168.1.10 port: 8080" | tr -d '0-9'
# Expected output:
# IP: ... port: 

# tr: squeeze repeated spaces
echo "too   many    spaces" | tr -s ' '
# Expected output:
# too many spaces

# tr: split PATH into one entry per line
echo "$PATH" | tr ':' '\n'
# Expected output (one path per line):
# /usr/local/sbin
# /usr/local/bin
# ...

# head and tail
head -3 access.log   # first 3 lines
tail -3 access.log   # last 3 lines

# tail -f: follow a live file
# In production: tail -f /var/log/syslog | grep -i error
# Offline demo:
echo "App started" > live.log
sleep 0.1 && echo "2024-01-15 INFO  Request received" >> live.log &
sleep 0.2 && echo "2024-01-15 ERROR DB timeout" >> live.log &
sleep 0.3 && echo "2024-01-15 INFO  Reconnecting" >> live.log &
tail -f live.log &
# (let it run; stop with: fg; then Ctrl+C)
wait
# Expected output:
# App started
# 2024-01-15 INFO  Request received
# 2024-01-15 ERROR DB timeout
# 2024-01-15 INFO  Reconnecting
```

## Exercise 6: Lab — Web Server Log Analysis Pipeline

Analyse a realistic access log using only pipe-chained tools.

```bash
cd ~/linux101/text-lab

cat > server.log << 'EOF'
203.0.113.42 - - [15/Jan/2024:08:00:01 +0000] "GET /api/users HTTP/1.1" 200 1234 "https://example.com" "Mozilla/5.0"
10.0.0.5 - bob [15/Jan/2024:08:00:03 +0000] "POST /api/login HTTP/1.1" 200 89 "-" "curl/7.88"
192.168.1.10 - alice [15/Jan/2024:08:00:05 +0000] "GET /api/users/42 HTTP/1.1" 404 45 "-" "Go-http-client/1.1"
10.0.0.8 - carol [15/Jan/2024:08:00:07 +0000] "DELETE /api/users/99 HTTP/1.1" 403 30 "-" "curl/7.88"
203.0.113.42 - - [15/Jan/2024:08:00:09 +0000] "GET /api/products HTTP/1.1" 200 5678 "https://example.com" "Mozilla/5.0"
10.0.0.5 - bob [15/Jan/2024:08:00:11 +0000] "GET /api/orders HTTP/1.1" 500 102 "-" "curl/7.88"
192.168.1.10 - alice [15/Jan/2024:08:00:13 +0000] "POST /api/products HTTP/1.1" 201 200 "-" "Go-http-client/1.1"
203.0.113.42 - - [15/Jan/2024:08:00:15 +0000] "GET /admin/config HTTP/1.1" 401 55 "-" "python-requests/2.28"
10.0.0.8 - carol [15/Jan/2024:08:00:17 +0000] "GET /api/users HTTP/1.1" 200 1234 "-" "curl/7.88"
192.168.1.20 - dave [15/Jan/2024:08:00:19 +0000] "GET /api/users HTTP/1.1" 200 1234 "-" "Mozilla/5.0"
203.0.113.42 - - [15/Jan/2024:08:00:21 +0000] "GET /api/users HTTP/1.1" 200 1234 "https://example.com" "Mozilla/5.0"
10.0.0.5 - bob [15/Jan/2024:08:00:23 +0000] "GET /api/users HTTP/1.1" 200 1234 "-" "curl/7.88"
192.168.1.10 - alice [15/Jan/2024:08:00:25 +0000] "GET /api/products HTTP/1.1" 200 5678 "-" "Go-http-client/1.1"
10.0.0.8 - carol [15/Jan/2024:08:00:27 +0000] "POST /api/login HTTP/1.1" 200 89 "-" "curl/7.88"
203.0.113.42 - - [15/Jan/2024:08:00:29 +0000] "GET /api/products HTTP/1.1" 200 5678 "https://example.com" "Mozilla/5.0"
192.168.1.20 - dave [15/Jan/2024:08:00:31 +0000] "GET /api/orders HTTP/1.1" 500 102 "-" "Mozilla/5.0"
EOF

echo "=== TOP 5 CLIENT IP ADDRESSES ==="
awk '{print $1}' server.log | sort | uniq -c | sort -rn | head -5
# Expected output:
#   5 203.0.113.42
#   4 10.0.0.5
#   3 10.0.0.8
#   3 192.168.1.10
#   2 192.168.1.20

echo ""
echo "=== TOP 5 REQUESTED URLs ==="
awk '{print $7}' server.log | sort | uniq -c | sort -rn | head -5
# Expected output:
#   5 /api/users
#   4 /api/products
#   2 /api/login
#   2 /api/orders
#   1 /admin/config

echo ""
echo "=== HTTP STATUS CODE BREAKDOWN ==="
awk '{print $9}' server.log | sort | uniq -c | sort -rn
# Expected output:
#  10 200
#   2 500
#   1 201
#   1 401
#   1 403
#   1 404

echo ""
echo "=== TOTAL BYTES TRANSFERRED ==="
awk '{sum += $10} END {printf "%.2f KB\n", sum/1024}' server.log
# Expected output:
# 35.87 KB

echo ""
echo "=== SUSPICIOUS 40x ERRORS BY IP ==="
grep -E '" 40[0-9] ' server.log | awk '{print $1}' | sort | uniq -c | sort -rn
# Expected output:
#   1 10.0.0.8
#   1 192.168.1.10
#   1 203.0.113.42

echo ""
echo "=== USER AGENTS ==="
awk -F'"' '{print $6}' server.log | sort | uniq -c | sort -rn
# Expected output:
#   6 Mozilla/5.0
#   5 curl/7.88
#   3 Go-http-client/1.1
#   1 python-requests/2.28
```

## Key Takeaways

1. **`grep -E`** with extended regex is far more powerful than basic grep — use it by default
2. **`awk` is a complete language**: when you need field extraction + arithmetic + aggregation, reach for awk before building a full script
3. **`sed -i.bak`** is the safe way to edit files in-place — always keep a backup
4. **`sort | uniq -c | sort -rn`** is the canonical frequency-count pipeline — memorise it
5. **`tail -f`** is your best friend during incident response — pipe it through `grep` to filter live logs
6. **Chaining tools with `|`** avoids temporary files and keeps transformations visible and auditable

## Best Practices Learned

- Always test `sed` without `-i` first — redirect to stdout to verify the transformation
- Use `grep -v '^#'` to strip comment lines before processing config files
- Prefer `awk -F':'` over multiple `cut` invocations for multi-field extraction
- Add `--color=auto` to grep (or alias it) to highlight matches in interactive use
- When parsing logs in production scripts, quote field separators and handle lines with missing fields
- Use `wc -l` as a quick sanity check before and after a transformation to ensure you haven't lost records

## Next Steps

In [Lesson 4](./lesson-04-file-management.md) we'll learn:
- Finding files with powerful `find` expressions
- Compressing and archiving with `tar`, `gzip`, and `xz`
- Efficient file transfers with `rsync`

## Verification Checklist

- [ ] Used `grep -E` to match HTTP 4xx/5xx status codes
- [ ] Used `sed` to substitute text and delete lines from a log file
- [ ] Used `awk` to count occurrences and compute a sum across fields
- [ ] Used `cut` to extract a specific column from delimited text
- [ ] Used the `sort | uniq -c | sort -rn` pipeline to rank items by frequency
- [ ] Monitored a live file with `tail -f`
- [ ] Completed the log analysis pipeline lab and interpreted its output

## Troubleshooting

**Issue**: `sed -i` works on Linux but not macOS
**Solution**: macOS `sed` requires an extension argument — use `sed -i '' 's/old/new/g'` on macOS

**Issue**: `awk` prints nothing or errors on certain lines
**Solution**: Check for lines with fewer fields than expected — guard with `NF >= N` as a pattern

**Issue**: `grep -E` gives "invalid regex" error
**Solution**: Special characters like `.`, `*`, `(`, `)` need escaping with `\` when meant literally — e.g. `grep -E '192\.168\.'`

**Issue**: `uniq` doesn't collapse all duplicates
**Solution**: `uniq` only collapses *adjacent* identical lines — always `sort` before `uniq`

**Issue**: `sort -n` doesn't handle lines with leading whitespace correctly
**Solution**: Ensure there is no leading whitespace (added by `uniq -c`) — pipe through `awk '{print $1}'` first, or use `sort -k1,1n`
