# Cloud-Hosted Enterprise Wi-Fi Authentication (IEEE 802.1X)

Cloud-simulated WPA2-Enterprise (IEEE 802.1X) authentication system using **OpenLDAP (LDAPS)**, **FreeRADIUS (EAP-TTLS/PAP)**, and **hostapd / wpa_supplicant (`mac80211_hwsim`)** across isolated VMware VPC subnets.

## Architecture
- `ldap-vm` (`10.0.2.10` - Isolated `Private-VPC`): OpenLDAP over `LDAPS (TCP 636)`, `{SSHA}` hashing, non-root bind (`cn=radius-bind`), strict ACLs, and `ufw` firewall.
- `radius-vm` (`192.168.10.134` NAT / `10.0.2.1` `Private-VPC`): FreeRADIUS 3.2.8 (`EAP-TTLS/PAP`, custom CA/TLS certs), `hostapd` (`wlan0` SSID: `Cloud-Enterprise-WiFi`), and `wpa_supplicant` (`wlan1`).

## Repository Structure
- `ldap/`: Sanitized LDIF files (`01-tls.ldif`, `02-dit.ldif`, `03-users-groups.ldif`).
- `freeradius/`: Sanitized FreeRADIUS (`mods-ldap.conf`, `mods-eap.conf`, `clients.conf`, `site-default`, `site-inner-tunnel`).
- `hostapd.conf` & `eap-ttls.conf`: Sanitized AP and supplicant configs.
- `radius-netplan.yaml`: VMware dual-NIC Netplan config.

> Note: All secrets, passwords, and `{SSHA}` hashes are sanitized with `PLACEHOLDER_*` values.
