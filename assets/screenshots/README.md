# Screenshots from the build

## OPNsense

**The dashboard, with all five networks up**

<img src="opnsense-dashboard.png" width="100%" alt="OPNsense dashboard showing system information, interface traffic, a live firewall log and the WAN, DMZ, Server, Client and Guest interfaces, all up">

**The same networks in the console.** I covered the certificate fingerprint.

<img src="opnsense-console.png" width="80%" alt="OPNsense console menu listing the address of each interface: Client 172.16.30.1, DMZ 172.16.10.1, Guest 172.16.100.1, Server 172.16.20.1 and WAN 192.168.1.32">

**Five network adapters on one VM.** VirtualBox's settings window stops at four, so I added the guest one from the command line. The first adapter was still on NAT here. I switched it to bridged later.

<img src="opnsense-adapters.png" width="55%" alt="VirtualBox network settings listing five adapters: NAT, then internal networks for the DMZ, servers, clients and guests">

**The firewall reaching the internet**

<img src="opnsense-ping.png" width="100%" alt="OPNsense ping tool showing no packet loss to 1.1.1.1 and google.com">

**Every interface, after I added the VPN**

<img src="interfaces.png" width="100%" alt="OPNsense interface overview including the WireGuard management interface">

## Bastion host

**A password login gets refused.** I turned keys off for this one, and the bastion wouldn't let me in without them.

<img src="bastion-password-refused.png" width="75%" alt="SSH to the bastion with public key authentication turned off, answered with Permission denied (publickey)">

**The bastion reaching the firewall and the internet**

<img src="bastion-ping.png" width="60%" alt="Pings from the bastion to 172.16.10.1 and 1.1.1.1 with no packet loss">

## Domain controller

**Windows firewall rule for SSH.** It only accepts the bastion's address, and it's off for public networks.

<img src="dc-ssh-scope.png" width="40%" alt="Scope tab of the OpenSSH firewall rule with the remote address limited to 172.16.10.10"> <img src="dc-ssh-profiles.png" width="40%" alt="Advanced tab of the OpenSSH firewall rule with Domain and Private checked, Public unchecked and edge traversal blocked">

**Users synced to Microsoft Entra ID.** I covered the tenant details.

<img src="entra-users.png" width="90%" alt="Microsoft Entra ID user list with on-premises sync enabled set to Yes">
