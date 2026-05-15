# Lesson 8: Users, Groups, and Permissions

## Learning Objectives
- Create and manage user accounts and groups using standard Linux tools
- Read and understand `/etc/passwd`, `/etc/shadow`, and `/etc/group`
- Set and interpret file permissions using symbolic and octal notation
- Apply special permissions (setuid, setgid, sticky bit) appropriately
- Configure targeted `sudo` access using `visudo`
- Use Access Control Lists (ACLs) for permissions beyond the basic owner/group/other model

## Key Concepts

### Linux Identity Model
Every process and file on Linux has an owner (UID) and a group (GID). The kernel uses these IDs — not names — to make access decisions.

- **UID 0** – root (superuser)
- **UID 1–999** – system/service accounts (no login shell by default)
- **UID 1000+** – regular user accounts

Key identity commands:
```bash
whoami           # current effective username
id               # UID, GID, and supplementary groups
id username      # identity of another user
who              # who is currently logged in (terminals)
w                # who is logged in + what they're doing
last             # login history from /var/log/wtmp
```

### /etc/passwd Structure
Seven colon-separated fields:
```
username:password:UID:GID:comment:home_dir:shell
root:x:0:0:root:/root:/bin/bash
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
deploy:x:1001:1001:Deploy User:/home/deploy:/bin/bash
```
- `x` in the password field means the actual hash is in `/etc/shadow`
- `/usr/sbin/nologin` or `/bin/false` as shell prevents interactive login

### /etc/shadow Structure
```
username:hashed_password:last_change:min_age:max_age:warn_days:inactive:expiry
deploy:$6$salt$hash...:19732:0:99999:7:::
```
Only root can read `/etc/shadow`.

### /etc/group Structure
```
groupname:password:GID:members
sudo:x:27:alice,bob
docker:x:999:alice,deploy
developers:x:1002:alice,bob,carol
```

### User Management Commands

```bash
# Create user with home dir, specific shell, and additional group
sudo useradd -m -s /bin/bash -G sudo,docker deploy

# Modify existing user
sudo usermod -aG developers alice      # append to group (never drop -a!)
sudo usermod -s /bin/bash alice        # change shell
sudo usermod -l newname oldname        # rename user

# Delete user
sudo userdel deploy                    # remove user (keep home dir)
sudo userdel -r deploy                 # remove user AND home dir

# Set/change password
sudo passwd deploy
passwd                                 # change your own password

# Lock/unlock account
sudo passwd -l deploy                  # lock (prepend ! to hash)
sudo passwd -u deploy                  # unlock
```

### Group Management
```bash
sudo groupadd developers
sudo groupmod -n devs developers       # rename group
sudo groupdel developers               # delete group (must have no members)
groups alice                           # show groups for user
```

### File Permission Bits
Every file and directory has three permission triplets: **owner**, **group**, **other**.

```
-rwxr-xr--  1  alice  developers  4096  Jan 6  10:00  deploy.sh
│└┬┘└┬┘└┬┘
│ │  │  └── other:  r-- (4) = read only
│ │  └───── group:  r-x (5) = read + execute
│ └──────── owner:  rwx (7) = read + write + execute
└────────── file type: - (regular), d (directory), l (symlink)
```

Octal values: `r=4`, `w=2`, `x=1`

Common permission combinations:
| Octal | Symbolic | Typical Use |
|-------|----------|-------------|
| 644 | rw-r--r-- | Regular files |
| 755 | rwxr-xr-x | Executables, directories |
| 600 | rw------- | Private keys, secret files |
| 700 | rwx------ | Private directories |
| 664 | rw-rw-r-- | Group-shared files |
| 775 | rwxrwxr-x | Group-shared directories |

### chmod — Changing Permissions
```bash
# Symbolic mode
chmod u+x script.sh            # add execute for owner
chmod g-w shared.txt           # remove write from group
chmod o= private.key           # clear all other permissions
chmod a+r README.md            # add read for all (a = ugo)
chmod u=rw,g=r,o= secret.conf  # set exact permissions

# Octal mode
chmod 755 script.sh
chmod 644 config.yml
chmod 600 ~/.ssh/id_rsa
chmod -R 750 /opt/myapp        # recursive
```

### chown and chgrp
```bash
sudo chown alice file.txt              # change owner
sudo chown alice:developers file.txt   # change owner and group
sudo chown :developers file.txt        # change group only
sudo chown -R alice:alice /home/alice  # recursive
sudo chgrp developers /opt/project     # change group only
```

