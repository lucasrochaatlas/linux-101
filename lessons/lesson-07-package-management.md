# Lesson 7: Package Management

## Learning Objectives
- Install, update, and remove software packages using APT on Debian/Ubuntu systems
- Inspect installed packages and their files with `dpkg`
- Understand YUM/DNF package management on RedHat/CentOS/Fedora systems
- Manage Snap packages and understand their confinement model
- Add third-party repositories and PPAs safely
- Build software from source and hold/pin specific package versions

## Key Concepts

### Why Package Managers?
Package managers solve dependency hell by tracking what software is installed, what it depends on, and how to cleanly remove it. They also verify package integrity via cryptographic signatures.

Key concepts:
- **Repository** – A server hosting signed package archives
- **Metadata** – Package lists downloaded during `apt update`
- **Dependency resolution** – Automatically installs required libraries
- **Cache** – Downloaded `.deb` files stored in `/var/cache/apt/archives/`

### APT (Advanced Package Tool) — Debian/Ubuntu
APT is the high-level package manager for Debian-based distributions.

| Command | Purpose |
|---------|---------|
| `apt update` | Refresh package index from repositories |
| `apt upgrade` | Upgrade all upgradable packages |
| `apt full-upgrade` | Upgrade with dependency changes allowed |
| `apt install pkg` | Install a package |
| `apt remove pkg` | Remove package, keep config files |
| `apt purge pkg` | Remove package and config files |
| `apt autoremove` | Remove orphaned dependencies |
| `apt search keyword` | Search package descriptions |
| `apt show pkg` | Display detailed package info |
| `apt list --installed` | List all installed packages |
| `apt list --upgradable` | Show upgradable packages |

### Repository Configuration
APT sources are configured in `/etc/apt/sources.list` and `/etc/apt/sources.list.d/`.

```
# Format: deb [options] uri suite components
deb http://archive.ubuntu.com/ubuntu jammy main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu jammy-security main restricted universe
deb http://archive.ubuntu.com/ubuntu jammy-updates main restricted universe
```

### dpkg — The Low-Level Package Tool
`dpkg` operates directly on `.deb` files. APT calls dpkg under the hood.

```bash
sudo dpkg -i package.deb          # install a local .deb file
sudo dpkg -r package-name         # remove (keep config)
sudo dpkg -P package-name         # purge (remove + config)
dpkg -l                           # list all installed packages
dpkg -l | grep nginx              # filter installed list
dpkg -s nginx                     # show status of installed package
dpkg -L nginx                     # list all files installed by package
dpkg -S /usr/bin/curl             # which package owns this file
sudo dpkg --configure -a          # fix interrupted installations
```

### YUM/DNF — RedHat/CentOS/Fedora
DNF is the modern successor to YUM. Both use `.rpm` packages.

```bash
sudo dnf install nginx            # install
sudo dnf update                   # update all
sudo dnf update nginx             # update specific package
sudo dnf remove nginx             # remove
sudo dnf search keyword           # search
sudo dnf info nginx               # detailed info
sudo dnf list installed           # list installed
sudo dnf list available           # list available in repos
sudo dnf groupinstall "Development Tools"  # install a group
sudo dnf repolist                 # list enabled repositories
sudo dnf clean all                # clear cache
```

Repository configs live in `/etc/yum.repos.d/*.repo`:
```ini
[nginx-stable]
name=nginx stable repo
baseurl=http://nginx.org/packages/centos/$releasever/$basearch/
gpgcheck=1
enabled=1
gpgkey=https://nginx.org/keys/nginx_signing.key
```

### RPM — Low-Level RedHat Package Tool
```bash
sudo rpm -i package.rpm           # install
sudo rpm -U package.rpm           # upgrade
sudo rpm -e package-name          # erase/remove
rpm -q nginx                      # query if installed
rpm -ql nginx                     # list files in package
rpm -qi nginx                     # detailed info
rpm -qf /usr/sbin/nginx           # find owning package
sudo rpm -i --nodeps pkg.rpm      # install ignoring deps (use with caution)
```

### Snap Packages
Snaps are containerized packages that bundle their own dependencies.

