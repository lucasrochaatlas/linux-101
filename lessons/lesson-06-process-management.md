# Lesson 6: Process Management

## Learning Objectives
- Inspect running processes using `ps`, `pgrep`, and `pstree` with meaningful filters
- Monitor system activity in real time with `top` and `htop`
- Manage background jobs with `&`, `jobs`, `fg`, `bg`, `nohup`, and `disown`
- Send signals to processes using `kill`, `pkill`, and `killall`
- Control process priority with `nice` and `renice`
- Manage and inspect systemd services and query logs with `journalctl`

## Key Concepts

### What Is a Process?
Every running program on Linux is a process. Each process has a unique **PID** (Process ID), a parent process (**PPID**), an owner, and a state (running, sleeping, stopped, zombie).

Key attributes:
- **PID** – Process identifier
- **PPID** – Parent process identifier
- **UID/GID** – Owner of the process
- **Nice value** – Scheduling priority hint (-20 = highest priority, +19 = lowest)
- **State** – R (running), S (sleeping), D (uninterruptible sleep), Z (zombie), T (stopped)

### Viewing Processes with `ps`
`ps` takes a snapshot of running processes. Common flag combinations:

| Command | Description |
|---------|-------------|
| `ps aux` | All processes, BSD-style, with CPU/mem usage |
| `ps -ef` | All processes, full format (PPID visible) |
| `ps -u username` | Processes owned by a specific user |
| `ps --forest` | ASCII tree of parent/child relationships |
| `ps -p PID` | Details for a specific PID |

### Real-Time Monitoring
- **`top`** – Classic real-time view. Interactive keys: `k` (kill), `r` (renice), `q` (quit), `1` (per-CPU), `M` (sort by memory), `P` (sort by CPU)
- **`htop`** – Color-coded, mouse-friendly alternative; `F5` for tree view, `F9` to send signal

### Background Jobs
The shell tracks jobs started in the current session:
- `command &` – Start a command in the background
- `jobs` – List current background jobs
- `fg %N` – Bring job N to foreground
- `bg %N` – Resume stopped job N in background
- `Ctrl+Z` – Suspend the foreground process

### Surviving Terminal Closure: `nohup` and `disown`
When a terminal closes, the shell sends `SIGHUP` to all its child processes. Two solutions:

```bash
nohup ./long-running-script.sh > output.log 2>&1 &   # immune from SIGHUP
disown %1                                              # remove job from shell's job table
```

### Linux Signals
Signals are software interrupts sent to processes.

| Signal | Number | Meaning |
|--------|--------|---------|
| SIGHUP | 1 | Hangup / reload config |
| SIGINT | 2 | Interrupt (Ctrl+C) |
| SIGTERM | 15 | Polite termination request |
| SIGKILL | 9 | Immediate kill (cannot be caught) |
| SIGSTOP | 19 | Pause process |
| SIGCONT | 18 | Resume paused process |

```bash
kill -15 PID        # polite stop
kill -9 PID         # force kill
kill -1 PID         # reload (e.g., nginx)
pkill -f "python"   # kill by process name pattern
killall nginx       # kill all processes named nginx
```

### Using `trap` in Shell Scripts
```bash
#!/bin/bash
cleanup() {
    echo "Caught signal, cleaning up..."
    rm -f /run/myscript.lock
    exit 0
}
trap cleanup SIGTERM SIGINT
```

### Process Priority: `nice` and `renice`
```bash
nice -n 10 ./heavy-job.sh          # start with lower priority
sudo renice -n -5 -p 1234          # raise priority of existing PID (requires root for negative)
```

### systemd and `systemctl`
systemd is the init system on modern Linux. It manages services as **units**.

```bash
systemctl status nginx              # check service status
sudo systemctl start nginx          # start
sudo systemctl stop nginx           # stop
sudo systemctl restart nginx        # restart
sudo systemctl reload nginx         # reload config without restart
sudo systemctl enable nginx         # start on boot
sudo systemctl disable nginx        # remove from boot
systemctl list-units --type=service # list all service units
systemctl list-units --failed       # list failed units
```

### Unit File Structure
Unit files live in `/etc/systemd/system/` (custom) or `/lib/systemd/system/` (package-managed).

