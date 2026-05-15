# Lesson 1: Linux Fundamentals

## Learning Objectives
- Understand the Linux Filesystem Hierarchy Standard (FHS) and the purpose of each major directory
- Navigate the filesystem confidently using `cd`, `ls`, `pwd`, and `tree`
- Create, copy, move, rename, and delete files and directories
- Inspect file contents and metadata using `cat`, `less`, `file`, and `stat`
- Distinguish between absolute and relative paths, hidden files, and symbolic links
- Build a realistic project directory structure for a web application

## Key Concepts

### The Filesystem Hierarchy Standard (FHS)

Linux organizes files into a single tree rooted at `/`. Each directory has a well-defined purpose:

| Directory | Purpose |
|-----------|---------|
| `/`       | Root — the top of the entire tree |
| `/etc`    | System-wide configuration files |
| `/var`    | Variable data: logs, caches, spool files |
| `/home`   | Per-user home directories |
| `/tmp`    | Temporary files (cleared on reboot) |
| `/usr`    | User-space programs, libraries, documentation |
| `/bin`    | Essential user binaries (now often a symlink to `/usr/bin`) |
| `/sbin`   | System administration binaries |
| `/opt`    | Optional third-party software |
| `/proc`   | Virtual filesystem exposing kernel/process data |
| `/dev`    | Device files (disks, terminals, null, random) |

### Absolute vs Relative Paths

- **Absolute path**: always starts with `/` — e.g. `/home/ubuntu/projects`
- **Relative path**: relative to the current working directory — e.g. `../config` or `./scripts/run.sh`

Special relative tokens:
- `.` — current directory
- `..` — parent directory
- `~` — current user's home directory

### Hidden Files (Dot Files)

Any file or directory whose name begins with `.` is hidden from `ls` by default.  
Common examples: `.bashrc`, `.gitignore`, `.env`, `.ssh/`

### Symbolic Links

A symbolic link (symlink) is a pointer to another file or directory. Use `ln -s TARGET LINK_NAME`.

```
/etc/nginx/sites-enabled/myapp -> /etc/nginx/sites-available/myapp
```

Hard links vs symlinks:
- **Hard link**: another directory entry pointing to the same inode (same filesystem only)
- **Symlink**: a redirect to a path (cross-filesystem, can point to directories)

## Exercise 1: Exploring the Filesystem Hierarchy

```bash
# See the top-level layout
ls -la /
# Expected output:
# drwxr-xr-x  20 root root 4096 Jan  1 00:00 .
# lrwxrwxrwx   1 root root    7 Jan  1 00:00 bin -> usr/bin
# drwxr-xr-x   4 root root 4096 Jan  1 00:00 boot
# ...

# Inspect /etc — configuration files
ls /etc | head -20
# Expected output:
# adduser.conf
# apt
# bash.bashrc
# ca-certificates.conf
# cron.d
# ...

# Look at what /proc exposes about your system
cat /proc/cpuinfo | grep "model name" | head -1
# Expected output:
# model name : Intel(R) Core(TM) i7-...

cat /proc/meminfo | grep MemTotal
# Expected output:
# MemTotal:       16384000 kB

# Inspect device files
ls -la /dev/null /dev/zero /dev/random
# Expected output:
# crw-rw-rw- 1 root root 1, 3 Jan  1 00:00 /dev/null
# crw-rw-rw- 1 root root 1, 8 Jan  1 00:00 /dev/random
# crw-rw-rw- 1 root root 1, 5 Jan  1 00:00 /dev/zero

# See how /bin is a symlink on modern Ubuntu
ls -la /bin
# Expected output:
# lrwxrwxrwx 1 root root 7 Apr 22 14:00 /bin -> usr/bin
```

## Exercise 2: Navigation Commands

