# A Secure Front Door for a Growing Office

**As an office grows, how do the right people get in without leaving the door open for everyone else?** Every new server is one more thing someone has to manage, and one more thing that can be broken into. For this lab I built a small office network where admins coming in from outside have one way to the servers: through a VPN, then through a locked-down bastion host.

<a href="https://www.linkedin.com/in/patrickbobbitt"><img src="https://raw.githubusercontent.com/pbobbitt/pbobbitt/main/assets/badges/linkedin-profile.png" height="20" alt="LinkedIn"></a> <a href="mailto:patrickbobbitt.tech+github@gmail.com"><img src="https://raw.githubusercontent.com/pbobbitt/pbobbitt/main/assets/badges/email.png" height="20" alt="Email"></a> <a href="https://www.credly.com/users/patrick-bobbitt"><img src="https://raw.githubusercontent.com/pbobbitt/pbobbitt/main/assets/badges/top-certs.png" height="20" alt="My top certifications"></a>

<p align="center"><img src="assets/front-door.png" width="100%" alt="Three people reach the OPNsense firewall. Someone without the VPN tries SSH on port 22 and times out. An admin connects through the WireGuard VPN, then can only SSH to the bastion host, and from there to the servers. Website visitors can only get to the reverse proxy over HTTPS on port 443, with port 80 redirecting to it. The proxy passes requests to the web server on port 8080, which talks to the database on port 3306."></p>

<p align="center">
<img src="assets/badges/opnsense.png" height="20" alt="OPNsense">
<img src="assets/badges/wireguard.png" height="20" alt="WireGuard">
<img src="assets/badges/ubuntu.png" height="20" alt="Ubuntu Server">
<img src="assets/badges/nginx.png" height="20" alt="Nginx">
<img src="assets/badges/mariadb.png" height="20" alt="MariaDB">
<img src="assets/badges/windows-server-2025.png" height="20" alt="Windows Server 2025">
<img src="https://raw.githubusercontent.com/pbobbitt/pbobbitt/main/assets/badges/entra-id.png" height="20" alt="Microsoft Entra ID">
</p>

## One decision kept leading to the next

I didn't set out to build all of this. I had a domain controller and a Windows PC in VirtualBox from my [IT Support Lab Series](https://github.com/pbobbitt/IT-Support-Lab-Series), and I wanted to practice Linux, so I was going to add a web server. But I already had a domain controller, so it made sense to connect the two. That meant routing, routing meant subnets, and once I had subnets I needed something to sit between them. That's how I ended up with OPNsense.

Having a real firewall changed what I was building. I could now decide what each part of the network was allowed to talk to, so I started planning for one of the servers being broken into. I also wanted to manage it the way I'd seen a network admin do it, connecting to the servers from somewhere else. I set up a bastion host that only accepts SSH keys and talked it over with him, and he pointed out that it should be behind a VPN too. So I went back and learned WireGuard before going any further.

The web server I wanted in the first place was one of the last things I built.

## Admins go through the VPN, then the bastion

<p align="center"><img src="assets/vpn-then-ssh.gif" width="100%" alt="With WireGuard inactive, ssh bastion times out. After the VPN is turned on, the same command logs in to the bastion host."></p>
<p align="center"><i>The same command with the VPN off, then on. I cut out the waiting and covered the VPN's public keys.</i></p>

With the VPN off, the bastion doesn't answer at all. With it on, the only thing an admin can reach is SSH on that one server. I tried it from a different location too, and it worked the same way.

From there, `ssh dc01` goes through the bastion to the domain controller in one step. The private key stays on the admin's laptop, so there isn't one sitting on the bastion for someone to steal. This is the same idea as a bastion host in AWS or Azure, which is a big part of why I wanted to build one.

<details><summary><picture><img src="assets/plus.png" height="18" align="absmiddle" alt=""></picture> <b>How I tested the login</b></summary>

| What I tried | What happened |
|---|---|
| SSH with the VPN off | Timed out |
| SSH with the VPN on and my key | Logged in |
| SSH with keys turned off, to force a password | `Permission denied (publickey)` |
| SSH as `root` | `Permission denied (publickey)` |
| SSH with a key the bastion doesn't know | `Permission denied (publickey)` |
| Ping over the VPN | Timed out, because only SSH is allowed |

