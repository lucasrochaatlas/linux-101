# Linux 101 Troubleshooting Guide

A reference for diagnosing and resolving common problems encountered throughout the course.

---

## Filesystem & Navigation Issues

**Issue**: `cd: /some/path: No such file or directory`
**Solution**: Verify the path exists with `ls /some/path`. Check for typos and remember that Linux paths are case-sensitive. Use tab-completion to avoid typing errors.

**Issue**: `ls` shows no output but you expect files to be there
**Solution**: Run `ls -la` to include hidden files (those starting with `.`) and confirm the working directory with `pwd`. The directory may contain only dotfiles.

**Issue**: `Permission denied` when navigating into a directory
**Solution**: You need execute permission on the directory. Check with `ls -ld /path/to/dir`. Grant access with `chmod +x dir` (if you own it) or ask an administrator.

**Issue**: Disk full errors despite `df -h` showing free space
**Solution**: The filesystem may be out of inodes rather than data blocks. Check with `df -i`. If inode usage is at 100%, remove many small files (e.g., old cache entries, sessions).

**Issue**: A file cannot be deleted even though you own it
**Solution**: The directory may have the sticky bit set (e.g., `/tmp`), or the file may have the immutable attribute. Check with `lsattr file` and remove the attribute with `chattr -i file` if appropriate.

---

## Shell & Scripting Issues

**Issue**: `command not found` for a newly installed binary
**Solution**: The binary's directory may not be in `PATH`. Find it with `which command` or `type command`. Add its directory to `PATH` in `~/.bashrc`: `export PATH="$PATH:/new/dir"` then `source ~/.bashrc`.

**Issue**: Changes to `~/.bashrc` don't take effect
**Solution**: `~/.bashrc` is sourced for interactive non-login shells. Either open a new terminal or run `source ~/.bashrc`. For login shells, edits belong in `~/.bash_profile` or `~/.profile`.

**Issue**: `./script.sh: Permission denied`
**Solution**: The script is not executable. Run `chmod +x script.sh` and try again.

**Issue**: Script works interactively but fails in cron
**Solution**: Cron uses a minimal `PATH`. Use full absolute paths (`/usr/bin/python3`, `/usr/local/bin/myapp`) inside scripts. Redirect output: `command >> /var/log/job.log 2>&1` to capture errors.

**Issue**: `set -u` causes the script to abort with `unbound variable`
**Solution**: A variable is being referenced before it is set. Assign a default with `${VAR:-default}` or `${VAR:?Error: VAR is required}` to provide a meaningful error.

---

## Text Processing Issues

**Issue**: `grep` returns no output but you are sure the text is there
**Solution**: Check for case sensitivity — use `grep -i` for case-insensitive matching. Also verify you are searching the correct file: `cat file | grep pattern` to confirm the file's contents.

**Issue**: `sed 's/old/new/' file` doesn't change the file
**Solution**: `sed` writes to stdout by default. Use `sed -i 's/old/new/' file` to edit in place, or redirect: `sed 's/old/new/' file > newfile`. Always back up before using `-i`.

**Issue**: `awk` prints the entire line instead of a specific field
**Solution**: The default field separator is whitespace. For CSV or colon-delimited files, specify the separator: `awk -F',' '{print $3}' file` or `awk -F: '{print $1}' /etc/passwd`.

**Issue**: `sort` output is not in the expected order for numeric data
**Solution**: Without flags, `sort` sorts lexicographically (so `10` comes before `9`). Use `sort -n` for numeric sort. For reverse order: `sort -rn`.

**Issue**: `uniq` is not removing duplicate lines
**Solution**: `uniq` only removes *adjacent* duplicates. Sort the input first: `sort file | uniq` or `sort -u file`.

---

## File Management Issues

**Issue**: `cp -r` copies a symlink as a symlink instead of the target directory
**Solution**: Use `cp -rL` (dereference symlinks) to copy the actual files the links point to.

**Issue**: `find` returns `Permission denied` for many directories
**Solution**: Suppress those errors by redirecting stderr: `find / -name "file" 2>/dev/null`. Alternatively, limit the search to directories you own.