```bash
snap install code --classic       # install VS Code (classic confinement)
snap install docker               # install Docker snap
snap list                         # list installed snaps
snap info code                    # details about a snap
snap refresh                      # update all snaps
snap refresh code                 # update specific snap
snap remove code                  # uninstall
snap revert code                  # rollback to previous version
snap changes                      # recent snap activity
```

### Adding PPAs (Ubuntu Personal Package Archives)
```bash
sudo add-apt-repository ppa:ondrej/php
sudo apt update
sudo apt install php8.2
```

### Building from Source
When a package isn't available in repositories, build from source:

```bash
# 1. Install build tools
sudo apt install build-essential

# 2. Download source
wget https://example.com/software-1.0.tar.gz
tar -xzf software-1.0.tar.gz
cd software-1.0/

# 3. Check and configure (sets compile-time options)
./configure --prefix=/usr/local --enable-ssl

# 4. Compile
make -j$(nproc)          # parallel build with all CPU cores

# 5. Install
sudo make install

# Alternative: use checkinstall to create a proper .deb
sudo apt install checkinstall
sudo checkinstall           # creates .deb and installs it
```

### Package Pinning and Holds
Prevent APT from upgrading a specific package:
```bash
sudo apt-mark hold nginx           # hold at current version
sudo apt-mark unhold nginx         # remove hold
apt-mark showhold                  # list held packages

# Pin via preferences file (more granular)
cat /etc/apt/preferences.d/nginx-pin
# Package: nginx
# Pin: version 1.24.*
# Pin-Priority: 1001
```

---

## Exercise 1: APT Basics

### Update the package index

```bash
sudo apt update
```

**Expected output:**
```
Hit:1 http://archive.ubuntu.com/ubuntu jammy InRelease
Hit:2 http://archive.ubuntu.com/ubuntu jammy-updates InRelease
Get:3 http://archive.ubuntu.com/ubuntu jammy-security InRelease [110 kB]
Fetched 110 kB in 1s (98.7 kB/s)
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
42 packages can be upgraded. Run 'apt list --upgradable' to see them.
```

### Check what can be upgraded

```bash
apt list --upgradable 2>/dev/null | head -15
```

**Expected output:**
```
Listing... Done
bash/jammy-updates 5.1-6ubuntu1.1 amd64 [upgradable from: 5.1-6ubuntu1]
curl/jammy-updates 7.81.0-1ubuntu1.15 amd64 [upgradable from: 7.81.0-1ubuntu1.14]
openssh-client/jammy-updates 1:8.9p1-3ubuntu0.6 amd64 [upgradable from: 1:8.9p1-3ubuntu0.5]
```

### Install a group of useful devops tools

```bash
sudo apt install -y \
    curl \
    wget \
    jq \
    tree \
    htop \
    netcat-openbsd \
    dnsutils \
    net-tools \
    unzip
```

**Expected output:**
```
Reading package lists... Done
Building dependency tree... Done
The following NEW packages will be installed:
  curl jq tree htop netcat-openbsd dnsutils net-tools unzip wget
0 upgraded, 9 newly installed, 0 to remove and 42 not upgraded.
...
Setting up jq (1.6-2.1ubuntu3) ...
Processing triggers for man-db (2.10.2-1) ...
```

### Search for a package

```bash
apt search "disk usage" | head -20
```

**Expected output:**
```
Sorting... Done
Full-Text Search... Done
baobab/jammy 42.0-1 amd64
  GNOME disk usage analyzer

duc/jammy 1.4.4-4 amd64
  index, query and graph disk usage

ncdu/jammy 1.15.1-1 amd64
  ncurses-based disk usage viewer
```

### Get detailed package information

```bash
apt show curl
```

