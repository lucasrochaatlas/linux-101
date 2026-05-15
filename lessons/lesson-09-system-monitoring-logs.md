# Lesson 9: System Monitoring and Logs

## Learning Objectives
- Navigate and interpret key log files in `/var/log/`
- Query structured logs efficiently using `journalctl` filters
- Monitor system resources in real time with `free`, `vmstat`, `iostat`, and `watch`
- Identify open files, network connections, and active processes with `lsof`
- Use `strace` and `/proc` for deep debugging of system calls and kernel state
- Configure and test `logrotate` to manage log file growth

## Key Concepts

### The Linux Log Ecosystem
Linux logs come from two complementary systems:

1. **Traditional text logs** in `/var/log/` — written by syslog daemons (rsyslog, syslog-ng) and applications directly
2. **systemd Journal** — binary, indexed log captured by `systemd-journald`, queried with `journalctl`

Key log files:
| File | Contents |
|------|---------|
| `/var/log/syslog` | General system messages (Ubuntu/Debian) |
| `/var/log/auth.log` | Authentication events: logins, sudo, SSH |
| `/var/log/kern.log` | Kernel messages |
| `/var/log/dpkg.log` | Package install/remove history |
| `/var/log/apt/history.log` | APT transaction history |
| `/var/log/nginx/access.log` | Nginx HTTP access log |
| `/var/log/nginx/error.log` | Nginx error log |
| `/var/log/mysql/error.log` | MySQL/MariaDB errors |

### journalctl Quick Reference
```bash
journalctl                              # all logs (oldest first)
journalctl -r                           # reverse (newest first)
journalctl -f                           # follow live (like tail -f)
journalctl -n 50                        # last 50 lines
journalctl -u nginx                     # logs for nginx.service unit
journalctl -u nginx -f                  # follow nginx logs
journalctl -u nginx --since "1 hour ago"
journalctl --since "2025-01-06 09:00" --until "2025-01-06 10:00"
journalctl -p err                       # priority: emerg crit alert err warning notice info debug
journalctl -p warning -u ssh
journalctl -b                           # current boot
journalctl -b -1                        # previous boot
journalctl --list-boots                 # all recorded boots
journalctl -o json-pretty -n 5         # JSON output
journalctl --no-pager | grep "Failed"
journalctl --disk-usage                 # journal size on disk
```

### dmesg — Kernel Ring Buffer
```bash
dmesg                       # all kernel messages
dmesg -T                    # with human-readable timestamps
dmesg --level err,warn      # filter by level
dmesg -w                    # follow (like -f)
dmesg | grep -i "error\|fail\|warn" | tail -20
dmesg | grep -i "usb\|disk\|sda"    # hardware messages
```

### Live Log Following
```bash
tail -f /var/log/syslog                      # follow a single log
tail -f /var/log/auth.log /var/log/syslog    # follow multiple files
# multitail (install separately) — split-pane log viewer
sudo apt install multitail
multitail /var/log/syslog /var/log/auth.log
```

### logrotate — Managing Log File Growth
`logrotate` automatically compresses and rotates log files. Config files live in `/etc/logrotate.d/`.

Example config:
```
/var/log/myapp/*.log {
    daily
    missingok
    rotate 14
    compress
    delaycompress
    notifempty
    create 0640 www-data adm
    sharedscripts
    postrotate
        systemctl reload nginx > /dev/null 2>&1 || true
    endscript
}
```

```bash
sudo logrotate -d /etc/logrotate.d/nginx    # dry run (debug)
sudo logrotate -f /etc/logrotate.d/nginx    # force rotation now
```

### System Metrics

#### Memory — `free`
```bash
free -h              # human-readable (MB/GB)
free -h -s 2         # refresh every 2 seconds
free -m              # in megabytes
```

Output columns: `total`, `used`, `free`, `shared`, `buff/cache`, `available`
> **Key insight**: `available` is what matters — it includes reclaimable cache, unlike `free`.