```bash
# Print the current directory
pwd
# Expected output:
# /home/ubuntu

# Navigate to /var/log and list contents with sizes
cd /var/log
ls -lh
# Expected output:
# -rw-r--r-- 1 root   root   24K Jan  1 00:00 auth.log
# drwxr-xr-x 2 root   root  4.0K Jan  1 00:00 apt
# ...

# Use tree to visualise directory structure (install if needed)
sudo apt-get install -y tree 2>/dev/null || true
tree /var/log -L 2
# Expected output:
# /var/log
# ├── apt
# │   ├── history.log
# │   └── term.log
# ├── auth.log
# └── syslog
# ...

# Navigate back to home
cd ~
pwd
# Expected output:
# /home/ubuntu

# Use relative path to go up two levels and back
cd /usr/local/bin
cd ../..
pwd
# Expected output:
# /usr

# List with color, human-readable sizes, all files
ls -lha --color=auto /etc | head -15
# Expected output:
# total 1.2M
# drwxr-xr-x 135 root root  12K Jan  1 00:00 .
# drwxr-xr-x  20 root root 4.0K Jan  1 00:00 ..
# ...
```

## Exercise 3: File Operations

```bash
# Go back to home and create a working directory
cd ~
mkdir -p linux101/practice
cd linux101/practice

# Create empty files
touch app.log app.conf README.md

# Verify
ls -la
# Expected output:
# -rw-rw-r-- 1 ubuntu ubuntu 0 Jan  1 00:01 app.conf
# -rw-rw-r-- 1 ubuntu ubuntu 0 Jan  1 00:01 app.log
# -rw-rw-r-- 1 ubuntu ubuntu 0 Jan  1 00:01 README.md

# Create a directory tree in one command
mkdir -p src/{api,models,middleware} tests/{unit,integration} scripts

# See the full structure
tree .
# Expected output:
# .
# ├── README.md
# ├── app.conf
# ├── app.log
# ├── scripts
# ├── src
# │   ├── api
# │   ├── middleware
# │   └── models
# └── tests
#     ├── integration
#     └── unit

# Copy a file (preserving timestamps)
cp -p app.conf app.conf.bak
ls -la app.conf app.conf.bak
# Expected output (same timestamps):
# -rw-rw-r-- 1 ubuntu ubuntu 0 Jan  1 00:01 app.conf
# -rw-rw-r-- 1 ubuntu ubuntu 0 Jan  1 00:01 app.conf.bak

# Move (rename) a file
mv app.log src/api/access.log
ls src/api/
# Expected output:
# access.log

# Remove the backup
rm app.conf.bak

# Remove an empty directory
rmdir scripts
# To remove a non-empty directory use: rm -rf directory_name  (use carefully!)
```

## Exercise 4: Viewing Files and Metadata

```bash
cd ~/linux101/practice

# Write some content to inspect
cat > src/api/access.log << 'EOF'
2024-01-15 08:00:01 GET /api/users 200 45ms
2024-01-15 08:00:03 POST /api/users 201 120ms
2024-01-15 08:00:05 GET /api/users/42 404 12ms
2024-01-15 08:00:07 DELETE /api/users/99 403 8ms
2024-01-15 08:00:10 GET /api/health 200 2ms
EOF

# cat: print entire file
cat src/api/access.log
# Expected output: the 5 log lines above

# head / tail
head -3 src/api/access.log
# Expected output:
# 2024-01-15 08:00:01 GET /api/users 200 45ms
# 2024-01-15 08:00:03 POST /api/users 201 120ms
# 2024-01-15 08:00:05 GET /api/users/42 404 12ms

tail -2 src/api/access.log
# Expected output:
# 2024-01-15 08:00:07 DELETE /api/users/99 403 8ms
# 2024-01-15 08:00:10 GET /api/health 200 2ms

# file: detect the type of a file (does not rely on extension)
file src/api/access.log
# Expected output:
# src/api/access.log: ASCII text

file /bin/ls
# Expected output:
# /bin/ls: ELF 64-bit LSB pie executable, x86-64, ...

# stat: full metadata including inode, timestamps, permissions
stat src/api/access.log
# Expected output:
#   File: src/api/access.log
#   Size: 192             Blocks: 8          IO Block: 4096   regular file
# Device: 8,1     Inode: 131074      Links: 1
# Access: (0664/-rw-rw-r--)  Uid: (1000/ubuntu)   Gid: (1000/ubuntu)
# Access: 2024-01-15 08:05:00
# Modify: 2024-01-15 08:00:10
# Change: 2024-01-15 08:00:10
```