### Special Permissions
```bash
# Setuid (4xxx) — runs as file owner, not caller
chmod 4755 /usr/bin/passwd   # passwd runs as root always
ls -l /usr/bin/passwd        # shows: -rwsr-xr-x (s in owner execute bit)

# Setgid (2xxx) — runs as file group; on directory: new files inherit group
chmod 2775 /opt/shared        # new files in /opt/shared get group "shared"
ls -ld /opt/shared            # shows: drwxrwsr-x

# Sticky bit (1xxx) — on directories: only owner can delete their own files
chmod 1777 /tmp               # users can't delete each other's files
ls -ld /tmp                   # shows: drwxrwxrwt (t in other execute bit)
```

### umask
`umask` subtracts permissions from the default (666 for files, 777 for dirs).

```bash
umask          # show current mask (commonly 0022 or 0002)
umask 027      # new files: 640, new dirs: 750
# Add to ~/.bashrc to persist
```

| umask | Files created as | Dirs created as |
|-------|-----------------|-----------------|
| 022 | 644 (rw-r--r--) | 755 (rwxr-xr-x) |
| 027 | 640 (rw-r-----) | 750 (rwxr-x---) |
| 002 | 664 (rw-rw-r--) | 775 (rwxrwxr-x) |

### Access Control Lists (ACLs)
ACLs extend permissions beyond the three-triplet model.

```bash
# View ACL
getfacl /opt/shared/file.txt

# Grant specific user read+write without changing ownership
setfacl -m u:bob:rw /opt/shared/file.txt

# Grant a group execute on a directory
setfacl -m g:developers:rx /opt/scripts/

# Default ACL (applies to new files created in directory)
setfacl -d -m g:developers:rwx /opt/shared/

# Remove a specific ACL entry
setfacl -x u:bob /opt/shared/file.txt

# Remove all ACL entries
setfacl -b /opt/shared/file.txt
```

### sudo Configuration
`sudo` allows non-root users to execute commands as root (or another user).

```bash
sudo visudo                     # ALWAYS use visudo to edit /etc/sudoers
sudo -l                         # list your own sudo privileges
sudo -u postgres psql           # run command as another user
sudo -i                         # open root shell (login shell)
sudo -s                         # open root shell (non-login)
```

Key `/etc/sudoers` syntax:
```
# Allow user to run all commands as root
alice ALL=(ALL:ALL) ALL

# Allow without password prompt
deploy ALL=(ALL) NOPASSWD: /usr/bin/systemctl restart nginx

# Allow group to run specific commands
%developers ALL=(ALL) NOPASSWD: /usr/bin/docker, /usr/bin/kubectl

# Drop-in file (preferred over editing sudoers directly)
# /etc/sudoers.d/deploy
deploy ALL=(ALL) NOPASSWD: /usr/bin/systemctl
```

---

## Exercise 1: User and Group Setup

### Create a project group and users

```bash
# Create a group for the development team
sudo groupadd devteam

# Create two developer accounts
sudo useradd -m -s /bin/bash -G devteam alice_dev
sudo useradd -m -s /bin/bash -G devteam bob_dev

# Set passwords
echo "alice_dev:SecurePass123!" | sudo chpasswd
echo "bob_dev:SecurePass123!" | sudo chpasswd

# Verify creation
grep "alice_dev\|bob_dev\|devteam" /etc/passwd /etc/group
```

**Expected output:**
```
/etc/passwd:alice_dev:x:1002:1002::/home/alice_dev:/bin/bash
/etc/passwd:bob_dev:x:1003:1003::/home/bob_dev:/bin/bash
/etc/group:devteam:x:1005:alice_dev,bob_dev
```

### Inspect user identity

```bash
id alice_dev
```

**Expected output:**
```
uid=1002(alice_dev) gid=1002(alice_dev) groups=1002(alice_dev),1005(devteam)
```

### View who is logged in

```bash
who
w
```

**Expected output (w):**
```
 10:30:00 up  1:23,  1 user,  load average: 0.15, 0.10, 0.08
USER     TTY      FROM             LOGIN@   IDLE JCPU   PCPU WHAT
yourusrn pts/0    192.168.1.10     10:15    0.00s  0.12s  0.01s w
```

---

## Exercise 2: File Permissions

### Create files and observe default permissions

```bash
mkdir -p ~/permissions-lab
cd ~/permissions-lab

# Create files with default umask
touch private.key config.yml script.sh
ls -la
```