#### Virtual Memory Statistics — `vmstat`
```bash
vmstat 1 10          # 1-second interval, 10 samples
vmstat -s            # summary of memory stats
vmstat -d            # disk statistics
```

Key columns: `r` (run queue), `b` (blocked), `swpd` (swap used), `si`/`so` (swap in/out), `bi`/`bo` (block I/O), `us`/`sy`/`id`/`wa` (CPU %)

#### Disk I/O — `iostat`
```bash
iostat -x 1 5        # extended stats, 1-second interval, 5 samples
iostat -x -h 1       # human-readable
```

Key columns: `%util` (device utilization), `await` (avg I/O wait ms), `r/s`, `w/s`, `rkB/s`, `wkB/s`

#### System Load and Uptime
```bash
uptime               # load averages: 1min, 5min, 15min
cat /proc/loadavg    # same data in file form
w                    # uptime + who is logged in
```

### `watch` — Repeating Commands
```bash
watch -n 2 free -h                    # refresh every 2 seconds
watch -n 1 -d "cat /proc/loadavg"    # highlight changes (-d)
watch -n 5 "df -h | grep -v tmpfs"   # disk usage every 5s
```

### `lsof` — List Open Files
Everything in Linux is a file — sockets, pipes, devices, regular files.

```bash
lsof                          # all open files (very verbose)
lsof /var/log/nginx           # what has this file open
lsof -p 1234                  # all files opened by PID 1234
lsof -u alice                 # files opened by user alice
lsof -i                       # all network connections
lsof -i :80                   # processes listening/connected on port 80
lsof -i :80 -i :443           # port 80 and 443
lsof -i tcp                   # TCP connections only
lsof -i 4                     # IPv4 only
lsof +D /opt/myapp            # all files under a directory
sudo lsof -i -n -P | grep LISTEN  # all listening sockets with port numbers
```

### `strace` — System Call Tracing
`strace` intercepts and records Linux system calls made by a process. Invaluable for debugging "why is this program failing?"

```bash
strace ls /tmp                     # trace all syscalls of ls
strace -e open,read,write ls       # filter to specific syscalls
strace -o /tmp/trace.log ls        # write output to file
strace -p 1234                     # attach to running process
strace -c ls /tmp                  # count/summarize syscalls
strace -f ./my-script.sh           # follow child processes (fork)
strace -e trace=network curl -s example.com  # network calls only
```

### /proc Filesystem for Monitoring
```bash
cat /proc/meminfo              # detailed memory breakdown
cat /proc/cpuinfo              # per-CPU info
cat /proc/loadavg              # load averages + process count
cat /proc/net/tcp              # raw TCP connection table
cat /proc/diskstats            # raw disk I/O statistics
cat /proc/sys/fs/file-nr       # open file descriptors: used / free / max
```

### iotop — I/O Monitoring per Process
```bash
sudo apt install iotop
sudo iotop                     # interactive I/O monitor
sudo iotop -b -n 5             # batch mode, 5 iterations
sudo iotop -o                  # show only processes doing I/O
```

---

## Exercise 1: Exploring System Logs

### Read the last 30 lines of syslog

```bash
sudo tail -30 /var/log/syslog
```

**Expected output:**
```
Jan  6 10:00:01 hostname CRON[12345]: (root) CMD (   cd / && run-parts --report /etc/cron.hourly)
Jan  6 10:01:23 hostname systemd[1]: Started Session 4 of user alice.
Jan  6 10:05:47 hostname sudo:    alice : TTY=pts/0 ; PWD=/home/alice ; USER=root ; COMMAND=/usr/bin/apt update
Jan  6 10:06:01 hostname apt-compat[13000]: Aborting packages: partial upgrade
```

### Find recent authentication events

```bash
sudo grep -E "session opened|Failed|Accepted" /var/log/auth.log | tail -20
```

**Expected output:**
```
Jan  6 09:00:01 hostname sudo: pam_unix(sudo:session): session opened for user root by alice(uid=1000)
Jan  6 09:00:01 hostname sudo: pam_unix(sudo:session): session closed for user root
Jan  6 10:05:50 hostname sudo: pam_unix(sudo:session): session opened for user root by alice(uid=1000)
Jan  6 10:00:02 hostname sshd[987]: Accepted publickey for alice from 192.168.1.10 port 54321 ssh2
```

