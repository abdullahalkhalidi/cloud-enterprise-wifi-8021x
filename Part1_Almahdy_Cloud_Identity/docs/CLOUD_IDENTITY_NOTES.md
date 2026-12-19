# Partner 1 — Cloud Infrastructure, Security & OpenLDAP (Almahdy Waleed)

## Owned Components
- **Simulated Cloud VPC & Subnet Isolation:**
  - `radius-vm` (Public/Edge): `ens33` NAT (`192.168.10.134/24`) + `ens37` `Private-VPC` (`10.0.2.1/24`)
  - `ldap-vm` (Isolated Private Subnet): `ens33` ONLY `Private-VPC` (`10.0.2.10/24`), temporary NAT removed post-install.
- **Host Firewalls (`ufw`):**
  - `ldap-vm` allows `TCP 636` (LDAPS) and `TCP 22` (SSH) strictly from `10.0.2.1`.
  - Plaintext `TCP 389` is completely disabled.
- **OpenLDAP Directory (`dc=example,dc=edu`):**
  - OUs: `ou=people` (`ou=students`, `ou=faculty`), `ou=groups`, `ou=service-accounts`.
  - `{SSHA}` salted password hashing via `slappasswd`.
  - Non-root read-only bind account `cn=radius-bind` with strict `olcAccess` ACLs hiding `userPassword` and blocking anonymous enumeration.
  - Internal CA (`ca.crt`) + SAN certificate (`IP:10.0.2.10`) for LDAPS.