**Expected output:**
```
total 8
drwxr-xr-x 2 user user 4096 Jan  6 10:35 .
drwxr-xr-x 8 user user 4096 Jan  6 10:35 ..
-rw-r--r-- 1 user user    0 Jan  6 10:35 config.yml
-rw-r--r-- 1 user user    0 Jan  6 10:35 private.key
-rw-r--r-- 1 user user    0 Jan  6 10:35 script.sh
```

### Apply appropriate permissions

```bash
# Private key: owner read/write only
chmod 600 private.key

# Config: owner read/write, group read
chmod 640 config.yml

# Script: owner full, group/other read+execute
chmod 755 script.sh

ls -la
```

**Expected output:**
```
-rw-r----- 1 user user 0 Jan  6 10:35 config.yml
-rw------- 1 user user 0 Jan  6 10:35 private.key
-rwxr-xr-x 1 user user 0 Jan  6 10:35 script.sh
```

### Use symbolic chmod

```bash
# Add write for group
chmod g+w config.yml

# Remove execute from other
chmod o-x script.sh

# Set exact permissions symbolically
chmod u=rw,g=r,o= private.key

ls -la
```

**Expected output:**
```
-rw-rw-r-- 1 user user 0 Jan  6 10:35 config.yml
-rw-r----- 1 user user 0 Jan  6 10:35 private.key
-rwxr-xr-- 1 user user 0 Jan  6 10:35 script.sh
```

---

## Exercise 3: Shared Group Directory

### Set up a shared project directory with group permissions

```bash
# Create the shared project directory
sudo mkdir -p /opt/devteam-project

# Assign ownership to the devteam group
sudo chown root:devteam /opt/devteam-project

# Set permissions + setgid (new files inherit devteam group)
sudo chmod 2775 /opt/devteam-project

ls -ld /opt/devteam-project
```

**Expected output:**
```
drwxrwsr-x 2 root devteam 4096 Jan  6 10:40 /opt/devteam-project
```

### Test that new files inherit the group

```bash
# Create a file as alice_dev
sudo -u alice_dev touch /opt/devteam-project/alice-work.txt
ls -la /opt/devteam-project/
```

**Expected output:**
```
total 8
drwxrwsr-x 2 root     devteam 4096 Jan  6 10:41 .
drwxr-xr-x 4 root     root    4096 Jan  6 10:40 ..
-rw-rw-r-- 1 alice_dev devteam    0 Jan  6 10:41 alice-work.txt
```

> Note: `alice-work.txt` gets group `devteam` automatically because of the setgid bit.

### Verify bob_dev can read and write

```bash
sudo -u bob_dev bash -c 'echo "Bobs contribution" >> /opt/devteam-project/alice-work.txt'
sudo -u bob_dev cat /opt/devteam-project/alice-work.txt
```

**Expected output:**
```
Bobs contribution
```

---

## Exercise 4: Special Permissions

### Demonstrate the sticky bit on a shared temp area

```bash
# Create a shared writable area
sudo mkdir /opt/shared-temp
sudo chmod 1777 /opt/shared-temp
ls -ld /opt/shared-temp
```

**Expected output:**
```
drwxrwxrwt 2 root root 4096 Jan  6 10:45 /opt/shared-temp
```

### Show that users cannot delete each other's files

```bash
# Alice creates a file
sudo -u alice_dev touch /opt/shared-temp/alice-private.txt

# Bob tries to delete Alice's file
sudo -u bob_dev rm /opt/shared-temp/alice-private.txt
```

**Expected output:**
```
rm: cannot remove '/opt/shared-temp/alice-private.txt': Operation not permitted
```

### Demonstrate setuid on an executable

```bash
# Create a script that prints its effective UID
cat > /opt/show-euid.sh << 'EOF'
#!/bin/bash
echo "Running as UID: $(id -u) ($(whoami))"
EOF
chmod 755 /opt/show-euid.sh

# Run normally — shows your UID
/opt/show-euid.sh

# Set owner to root and add setuid
sudo chown root /opt/show-euid.sh
sudo chmod 4755 /opt/show-euid.sh
ls -l /opt/show-euid.sh
```

**Expected output:**
```
Running as UID: 1000 (youruser)
-rwsr-xr-x 1 root root 42 Jan  6 10:50 /opt/show-euid.sh
```

> **Security Note**: Setuid shell scripts are ignored by the Linux kernel for security reasons — only binary executables honor setuid. This demonstrates the bit, not actual setuid behavior for scripts.