### Follow auth log live while triggering an event

```bash
# In this terminal: follow the log
sudo tail -f /var/log/auth.log &
TAIL_PID=$!

# Trigger a sudo event
sudo echo "testing" > /dev/null

sleep 2 && kill $TAIL_PID
```

**Expected output:**
```
Jan  6 10:30:00 hostname sudo:    youruser : TTY=pts/0 ; PWD=/home/youruser ; USER=root ; COMMAND=/bin/echo testing
Jan  6 10:30:00 hostname sudo: pam_unix(sudo:session): session opened for user root by youruser(uid=1000)
Jan  6 10:30:00 hostname sudo: pam_unix(sudo:session): session closed for user root
```

---

## Exercise 2: journalctl Filtering

### View logs for a specific service

```bash
journalctl -u ssh --since "1 hour ago" --no-pager | head -20
```

**Expected output:**
```
Jan 06 10:00:02 hostname sshd[987]: Server listening on 0.0.0.0 port 22.
Jan 06 10:00:02 hostname sshd[987]: Server listening on :: port 22.
Jan 06 10:00:02 hostname sshd[987]: Accepted publickey for alice from 192.168.1.10 port 54321
```

### Filter by priority level

```bash
journalctl -p err --since "today" --no-pager | head -15
```

**Expected output:**
```
Jan 06 08:15:22 hostname kernel: EXT4-fs error (device sda1): ext4_validate_block_bitmap:376
Jan 06 09:32:11 hostname sshd[987]: error: PAM: Authentication failure for illegal user admin
Jan 06 09:44:05 hostname systemd[1]: Failed to start Docker Application Container Engine.
```

### Export logs as JSON for scripting

```bash
journalctl -u ssh -n 3 -o json-pretty --no-pager
```

**Expected output:**
```json
{
  "__CURSOR" : "s=abc...",
  "__REALTIME_TIMESTAMP" : "1704531602000000",
  "_HOSTNAME" : "hostname",
  "SYSLOG_IDENTIFIER" : "sshd",
  "MESSAGE" : "Accepted publickey for alice from 192.168.1.10 port 54321 ssh2",
  "_PID" : "987",
  "PRIORITY" : "6"
}
```

### List previous boots and query old boot logs

```bash
journalctl --list-boots
```

**Expected output:**
```
-2 f3a1b2c3d4e5... Mon 2025-01-04 08:00:00 UTC—Mon 2025-01-04 18:30:00 UTC
-1 a1b2c3d4e5f6... Tue 2025-01-05 08:00:00 UTC—Tue 2025-01-05 17:45:00 UTC
 0 1a2b3c4d5e6f... Mon 2025-01-06 09:00:00 UTC—Mon 2025-01-06 10:35:00 UTC
```

```bash
# Get errors from the previous boot
journalctl -b -1 -p err --no-pager | head -10
```

---

## Exercise 3: Memory and CPU Monitoring

### Check memory utilization

```bash
free -h
```

**Expected output:**
```
               total        used        free      shared  buff/cache   available
Mem:            15Gi       3.2Gi       8.1Gi       256Mi       4.1Gi      11.8Gi
Swap:          2.0Gi          0B       2.0Gi
```

### Watch memory in real time

```bash
watch -n 2 -d "free -h"
# Press Ctrl+C after a few seconds
```

### Run vmstat for 10 seconds

```bash
vmstat 1 10
```

**Expected output:**
```
procs -----------memory---------- ---swap-- -----io---- -system-- ------cpu-----
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st
 1  0      0 8304396 187420 4301528    0    0     1     3   35   68  2  1 97  0  0
 0  0      0 8304396 187420 4301528    0    0     0     0  120  234  0  0 100  0  0
 0  0      0 8304396 187420 4301544    0    0     0    24  118  229  0  0 100  0  0
```