```ini
[Unit]
Description=My Web App
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/opt/myapp
ExecStart=/opt/myapp/server --port 8080
Restart=on-failure
RestartSec=5s
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

### Reading Logs with `journalctl`
```bash
journalctl -u nginx                        # logs for nginx unit
journalctl -u nginx -f                     # follow live
journalctl -u nginx --since "1 hour ago"   # last hour
journalctl -u nginx --since "2024-01-01" --until "2024-01-02"
journalctl -n 50                           # last 50 lines
journalctl -p err                          # errors and above
journalctl -p warning -u ssh              # warnings for ssh
journalctl -b                              # logs since last boot
journalctl -b -1                           # logs from previous boot
journalctl --no-pager | grep "Failed"      # grep across all logs
```

### The /proc Filesystem
`/proc` is a virtual filesystem exposing kernel and process data.

```bash
cat /proc/uptime                     # system uptime in seconds
cat /proc/meminfo                    # detailed memory stats
cat /proc/cpuinfo                    # CPU details
cat /proc/$$/cmdline | tr '\0' ' '   # current shell's command line
cat /proc/1234/cmdline | tr '\0' ' ' # command line of PID 1234
cat /proc/1234/environ | tr '\0' '\n' | head # environment of PID 1234
ls -la /proc/1234/fd/               # open file descriptors
```

---

## Exercise 1: Exploring Processes

### Start some background processes to inspect

```bash
# Start a few background jobs
sleep 300 &
sleep 400 &
sleep 500 &
```

**Expected output:**
```
[1] 12345
[2] 12346
[3] 12347
```

### View them with ps

```bash
ps aux | grep sleep
```

**Expected output:**
```
user     12345  0.0  0.0   7232   640 pts/0    S    10:00   0:00 sleep 300
user     12346  0.0  0.0   7232   640 pts/0    S    10:00   0:00 sleep 400
user     12347  0.0  0.0   7232   640 pts/0    S    10:00   0:00 sleep 500
```

### Use pgrep to find PIDs

```bash
pgrep sleep
pgrep -a sleep       # show full command
pgrep -l sleep       # show name and PID
```

**Expected output (pgrep -a):**
```
12345 sleep 300
12346 sleep 400
12347 sleep 500
```

### View process tree

```bash
pstree -p $$         # tree rooted at current shell, with PIDs
```

**Expected output (abbreviated):**
```
bash(9001)─┬─sleep(12345)
           ├─sleep(12346)
           └─sleep(12347)
```

---

## Exercise 2: Job Control

### Manage jobs in the shell

```bash
# Check current jobs
jobs -l
```

**Expected output:**
```
[1]  12345 Running                 sleep 300 &
[2]  12346 Running                 sleep 400 &
[3]- 12347 Running                 sleep 500 &
```

### Suspend, background, and foreground

```bash
# Start a new foreground process
sleep 600

# Press Ctrl+Z to suspend it
# Output: [4]+  Stopped    sleep 600

# Send it to the background
bg %4

# Bring job 1 to foreground
fg %1
# Press Ctrl+C to terminate it
```

### Verify jobs after manipulation

```bash
jobs -l
```

**Expected output:**
```
[2]  12346 Running                 sleep 400 &
[3]- 12347 Running                 sleep 500 &
[4]+ 12348 Running                 sleep 600 &
```

---

## Exercise 3: nohup and disown

### Keep a job alive after terminal closes

```bash
# Create a simple long-running script
cat > /tmp/worker.sh << 'EOF'
#!/bin/bash
while true; do
    echo "$(date): working..." >> ~/worker.log
    sleep 10
done
EOF
chmod +x /tmp/worker.sh

# Run with nohup
nohup /tmp/worker.sh > ~/worker.log 2>&1 &
echo "PID: $!"
```

**Expected output:**
```
PID: 13001
nohup: ignoring input and appending output to 'nohup.out'
```

### Verify the log is being written

```bash
sleep 2 && tail -5 ~/worker.log
```

**Expected output:**
```
Mon Jan 06 10:01:00 UTC 2025: working...
Mon Jan 06 10:01:10 UTC 2025: working...
```

### Use disown to detach an existing background job

```bash
sleep 999 &
WORKER_PID=$!
disown $WORKER_PID
jobs -l   # job should no longer appear
```

**Expected output:**
```
(no output — job table is empty for that PID)
```

### Clean up

```bash
pkill -f worker.sh
pkill -f "sleep 999"
```

---

## Exercise 4: Signals

### Send SIGTERM for polite shutdown

```bash
sleep 1000 &
TARGET_PID=$!
echo "Started PID $TARGET_PID"

kill -15 $TARGET_PID
sleep 1
ps -p $TARGET_PID 2>&1
```

**Expected output:**
```
Started PID 13100
[1]+  Terminated              sleep 1000
-bash: kill: (13100) - No such process
```

### Demonstrate SIGKILL on a trap-resistant script

```bash
cat > /tmp/ignore_term.sh << 'EOF'
#!/bin/bash
trap "echo 'Caught SIGTERM, ignoring!'" SIGTERM
echo "PID: $$"
while true; do sleep 1; done
EOF
chmod +x /tmp/ignore_term.sh
/tmp/ignore_term.sh &
IGNORE_PID=$!
sleep 1