---

## Exercise 5: umask

### Observe current umask and its effect

```bash
umask
# Common output: 0022

mkdir ~/umask-test && cd ~/umask-test
touch newfile.txt
mkdir newdir
ls -la
```

**Expected output:**
```
drwxr-xr-x 2 user user 4096 Jan  6 11:00 newdir
-rw-r--r-- 1 user user    0 Jan  6 11:00 newfile.txt
```

### Change umask for group-collaborative work

```bash
# Set umask to 002 (group gets write permission)
umask 002
touch shared-file.txt
mkdir shared-dir
ls -la
```

**Expected output:**
```
drwxrwxr-x 2 user user 4096 Jan  6 11:01 shared-dir
-rw-rw-r-- 1 user user    0 Jan  6 11:01 shared-file.txt
```

### Add umask to shell profile

```bash
grep -n umask ~/.bashrc || echo "umask 002" >> ~/.bashrc
grep umask ~/.bashrc
```

### Clean up

```bash
cd ~ && rm -rf ~/umask-test ~/permissions-lab
```

---

## Exercise 6: Access Control Lists

### Install ACL tools (if not present)

```bash
sudo apt install -y acl
```

### Create a file with ACLs for a specific user

```bash
mkdir -p /opt/acl-demo
echo "Sensitive configuration data" | sudo tee /opt/acl-demo/app.conf > /dev/null
sudo chown root:root /opt/acl-demo/app.conf
sudo chmod 640 /opt/acl-demo/app.conf

# View default ACL
getfacl /opt/acl-demo/app.conf
```

**Expected output:**
```
# file: opt/acl-demo/app.conf
# owner: root
# group: root
user::rw-
group::r--
other::---
```

### Grant alice_dev read access without changing group

```bash
sudo setfacl -m u:alice_dev:r /opt/acl-demo/app.conf
getfacl /opt/acl-demo/app.conf
```

**Expected output:**
```
# file: opt/acl-demo/app.conf
# owner: root
# group: root
user::rw-
user:alice_dev:r--
group::r--
mask::r--
other::---
```

### Verify alice can read but bob cannot

```bash
sudo -u alice_dev cat /opt/acl-demo/app.conf
sudo -u bob_dev cat /opt/acl-demo/app.conf
```

**Expected output:**
```
Sensitive configuration data
cat: /opt/acl-demo/app.conf: Permission denied
```

### Set default ACL on directory (new files inherit)

```bash
sudo setfacl -d -m u:alice_dev:rw /opt/acl-demo/
sudo setfacl -d -m u:bob_dev:r /opt/acl-demo/

# New file created in directory should inherit defaults
sudo touch /opt/acl-demo/new-file.conf
getfacl /opt/acl-demo/new-file.conf
```

**Expected output:**
```
# file: opt/acl-demo/new-file.conf
# owner: root
# group: root
user::rw-
user:alice_dev:rw-
user:bob_dev:r--
group::r--
mask::rw-
other::---
```

---

## Exercise 7: sudo Configuration

### Create a drop-in sudo rule for the deploy user

```bash
# Create a deploy user (no home, no shell for security)
sudo useradd -r -s /usr/sbin/nologin deploy_svc

# Create a targeted sudoers drop-in
sudo bash -c 'cat > /etc/sudoers.d/deploy_svc << EOF
# Deploy service account: can only restart/reload web services
deploy_svc ALL=(ALL) NOPASSWD: /usr/bin/systemctl restart nginx, \
                               /usr/bin/systemctl reload nginx, \
                               /usr/bin/systemctl status nginx
EOF'

# Validate the file (IMPORTANT: always validate before relying on it)
sudo visudo -c -f /etc/sudoers.d/deploy_svc
```

**Expected output:**
```
/etc/sudoers.d/deploy_svc: parsed OK
```

### List sudo privileges for a user

```bash
sudo -l -U deploy_svc
```

**Expected output:**
```
Matching Defaults entries for deploy_svc on hostname:
    env_reset, mail_badpass, secure_path=/usr/local/sbin\:/usr/local/bin\:/usr/sbin\:/usr/bin\:/sbin\:/bin

User deploy_svc may run the following commands on hostname:
    (ALL) NOPASSWD: /usr/bin/systemctl restart nginx,
                   /usr/bin/systemctl reload nginx,
                   /usr/bin/systemctl status nginx
```

### Test that sudo restrictions work

