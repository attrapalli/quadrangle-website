# Custom MSTSC connector

**Use OOTB `PSM-RDP` whenever possible.** This sample is for exceptional cases where you must drive `mstsc.exe` yourself inside a Universal Connector.

Security notes:

- `cmdkey` temporarily stores credentials — delete immediately after launch.
- Ensure AppLocker allows `mstsc.exe` and `cmdkey.exe`.
- Nested RDP (PSM → mstsc → target) has UX and recording implications; validate with your PAM design.
