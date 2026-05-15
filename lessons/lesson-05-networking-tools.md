# Lesson 5: Networking Tools

## Learning Objectives
- Use `curl` to interact with REST APIs and debug HTTP requests end-to-end
- Retrieve files and spider websites with `wget`
- Configure SSH for key-based authentication, `~/.ssh/config` shortcuts, and port forwarding
- Diagnose network connectivity with `ping`, `traceroute`, and `ss`
- Resolve DNS records using `dig` and interpret the results
- Scan ports and test raw TCP connectivity with `nc` (netcat)

## Key Concepts

### curl — HTTP Swiss Army Knife

`curl` transfers data to or from a server. It supports HTTP, HTTPS, FTP, SFTP, and dozens of other protocols.

| Flag | Meaning |
|------|---------|
| `-X METHOD` | HTTP method (GET, POST, PUT, PATCH, DELETE) |
| `-H 'Header: Value'` | Add request header |
| `-d 'data'` | Request body (implies POST) |
| `-o file` | Save response body to file |
| `-O` | Save with remote filename |
| `-L` | Follow redirects |
| `-u user:pass` | Basic authentication |
| `-v` | Verbose: show headers, TLS handshake |
| `-s` | Silent: suppress progress meter |
| `-w format` | Print custom info after response |
| `-I` | HEAD request (headers only) |
| `-k` | Skip TLS certificate verification |
| `--retry N` | Retry failed requests N times |
| `--retry-delay N` | Wait N seconds between retries |
| `-c cookiejar` | Save/send cookies |
| `--compressed` | Request and decode gzip response |

### wget — File Retrieval

```bash
wget URL                  # download to current directory
wget -O output.html URL   # save as specific filename
wget -q URL               # quiet (no progress)
wget -r -l2 URL           # recursive, 2 levels deep
wget --spider URL         # check URL without downloading
wget -c URL               # resume interrupted download
```

### SSH — Secure Shell

```
~/.ssh/
├── id_rsa          (private key — keep secret, chmod 600)
├── id_rsa.pub      (public key — copy to servers)
├── authorized_keys (public keys this host trusts)
└── config          (shortcuts and options)
```

Port forwarding:
- **Local (`-L`)**: `ssh -L 8080:db-server:5432 jump-host` — access `db-server:5432` via `localhost:8080`
- **Remote (`-R`)**: `ssh -R 9090:localhost:3000 bastion` — expose your local port 3000 on the remote host
- **Dynamic (`-D`)**: `ssh -D 1080 jump-host` — SOCKS5 proxy through the remote host

### DNS Resolution Order

```
Application → /etc/nsswitch.conf → /etc/hosts → resolv.conf nameservers
```

### ss and netstat — Socket Statistics

```bash
ss -tuln          # TCP/UDP listening sockets, no DNS resolution
ss -tlnp          # also show the process name/PID
ss -s             # summary statistics
ss state established '( dport = :80 )'   # established HTTP connections
```

## Exercise 1: curl Basics — HTTP Methods

```bash
# GET request to a public API (JSONPlaceholder — a free fake REST API)
curl -s https://jsonplaceholder.typicode.com/todos/1
# Expected output:
# {
#   "userId": 1,
#   "id": 1,
#   "title": "delectus aut autem",
#   "completed": false
# }

# Pretty-print JSON (requires jq — install if needed)
sudo apt-get install -y jq 2>/dev/null || true
curl -s https://jsonplaceholder.typicode.com/todos/1 | jq .
# Expected output (formatted):
# {
#   "userId": 1,
#   "id": 1,
#   "title": "delectus aut autem",
#   "completed": false
# }

# GET with query parameters
curl -s "https://jsonplaceholder.typicode.com/posts?userId=1&_limit=3" | jq '.[].title'
# Expected output:
# "sunt aut facere repellat provident occaecati excepturi optio reprehenderit"
# "qui est esse"
# "ea molestias quasi exercitationem repellat qui ipsa sit aut"

# POST — create a new resource
curl -s -X POST https://jsonplaceholder.typicode.com/posts \
  -H "Content-Type: application/json" \
  -d '{
    "title": "My New Post",
    "body": "This is the post content",
    "userId": 1
  }' | jq .
# Expected output:
# {
#   "title": "My New Post",
#   "body": "This is the post content",
#   "userId": 1,
#   "id": 101
# }

# PUT — full replacement of a resource
curl -s -X PUT https://jsonplaceholder.typicode.com/posts/1 \
  -H "Content-Type: application/json" \
  -d '{"id": 1, "title": "Updated Title", "body": "Updated body", "userId": 1}' \
  | jq '{id, title}'
# Expected output:
# {
#   "id": 1,
#   "title": "Updated Title"
# }

# PATCH — partial update
curl -s -X PATCH https://jsonplaceholder.typicode.com/posts/1 \
  -H "Content-Type: application/json" \
  -d '{"title": "Patched Title"}' \
  | jq '{id, title}'
# Expected output:
# {
#   "id": 1,
#   "title": "Patched Title"
# }

# DELETE
curl -s -o /dev/null -w "HTTP status: %{http_code}\n" \
  -X DELETE https://jsonplaceholder.typicode.com/posts/1
# Expected output:
# HTTP status: 200
```

