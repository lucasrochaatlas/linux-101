# Linux Best Practices Guide

This guide outlines essential best practices for working effectively and safely on Linux systems.

## Shell Scripting Best Practices

### Robustness
- **Always set safe options**: Begin scripts with `set -euo pipefail` to exit on errors, treat unset variables as errors, and propagate pipe failures
- **Use `[[ ]]` over `[ ]`**: The double-bracket form is more robust, supports regex, and avoids word-splitting issues
- **Quote all variable expansions**: Write `"$var"` instead of `$var` to prevent word-splitting and glob expansion
- **Check command availability**: Verify required commands exist at the start of scripts with `command -v`
- **Validate inputs**: Check argument count and validate user-supplied values before using them

### Readability
- **Add a shebang**: Start every script with `#!/bin/bash` (or `#!/usr/bin/env bash` for portability)
- **Use meaningful variable names**: Prefer `backup_dir` over `bd`
- **Keep functions short**: Each function should do one thing well
- **Comment non-obvious logic**: Explain *why*, not just *what*, when the intent is unclear
- **Prefer long option flags in scripts**: `grep --recursive` is clearer than `grep -r` in a script meant to be read later

### Error Handling
- **Always check exit codes**: Test the return value of commands that might fail
- **Provide useful error messages**: Print to stderr with `echo "Error: ..." >&2` before exiting
- **Use meaningful exit codes**: Exit with `0` for success, non-zero (conventionally `1`) for errors
- **Clean up on exit**: Use `trap 'cleanup_function' EXIT` to remove temp files or undo partial changes

## File & Directory Organization

- **Follow the Filesystem Hierarchy Standard (FHS)**: Keep system files in their proper locations (`/etc`, `/var`, `/usr`, `/opt`)
- **Use descriptive file names**: Include dates in log file names (`app-2024-01-15.log`) and avoid spaces in filenames
- **Separate concerns**: Keep config, data, logs, and scripts in distinct directories
- **Use `.d` directories for configs**: Drop-in config fragments (e.g., `/etc/nginx/conf.d/`) are easier to manage than monolithic files
- **Archive, don't delete**: Move old files to an archive directory rather than deleting immediately when in doubt
- **Apply consistent naming conventions**: Use lowercase, hyphens (not spaces or underscores) for directory names in projects

## Security Best Practices

### File Permissions
- **Use the principle of least privilege**: Grant only the permissions a file or process actually needs
- **Avoid world-writable files**: `chmod o-w` sensitive files; check with `find / -perm -o+w`
- **Secure sensitive config files**: Config files containing passwords should be `640` or `600`, owned by the application user
- **Audit setuid/setgid binaries regularly**: `find / -perm /6000 -type f` lists all setuid/setgid files
- **Use umask 027 or 022**: Set an appropriate default `umask` in `/etc/profile` or per-user shell config

### sudo & Privilege Escalation
- **Never run applications as root**: Create dedicated service accounts instead
- **Use `sudo` instead of `su`**: `sudo` logs every command and limits scope
- **Keep sudoers entries specific**: Grant specific commands (`NOPASSWD: /usr/bin/systemctl restart nginx`) rather than blanket `ALL`
- **Audit sudoers regularly**: Review `/etc/sudoers` and `/etc/sudoers.d/` for unnecessary entries
- **Disable root SSH login**: Set `PermitRootLogin no` in `/etc/ssh/sshd_config`

### SSH Keys
- **Use ed25519 keys**: Generate with `ssh-keygen -t ed25519 -C "comment"`; avoid RSA below 4096 bits
- **Protect private keys with a passphrase**: Use `ssh-agent` to avoid re-entering it repeatedly
- **Restrict authorized_keys entries**: Prefix keys with `from="IP"` or `command="..."` to limit scope
- **Rotate keys when staff leave**: Remove or replace keys for departed team members immediately
- **Use separate keys per host/environment**: Don't reuse the same key pair across personal and work accounts

## Log Management

- **Write to stdout/stderr in applications**: Let the OS or container runtime handle log routing
- **Use structured logging**: JSON-formatted logs are easier to parse with `jq`, Elasticsearch, and log aggregators
- **Configure log rotation**: Use `logrotate` to cap file sizes and retain a fixed number of archives
- **Set appropriate retention**: Keep 30 days of application logs, 90 days of security logs, 1 year of audit logs (adjust to your compliance requirements)
- **Centralize logs in production**: Forward logs to a central system (rsyslog, Loki, ELK) so logs survive server failure
- **Monitor log disk usage**: Unbounded log growth fills disks; alert when `/var/log` exceeds a threshold

## Process & Resource Management

- **Run services via systemd units**: Prefer `systemd` service files over ad hoc init scripts or screen sessions
- **Set resource limits**: Use `LimitNOFILE`, `LimitNPROC`, and `MemoryMax` in systemd unit files to cap resource usage
- **Use `nice` and `ionice`**: Lower the priority of batch jobs so they don't starve interactive processes
- **Profile before optimizing**: Use `strace`, `perf`, `vmstat`, and `iotop` to identify actual bottlenecks
- **Monitor zombie processes**: A high count of zombie processes indicates a parent is not reaping its children
- **Prefer `pkill -f` over `kill -9`**: Send `SIGTERM` first and allow graceful shutdown; use `SIGKILL` only as a last resort

## Networking & Connectivity

- **Firewall all servers**: Use `ufw` (Ubuntu) or `firewalld` (RHEL/Fedora); deny all inbound by default and open only required ports
- **Prefer SSH tunnels over VPNs for simple cases**: `ssh -L` and `-R` can forward ports without a full VPN setup
- **Validate hostnames with DNS before trusting IPs**: Reverse DNS is spoofable; use certificate-based auth
- **Use `ss` instead of `netstat`**: `ss` is faster, actively maintained, and comes with `iproute2`
- **Test connectivity with `nc` and `curl`**: These tools confirm port reachability without relying on application-level logic
- **Never disable host-key checking in production**: `StrictHostKeyChecking no` is acceptable in controlled CI/CD; it is dangerous elsewhere

## Package Management

- **Pin critical dependencies**: Specify exact or minimum versions in automation; don't rely on `latest`
- **Update regularly**: Apply security patches promptly; subscribe to your distro's security mailing list
- **Test updates in staging first**: Never run `apt upgrade` blindly on a production server
- **Remove unused packages**: `apt autoremove` reduces the attack surface
- **Audit third-party repositories**: Only add PPAs or custom repos from trusted sources; verify GPG keys
- **Prefer distro packages over pip/npm installs as root**: Distro packages integrate with the system update cycle

## Automation & Cron

- **Use full paths in cron jobs**: The `PATH` in cron is minimal; use `/usr/bin/python3` not `python3`
- **Redirect cron output**: Log stdout and stderr: `* * * * * /path/to/job >> /var/log/job.log 2>&1`
- **Set `MAILTO` in crontab**: Receive email when a cron job fails (or set it to empty to silence output you don't need)
- **Prefer systemd timers for new automation**: They support dependencies, logging via journald, and better control than cron
- **Idempotent scripts are safer**: Design automation to be safe to run multiple times without side effects
- **Test cron jobs manually first**: Run the exact command from a shell before scheduling it to confirm it works outside the cron environment