**Expected output:**
```
Package: curl
Version: 7.81.0-1ubuntu1.15
Priority: optional
Section: web
Maintainer: Ubuntu Developers <ubuntu-devel-discuss@lists.ubuntu.com>
Installed-Size: 488 kB
Depends: libc6 (>= 2.17), libcurl4 (= 7.81.0-1ubuntu1.15), zlib1g (>= 1:1.1.4)
Homepage: https://curl.haxx.se
Description: command line tool for transferring data with URL syntax
 curl is a command line tool for transferring data with URL syntax,
 supporting DICT, FILE, FTP, FTPS, GOPHER, HTTP, HTTPS, IMAP, IMAPS,
 LDAP, LDAPS, POP3, POP3S, RTMP, RTSP, SCP, SFTP, SMTP, SMTPS, TELNET
 and TFTP.
```

---

## Exercise 2: Inspecting Packages with dpkg

### List all installed packages and count them

```bash
dpkg -l | grep "^ii" | wc -l
```

**Expected output:**
```
742
```

### Inspect an installed package

```bash
dpkg -s curl
```

**Expected output:**
```
Package: curl
Status: install ok installed
Priority: optional
Section: web
Installed-Size: 488
Maintainer: Ubuntu Developers <ubuntu-devel-discuss@lists.ubuntu.com>
Architecture: amd64
Version: 7.81.0-1ubuntu1.15
Depends: libc6 (>= 2.17), libcurl4 (= 7.81.0-1ubuntu1.15), zlib1g (>= 1:1.1.4)
Description: command line tool for transferring data with URL syntax
```

### Find all files installed by a package

```bash
dpkg -L curl
```

**Expected output:**
```
/.
/usr
/usr/bin
/usr/bin/curl
/usr/share
/usr/share/doc
/usr/share/doc/curl
/usr/share/doc/curl/changelog.Debian.gz
/usr/share/man
/usr/share/man/man1
/usr/share/man/man1/curl.1.gz
```

### Find which package owns a binary

```bash
dpkg -S /usr/bin/curl
dpkg -S /usr/bin/jq
dpkg -S /bin/bash
```

**Expected output:**
```
curl: /usr/bin/curl
jq: /usr/bin/jq
bash: /bin/bash
```

### List packages by install date (most recent first)

```bash
grep " install " /var/log/dpkg.log | tail -10
```

**Expected output:**
```
2025-01-06 10:05:01 install curl:amd64 <none> 7.81.0-1ubuntu1.15
2025-01-06 10:05:02 install jq:amd64 <none> 1.6-2.1ubuntu3
2025-01-06 10:05:03 install tree:amd64 <none> 2.0.2-1
2025-01-06 10:05:04 install htop:amd64 <none> 3.0.5-7build2
```

---

## Exercise 3: Package Removal and Cleanup

### Remove a package (keep config)

```bash
sudo apt remove tree
dpkg -l tree
```

**Expected output (dpkg -l):**
```
rc  tree           2.0.2-1    amd64    displays an indented directory tree
```
> `rc` means: removed but config retained. `ii` means fully installed.

### Purge a package (remove + config)

```bash
sudo apt purge tree
dpkg -l tree 2>/dev/null || echo "Package not found"
```

**Expected output:**
```
Package not found
```

### Remove orphaned dependencies

```bash
sudo apt autoremove --dry-run
```

**Expected output:**
```
The following packages will be REMOVED:
  libpython3.10-minimal libpython3.10-stdlib python3.10 python3.10-minimal
0 upgraded, 0 newly installed, 4 to remove and 0 not upgraded.
```

### Clean up the package cache

```bash
# Show cache size before
du -sh /var/cache/apt/archives/

# Remove only obsolete packages from cache
sudo apt clean

# Show cache size after
du -sh /var/cache/apt/archives/
```

**Expected output:**
```
158M    /var/cache/apt/archives/
0       /var/cache/apt/archives/
```

---

## Exercise 4: Adding a Third-Party Repository

### Add the official Git PPA for Ubuntu (latest Git version)

```bash
# Check current git version
git --version

# Add the PPA
sudo add-apt-repository ppa:git-core/ppa -y
sudo apt update
apt-cache policy git | head -10
```

**Expected output (apt-cache policy):**
```
git:
  Installed: 1:2.34.1-1ubuntu1.10
  Candidate: 1:2.44.0-0ppa1~ubuntu22.04
  Version table:
     1:2.44.0-0ppa1~ubuntu22.04 500
        500 https://ppa.launchpadcontent.net/git-core/ppa/ubuntu jammy/main amd64 Packages
 *** 1:2.34.1-1ubuntu1.10 100
        100 /var/lib/dpkg/status
```