## Exercise 2: curl Advanced — Headers, Auth, Timing

```bash
# Show only response headers (HEAD request)
curl -sI https://httpbin.org/get
# Expected output:
# HTTP/2 200
# content-type: application/json
# date: Mon, 15 Jan 2024 09:00:00 GMT
# ...

# Add custom headers — common for APIs requiring tokens
curl -s https://httpbin.org/headers \
  -H "Authorization: Bearer mytoken123" \
  -H "X-Request-ID: $(uuidgen 2>/dev/null || echo req-abc123)" \
  | jq '.headers'
# Expected output:
# {
#   "Authorization": "Bearer mytoken123",
#   "Host": "httpbin.org",
#   "X-Request-Id": "req-abc123",
#   ...
# }

# Measure response time components
curl -s -o /dev/null -w "
   DNS lookup:    %{time_namelookup}s
   TCP connect:   %{time_connect}s
   TLS handshake: %{time_appconnect}s
   TTFB:          %{time_starttransfer}s
   Total:         %{time_total}s
   HTTP status:   %{http_code}
" https://httpbin.org/get
# Expected output:
#    DNS lookup:    0.012s
#    TCP connect:   0.085s
#    TLS handshake: 0.234s
#    TTFB:          0.401s
#    Total:         0.405s
#    HTTP status:   200

# Follow redirects — httpbin returns a 302
curl -sv -L -o /dev/null "https://httpbin.org/redirect/2" 2>&1 | grep -E "^[<>*]"
# Expected output shows the redirect chain:
# > GET /redirect/2 HTTP/2
# < HTTP/2 302
# > GET /redirect/1 HTTP/2
# < HTTP/2 302
# > GET /get HTTP/2
# < HTTP/2 200

# Retry on failure (useful in CI/CD pipelines)
curl -s --retry 3 --retry-delay 2 --retry-all-errors \
  -o /dev/null -w "Status: %{http_code}\n" \
  https://httpbin.org/status/200
# Expected output:
# Status: 200

# Download a file, save with remote name, show progress
curl -L -O https://raw.githubusercontent.com/nicowillis/100lines/main/cat.sh 2>/dev/null \
  || curl -s -o downloaded-example.txt https://httpbin.org/base64/SGVsbG8gV29ybGQ=
cat downloaded-example.txt 2>/dev/null || true
# Expected output:
# Hello World
```

## Exercise 3: wget

```bash
mkdir -p ~/linux101/wget-lab && cd ~/linux101/wget-lab

# Basic download
wget -q https://httpbin.org/json -O sample.json
cat sample.json
# Expected output:
# {"slideshow": {"author": "Yours Truly", ...}}

# Check if a URL is accessible without downloading (--spider)
wget --spider -q https://httpbin.org/get
echo "Exit code: $?"
# Expected output:
# Exit code: 0 (means accessible)

wget --spider -q https://httpbin.org/status/404
echo "Exit code: $?"
# Expected output:
# Exit code: 8 (means server error / 404)

# Download with verbose output to see headers
wget -S -q -O /dev/null https://httpbin.org/get 2>&1 | head -10
# Expected output:
#   HTTP/1.1 200 OK
#   Content-Type: application/json
#   ...

# Limit download speed (simulates bandwidth-constrained environment)
wget -q --limit-rate=100k -O /dev/null https://httpbin.org/bytes/50000
echo "Downloaded with rate limit"
# Expected output:
# Downloaded with rate limit

echo "wget exercises complete"
```

