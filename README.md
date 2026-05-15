# Linux 101: Linux Fundamentals for Developers & DevOps

A practical course for developers and DevOps engineers to master essential Linux skills through hands-on exercises.

## Prerequisites
- Basic familiarity with a command-line interface
- Any Linux distribution (Ubuntu, Debian, Fedora, Arch, etc.) or macOS with a terminal, or Windows with WSL2
- A text editor (nano, vim, VS Code with remote SSH, etc.)

## Course Overview

This course builds a solid foundation in Linux from the ground up. You will learn how the Linux filesystem and shell work, how to manipulate text and search files efficiently, how to manage processes and network connections, and how to automate repetitive tasks with shell scripts. Each lesson introduces core concepts, demonstrates key commands, and includes hands-on exercises that reinforce what you have learned.

By the end of the course you will be comfortable navigating any Linux system, writing reliable shell scripts, troubleshooting common problems, and performing day-to-day administration tasks that are expected of developers and DevOps engineers working in Linux environments.

## Course Structure

### [Lesson 1: Linux Fundamentals](./lessons/lesson-01-linux-fundamentals.md)
- Linux history and distributions
- Filesystem hierarchy standard (FHS)
- Navigating the filesystem (cd, ls, pwd, tree)
- Understanding absolute vs relative paths

### [Lesson 2: Shell Basics](./lessons/lesson-02-shell-basics.md)
- Shell types and configuration files (.bashrc, .bash_profile)
- Environment variables and PATH
- Aliases, functions, and shell history
- Input/output redirection and pipes

### [Lesson 3: Text Processing Tools](./lessons/lesson-03-text-processing.md)
- Viewing files: cat, less, head, tail
- Searching with grep and regular expressions
- Transforming text with sed and awk
- Sorting and deduplication: sort, uniq, cut, tr

### [Lesson 4: File Management & Search](./lessons/lesson-04-file-management.md)
- Creating, copying, moving, and deleting files
- Finding files with find and locate
- Archiving and compression: tar, gzip, bzip2, zip
- Hard links, symbolic links, and inodes

### [Lesson 5: Networking Tools](./lessons/lesson-05-networking-tools.md)
- Network fundamentals (IP, ports, TCP/UDP, DNS)
- Connectivity tools: ping, curl, wget, nc
- Inspecting connections: ss, netstat, nmap
- Remote access: SSH, SCP, rsync

### [Lesson 6: Process Management](./lessons/lesson-06-process-management.md)
- Processes, PIDs, and the process tree
- Viewing and filtering processes: ps, pgrep, top, htop
- Signals and job control: kill, killall, bg, fg, nohup
- Scheduling with cron and at

### [Lesson 7: Package Management](./lessons/lesson-07-package-management.md)
- APT (Debian/Ubuntu): install, update, upgrade, remove
- DNF/YUM (RHEL/Fedora) and Zypper (openSUSE)
- Managing repositories and GPG keys
- Compiling from source and using alternative package managers (snap, flatpak)

### [Lesson 8: Users, Groups & Permissions](./lessons/lesson-08-users-permissions.md)
- User and group management: useradd, usermod, groupadd
- File permissions: read/write/execute, chmod, chown, chgrp
- Special permissions: setuid, setgid, sticky bit, umask
- sudo configuration and access control lists (ACLs)

### [Lesson 9: System Monitoring & Logs](./lessons/lesson-09-system-monitoring-logs.md)
- Disk and memory: df, du, free, vmstat
- System logs: journalctl, /var/log, syslog, dmesg
- Performance monitoring: iostat, sar, lsof
- Writing log-aware applications and log rotation

### [Lesson 10: Advanced Shell & Automation](./lessons/lesson-10-advanced-shell-automation.md)
- Shell scripting best practices and error handling
- Variables, arrays, conditionals, and loops
- Functions, argument parsing, and exit codes
- Automating workflows and writing production-grade scripts

## Lab Environment

All exercises use a local lab environment with no external dependencies. See the [Lab Setup Guide](./lab/README.md) for instructions on generating sample data and verifying your setup.

## Getting Started

1. Clone or download this repository
2. Set up the [lab environment](./lab/README.md) by running `./lab/setup.sh`
3. Verify the setup by running `./lab/verify-setup.sh`
4. Start with [Lesson 1](./lessons/lesson-01-linux-fundamentals.md) and work through in order

## Additional Resources

- [Best Practices Guide](./resources/best-practices.md)
- [Glossary](./resources/glossary.md)
- [Troubleshooting Guide](./resources/troubleshooting.md)
