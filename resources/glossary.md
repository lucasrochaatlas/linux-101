# Linux 101 Glossary

A reference for terms used throughout the Linux 101 course, listed alphabetically.

---

**ACL (Access Control List)** — An extended permission system that allows per-user and per-group permissions beyond the standard owner/group/other model. Managed with `getfacl` and `setfacl`.

**alias** — A user-defined shorthand for a command or command sequence. Defined with `alias ll='ls -lah'` and stored in shell config files like `~/.bashrc`.

**argument** — A value passed to a command or function. Positional arguments are referenced as `$1`, `$2`, etc. inside shell scripts.

**awk** — A field-oriented text processing language ideal for structured data. Processes input line by line, splitting each line into fields. Example: `awk -F: '{print $1}' /etc/passwd`.

**background job** — A process that runs detached from the terminal's foreground. Started by appending `&` or moved with `bg`. Managed with `jobs`, `fg`, `bg`.

**bash** — Bourne Again SHell; the default login shell on most Linux distributions. A superset of the original Bourne shell (`sh`) with additional scripting features.

**block device** — A device that transfers data in fixed-size blocks (e.g., hard disks, SSDs, USB drives). Represented as files under `/dev` (e.g., `/dev/sda`).

**cgroup (control group)** — A Linux kernel feature that limits and isolates the CPU, memory, and I/O usage of a group of processes. Used by systemd and container runtimes.

**character device** — A device that transfers data as a stream of characters (e.g., terminals, serial ports). Represented under `/dev` (e.g., `/dev/tty`).

**chmod** — Command to change file mode bits (permissions). Supports symbolic (`chmod u+x`) and octal notation (`chmod 755`).

**chown** — Command to change the owner and/or group of a file. Example: `chown user:group file`.

**cron** — A time-based job scheduler daemon. Jobs are configured in `crontab` files and run at defined intervals without manual intervention.

**daemon** — A background process that runs continuously and is not attached to a terminal. Typically started at boot by init or systemd (e.g., `sshd`, `nginx`).

**DNS (Domain Name System)** — A distributed naming system that translates human-readable hostnames (e.g., `example.com`) into IP addresses. Queried with `dig`, `nslookup`, or `host`.

**environment variable** — A named value stored in the shell's environment and inherited by child processes. Set with `export VAR=value`; listed with `env` or `printenv`.

**exit code** — An integer returned by a command or script on termination. `0` means success; any non-zero value indicates an error. Accessed via `$?`.

**fd (file descriptor)** — A non-negative integer that identifies an open file in a process. Standard descriptors: `0` = stdin, `1` = stdout, `2` = stderr.

**FHS (Filesystem Hierarchy Standard)** — The specification that defines the purpose and layout of directories in Unix-like operating systems (e.g., `/etc` for config, `/var` for variable data).

**foreground job** — A process that holds the terminal's input/output until it exits or is suspended.

**glob** — A pattern using wildcards (`*`, `?`, `[...]`) to match filenames. Expanded by the shell before the command runs. Example: `*.log` matches all files ending in `.log`.

**grep** — A command-line tool to search text using patterns (fixed strings or regular expressions). Example: `grep -r "error" /var/log/`.

**gzip** — A lossless compression program that produces `.gz` files. Commonly used with `tar` (`tar -czf archive.tar.gz dir/`).

**hard link** — A directory entry that points directly to an inode. Multiple hard links to the same inode share data; deleting one link does not remove the data until all links are removed.

**htop** — An interactive, color-coded process viewer. An enhanced alternative to `top` with mouse support and easier process management.

**inode** — A data structure on disk that stores metadata about a file (permissions, owner, timestamps, block locations) but not the filename. Each file has exactly one inode.

**IP address** — A numerical label assigned to each network interface. IPv4 addresses are 32-bit (e.g., `192.168.1.1`); IPv6 are 128-bit.

**job control** — The ability to manage foreground and background processes in the shell. Commands: `jobs`, `fg %1`, `bg %1`, `Ctrl-Z` (suspend), `Ctrl-C` (terminate).

**journal** — The structured binary log maintained by `systemd-journald`. Queried with `journalctl`. Supports filtering by unit, time range, priority, and more.

**kernel** — The core of the operating system. Manages hardware, memory, process scheduling, and system calls. The Linux kernel is the basis of all Linux distributions.

**kill** — A command that sends a signal to a process by PID. Despite the name it can send any signal: `kill -SIGTERM PID`, `kill -9 PID`.

**lsof** — "List open files." Displays all files (including sockets and pipes) currently opened by processes. Useful for debugging port conflicts and file locks.

**namespace** — A Linux kernel feature that isolates system resources (PIDs, network interfaces, mounts) for a group of processes. The foundation of container isolation.

**nc (netcat)** — A versatile networking utility for reading from and writing to TCP/UDP connections. Used for port scanning, data transfer, and connectivity testing.

**nohup** — A command that runs another command immune to the HUP signal, keeping it running after the user logs out. Output is redirected to `nohup.out` by default.