> High `wa` (I/O wait) indicates a storage bottleneck. High `r` (run queue > nCPUs) indicates CPU saturation.

### Check CPU info from /proc

```bash
grep -E "^(processor|model name|cpu cores)" /proc/cpuinfo | head -12
```

**Expected output:**
```
processor	: 0
model name	: Intel(R) Core(TM) i7-10700 CPU @ 2.90GHz
cpu cores	: 8
processor	: 1
model name	: Intel(R) Core(TM) i7-10700 CPU @ 2.90GHz
cpu cores	: 8
```

---

## Exercise 4: Disk I/O Monitoring

### Check disk I/O statistics

```bash
sudo apt install sysstat -y
iostat -x 1 5
```

**Expected output:**
```
Device            r/s     w/s     rkB/s     wkB/s   rrqm/s   wrqm/s  %util
sda              2.00    5.00     64.00    128.00     0.00     0.50   1.20
sda1             0.00    0.00      0.00      0.00     0.00     0.00   0.00
```

### Simulate disk activity and observe iostat

```bash
# In background: write 512MB to /dev/null (generates I/O)
dd if=/dev/zero of=~/io-test.dat bs=1M count=512 &
DD_PID=$!

# Watch iostat for I/O changes
iostat -x 1 3

# Clean up
wait $DD_PID && rm ~/io-test.dat
```

**Expected output (during dd):**
```
Device            r/s     w/s     rkB/s     wkB/s  %util
sda              0.00  256.00      0.00 262144.00  85.40
```

---

## Exercise 5: lsof Investigation

### Find which process is using a port

```bash
sudo lsof -i :22 -n -P
```

**Expected output:**
```
COMMAND  PID   USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
sshd     987   root    3u  IPv4  23456      0t0  TCP *:22 (LISTEN)
sshd     987   root    4u  IPv6  23457      0t0  TCP *:22 (LISTEN)
```

### List all listening ports

```bash
sudo lsof -i -n -P | grep LISTEN
```

**Expected output:**
```
systemd-r  789 systemd-resolve  13u  IPv4  20123  TCP 127.0.0.53:53 (LISTEN)
sshd       987            root   3u  IPv4  23456  TCP *:22 (LISTEN)
nginx     1200            root   6u  IPv4  30001  TCP *:80 (LISTEN)
nginx     1200            root   7u  IPv4  30002  TCP *:443 (LISTEN)
```

### Find all files opened by a process

```bash
SSHD_PID=$(pgrep -o sshd)
sudo lsof -p $SSHD_PID | head -20
```

**Expected output:**
```
COMMAND  PID USER   FD   TYPE             DEVICE SIZE/OFF   NODE NAME
sshd     987 root  cwd    DIR                8,1     4096      2 /
sshd     987 root  txt    REG                8,1   920752 131087 /usr/sbin/sshd
sshd     987 root  mem    REG                8,1  2029592 131076 /usr/lib/x86_64-linux-gnu/libc.so.6
sshd     987 root    3u  IPv4             23456      0t0         TCP *:ssh (LISTEN)
```

### Find which process has a log file open

```bash
sudo lsof /var/log/syslog
```

**Expected output:**
```
COMMAND   PID   USER   FD   TYPE DEVICE SIZE/OFF    NODE NAME
rsyslogd 1050 syslog    7w   REG    8,1  2048512 1054326 /var/log/syslog
```

---

## Exercise 6: Investigating a Simulated System Issue

### Scenario: High load and disk pressure

```bash
# Simulate load: 2 CPU spinners + disk writer
stress_load() {
    # CPU load
    for i in 1 2; do
        bash -c "while true; do :; done" &
    done
    # Disk I/O
    bash -c "while true; do dd if=/dev/urandom of=~/stress-test.dat bs=1M count=100 2>/dev/null; done" &

    echo "Stress PIDs: $(jobs -p | tr '\n' ' ')"
    echo "Running for 15 seconds..."
    sleep 15

    # Clean up
    kill $(jobs -p) 2>/dev/null
    rm -f ~/stress-test.dat
    echo "Stress test complete"
}
stress_load &
```