## Exercise 4: SSH Key-Based Authentication

```bash
# Generate an Ed25519 key pair (modern, fast, secure)
ssh-keygen -t ed25519 -C "devops-lab@example.com" -f ~/.ssh/lab_key -N ""
# Expected output:
# Generating public/private ed25519 key pair.
# Your identification has been saved in /home/ubuntu/.ssh/lab_key
# Your public key has been saved in /home/ubuntu/.ssh/lab_key.pub
# The key fingerprint is:
# SHA256:... devops-lab@example.com

ls -la ~/.ssh/
# Expected output:
# -rw------- 1 ubuntu ubuntu 411 Jan 15 09:00 lab_key
# -rw-r--r-- 1 ubuntu ubuntu 102 Jan 15 09:00 lab_key.pub

# Inspect the public key (safe to share)
cat ~/.ssh/lab_key.pub
# Expected output:
# ssh-ed25519 AAAAC3NzaC1lZDI1NTE5... devops-lab@example.com

# Set correct permissions (SSH refuses to use keys with loose permissions)
chmod 700 ~/.ssh
chmod 600 ~/.ssh/lab_key

# Configure ~/.ssh/config for convenient aliases
cat >> ~/.ssh/config << 'EOF'

# Lab server (example entry — replace with real values)
Host lab-server
    HostName 192.168.1.100
    User ubuntu
    IdentityFile ~/.ssh/lab_key
    Port 22
    StrictHostKeyChecking no
    ServerAliveInterval 60

# Jump through a bastion host
Host app-server
    HostName 10.0.0.50
    User ubuntu
    IdentityFile ~/.ssh/lab_key
    ProxyJump lab-server

# Generic wildcard — use key for all company hosts
Host *.internal.example.com
    User deployer
    IdentityFile ~/.ssh/lab_key
    ServerAliveInterval 30
EOF

chmod 600 ~/.ssh/config
cat ~/.ssh/config
# Expected output: the config entries above

# ssh-copy-id — deploy your public key to a remote server
# (Replace with a real server to test)
# ssh-copy-id -i ~/.ssh/lab_key.pub ubuntu@192.168.1.100

# Show SSH port forwarding concepts (documentation commands)
echo "Local port forwarding examples:"
echo "  ssh -L 5433:db-host:5432 jump-server   # access remote DB via localhost:5433"
echo "  ssh -L 8080:web-internal:80 bastion     # browse internal web via localhost:8080"
echo ""
echo "Remote port forwarding:"
echo "  ssh -R 9000:localhost:3000 remote-host  # expose local port 3000 on remote:9000"
echo ""
echo "Dynamic SOCKS5 proxy:"
echo "  ssh -D 1080 -N jump-server              # use as SOCKS5 proxy in browser"
```

## Exercise 5: ping, traceroute, and ss

```bash
# ping: verify connectivity and measure round-trip time
ping -c 4 8.8.8.8
# Expected output:
# PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
# 64 bytes from 8.8.8.8: icmp_seq=1 ttl=118 time=12.4 ms
# 64 bytes from 8.8.8.8: icmp_seq=2 ttl=118 time=11.9 ms
# 64 bytes from 8.8.8.8: icmp_seq=3 ttl=118 time=12.1 ms
# 64 bytes from 8.8.8.8: icmp_seq=4 ttl=118 time=12.3 ms
#
# --- 8.8.8.8 ping statistics ---
# 4 packets transmitted, 4 received, 0% packet loss
# rtt min/avg/max/mdev = 11.9/12.2/12.4/0.2 ms

# ping with interval and deadline
ping -c 10 -i 0.2 -W 2 8.8.4.4 | tail -3
# Expected output (summary):
# 10 packets transmitted, 10 received, 0% packet loss, time 1800ms
# rtt min/avg/max/mdev = ...

# traceroute — map the path packets take
traceroute -n 8.8.8.8 2>/dev/null || tracepath 8.8.8.8 2>/dev/null
# Expected output (each hop with latency):
# traceroute to 8.8.8.8 (8.8.8.8), 30 hops max
#  1  192.168.1.1    1.234 ms  1.102 ms  1.095 ms
#  2  10.0.0.1       5.123 ms  4.987 ms  5.012 ms
# ...

# ss: list all listening TCP/UDP sockets
ss -tuln
# Expected output:
# Netid  State   Recv-Q Send-Q   Local Address:Port   Peer Address:Port
# udp    UNCONN  0      0        127.0.0.53%lo:53      0.0.0.0:*
# tcp    LISTEN  0      128      0.0.0.0:22            0.0.0.0:*
# tcp    LISTEN  0      128      [::]:22               [::]:*

# ss: include process names (requires sudo for other users' processes)
sudo ss -tlnp
# Expected output:
# State  Recv-Q Send-Q   Local Address:Port  Peer Address:Port  Process
# LISTEN 0      128      0.0.0.0:22          0.0.0.0:*          users:(("sshd",pid=1234,...))

# ss: show established connections only
ss -tn state established
# Expected output: current active TCP connections

# ss: filter by port
ss -tn '( dport = :443 or sport = :443 )'
# Expected output: HTTPS connections

# Check if a port is in use
ss -tlnp | grep ':8080' || echo "Port 8080 is free"
# Expected output:
# Port 8080 is free
```