### Add a repository manually (example: GitHub CLI)

```bash
# Download and store the GPG key
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg

sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg

# Add the repository source file
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    | sudo tee /etc/apt/sources.list.d/github-cli.list

sudo apt update
sudo apt install gh -y
gh --version
```

**Expected output:**
```
gh version 2.43.1 (2024-01-24)
https://github.com/cli/cli/releases/tag/v2.43.1
```

---

## Exercise 5: Package Pinning and Holds

### Hold a package at its current version

```bash
# Install a specific version of nginx first
sudo apt install nginx -y

# Record current version
CURRENT=$(dpkg -s nginx | grep "^Version:" | awk '{print $2}')
echo "Current nginx version: $CURRENT"

# Place a hold
sudo apt-mark hold nginx
apt-mark showhold
```

**Expected output:**
```
Current nginx version: 1.24.0-2ubuntu7
nginx
```

### Verify hold prevents upgrade

```bash
sudo apt upgrade nginx
```

**Expected output:**
```
The following packages have been kept back:
  nginx
0 upgraded, 0 newly installed, 0 to remove and 1 not upgraded.
```

### Remove the hold

```bash
sudo apt-mark unhold nginx
apt-mark showhold
```

**Expected output:**
```
(no output — hold list is now empty)
```

### Pin to a version range using preferences

```bash
sudo bash -c 'cat > /etc/apt/preferences.d/nginx-pin << EOF
Package: nginx
Pin: version 1.24.*
Pin-Priority: 1001
EOF'

apt-cache policy nginx | head -5
```

**Expected output:**
```
nginx:
  Installed: 1.24.0-2ubuntu7
  Candidate: 1.24.0-2ubuntu7
  Pin: version 1.24.*
  Pin-Priority: 1001
```

### Remove the pin file

```bash
sudo rm /etc/apt/preferences.d/nginx-pin
```

---

## Exercise 6: Snap Package Management

### Install and inspect a snap package

```bash
# Install the hello-world snap as an example
sudo snap install hello-world

# List installed snaps
snap list
```

**Expected output:**
```
Name         Version    Rev    Tracking       Publisher   Notes
core22       20240111   1122   latest/stable  canonical   base
hello-world  6.4        29     latest/stable  canonical   -
```

### Get detailed information about a snap

```bash
snap info hello-world
```

**Expected output:**
```
name:      hello-world
summary:   The 'hello-world' of snaps
publisher: Canonical✓
contact:   snaps@canonical.com
license:   MIT
description: |
  This is a simple snap example that contains a single `hello-world` command
  which prints a friendly message.
commands:
  - hello-world
  - hello-world.env
  - hello-world.evil
snap-id:      buPKUD3TKqCOgLEjjHx5kSiCpIs5cMuQ
tracking:     latest/stable
refresh-date: 4 days ago, at 10:00 UTC
channels:
  latest/stable:    6.4 2019-04-17 (29) 20kB -
```

### Run the snap

```bash
hello-world
```

**Expected output:**
```
Hello World!
```

### Remove the snap

```bash
sudo snap remove hello-world
snap list
```

**Expected output:**
```
Name    Version    Rev    Tracking       Publisher   Notes
core22  20240111   1122   latest/stable  canonical   base
```

---

## Exercise 7: Building from Source

### Build a simple utility from source (ncdu — disk usage analyzer)

```bash
# Install dependencies
sudo apt install -y build-essential libncurses-dev pkg-config autoconf automake

# Check if already installed from repo
which ncdu && ncdu --version

# Create a source build directory
mkdir -p ~/src && cd ~/src

# Download ncdu source (small, fast build — good for demo)
wget -q https://dev.yorhel.nl/download/ncdu-1.19.tar.gz
tar -xzf ncdu-1.19.tar.gz
cd ncdu-1.19/

# Configure the build
./configure --prefix=/usr/local

# Compile (use all available cores)
make -j$(nproc)

# Check the binary was built
ls -lh ncdu
file ncdu
```