```bash
# Allowed: status
sudo -u deploy_svc sudo systemctl status nginx

# Denied: arbitrary command
sudo -u deploy_svc sudo systemctl stop ssh
```

**Expected output (denied):**
```
Sorry, user deploy_svc is not allowed to execute '/usr/bin/systemctl stop ssh' as root on hostname.
```

### Clean up lab resources

```bash
sudo userdel -r alice_dev 2>/dev/null
sudo userdel -r bob_dev 2>/dev/null
sudo userdel deploy_svc 2>/dev/null
sudo groupdel devteam 2>/dev/null
sudo rm -rf /opt/devteam-project /opt/shared-temp /opt/acl-demo /opt/show-euid.sh
sudo rm -f /etc/sudoers.d/deploy_svc
```

---

## Key Takeaways

1. **UIDs and GIDs are numbers** — usernames are just human-friendly labels; the kernel only sees numbers
2. **`usermod -aG` requires the `-a` flag** — omitting it replaces all groups instead of appending, potentially locking users out of sudo/docker
3. **Setgid on directories** is the correct pattern for collaborative project folders — new files automatically inherit the group
4. **Sticky bit on world-writable directories** prevents users from deleting each other's files (the `/tmp` model)
5. **Always use `visudo`** — it validates syntax before saving; a broken `/etc/sudoers` can lock you out of root access
6. **ACLs solve the three-entity limitation** — use `setfacl` when you need to grant a specific user access without changing the owning group
7. **NOPASSWD sudo** should be scoped to specific commands, not `ALL`, especially for service accounts

## Best Practices Learned

- Create a dedicated system user for each service (`useradd -r -s /usr/sbin/nologin myservice`) — never run services as root
- Use `/etc/sudoers.d/` drop-in files instead of editing `/etc/sudoers` directly
- Set `umask 027` in service user profiles for sensitive applications
- Audit world-writable files regularly: `find / -perm -002 -not -path "/proc/*" -not -path "/sys/*" 2>/dev/null`
- Protect SSH private keys with `chmod 600`; SSH will refuse keys that are too permissive
- Use `getfacl` to inspect effective permissions when ACLs are present — plain `ls -l` won't show ACL entries
- Prefer setgid directories over ACLs for team shared directories — it's simpler and well-understood

## Next Steps

In [Lesson 9](./lesson-09-system-monitoring-logs.md), we'll explore:
- Reading system logs from `/var/log/` and `journalctl`
- Monitoring real-time system metrics with `free`, `vmstat`, and `iostat`
- Investigating system issues with `lsof`, `strace`, and `iotop`
- Configuring log rotation with `logrotate`

## Verification Checklist

- [ ] Created users with `useradd -m -s -G` and set passwords
- [ ] Added a user to a supplementary group with `usermod -aG`
- [ ] Read and interpreted `/etc/passwd` and `/etc/group` entries
- [ ] Set permissions with both symbolic and octal `chmod`
- [ ] Changed ownership with `chown user:group`
- [ ] Created a setgid directory and confirmed group inheritance
- [ ] Applied the sticky bit to a shared directory
- [ ] Changed `umask` and observed the effect on new files
- [ ] Installed ACL tools and used `setfacl`/`getfacl`
- [ ] Created a `/etc/sudoers.d/` drop-in and validated it with `visudo -c`
- [ ] Verified sudo access scoping with `sudo -l -U username`

## Troubleshooting

**Issue**: User added to a group but `id` still shows old groups
**Solution**: The user must log out and back in (or run `newgrp groupname`) for new group memberships to take effect in the current session

**Issue**: `visudo` shows "syntax error" and won't save
**Solution**: Fix the syntax error before exiting; visudo will not save a broken file. Press `e` to re-edit.

**Issue**: Files in setgid directory don't inherit the group
**Solution**: Verify the setgid bit is set: `ls -ld /path/to/dir` should show `s` in the group execute position. Re-apply: `chmod g+s /path`

**Issue**: `setfacl` returns "Operation not supported"
**Solution**: The filesystem must be mounted with ACL support. For ext4, add `acl` to mount options in `/etc/fstab` and remount

**Issue**: `sudo` broken after editing sudoers directly
**Solution**: If locked out, boot to recovery mode and fix the file, or use `pkexec visudo` if available

**Issue**: `chmod -R 777` on a directory broke everything
**Solution**: Never use 777 recursively. Restore directory permissions with `find /path -type d -exec chmod 755 {} +` and file permissions with `find /path -type f -exec chmod 644 {} +`