## Exercise 5: Symbolic Links

```bash
cd ~/linux101/practice

# Create a symlink so that 'logs' points to 'src/api'
ln -s src/api logs

ls -la
# Expected output:
# lrwxrwxrwx 1 ubuntu ubuntu  7 Jan  1 00:02 logs -> src/api

# Access files through the symlink
cat logs/access.log
# Expected output: same 5 lines as before

# A common real-world pattern: versioned binary with a stable link
mkdir -p bin
echo '#!/bin/bash' > bin/myapp-v1.2.0
echo 'echo "MyApp v1.2.0"' >> bin/myapp-v1.2.0
chmod +x bin/myapp-v1.2.0
ln -s myapp-v1.2.0 bin/myapp   # stable entrypoint

ls -la bin/
# Expected output:
# -rwxrwxr-x 1 ubuntu ubuntu 30 Jan  1 00:02 myapp-v1.2.0
# lrwxrwxrwx 1 ubuntu ubuntu 11 Jan  1 00:02 myapp -> myapp-v1.2.0

bin/myapp
# Expected output:
# MyApp v1.2.0

# Update to a new version by re-pointing the symlink
echo '#!/bin/bash' > bin/myapp-v1.3.0
echo 'echo "MyApp v1.3.0"' >> bin/myapp-v1.3.0
chmod +x bin/myapp-v1.3.0
ln -sf myapp-v1.3.0 bin/myapp   # -f overwrites existing symlink

bin/myapp
# Expected output:
# MyApp v1.3.0
```

## Exercise 6: Lab — Build a Web App Project Structure

In this lab you will recreate a realistic directory structure for a Node.js/Python web application, including config files, dotfiles, and symlinks.

```bash
# Start fresh in your home directory
cd ~
mkdir -p webapp && cd webapp

# Create the full project tree
mkdir -p \
  src/{routes,controllers,models,middleware,utils} \
  tests/{unit,integration,e2e} \
  config/{environments} \
  scripts/{ci,db} \
  docs \
  public/{css,js,images} \
  logs

# Create key dotfiles (hidden configuration)
cat > .env.example << 'EOF'
# Copy this to .env and fill in real values
APP_PORT=3000
DB_HOST=localhost
DB_PORT=5432
DB_NAME=webapp_dev
DB_USER=appuser
DB_PASSWORD=
JWT_SECRET=
LOG_LEVEL=info
EOF

cat > .gitignore << 'EOF'
node_modules/
.env
*.log
dist/
coverage/
.DS_Store
EOF

# Create placeholder config files
cat > config/environments/development.json << 'EOF'
{
  "logLevel": "debug",
  "db": {
    "pool": { "min": 2, "max": 5 }
  }
}
EOF

cat > config/environments/production.json << 'EOF'
{
  "logLevel": "warn",
  "db": {
    "pool": { "min": 5, "max": 20 }
  }
}
EOF

# Create a symlink so app always reads 'config/current.json'
ln -s environments/development.json config/current.json

# Populate a README
cat > README.md << 'EOF'
# WebApp

A sample web application structure.

## Getting Started
1. Copy `.env.example` to `.env`
2. Edit `.env` with your values
3. Run `npm install && npm start`
EOF

# Touch placeholder source files
touch src/routes/{users,products,health}.js
touch src/controllers/{users,products}.js
touch src/models/{user,product}.js
touch src/middleware/{auth,logger,errorHandler}.js
touch src/utils/{db,cache,validators}.js
touch scripts/ci/test.sh scripts/db/migrate.sh scripts/db/seed.sh
chmod +x scripts/ci/test.sh scripts/db/migrate.sh scripts/db/seed.sh

# Verify the full structure
tree -a -I 'node_modules' .
# Expected output:
# .
# ├── .env.example
# ├── .gitignore
# ├── README.md
# ├── config
# │   ├── current.json -> environments/development.json
# │   └── environments
# │       ├── development.json
# │       └── production.json
# ├── docs
# ├── logs
# ├── public
# │   ├── css
# │   ├── images
# │   └── js
# ├── scripts
# │   ├── ci
# │   │   └── test.sh
# │   └── db
# │       ├── migrate.sh
# │       └── seed.sh
# ├── src
# │   ├── controllers
# │   ├── middleware
# │   ├── models
# │   ├── routes
# │   └── utils
# └── tests
#     ├── e2e
#     ├── integration
#     └── unit

# Show hidden files specifically
ls -la | grep '^\.'
# Expected output:
# -rw-rw-r-- 1 ubuntu ubuntu 220 Jan  1 00:03 .env.example
# -rw-rw-r-- 1 ubuntu ubuntu  64 Jan  1 00:03 .gitignore

# Confirm the config symlink resolves correctly
cat config/current.json
# Expected output:
# {
#   "logLevel": "debug",
#   ...
# }
```