## Exercise 6: dig and DNS Diagnostics

```bash
# Basic A record lookup
dig github.com
# Expected output (abbreviated):
# ;; ANSWER SECTION:
# github.com.             60    IN    A    140.82.114.4

# Short output — just the answer
dig +short github.com
# Expected output:
# 140.82.114.4

# AAAA (IPv6) record
dig +short AAAA google.com
# Expected output:
# 2607:f8b0:4004:808::200e

# MX records (mail servers)
dig +short MX gmail.com
# Expected output:
# 5 gmail-smtp-in.l.google.com.
# 10 alt1.gmail-smtp-in.l.google.com.
# ...

# TXT records (SPF, DKIM, verification tokens)
dig +short TXT github.com
# Expected output:
# "v=spf1 ip4:192.30.252.0/22 ..."

# Query a specific DNS server (bypass /etc/resolv.conf)
dig @1.1.1.1 +short example.com
# Expected output (resolved via Cloudflare):
# 93.184.216.34

dig @8.8.8.8 +short example.com
# Expected output (resolved via Google):
# 93.184.216.34

# Reverse DNS lookup (PTR record)
dig +short -x 8.8.8.8
# Expected output:
# dns.google.

# Trace the full resolution path
dig +trace github.com 2>/dev/null | head -30
# Expected output: root → TLD → authoritative nameserver chain

# Check NS records for a domain
dig +short NS github.com
# Expected output:
# dns1.p08.nsone.net.
# dns2.p08.nsone.net.
# ...

# DNSSEC validation
dig +dnssec example.com | grep -E "RRSIG|NSEC|flags"
# Expected output: DNSSEC records if the domain uses it

# nslookup (simpler alternative to dig)
nslookup github.com
# Expected output:
# Server:         127.0.0.53
# Address:        127.0.0.53#53
#
# Non-authoritative answer:
# Name:   github.com
# Address: 140.82.114.4
```

## Exercise 7: nc (netcat) for Connectivity Testing

```bash
# Test if a port is open (TCP connect scan)
nc -zv google.com 443 2>&1
# Expected output:
# Connection to google.com (142.250.x.x) 443 port [tcp/https] succeeded!

nc -zv google.com 22 2>&1
# Expected output:
# nc: connect to google.com port 22 (tcp) failed: Connection refused

# Scan a range of ports
for port in 80 443 8080 8443; do
  nc -zv -w 2 httpbin.org $port 2>&1 | grep -E "succeeded|refused|timed"
done
# Expected output (only open ports will succeed):
# Connection to httpbin.org 80 port [tcp/http] succeeded!
# Connection to httpbin.org 443 port [tcp/https] succeeded!

# Simple TCP server with nc (in background)
nc -l -p 9999 > nc-received.txt &
NC_PID=$!
sleep 0.2

# Send data to it
echo "Hello from netcat client" | nc -q 1 localhost 9999 2>/dev/null || \
  echo "Hello from netcat client" | nc localhost 9999
sleep 0.2
kill $NC_PID 2>/dev/null || true

cat nc-received.txt
# Expected output:
# Hello from netcat client

# Check if your app is listening (alternative to ss)
nc -zv localhost 22 2>&1
# Expected output (if SSH is running):
# Connection to localhost 22 port [tcp/ssh] succeeded!
```