**Issue**: `tar -xzf archive.tar.gz` extracts files into the current directory unexpectedly
**Solution**: Archives created without a top-level directory will extract all files flat. Use `tar -tzf archive.tar.gz` to preview contents first. To extract into a subfolder: `mkdir out && tar -xzf archive.tar.gz -C out`.

**Issue**: Deleted files are not freeing disk space shown by `df`
**Solution**: A running process still holds an open file descriptor to the deleted file. Find it with `lsof | grep deleted` and restart or reload the process holding the file.

**Issue**: `ln -s` creates a broken symlink
**Solution**: The target path is relative to the symlink's location, not your current directory. Use absolute paths: `ln -s /absolute/path/to/target linkname`, or `cd` to the directory where the link will live before creating it.

---

## Networking Issues

**Issue**: `curl` or `ping` hangs with no output
**Solution**: A firewall may be blocking traffic. Check whether the port is open on the remote end with `nc -zv host port`. Verify local firewall rules with `sudo ufw status` or `sudo firewall-cmd --list-all`.

**Issue**: SSH connection refused on port 22
**Solution**: Confirm `sshd` is running on the remote host: `sudo systemctl status sshd`. Check that the firewall allows port 22 and that the server is listening: `ss -tlnp | grep 22`.

**Issue**: `ssh` connects but immediately disconnects
**Solution**: Check the server's SSH log: `sudo journalctl -u sshd -n 50`. Common causes: incorrect `authorized_keys` permissions (must be `600`), bad `~/.ssh` directory permissions (must be `700`), or `AllowUsers`/`DenyUsers` rules in `sshd_config`.

**Issue**: DNS resolution fails (`curl: (6) Could not resolve host`)
**Solution**: Check `/etc/resolv.conf` for a configured nameserver. Test with `dig @8.8.8.8 example.com`. If DNS is the issue, temporarily add `8.8.8.8` as a nameserver or restart `systemd-resolved`: `sudo systemctl restart systemd-resolved`.

**Issue**: `port already in use` when starting a service
**Solution**: Find the process occupying the port: `sudo ss -tlnp | grep :PORT` or `sudo lsof -i :PORT`. Stop the conflicting process or change the port your service listens on.

---

## Process Management Issues

**Issue**: `kill PID` has no effect
**Solution**: The process may require `SIGKILL`: `kill -9 PID`. If you don't own the process, use `sudo kill PID`. Confirm the PID is correct with `ps aux | grep process_name`.

**Issue**: A process keeps restarting after being killed
**Solution**: It is managed by a supervisor such as systemd or a container runtime. Stop it properly: `sudo systemctl stop service-name` or `sudo systemctl disable --now service-name`.

**Issue**: `top` shows high CPU but `ps` shows nothing unusual
**Solution**: A burst of short-lived processes may be consuming CPU without appearing in `ps`. Use `atop` or `pidstat 1` (from `sysstat`) to capture a running average, or `perf top` for deeper profiling.

**Issue**: Cron job is not running
**Solution**: Check that `cron`/`crond` is running: `systemctl status cron`. Verify syntax at `crontab -e` (no trailing whitespace on the schedule line). Check `/var/log/syslog` or `journalctl | grep CRON` for error messages.

**Issue**: Background job disappears after terminal closes
**Solution**: Use `nohup command &` or `disown %1` after backgrounding, or run the job inside `screen` or `tmux` so it survives terminal logout.

---

## Package Management Issues

**Issue**: `apt: command not found`
**Solution**: You are on a non-Debian system. Use the appropriate package manager: `dnf` (RHEL/Fedora), `pacman` (Arch), `zypper` (openSUSE).

**Issue**: `apt-get install` fails with `Unable to fetch packages`
**Solution**: Update the package index first: `sudo apt-get update`. If repos are unreachable, check network connectivity and proxy settings. Also verify `/etc/apt/sources.list` is correct.

**Issue**: `dpkg: error processing package` during upgrade
**Solution**: A previous install may have been interrupted. Run `sudo dpkg --configure -a` to finish configuration, followed by `sudo apt-get install -f` to fix broken dependencies.

**Issue**: A newly installed binary is not found in `PATH`
**Solution**: Many packages install to `/usr/local/bin` or `/opt`. Run `which binary` or `find /usr -name binary` to locate it, then add the directory to `PATH` in `~/.bashrc`.

