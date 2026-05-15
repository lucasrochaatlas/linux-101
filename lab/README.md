# Linux 101 Lab Environment

This guide explains how to set up the local lab environment used throughout the Linux 101 course. All exercises run entirely on your machine — no cloud accounts, containers, or external services required.

## What the Lab Provides

The lab generates a self-contained directory (`~/linux-101-lab`) populated with:
- **Sample log files** — realistic Apache/Nginx access logs, application logs, auth logs, and error logs
- **Data files** — CSV and JSON files representing users, servers, and metrics
- **Config files** — INI-style app config, nginx config, and `.env` files
- **Project structure** — a sample Python web application with scripts
- **Large and aged files** — files sized and date-stamped for disk usage and `find` exercises

No internet connection is needed after cloning the course repository.

## Prerequisites

- Linux (any distro), macOS, or Windows with WSL2
- `bash` 4.0+
- Standard Unix utilities: `grep`, `awk`, `sed`, `find`, `tar`, `dd` (all available by default on any Linux system)

## Quick Start

```bash
# 1. Make the scripts executable
chmod +x lab/setup.sh lab/verify-setup.sh

# 2. Create the lab data
./lab/setup.sh

# 3. Verify everything is in place
./lab/verify-setup.sh
```

## What setup.sh Creates

```
~/linux-101-lab/
├── logs/
│   ├── access.log      # ~100 lines of Apache/Nginx access log entries
│   ├── app.log         # ~80 lines of application INFO/WARN/ERROR messages
│   ├── error.log       # ~30 lines of error log entries
│   └── auth.log        # ~40 lines of SSH login and sudo activity
├── data/
│   ├── users.csv       # 20-row CSV: id, name, email, role, department
│   ├── servers.csv     # 15-row CSV: hostname, ip, os, env, status
│   ├── metrics.json    # JSON array of server metrics (cpu, memory, disk)
│   ├── bigfile1.dat    # 5 MB dummy file for disk usage exercises
│   └── bigfile2.dat    # 3 MB dummy file for disk usage exercises
├── configs/
│   ├── app.conf        # INI-style config with [server], [database], [logging]
│   ├── nginx.conf      # Minimal nginx-style configuration
│   └── .env            # Sample environment variable file
└── projects/
    ├── webapp/
    │   ├── src/app.py
    │   ├── requirements.txt
    │   └── Dockerfile
    └── scripts/
        ├── deploy.sh
        └── backup.sh
```

## Using the Lab

Each lesson points to specific files:

| Lesson | Files Used |
|--------|-----------|
| 1 – Linux Fundamentals | Entire `~/linux-101-lab/` tree for navigation exercises |
| 2 – Shell Basics | `logs/app.log`, `configs/.env` for redirection and pipe exercises |
| 3 – Text Processing | `logs/access.log`, `data/users.csv` for grep, sed, awk exercises |
| 4 – File Management | All directories for find, tar, and link exercises |
| 5 – Networking | `configs/nginx.conf`, `configs/app.conf` for config inspection |
| 6 – Process Management | `projects/scripts/` for running background jobs |
| 7 – Package Management | General system exercises; no lab files required |
| 8 – Users & Permissions | All lab files for chmod, chown, ACL exercises |
| 9 – System Monitoring | `logs/` directory for journalctl and log rotation exercises |
| 10 – Advanced Shell | `projects/scripts/` as a base for writing automation scripts |

## Resetting the Lab

Re-run `setup.sh` at any time to regenerate all sample data from scratch. The script removes the existing `~/linux-101-lab` directory before recreating it.

```bash
./lab/setup.sh
```

## Troubleshooting

**`Permission denied` when running setup.sh**
```bash
chmod +x lab/setup.sh lab/verify-setup.sh
```

**`dd: unrecognized operand` on macOS**
The script uses `dd` with Linux-style size suffixes. On macOS, `dd` should still work as written. If it fails, install GNU coreutils via Homebrew: `brew install coreutils`.

**`touch -d` not working on macOS**
Install GNU coreutils (`brew install coreutils`) and prefix with `g`: `gtouch -d`.

**verify-setup.sh reports missing tools**
Install any missing tools through your system package manager. For example, on Ubuntu:
```bash
sudo apt-get install -y netcat-openbsd lsof
```

**Lab directory already exists from a previous session**
`setup.sh` automatically removes and recreates the lab directory. If you have custom files in `~/linux-101-lab` that you want to keep, back them up first.