### Monitor load average

```bash
watch -n 1 "uptime && echo '---' && vmstat 1 3 | tail -1"
# Press Ctrl+C after observing
```

**Expected output (during load):**
```
 10:50:00 up  1:50,  1 user,  load average: 2.14, 1.02, 0.52
---
 3  0      0 7950000 187420 4301528    0    0     0  8192  350 1250 52 5 24 19  0
```

### Identify the culprits with ps

```bash
ps aux --sort=-%cpu | head -10
```

**Expected output:**
```
USER       PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
youruser 14001 99.9  0.0  11220  1024 pts/0    R    10:50   0:08 bash -c while true...
youruser 14002 99.9  0.0  11220  1024 pts/0    R    10:50   0:07 bash -c while true...
youruser 14003  1.2  0.0  11220  1024 pts/0    R    10:50   0:00 bash -c while true; ...
```

### Check disk usage rapidly

```bash
df -h | grep -v tmpfs
du -sh /var/log/* 2>/dev/null | sort -rh | head -10
```

**Expected output:**
```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        50G   12G   35G  26% /

240M    /var/log/journal
 12M    /var/log/syslog
4.0M    /var/log/auth.log
2.1M    /var/log/kern.log
```

### Use strace to debug a failing command

```bash
# strace a simple command to see what files it opens
strace -e trace=openat,read,write -o ~/strace-ls.log ls /etc 2>/dev/null
head -20 ~/strace-ls.log
```

**Expected output:**
```
openat(AT_FDCWD, "/etc/ld.so.cache", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/lib/x86_64-linux-gnu/libselinux.so.1", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/lib/x86_64-linux-gnu/libc.so.6", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/proc/filesystems", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/etc", O_RDONLY|O_NONBLOCK|O_CLOEXEC|O_DIRECTORY) = 3
```

### Clean up

```bash
rm -f ~/strace-ls.log
```

---

## Exercise 7: logrotate Configuration

### Inspect existing logrotate configs

```bash
cat /etc/logrotate.conf
ls /etc/logrotate.d/
cat /etc/logrotate.d/rsyslog
```

**Expected output (rsyslog config):**
```
/var/log/syslog
/var/log/mail.info
/var/log/mail.warn
/var/log/mail.err
/var/log/mail.log
/var/log/daemon.log
/var/log/kern.log
/var/log/auth.log
/var/log/user.log
/var/log/lpr.log
/var/log/cron.log
/var/log/debug
/var/log/messages
{
        rotate 4
        weekly
        missingok
        notifempty
        compress
        delaycompress
        sharedscripts
        postrotate
                /usr/lib/rsyslog/rsyslog-rotate
        endscript
}
```

### Create a logrotate config for a custom application

```bash
sudo mkdir -p /var/log/myapp
sudo touch /var/log/myapp/app.log /var/log/myapp/error.log

sudo bash -c 'cat > /etc/logrotate.d/myapp << EOF
/var/log/myapp/*.log {
    daily
    missingok
    rotate 7
    compress
    delaycompress
    notifempty
    create 0640 root adm
    copytruncate
}
EOF'

# Test with dry run
sudo logrotate -d /etc/logrotate.d/myapp
```

**Expected output:**
```
reading config file /etc/logrotate.d/myapp
Handling 1 logs
rotating pattern: /var/log/myapp/*.log  after 1 days (7 rotations)
empty log files are not rotated, old logs are removed
considering log /var/log/myapp/app.log
  log does not need rotating (log is empty)
considering log /var/log/myapp/error.log
  log does not need rotating (log is empty)
```

### Force a manual rotation

```bash
echo "Test log entry $(date)" | sudo tee /var/log/myapp/app.log
sudo logrotate -f /etc/logrotate.d/myapp
ls -la /var/log/myapp/
```

