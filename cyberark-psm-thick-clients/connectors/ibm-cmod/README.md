# PSM-IBM-CMOD thick-client connector

Automates the **IBM Content Manager OnDemand** Windows client logon for PSM sessions.

Web/HTML CMOD portals can often use CyberArk’s **Web Application** connection component. Use this AutoIt connector when users must run the **thick OnDemand client**.

## Calibration checklist

1. Install the exact OnDemand client bitness/version on the PSM image.
2. Run Au3Info → open the logon dialog → record:
   - Window title
   - Window class
   - Server / User / Password / OK ClassNN or NAME
3. Update constants in `PSM-IBM-CMOD.au3`.
4. Compile, package, deploy as Universal Connector ID `PSM-IBM-CMOD`.

## Properties

| Property | Required | Notes |
|----------|----------|-------|
| Address | Yes | Host or library server |
| Username / Password | Yes | |
| Port | No | Appended as `host:port` when set |
| Folder / ExtraInfo | No | Named server alias override |