kill -15 $IGNORE_PID   # polite — ignored
sleep 1
ps -p $IGNORE_PID      # still running

kill -9 $IGNORE_PID    # force kill
sleep 1
ps -p $IGNORE_PID 2>&1
```

**Expected output (last ps):**
```
Caught SIGTERM, ignoring!
  PID TTY          TIME CMD
13200 pts/0    00:00:00 ignore_term.sh
[1]+  Killed                  /tmp/ignore_term.sh
-bash: kill: (13200) - No such process
```

### Use pkill to target by name

```bash
sleep 777 &
sleep 777 &
pkill -f "sleep 777"
jobs
```

**Expected output:**
```
[1]-  Terminated              sleep 777
[2]+  Terminated              sleep 777
```

---

## Exercise 5: Process Priority

### Start a CPU-intensive job at low priority

```bash
# Start a background job at nice value 15 (low priority)
nice -n 15 bash -c "while true; do :; done" &
LOW_PID=$!
echo "Low priority PID: $LOW_PID"

# Check its nice value
ps -o pid,ni,comm -p $LOW_PID
```

**Expected output:**
```
Low priority PID: 14001
  PID  NI COMMAND
14001  15 bash
```

### Renice an already-running process

```bash
# Renice to a higher nice value (even lower priority)
renice -n 19 -p $LOW_PID

# Confirm the change
ps -o pid,ni,comm -p $LOW_PID
```

**Expected output:**
```
14001 (process ID) old priority 15, new priority 19
  PID  NI COMMAND
14001  19 bash
```

### Clean up CPU burner

```bash
kill $LOW_PID
```

---

## Exercise 6: systemd Service Inspection

### Check the status of a common service

```bash
systemctl status ssh
```

**Expected output (abbreviated):**
```
● ssh.service - OpenBSD Secure Shell server
     Loaded: loaded (/lib/systemd/system/ssh.service; enabled; vendor preset: enabled)
     Active: active (running) since Mon 2025-01-06 10:00:00 UTC; 1h 23min ago
   Main PID: 987 (sshd)
      Tasks: 1 (limit: 4915)
     Memory: 4.2M
        CPU: 234ms
     CGroup: /system.slice/ssh.service
             └─987 sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups
```

### List all loaded services

```bash
systemctl list-units --type=service --state=running
```

**Expected output (abbreviated):**
```
  UNIT                      LOAD   ACTIVE SUB     DESCRIPTION
  cron.service              loaded active running Regular background program
  dbus.service              loaded active running D-Bus System Message Bus
  networkd-dispatcher.se... loaded active running Dispatcher daemon for...
  ssh.service               loaded active running OpenBSD Secure Shell server
  systemd-journald.service  loaded active running Journal Service
```

### Create a simple custom service unit

```bash
sudo bash -c 'cat > /etc/systemd/system/hello-world.service << EOF
[Unit]
Description=Hello World Service (Linux 101 Demo)
After=network.target

[Service]
Type=oneshot
ExecStart=/bin/echo "Hello from systemd!"
RemainAfterExit=yes
StandardOutput=journal

[Install]
WantedBy=multi-user.target
EOF'

sudo systemctl daemon-reload
sudo systemctl start hello-world
systemctl status hello-world
```

**Expected output:**
```
● hello-world.service - Hello World Service (Linux 101 Demo)
     Loaded: loaded (/etc/systemd/system/hello-world.service; disabled)
     Active: active (exited) since Mon 2025-01-06 10:30:00 UTC; 2s ago
    Process: 15000 ExecStart=/bin/echo Hello from systemd! (code=exited, status=0/SUCCESS)
   Main PID: 15000 (code=exited, status=0/SUCCESS)
```

---

## Exercise 7: Journalctl Deep Dive

### Read logs for a specific service

```bash
journalctl -u ssh --since "1 hour ago" --no-pager | tail -20
```

**Expected output:**
```
Jan 06 10:00:01 hostname sshd[987]: Server listening on 0.0.0.0 port 22.
Jan 06 10:00:01 hostname sshd[987]: Server listening on :: port 22.
```

### Follow logs in real time

```bash
# In one terminal, follow logs
journalctl -u hello-world -f &
FOLLOW_PID=$!

# Trigger the service again
sudo systemctl restart hello-world