## Key Takeaways

1. The FHS gives every directory a purpose — knowing it lets you find any file on any Linux system
2. `ls -la` and `tree` are your first tools when orienting yourself in an unfamiliar filesystem
3. `mkdir -p` with brace expansion (`{a,b,c}`) is the fastest way to scaffold directory trees
4. `stat` reveals everything about a file: size, inode, all three timestamps, and permissions
5. Symlinks enable zero-downtime version switching and stable config paths without duplicating data
6. Hidden dotfiles (`.env`, `.gitignore`, `.bashrc`) hold configuration that should not clutter directory listings

## Best Practices Learned

- Never store secrets in files tracked by git — use `.env` files listed in `.gitignore`
- Use `mkdir -p` to create nested directories in a single command
- Prefer symlinks over copying config files — one source of truth
- Use `file` rather than extensions to determine what something actually is
- Keep logs outside your source tree (`logs/`) so they are never accidentally committed
- Use `tree -a` to see hidden files, `-I pattern` to exclude noise like `node_modules`

## Next Steps

In [Lesson 2](./lesson-02-shell-basics.md) we'll learn:
- How the Bash shell processes commands and variables
- Writing reusable scripts with proper quoting and expansions
- Redirecting input/output and chaining commands with pipes

## Verification Checklist

- [ ] Listed the contents of at least 5 top-level FHS directories
- [ ] Navigated using both absolute and relative paths
- [ ] Created a nested directory tree with `mkdir -p` and brace expansion
- [ ] Used `stat` and `file` to inspect a file's metadata and type
- [ ] Created a symbolic link and verified it resolves to the target
- [ ] Built the full web app project structure in the lab exercise
- [ ] Located hidden dot files using `ls -la`

## Troubleshooting

**Issue**: `tree` command not found
**Solution**: `sudo apt-get install -y tree`

**Issue**: `rm -rf` accidentally deleted the wrong directory
**Solution**: There is no undo — always double-check the path with `ls` before running `rm -rf`. Consider using `trash-cli` (`sudo apt install trash-cli`) for safer deletes

**Issue**: `ln -s` gives "File exists" error
**Solution**: Use `ln -sf` (force) to overwrite an existing symlink, or `rm` the old link first

**Issue**: `cat` of a large file floods the terminal
**Solution**: Use `less filename` to page through it, or `head -n 50 filename` to preview the first 50 lines

**Issue**: `permission denied` when reading a file in `/etc`
**Solution**: Some config files are root-only — prefix with `sudo`: `sudo cat /etc/shadow`
