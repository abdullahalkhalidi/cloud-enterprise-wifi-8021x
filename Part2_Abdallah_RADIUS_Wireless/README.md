# Cloud-Hosted Enterprise Wi-Fi Authentication (IEEE 802.1X)

Cloud-simulated WPA2-Enterprise (IEEE 802.1X) wireless authentication using **OpenLDAP (LDAPS)**, **FreeRADIUS 3.2.8 (EAP-TTLS/PAP)**, and **hostapd / wpa_supplicant (`mac80211_hwsim`)** across isolated VMware VPC subnets.

## Team Division
- **Partner 1 — Almahdy Waleed (Cloud & Identity):** `ldap/`, `network/`, `scripts/setup-ldap-cloud.sh`, `docs/`
- **Partner 2 — Abdallah Mohammed (RADIUS & Wireless):** `freeradius/`, `wireless/`, `scripts/setup-radius-wireless.sh`

> All passwords, RADIUS shared secrets, private keys, and `{SSHA}` hashes have been sanitized with `PLACEHOLDER_*` tokens.