# Stop following
sleep 2 && kill $FOLLOW_PID
```

**Expected output:**
```
Jan 06 10:31:00 hostname echo[15100]: Hello from systemd!
Jan 06 10:31:00 hostname systemd[1]: hello-world.service: Deactivating...
```

### Filter by priority

```bash
journalctl -p err --since "today" --no-pager | head -20
```

**Expected output:**
```
Jan 06 08:01:23 hostname kernel: EXT4-fs error (device sda1): ...
Jan 06 09:15:47 hostname sshd[987]: error: PAM: Authentication failure...
```

### Read logs from /proc

```bash
# System uptime
cat /proc/uptime
# Output: 5423.12 10847.65   (seconds since boot, idle time)

# Memory info summary
grep -E "^(MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree)" /proc/meminfo
```

**Expected output:**
```
MemTotal:       16384000 kB
MemFree:         2048000 kB
MemAvailable:    8192000 kB
SwapTotal:       2097152 kB
SwapFree:        2097152 kB
```

### Inspect a process via /proc

```bash
# Find the PID of sshd
SSH_PID=$(pgrep -o sshd)
echo "sshd PID: $SSH_PID"

# See its command line
cat /proc/$SSH_PID/cmdline | tr '\0' ' '
echo

# Count open file descriptors
ls /proc/$SSH_PID/fd | wc -l
```

**Expected output:**
```
sshd PID: 987
sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups 
12
```

---

## Key Takeaways

1. `ps aux` and `ps -ef` are your first tools for a process snapshot; `pgrep` and `pstree` add filtering and hierarchy views
2. `top` and `htop` give live visibility into CPU and memory; know the interactive keys (`k`, `r`, `M`, `P`)
3. Background jobs (`&`, `jobs`, `fg`, `bg`) are session-scoped; use `nohup` or `disown` to survive terminal closure
4. SIGTERM (15) is the polite shutdown signal; SIGKILL (9) cannot be caught or ignored — use it as a last resort
5. `nice`/`renice` let you tune scheduling priority; negative values require root
6. systemd manages services declaratively; `systemctl status` and `journalctl -u` are your primary troubleshooting tools
7. The `/proc` filesystem exposes live kernel data — any process's environment, open files, and command line are readable there

## Best Practices Learned

- Always try `kill -15` (SIGTERM) before resorting to `kill -9` (SIGKILL) — give processes a chance to clean up
- Use `nohup` when running long jobs over SSH sessions that might disconnect
- Set `Restart=on-failure` in systemd unit files for resilient production services
- Always `journalctl -u service -f` after `systemctl restart` to verify the service started cleanly
- Avoid running production workloads at high CPU priority (negative nice); it can starve other system processes
- Use `systemctl enable` only when a service should start at boot — don't enable everything by default
- Inspect `/proc/PID/environ` carefully when debugging container or application environment issues

## Next Steps

In [Lesson 7](./lesson-07-package-management.md), we'll cover:
- Installing and managing software with APT and dpkg
- Working with YUM/DNF on RedHat-based systems
- Installing snaps and building packages from source
- Managing repositories and package pinning

## Verification Checklist

- [ ] Listed running processes with `ps aux` and filtered with `grep`
- [ ] Used `pgrep -a` and `pstree -p` to find and visualize processes
- [ ] Started background jobs and managed them with `jobs`, `fg`, `bg`
- [ ] Used `nohup` and `disown` to detach a process from the terminal
- [ ] Sent SIGTERM and SIGKILL signals with `kill` and `pkill`
- [ ] Started and adjusted priority with `nice` and `renice`
- [ ] Inspected a systemd service with `systemctl status`
- [ ] Created a custom `.service` unit file and activated it
- [ ] Queried logs with `journalctl` filtering by unit, time, and priority
- [ ] Read process and memory data from `/proc`

## Troubleshooting

**Issue**: `kill: (PID) - Operation not permitted`
**Solution**: You cannot kill a process owned by another user without `sudo`. Use `sudo kill -15 PID`.

**Issue**: Process won't die after `kill -15`
**Solution**: The process may be in uninterruptible sleep (D state) or ignoring SIGTERM. Use `kill -9 PID` or wait for the blocking I/O to complete.

**Issue**: `nohup` job disappears after terminal closes
**Solution**: Ensure you redirected both stdout and stderr: `nohup cmd > out.log 2>&1 &`

**Issue**: `systemctl start myservice` fails immediately
**Solution**: Run `journalctl -u myservice -n 30 --no-pager` to see the exact error from the service startup.

**Issue**: `systemctl daemon-reload` needed after editing unit file
**Solution**: Any change to a `.service` file in `/etc/systemd/system/` requires `sudo systemctl daemon-reload` before the change takes effect.

**Issue**: `renice` returns "Permission denied" for negative values
**Solution**: Only root can set a negative nice value (higher priority). Run with `sudo renice -n -5 -p PID`.