**Expected output:**
```
total 12
drwxr-xr-x 2 root root  4096 Jan  6 11:10 .
drwxrwxr-x 8 root syslog 4096 Jan  6 11:10 ..
-rw-r----- 1 root adm      0 Jan  6 11:10 app.log
-rw-r----- 1 root adm     33 Jan  6 11:10 app.log.1
-rw-r----- 1 root adm      0 Jan  6 11:10 error.log
```

---

## Key Takeaways

1. **`journalctl -u service -f`** is your first stop when a service misbehaves — it shows structured, timestamped logs in real time
2. **`free -h` `available` column** is what matters for memory pressure, not `free` — Linux aggressively uses RAM for cache
3. **Load average > number of CPUs** means processes are waiting; use `vmstat` and `ps aux --sort=-%cpu` to identify the cause
4. **`lsof -i :PORT`** immediately tells you what is listening on a port and the PID — no need for `netstat` on modern systems
5. **`strace -p PID`** can diagnose mysterious failures by showing exactly which system calls are blocking or failing
6. **logrotate prevents disk-full incidents** — always create a `/etc/logrotate.d/` config for any application writing its own log files
7. **`/proc` is the ground truth** — `meminfo`, `loadavg`, `diskstats`, and per-PID directories expose the raw kernel view of the system

## Best Practices Learned

- Set up alerting when load average exceeds CPU count × 2 — investigate before the system becomes unresponsive
- Use `journalctl --disk-usage` periodically and set `SystemMaxUse=` in `/etc/systemd/journald.conf` to cap journal size
- Pipe `strace` output to a file with `-o` — the output is very verbose and easy to miss in a scrolling terminal
- Use `lsof +D /path` before unmounting a filesystem to find what's holding it open
- Rotate logs for any application that writes to disk; a log filling `/var` will cause system-wide issues
- Run `dmesg -T | grep -i error` after hardware changes or reboots to catch disk, memory, or driver errors early
- Use `watch -d` to highlight changes — it makes spotting trends much easier than staring at static numbers

## Next Steps

In [Lesson 10](./lesson-10-advanced-shell-automation.md), we'll explore:
- Shell scripting best practices and error handling with `set -euo pipefail`
- Building reusable automation scripts with functions and argument parsing
- Scheduling jobs with cron and `at`
- Parallel execution with `xargs -P` and GNU parallel

## Verification Checklist

- [ ] Read recent entries from `/var/log/syslog` and `/var/log/auth.log`
- [ ] Filtered journalctl logs by unit, time range, and priority
- [ ] Followed a log in real time with `journalctl -f` and `tail -f`
- [ ] Listed previous boots with `journalctl --list-boots`
- [ ] Read memory stats with `free -h` and understood the `available` column
- [ ] Ran `vmstat 1 5` and interpreted the output columns
- [ ] Used `iostat -x` to observe disk I/O during a write test
- [ ] Found a listening process with `lsof -i :PORT`
- [ ] Traced file opens with `strace -e trace=openat`
- [ ] Created a logrotate config and performed a manual rotation

## Troubleshooting

**Issue**: `journalctl` shows "No journal files were found"
**Solution**: The journal directory may be missing or wrong permissions. Run `sudo systemd-tmpfiles --create --prefix /var/log/journal`

**Issue**: `iostat` command not found
**Solution**: Install the sysstat package: `sudo apt install sysstat`

**Issue**: `lsof -i :80` shows no output but something is listening
**Solution**: Run with `sudo` — `lsof` can only see processes owned by the current user without elevated privileges

**Issue**: `strace` output is overwhelming
**Solution**: Filter with `-e trace=openat,read,write,connect` to focus on relevant syscalls; use `-o file.log` to capture to a file for grep

**Issue**: Log files fill up disk before logrotate runs
**Solution**: Use `copytruncate` in logrotate config for apps that cannot reopen log files; or force immediate rotation with `sudo logrotate -f /etc/logrotate.conf`

**Issue**: `dmesg -T` shows no timestamps
**Solution**: Some older kernels don't support `-T`. Use `dmesg | while read line; do echo "$(date) $line"; done` or upgrade the kernel
