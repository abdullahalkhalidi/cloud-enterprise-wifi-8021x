#!/usr/bin/env bash
# Partner 1 (Almahdy Waleed) - Cloud VPC, Firewall & OpenLDAP LDAPS Setup (Sanitized)
set -euo pipefail

sudo apt update && sudo apt install -y slapd ldap-utils openssl

# Generate Private CA and SAN server certificate for 10.0.2.10
sudo mkdir -p /etc/ldap/certs
sudo openssl genrsa -out /etc/ldap/certs/ca.key 4096
sudo openssl req -x509 -new -nodes -key /etc/ldap/certs/ca.key -sha256 -days 3650 \
  -subj "/CN=Enterprise-WiFi-Internal-CA" -out /etc/ldap/certs/ca.crt

sudo openssl genrsa -out /etc/ldap/certs/ldap.key 2048
sudo openssl req -new -key /etc/ldap/certs/ldap.key -subj "/CN=ldap.example.edu" -out /tmp/ldap.csr
cat > /tmp/ldap.ext <<'EOF'
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = IP:10.0.2.10,DNS:ldap.example.edu
EOF
sudo openssl x509 -req -in /tmp/ldap.csr -CA /etc/ldap/certs/ca.crt -CAkey /etc/ldap/certs/ca.key \
  -CAcreateserial -out /etc/ldap/certs/ldap.crt -days 825 -sha256 -extfile /tmp/ldap.ext

sudo chown -R openldap:openldap /etc/ldap/certs
sudo chmod 640 /etc/ldap/certs/ldap.key /etc/ldap/certs/ca.key
sudo chmod 644 /etc/ldap/certs/ldap.crt /etc/ldap/certs/ca.crt

# Enable LDAPS (636) only and disable plaintext LDAP (389)
sudo ldapmodify -Y EXTERNAL -H ldapi:/// -f ldap/01-tls.ldif
sudo sed -i 's|^SLAPD_SERVICES=.*|SLAPD_SERVICES="ldaps:/// ldapi:///"|' /etc/default/slapd
sudo systemctl restart slapd

# Load DIT, users, groups, and least-privilege ACLs
# (Replace PLACEHOLDER_HASH with slappasswd -h {SSHA} outputs before running)
ldapadd -x -H ldapi:/// -D "cn=admin,dc=example,dc=edu" -W -f ldap/02-dit.ldif
ldapadd -x -H ldapi:/// -D "cn=admin,dc=example,dc=edu" -W -f ldap/03-users-groups.ldif
sudo ldapmodify -Y EXTERNAL -H ldapi:/// -f ldap/04-acls.ldif

# Host firewall: isolate ldap-vm to radius-vm (10.0.2.1) ONLY
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 10.0.2.1 to any port 636 proto tcp
sudo ufw allow from 10.0.2.1 to any port 22 proto tcp
sudo ufw --force enable
sudo systemctl mask systemd-networkd-wait-online.service
