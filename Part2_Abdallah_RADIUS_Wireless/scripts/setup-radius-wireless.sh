#!/usr/bin/env bash
# Partner 2 (Abdallah Mohammed) - FreeRADIUS, Custom TLS & Virtualized Wi-Fi Setup (Sanitized)
set -euo pipefail

sudo apt update && sudo apt install -y freeradius freeradius-ldap freeradius-utils eapoltest hostapd wpasupplicant iw

# Custom CA and SAN Server Cert for FreeRADIUS
sudo openssl genrsa -out /etc/freeradius/3.0/certs/ca.key 4096
sudo openssl req -x509 -new -nodes -key /etc/freeradius/3.0/certs/ca.key -sha256 -days 3650 \
  -subj "/CN=Enterprise-WiFi-RADIUS-CA" -out /etc/freeradius/3.0/certs/ca.pem

sudo openssl genrsa -out /etc/freeradius/3.0/certs/server.key 2048
sudo openssl req -new -key /etc/freeradius/3.0/certs/server.key \
  -subj "/CN=radius.example.edu" -out /tmp/radius.csr
cat > /tmp/radius.ext <<'EOF'
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = DNS:radius.example.edu,IP:192.168.10.134,IP:127.0.0.1
EOF
sudo openssl x509 -req -in /tmp/radius.csr -CA /etc/freeradius/3.0/certs/ca.pem \
  -CAkey /etc/freeradius/3.0/certs/ca.key -CAcreateserial \
  -out /etc/freeradius/3.0/certs/server.crt -days 825 -sha256 -extfile /tmp/radius.ext

sudo chown -R freerad:freerad /etc/freeradius/3.0/certs
sudo chmod 640 /etc/freeradius/3.0/certs/*.key
sudo chmod 644 /etc/freeradius/3.0/certs/server.crt /etc/freeradius/3.0/certs/ca.pem

# Firewall for radius-vm
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow in on ens33 to any port 22 proto tcp
sudo ufw allow in on ens33 to any port 1812 proto udp
sudo ufw allow in on ens33 to any port 1813 proto udp
sudo ufw --force enable

# Persistent mac80211_hwsim (wlan0 AP + wlan1 Supplicant)
echo "mac80211_hwsim" | sudo tee /etc/modules-load.d/hwsim.conf
echo "options mac80211_hwsim radios=2" | sudo tee /etc/modprobe.d/hwsim.conf
sudo modprobe mac80211_hwsim radios=2
