# OPNsense rules

OPNsense reads each list from the top and stops at the first match, so the order matters. Anything that doesn't match a rule is blocked.

`Private networks` is an alias for `10.0.0.0/8`, `172.16.0.0/12` and `192.168.0.0/16`. Blocking it covers every inside network at once, including ones added later.

The website rules are for the HTTPS version. In the lab it ran on plain HTTP, so the proxy reached the web server on port 80.

## Admin VPN

| # | Action | From | To | Port |
|---|---|---|---|---|
| 1 | Pass | VPN network | Bastion `172.16.10.10` | TCP 22 |

## DMZ

| # | Action | From | To | Port |
|---|---|---|---|---|
| 1 | Pass | Bastion `172.16.10.10` | Server network | TCP 22 |
| 2 | Pass | Reverse proxy `172.16.10.20` | Web server `172.16.20.10` | TCP 8080 |
| 3 | Pass | DMZ network | Domain controller `172.16.20.30` | TCP/UDP 53 |
| 4 | Block | DMZ network | Private networks | Any |
| 5 | Pass | DMZ network | Internet | Any |

## Guest

Not loaded on the lab firewall yet.

| # | Action | From | To | Port |
|---|---|---|---|---|
| 1 | Pass | Guest network | Firewall's guest address `172.16.100.1` | TCP/UDP 53 |
| 2 | Block | Guest network | Private networks | Any |
| 3 | Pass | Guest network | Internet | Any |

## Client (staff PCs)

Not loaded on the lab firewall yet.

| # | Action | From | To | Port |
|---|---|---|---|---|
| 1 | Pass | Client network | Domain controller `172.16.20.30` | TCP/UDP 53, 88, 389, 464 |
| 2 | Pass | Client network | Domain controller `172.16.20.30` | TCP 135, 445, 636, 3268-3269, 49152-65535 |
| 3 | Pass | Client network | Domain controller `172.16.20.30` | UDP 123 |
| 4 | Pass | Client network | Reverse proxy `172.16.10.20` | TCP 80, 443 |
| 5 | Block | Client network | Private networks | Any |
| 6 | Pass | Client network | Internet | Any |

Rules 1 to 3 are what a Windows PC needs to sign in to the domain, get its policies and open shared folders.