</details>

## A break-in at the website shouldn't reach everything

The reverse proxy is the part meant to face the public, so it's the one I'd expect to be attacked first. It would have been easier to run it on the same server as the bastion, but then breaking into the website would also put someone on the server that can reach all the others. I kept them separate, and the bastion only takes SSH from the VPN, so the proxy can't log in to it even though they're on the same subnet.

The rest follows the same thinking. Visitors only ever talk to the proxy. The web server only takes web traffic from the proxy, and the database only takes connections from the web server. The web server and the database share a subnet, so traffic between them never passes through OPNsense. Those limits had to go on the servers themselves.

<p align="center"><img src="assets/office-network.png" width="100%" alt="The whole network with addresses. OPNsense connects four subnets. The DMZ, 172.16.10.0/24, has the bastion host, which only accepts SSH from the VPN, and the reverse proxy, which takes HTTPS on port 443 and redirects port 80 to it. The server subnet, 172.16.20.0/24, has the domain controller, a database that only accepts the web server on port 3306, and a web server that only accepts the proxy, on port 8080. Servers only accept SSH from the bastion. Staff PCs, 172.16.30.0/24, get DNS from the domain controller. Guests, 172.16.100.0/24, get DNS from OPNsense. Users sync to Microsoft Entra ID."></p>
<p align="center"><i>Both diagrams show the website with HTTPS. In the lab it ran on plain HTTP, and switching it over is the next step.</i></p>

<details><summary><picture><img src="assets/plus.png" height="18" align="absmiddle" alt=""></picture> <b>Who can talk to what</b></summary>

| From | To | Allowed |
|---|---|---|
| Admin VPN | Bastion | SSH |
| Bastion | Server subnet | SSH |
| Reverse proxy | Web server | HTTP on 8080 |
| Web server | Database | MariaDB |
| DMZ | Domain controller | DNS |
| DMZ | Everything else inside | Blocked |
| Staff PCs | Domain controller | Sign-in, DNS and shared folders |
| Staff PCs | Reverse proxy | HTTPS |
| Staff PCs | Everything else inside | Blocked |
| Guests | Everything inside | Blocked |
| Guests and staff PCs | Internet | Allowed |

The full list, in order, is in [`firewall-rules.md`](configs/firewall-rules.md).

</details>

<details><summary><picture><img src="assets/plus.png" height="18" align="absmiddle" alt=""></picture> <b>The networks and addresses</b></summary>

| Network | Range | What's on it |
|---|---|---|
| DMZ | `172.16.10.0/24` | Bastion `.10`, reverse proxy `.20` |
| Server | `172.16.20.0/24` | Web `.10`, database `.20`, domain controller `.30` |
| Client | `172.16.30.0/24` | Windows 11 PC, with addresses from DHCP |
| Guest | `172.16.100.0/24` | Visitor devices, with addresses from DHCP |
| Admin VPN | `10.10.0.0/24` | One fixed address per admin device |

<p align="center"><img src="assets/screenshots/interfaces.png" width="100%" alt="OPNsense interface overview showing the WAN, DMZ, Server, Client, Guest and WireGuard management interfaces, all up"><br><i>All of them in OPNsense. VirtualBox's settings window stops at four network adapters, so I added the fifth from the command line.</i></p>

</details>

## Guests and staff only get what they need

Guests and staff PCs each have their own subnet, and the rules for them come down to least privilege. A guest needs the internet and nothing else, so everything inside is blocked. A staff PC needs the domain controller to sign in and the proxy to open the website. It has no reason to reach the database or SSH to anything, so it can't.

The order is what makes it work. OPNsense stops at the first rule that matches, so the few things that are allowed go first, then a block for every private address, then the internet. If the internet rule were at the top, it would let guests reach the servers too, because "any" includes the inside of the network. I wrote these two sets after I'd shut the lab down, so they're the part I haven't loaded and tested yet.

## The domain controller moved in with its users