**Issue**: `add-apt-repository` is missing
**Solution**: Install `software-properties-common`: `sudo apt-get install software-properties-common`.

---

## Permissions Issues

**Issue**: `chmod 777` was applied to a file but a service still cannot read it
**Solution**: The service may be running as a user that is blocked by SELinux or AppArmor policies, not traditional Unix permissions. Check SELinux status with `getenforce` and audit log with `ausearch -m avc`. Check AppArmor with `sudo aa-status`.

**Issue**: Files created by a script are owned by `root` instead of the current user
**Solution**: The script is being run with `sudo`. If you need to create files as the calling user inside a script run as root, use `sudo -u $SUDO_USER command`.

**Issue**: `sudo command` works but the same command fails without sudo
**Solution**: The command requires elevated privileges or access to a file owned by root. Check which specific file or syscall is failing by running with `strace -e trace=file sudo command 2>&1 | head`.

**Issue**: Newly added user cannot log in via SSH
**Solution**: Check that the user's home directory exists and has correct ownership (`drwx------`). Verify the `~/.ssh/authorized_keys` file is `600` and `~/.ssh` is `700`. Confirm the user is not listed in `/etc/ssh/sshd_config` `DenyUsers`.

**Issue**: `chown` returns `Operation not permitted`
**Solution**: Only root can change a file's owner to an arbitrary user. Regular users can only change group ownership to a group they belong to. Use `sudo chown user:group file`.

---

## Monitoring & Logs Issues

**Issue**: `journalctl` shows no output or `No journal files were found`
**Solution**: `systemd-journald` may not be running: `sudo systemctl start systemd-journald`. On systems with `rsyslog` only, check `/var/log/syslog` and `/var/log/messages` directly.

**Issue**: Log files grow unboundedly and fill the disk
**Solution**: Configure `logrotate` for the application's log directory. Add a config file in `/etc/logrotate.d/` specifying rotation frequency, `maxsize`, number of archives to keep, and `compress`. Run `sudo logrotate -f /etc/logrotate.conf` to test.

**Issue**: `df -h` shows a full filesystem but `du -sh /*` totals less than reported
**Solution**: Deleted files still held open by processes account for the difference. Find them: `sudo lsof | grep deleted`. Restarting the culprit process will release the space.

**Issue**: `dmesg` output is blank or shows "klogd: Cannot open proc file system"
**Solution**: Use `sudo dmesg` — reading kernel messages typically requires root or membership in the `adm` group. On newer kernels with `dmesg_restrict=1`, non-root access is blocked by default.

**Issue**: Application logs show timestamps in UTC but you need local time
**Solution**: Set the application's timezone via the `TZ` environment variable or the application's own config. To change the system timezone: `sudo timedatectl set-timezone America/New_York`.

---

## Shell Scripting & Automation Issues

**Issue**: `[: too many arguments` error in a script
**Solution**: A variable expansion is unquoted and contains spaces or glob characters. Quote the variable: `if [ "$var" = "value" ]`. Better yet, switch to `[[ "$var" == "value" ]]`.

**Issue**: Script runs differently when executed directly vs. sourced
**Solution**: When sourced (`. script.sh`), the script runs in the current shell and can modify its environment. When executed (`./script.sh`), it runs in a subshell. Exit codes and variable changes in a subshell do not affect the parent.

**Issue**: `for f in $(ls *.txt)` breaks on filenames with spaces
**Solution**: Don't parse `ls`. Use a glob directly: `for f in *.txt; do echo "$f"; done`. Filenames with spaces are handled correctly because `"$f"` is quoted.

**Issue**: `set -e` causes the script to exit inside an `if` or `while` condition
**Solution**: `set -e` does not abort on a command used as a condition in `if`, `while`, or `until`. However, it will abort if the condition command is part of a pipeline. Use `cmd || true` to explicitly allow a command to fail without aborting.

**Issue**: Here-doc (`<<EOF`) indentation is included in the output
**Solution**: Use `<<-EOF` (note the dash) to strip leading tabs (not spaces) from the here-doc body. Alternatively, align the content to the left margin.