## Exercise 8: Lab — API Health Check Script

Build a practical script that checks the health of a set of HTTP services.

```bash
mkdir -p ~/linux101/net-lab && cd ~/linux101/net-lab

cat > health-check.sh << 'SCRIPT'
#!/bin/bash
# health-check.sh — check HTTP endpoints and report status
# Usage: ./health-check.sh [config_file]

set -euo pipefail

CONFIG_FILE="${1:-./endpoints.conf}"
TIMEOUT=5
PASS=0
FAIL=0
WARN=0

# Colour codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

check_endpoint() {
  local name="$1"
  local url="$2"
  local expected_code="${3:-200}"

  local result
  result=$(curl -s -o /dev/null --max-time "$TIMEOUT" \
    -w "%{http_code} %{time_total}" \
    -L "$url" 2>/dev/null) || result="000 0"

  local code
  code=$(echo "$result" | awk '{print $1}')
  local time_s
  time_s=$(echo "$result" | awk '{printf "%.3fs", $2}')

  if [[ "$code" == "$expected_code" ]]; then
    echo -e "  ${GREEN}✓ PASS${NC}  ${name} → ${code} (${time_s})"
    ((PASS++))
  elif [[ "$code" == "000" ]]; then
    echo -e "  ${RED}✗ FAIL${NC}  ${name} → TIMEOUT/UNREACHABLE (${time_s})"
    ((FAIL++))
  else
    echo -e "  ${YELLOW}! WARN${NC}  ${name} → ${code} expected ${expected_code} (${time_s})"
    ((WARN++))
  fi
}

echo "============================================"
echo "  HTTP Health Check — $(date '+%Y-%m-%d %H:%M:%S')"
echo "============================================"
echo ""

if [[ -f "$CONFIG_FILE" ]]; then
  while IFS='|' read -r name url expected || [[ -n "$name" ]]; do
    [[ "$name" =~ ^#.*$ || -z "$name" ]] && continue
    check_endpoint "$(echo $name | xargs)" "$(echo $url | xargs)" "$(echo ${expected:-200} | xargs)"
  done < "$CONFIG_FILE"
else
  echo "Config file not found: $CONFIG_FILE" >&2
  echo "Using built-in defaults..."
  check_endpoint "JSONPlaceholder"    "https://jsonplaceholder.typicode.com/todos/1"  "200"
  check_endpoint "HTTPBin GET"        "https://httpbin.org/get"                        "200"
  check_endpoint "HTTPBin 404"        "https://httpbin.org/status/404"                 "404"
  check_endpoint "HTTPBin 500"        "https://httpbin.org/status/500"                 "500"
  check_endpoint "GitHub API"         "https://api.github.com"                         "200"
fi

echo ""
echo "============================================"
TOTAL=$((PASS + FAIL + WARN))
echo "  Results: ${PASS} passed, ${WARN} warnings, ${FAIL} failed (${TOTAL} total)"
echo "============================================"

# Exit non-zero if any checks failed
[[ $FAIL -eq 0 ]]
SCRIPT

chmod +x health-check.sh

# Create a sample endpoints config
cat > endpoints.conf << 'EOF'
# name | url | expected_http_code
JSONPlaceholder API | https://jsonplaceholder.typicode.com/posts/1 | 200
HTTPBin GET         | https://httpbin.org/get                       | 200
HTTPBin 404 test    | https://httpbin.org/status/404                | 404
GitHub API root     | https://api.github.com                        | 200
EOF

# Run the health check
./health-check.sh endpoints.conf
# Expected output:
# ============================================
#   HTTP Health Check — 2024-01-15 09:45:00
# ============================================
#
#   ✓ PASS  JSONPlaceholder API → 200 (0.342s)
#   ✓ PASS  HTTPBin GET → 200 (0.518s)
#   ✓ PASS  HTTPBin 404 test → 404 (0.301s)
#   ✓ PASS  GitHub API root → 200 (0.423s)
#
# ============================================
#   Results: 4 passed, 0 warnings, 0 failed (4 total)
# ============================================

# Also run the DNS diagnostics pipeline
echo ""
echo "=== DNS check for httpbin.org ==="
echo -n "A record:   "; dig +short A httpbin.org | head -1
echo -n "Reverse:    "; dig +short -x "$(dig +short A httpbin.org | head -1)" 2>/dev/null || echo "N/A"
echo -n "Port 443:   "; nc -zv -w 3 httpbin.org 443 2>&1 | grep -oE "succeeded|failed"
# Expected output:
# === DNS check for httpbin.org ===
# A record:   3.230.x.x
# Reverse:    ec2-3-230-x-x.compute-1.amazonaws.com.
# Port 443:   succeeded
```

