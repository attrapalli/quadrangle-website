# MSTSC thick-client connector

Custom Universal Connector that launches `mstsc.exe` and fills the credential prompt using vaulted account properties.

## When to use

- OOTB **PSM-RDP** does not meet a special requirement (custom pre-connect UI, constrained launcher, etc.)
- You need a documented AutoIt pattern aligned with other thick clients in this repo

## When not to use

Prefer CyberArk **PSM-RDP** for standard Windows RDP privileged sessions.

## Capture before production

Control IDs for CredUI differ by Windows Server version. Run Au3Info on the PSM OS image and update constants in `PSM-MSTSC-Dispatcher.au3`.
