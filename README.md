# Linux 101: Linux Fundamentals for Developers & DevOps

A practical course for developers and DevOps engineers to master essential Linux skills through hands-on exercises.

## Prerequisites
- Basic familiarity with a command-line interface
- Any Linux distribution (Ubuntu, Debian, Fedora, Arch, etc.) with a terminal, or Windows with WSL2, or a Docker container with a Linux distribution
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

## Docker Container Option

If you are not using a native Linux machine, you can run this course inside a Linux container.

1. Install Docker Engine or Docker Desktop
2. From the repository root, start an Ubuntu container with this project mounted:

```bash
docker run --rm -it \
  --name linux-101-lab \
  -v "$(pwd)":/workspace \
  -w /workspace \
  ubuntu:24.04 bash
```

3. Inside the container, install basic tools and run the lab setup:

```bash
apt update
apt install -y bash coreutils findutils grep sed gawk tar gzip bzip2 xz-utils procps iproute2 iputils-ping curl wget less nano
chmod +x ./lab/setup.sh ./lab/verify-setup.sh
./lab/setup.sh
./lab/verify-setup.sh
```

4. Start the lessons from inside the container shell.

To open a shell again in a running container:

```bash
docker exec -it linux-101-lab bash
```

To stop and remove the container when you are done:

```bash
exit
```

## Getting Started

1. Clone or download this repository
2. Set up the [lab environment](./lab/README.md) by running `./lab/setup.sh`
3. Verify the setup by running `./lab/verify-setup.sh`
4. Start with [Lesson 1](./lessons/lesson-01-linux-fundamentals.md) and work through in order

## Recommended Tools

These tools are not strictly required for the course, but they dramatically improve day-to-day productivity on any Linux system. Install them as you progress through the lessons.

### Terminal & Shell
| Tool | Install | What it does |
|------|---------|-------------|
| [**fzf**](https://github.com/junegunn/fzf) | `sudo apt install fzf` | Fuzzy finder for files, history (`Ctrl+R`), and any list |
| [**zsh**](https://www.zsh.org/) + [Oh My Zsh](https://ohmyz.sh/) | `sudo apt install zsh` | Feature-rich shell with themes, plugins, and autocompletion |
| [**tmux**](https://github.com/tmux/tmux) | `sudo apt install tmux` | Terminal multiplexer — split panes, sessions, detach/reattach |
| [**bat**](https://github.com/sharkdp/bat) | `sudo apt install bat` | `cat` replacement with syntax highlighting and line numbers |
| [**eza**](https://github.com/eza-community/eza) | see GitHub releases | Modern `ls` replacement with colors, icons, and git status |
| [**fd**](https://github.com/sharkdp/fd) | `sudo apt install fd-find` | Fast, user-friendly alternative to `find` |
| [**ripgrep (rg)**](https://github.com/BurntSushi/ripgrep) | `sudo apt install ripgrep` | Extremely fast recursive `grep` replacement |

### System Monitoring
| Tool | Install | What it does |
|------|---------|-------------|
| [**htop**](https://htop.dev/) | `sudo apt install htop` | Interactive process viewer (better `top`) |
| [**btop**](https://github.com/aristocratos/btop) | `sudo apt install btop` | Beautiful resource monitor (CPU, mem, disk, net) |
| [**ncdu**](https://dev.yorhel.nl/ncdu) | `sudo apt install ncdu` | Interactive disk usage analyzer (better `du`) |
| [**iotop**](https://github.com/Tomas-M/iotop) | `sudo apt install iotop` | Live disk I/O monitor per process |
| [**glances**](https://nicolargo.github.io/glances/) | `pip install glances` | Cross-platform system monitor with web UI option |

### Networking
| Tool | Install | What it does |
|------|---------|-------------|
| [**httpie**](https://httpie.io/) | `sudo apt install httpie` | User-friendly `curl` alternative for API testing |
| [**mtr**](https://www.bitwizard.nl/mtr/) | `sudo apt install mtr` | Combines `ping` + `traceroute` in real-time |
| [**nmap**](https://nmap.org/) | `sudo apt install nmap` | Network scanner and port discovery |
| [**dog**](https://github.com/ogham/dog) | see GitHub releases | Colorful `dig` alternative with clean output |

### File & Text
| Tool | Install | What it does |
|------|---------|-------------|
| [**jq**](https://jqlang.github.io/jq/) | `sudo apt install jq` | JSON processor — query and transform JSON from the CLI |
| [**yq**](https://github.com/mikefarah/yq) | see GitHub releases | Like `jq` but for YAML (and JSON, XML, TOML) |
| [**delta**](https://github.com/dandavison/delta) | see GitHub releases | Syntax-highlighting pager for `git diff` |

### Development & DevOps
| Tool | Install | What it does |
|------|---------|-------------|
| [**lazygit**](https://github.com/jesseduffield/lazygit) | see GitHub releases | Terminal UI for git — stage, commit, branch visually |
| [**lazydocker**](https://github.com/jesseduffield/lazydocker) | see GitHub releases | Terminal UI for Docker — inspect containers, logs, stats |
| [**direnv**](https://direnv.net/) | `sudo apt install direnv` | Auto-load `.env` variables when entering a directory |
| [**tldr**](https://tldr.sh/) | `sudo apt install tldr` | Simplified man pages with practical examples |
| [**asdf**](https://asdf-vm.com/) | see docs | Version manager for any language/runtime (Node, Python, Go…) |

### Quick Install (Ubuntu/Debian)

```bash
# Core productivity tools
sudo apt update && sudo apt install -y \
  fzf tmux bat fd-find ripgrep htop btop ncdu iotop \
  httpie mtr nmap jq tldr

# bat may be installed as 'batcat' on Ubuntu — create alias
echo "alias bat='batcat'" >> ~/.bashrc

# fd may be installed as 'fdfind' — create alias
echo "alias fd='fdfind'" >> ~/.bashrc

source ~/.bashrc
```

> **Tip:** After installing `fzf`, add shell integration to your `.bashrc` for fuzzy history search (`Ctrl+R`) and fuzzy `cd` (`Alt+C`):
> ```bash
> echo '[ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && source /usr/share/doc/fzf/examples/key-bindings.bash' >> ~/.bashrc
> source ~/.bashrc
> ```

## Additional Resources

- [Best Practices Guide](./resources/best-practices.md)
- [Glossary](./resources/glossary.md)
- [Troubleshooting Guide](./resources/troubleshooting.md)