## Key Takeaways

1. **`curl -w`** with a format string gives you detailed timing — invaluable for diagnosing slow APIs
2. **`ssh ~/.ssh/config`** entries eliminate repetitive flags and are essential for managing many hosts
3. **`dig +short`** is the fastest way to check DNS resolution — always specify `@server` to bypass cache
4. **`ss -tlnp`** is the modern replacement for `netstat` and shows listening sockets with their owning process
5. **`nc -zv host port`** quickly confirms whether a TCP port is reachable — before blaming your application
6. **SSH port forwarding** (`-L`) lets you safely connect to services behind firewalls without a VPN

## Best Practices Learned

- Always use `curl -s -o /dev/null -w "%{http_code}"` in scripts — captures status code cleanly
- Store SSH keys with strong passphrases and use `ssh-agent` to avoid re-entering them
- Set `ServerAliveInterval 60` in `~/.ssh/config` to prevent idle connection drops
- Use `dig @8.8.8.8` or `@1.1.1.1` to rule out local DNS caching issues during debugging
- Add `--retry 3 --retry-delay 2` to `curl` in CI/CD pipelines to handle transient network errors
- Never run `nc -l` without firewall rules on a production server — it binds on all interfaces

## Next Steps

You have now covered the core Linux tools every developer and DevOps engineer uses daily. Consider exploring:
- **Lesson 6**: Process Management — `ps`, `top`, `htop`, `kill`, `systemd`
- **Lesson 7**: Users, Groups, and Permissions — `chmod`, `chown`, `sudo`, `PAM`
- **Lesson 8**: Shell Scripting — functions, error handling, argument parsing with `getopts`

## Verification Checklist

- [ ] Made GET, POST, PUT, and DELETE requests with `curl`
- [ ] Used `-w` to measure curl response time components
- [ ] Downloaded a file with `wget` and verified it with `--spider`
- [ ] Generated an SSH key pair with `ssh-keygen -t ed25519`
- [ ] Created a `~/.ssh/config` entry with `HostName`, `User`, and `IdentityFile`
- [ ] Used `dig +short` to look up A, MX, and TXT records
- [ ] Used `ss -tlnp` to list listening sockets
- [ ] Tested TCP port connectivity with `nc -zv`
- [ ] Successfully ran the health-check lab script

## Troubleshooting

**Issue**: `curl: (60) SSL certificate problem: unable to get local issuer certificate`
**Solution**: The server's certificate chain is incomplete. Use `-k` to skip verification (dev only) or install missing CA certs: `sudo apt-get install -y ca-certificates`

**Issue**: `ssh: WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED`
**Solution**: The server's host key changed (reinstalled OS, different VM). Remove the stale entry: `ssh-keygen -R hostname`. Verify the new fingerprint with the server owner before proceeding.

**Issue**: `dig` returns `SERVFAIL` for a domain
**Solution**: Try a public resolver: `dig @1.1.1.1 domain.com`. If it works, your local DNS is misconfigured or the domain has DNSSEC issues.

**Issue**: `nc` hangs without output
**Solution**: Some hosts require `-q 1` (quit after 1 second of EOF) or `--send-only`. On newer `nc`, use `-N` to close stdin after EOF.

**Issue**: SSH port forwarding stops working after a few minutes of idle
**Solution**: Add `ServerAliveInterval 30` and `ServerAliveCountMax 3` to your `~/.ssh/config` entry — this sends keepalives to prevent the connection from being dropped by NAT firewalls.

**Issue**: `Permission denied (publickey)` when connecting with SSH key
**Solution**: Check `~/.ssh/authorized_keys` on the server contains your public key. Verify permissions: `chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys`. Run `ssh -vvv` to see which keys are being tried.
