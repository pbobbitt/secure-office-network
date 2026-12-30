# UFW rules for each Linux server. Run only the block that belongs to the server you're on.

# Bastion (172.16.10.10): SSH from the VPN only
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow in on lo
sudo ufw allow from 10.10.0.0/24 to any port 22 proto tcp comment 'Allow SSH from WireGuard VPN'
sudo ufw enable

# Web server (172.16.20.10): SSH from the bastion, web traffic from the reverse proxy
# (the lab used port 80 here, before HTTPS)
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 172.16.10.10 to any port 22 proto tcp
sudo ufw allow from 172.16.10.20 to any port 8080 proto tcp
sudo ufw enable

# Database server (172.16.20.20): SSH from the bastion, MariaDB from the web server
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 172.16.10.10 to any port 22 proto tcp
sudo ufw allow from 172.16.20.10 to any port 3306 proto tcp
sudo ufw enable