I didn't rebuild the domain controller for this. It's the same one from my IT Support Lab Series, already syncing its users to Microsoft Entra ID. I moved it to the server subnet, gave it a new address and pointed the client network's DNS at it. SSH to it is only allowed from the bastion.

<details><summary><picture><img src="assets/plus.png" height="18" align="absmiddle" alt=""></picture> <b>See the synced users and the SSH rule</b></summary>

<p align="center"><img src="assets/screenshots/entra-users.png" width="90%" alt="Microsoft Entra ID user list with 101 users found, showing on-premises sync enabled set to Yes, with the tenant details covered"><br><i>The domain's users in Entra ID, from <a href="https://github.com/pbobbitt/IT-Support-Lab-Series/tree/main/part-3-hybrid-cloud-integration">part 3 of the lab series</a>, where I set up the sync.</i></p>

<p align="center"><img src="assets/screenshots/dc-ssh-scope.png" width="40%" alt="Windows firewall rule for OpenSSH with the remote address limited to 172.16.10.10"><br><i>The domain controller's own firewall only accepts SSH from the bastion.</i></p>

</details>

## What broke along the way

**The VPN connected, but SSH didn't.** One laptop could join the VPN and still not reach the bastion. I'd given it `10.10.0.4`, which already belonged to my desktop. WireGuard ties each address to one device's key, so the firewall was dropping everything the laptop sent. I gave it `10.10.0.3`, then watched the connection arrive with `tcpdump` on the bastion.

**The VPN stopped working after a reboot.** WireGuard was starting before the firewall's network adapter was ready, so the tunnel sent data and got nothing back. I added [a small startup script](configs/99-wireguard-delay) that waits 30 seconds and restarts it.

**The PCs stopped getting addresses properly.** I had Kea handing out addresses for the client and guest networks, and forgot that Dnsmasq was already running for the DMZ. Both do DHCP, so they were fighting over the same ports and neither one worked right. I moved everything to Dnsmasq and turned Kea off.

## What I'd do next

* **Put the firewall's admin page behind the VPN.** I left it reachable from my home network while I was building.
* **Switch the website to HTTPS.** I ran it on plain HTTP. [The proxy config](configs/reverse-proxy-nginx.conf) for 443 is written but not loaded yet.
* **Build it from code.** I set all of this up by hand, and I'd use Ansible next time. I've since done that for [a Windows domain](https://github.com/pbobbitt/windows-domain-from-code).
* **Collect logs in one place,** so I'd know if someone was trying to get in.

<details><summary><picture><img src="assets/plus.png" height="18" align="absmiddle" alt=""></picture> <b>What's in this repo</b></summary>

These are the settings for the lab, not something you can deploy in one step. Keys and passwords are left out.

| File | What it does |
|---|---|
| [`bastion-sshd.conf`](configs/bastion-sshd.conf) | Turns off passwords and root login on the bastion |
| [`admin-ssh-config`](configs/admin-ssh-config) | Sends an admin's SSH through the bastion |
| [`firewall-rules.md`](configs/firewall-rules.md) | The OPNsense rules for each network, in order |
| [`host-firewalls.sh`](configs/host-firewalls.sh) | Firewall rules for the bastion, web server and database |
| [`reverse-proxy-nginx.conf`](configs/reverse-proxy-nginx.conf) | Moves visitors to HTTPS and passes them to the web server |
| [`99-wireguard-delay`](configs/99-wireguard-delay) | Restarts the VPN once the network is ready |
| [`screenshots`](assets/screenshots) | More screenshots from the build |

</details>

## Let's connect

I'm always happy to talk about cloud, networking or homelabs.

<a href="https://www.linkedin.com/in/patrickbobbitt"><img src="https://raw.githubusercontent.com/pbobbitt/pbobbitt/main/assets/badges/linkedin-profile.png" height="20" alt="LinkedIn"></a> <a href="mailto:patrickbobbitt.tech+github@gmail.com"><img src="https://raw.githubusercontent.com/pbobbitt/pbobbitt/main/assets/badges/email.png" height="20" alt="Email"></a>