**Expected output:**
```
configure: creating ./config.status
...
make[1]: Leaving directory '/home/user/src/ncdu-1.19'

-rwxr-xr-x 1 user user 156K Jan 06 10:30 ncdu
ncdu: ELF 64-bit LSB pie executable, x86-64, dynamically linked, stripped
```

### Install the built binary

```bash
sudo make install
which ncdu
ncdu --version
```

**Expected output:**
```
/usr/local/bin/ncdu
ncdu 1.19
```

### Clean up build files

```bash
cd ~ && rm -rf ~/src/ncdu-1.19 ~/src/ncdu-1.19.tar.gz
```

---

## Key Takeaways

1. **`apt update` before `apt install`** — the local package index must be fresh to find new packages and get latest versions
2. **`apt remove` vs `apt purge`** — purge is the clean option for uninstalling; remove leaves config files behind
3. **`dpkg -S /path/to/file`** tells you which package owns any file on the system — invaluable for debugging
4. **Repositories need GPG keys** — never add a repo without importing its signing key; unsigned repos are a security risk
5. **Package holds protect critical services** — pin versions in production to prevent surprise breakage during `apt upgrade`
6. **Building from source gives flexibility** but bypasses package manager tracking; use `checkinstall` to get a proper `.deb`
7. **Snaps are self-contained** — they ship their own dependencies and receive automatic updates independently of APT

## Best Practices Learned

- Run `apt update && apt upgrade` regularly, especially before installing new packages
- Use `apt install -y` in scripts but always audit what will be installed first in production
- Store third-party GPG keys in `/usr/share/keyrings/` and reference them with `signed-by=` — the old `apt-key` method is deprecated
- Hold packages like `kubernetes-*`, `docker-ce`, or database engines to avoid unplanned upgrades in production
- Always check `apt show <package>` for the dependency list before installing unfamiliar packages
- Use `dpkg -l | grep "^rc"` periodically to find removed packages with leftover config files, then purge them
- Document any `./configure` flags when building from source; you'll need them when rebuilding after an OS upgrade

## Next Steps

In [Lesson 8](./lesson-08-users-permissions.md), we'll explore:
- Creating and managing users and groups
- Understanding Linux file permissions and ownership
- Working with special permissions (setuid, setgid, sticky bit)
- Configuring fine-grained access with sudo and ACLs

## Verification Checklist

- [ ] Ran `apt update` and reviewed upgradable packages
- [ ] Installed multiple packages with `apt install`
- [ ] Inspected a package with `apt show` and `dpkg -s`
- [ ] Listed files installed by a package with `dpkg -L`
- [ ] Found the package that owns a binary with `dpkg -S`
- [ ] Removed a package with `apt remove` and confirmed with `dpkg -l`
- [ ] Purged a package and verified config removal
- [ ] Added a third-party repository with a proper GPG key
- [ ] Placed and removed a package hold with `apt-mark`
- [ ] Installed and removed a snap package
- [ ] Compiled a small program from source with `./configure && make && make install`

## Troubleshooting

**Issue**: `apt update` fails with `NO_PUBKEY` error
**Solution**: Import the missing GPG key: `sudo apt-key adv --keyserver keyserver.ubuntu.com --recv-keys <KEYID>` (or use the modern `signed-by=` approach)

**Issue**: `dpkg --configure -a` loop / broken install
**Solution**: Run `sudo apt install -f` to fix broken dependencies, then retry `sudo dpkg --configure -a`

**Issue**: `add-apt-repository` command not found
**Solution**: Install it with `sudo apt install software-properties-common`

**Issue**: `./configure` fails with "missing library"
**Solution**: Read the error message for the library name, then find the dev package: `apt search libname-dev` and install it

**Issue**: Package exists but `apt install` says "Unable to locate package"
**Solution**: Run `sudo apt update` first; also check architecture (`dpkg --print-architecture`) and that the right repo component is enabled (universe/multiverse)

**Issue**: Snap install fails with "too many open files"
**Solution**: Snap mounts squashfs images; check `ulimit -n` and `/proc/sys/fs/file-max`, then increase if needed