**package manager** — A tool that automates installing, upgrading, configuring, and removing software packages. Examples: `apt` (Debian/Ubuntu), `dnf` (RHEL/Fedora), `pacman` (Arch).

**PATH** — An environment variable containing a colon-separated list of directories the shell searches when resolving command names. Example: `/usr/local/bin:/usr/bin:/bin`.

**PID (Process ID)** — A unique integer assigned to each running process by the kernel. Used by signals, `kill`, `ps`, and `/proc` entries.

**pipe (`|`)** — A mechanism that connects the stdout of one command to the stdin of the next. Example: `ps aux | grep nginx`.

**POSIX** — A family of standards specifying the interface between programs and Unix-like operating systems, ensuring portability across compliant systems.

**process** — An instance of a running program with its own address space, PID, file descriptors, and environment.

**redirect** — Sending a command's input or output to/from a file instead of the terminal. Examples: `>` (overwrite), `>>` (append), `<` (read from file), `2>` (redirect stderr).

**regex (regular expression)** — A sequence of characters that defines a search pattern. Used with `grep`, `sed`, `awk`, and many other tools.

**repository** — A curated collection of software packages hosted on a server. Package managers fetch and verify packages from configured repositories.

**rsync** — A fast, incremental file transfer tool. Uses delta encoding to transfer only changed parts of files. Supports local and remote (SSH) transfers.

**sed** — Stream EDitor; processes text line by line, applying substitutions and transformations. Example: `sed 's/old/new/g' file`.

**setgid** — A special permission bit on an executable that causes it to run with the group of the file rather than the group of the calling user. On directories, new files inherit the directory's group.

**setuid** — A special permission bit on an executable that causes it to run with the owner's privileges rather than the caller's. Example: `/usr/bin/passwd` runs as root.

**shebang** — The `#!` sequence at the start of a script file, followed by the interpreter path. Example: `#!/bin/bash`. Tells the kernel how to execute the file.

**shell** — A command-line interpreter that reads commands from the user or a script and executes them. Common shells: `bash`, `zsh`, `sh`, `fish`, `ksh`.

**signal** — An asynchronous notification sent to a process. Common signals: `SIGTERM` (15, graceful shutdown), `SIGKILL` (9, forced kill), `SIGHUP` (1, reload config), `SIGINT` (2, Ctrl-C).

**socket** — An endpoint for communication between processes, either on the same machine (Unix domain socket) or across a network (TCP/UDP socket).

**SSH (Secure Shell)** — A cryptographic protocol for secure remote login and command execution over an insecure network. The client is `ssh`; the server daemon is `sshd`.

**stderr (standard error)** — File descriptor 2. The default destination for error messages and diagnostics. Redirected separately from stdout.

**stdin (standard input)** — File descriptor 0. The default source of input for a command, typically the keyboard or a pipe from another command.

**stdout (standard output)** — File descriptor 1. The default destination for a command's normal output, typically the terminal.

**sticky bit** — A permission bit on a directory that prevents users from deleting or renaming files they don't own, even if they have write permission on the directory. Used on `/tmp`.

**symlink (symbolic link)** — A file that contains a path to another file or directory. Unlike hard links, symlinks can span filesystems and can point to non-existent targets.

**systemd** — An init system and service manager that is the default on most modern Linux distributions. Manages services as units defined in `.service`, `.timer`, and `.socket` files.

**tar** — An archiving utility that bundles multiple files and directories into a single `.tar` file. Commonly combined with compression: `tar -czf archive.tar.gz dir/`.

**TCP (Transmission Control Protocol)** — A connection-oriented transport protocol that guarantees ordered, reliable delivery of data. Used by HTTP, SSH, FTP, and most application protocols.

**TTY** — Originally "TeleTYpewriter"; now refers to a terminal device. `/dev/tty` represents the controlling terminal of the current process.

**UDP (User Datagram Protocol)** — A connectionless transport protocol with lower overhead than TCP but no delivery guarantee. Used by DNS, NTP, and streaming applications.

**umask** — A value that masks (removes) bits from the default permissions when new files and directories are created. Example: `umask 022` results in `644` files and `755` directories.

**unit file** — A configuration file used by systemd to describe a service, socket, timer, mount, or other managed resource. Stored in `/etc/systemd/system/` or `/usr/lib/systemd/system/`.

**vim** — A highly configurable, modal text editor available on virtually every Unix-like system. The successor to `vi`. Has a steep learning curve but is extremely efficient once mastered.

**wildcard** — A shell metacharacter used in glob patterns. `*` matches any sequence of characters; `?` matches exactly one character; `[abc]` matches any of the listed characters.

**xargs** — Reads items from stdin and constructs and executes command lines. Useful for passing many arguments to a command: `find . -name "*.log" | xargs rm`.

**zombie process** — A process that has exited but whose parent has not yet called `wait()` to collect its exit status. Visible in `ps` output with state `Z`. Harmless in small numbers but indicates a bug in the parent.
