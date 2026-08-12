# Deployment, packaging & AppLocker

## Package layout

CyberArk connection component packages are ZIP archives. Recommended contents:

```text
PSM-SSMS.zip
├── package.json                 # AppLocker ClientAppPaths
├── PSM-SSMS-Dispatcher.exe      # compiled AutoIt
└── (optional) ConnectionComponent.xml
```

### package.json example

```json
{
  "PackageName": "PSM-SSMS",
  "ClientAppPaths": [
    {
      "Path": "C:\\Program Files (x86)\\Microsoft SQL Server Management Studio 19\\Common7\\IDE\\Ssms.exe"
    }
  ]
}
```

Notes:

- `package.json` must sit at the **root** of the ZIP.
- Every packaged `.exe` plus each `ClientAppPaths` entry is typically added to PSM AppLocker allow rules during import.
- Also allow any runtime deps the client needs (rare, but check vendor docs).

## Build a package (PowerShell helper)

From a Windows admin workstation:

```powershell
.\scripts\New-PSMConnectorPackage.ps1 `
  -ConnectionComponentId 'PSM-SSMS' `
  -DispatcherExe 'C:\build\PSM-SSMS-Dispatcher.exe' `
  -ClientAppPaths @(
    'C:\Program Files (x86)\Microsoft SQL Server Management Studio 19\Common7\IDE\Ssms.exe'
  ) `
  -DestinationZip 'C:\build\packages\PSM-SSMS.zip'
```

## Deploy manually (no package import)

On **each** PSM server:

1. Copy `PSM-*-Dispatcher.exe` to `C:\Program Files (x86)\CyberArk\PSM\Components\`
2. Confirm thick client path matches PVWA Client Specific settings
3. Update AppLocker (see below)
4. Recycle / no reboot usually required for new Components EXE; AppLocker policy apply may need `gpupdate` / PSM service awareness per your runbook

## AppLocker

If automatic package AppLocker update is not used:

1. Open local AppLocker policy on PSM (or GPO used by CyberArk hardening)
2. Allow:
   - Dispatcher EXE (path or publisher rule)
   - Thick client EXE
3. Deny-by-default environments will **silently block** launches if rules are missing — check Windows event logs + PSM dispatcher logs

## Import routes

Depending on your CyberArk version / process:

- PVWA / REST connection-component package import
- Vault upload of component package per CyberArk docs
- Manual file copy + PVWA Options XML change (lab only)

Prefer the supported package import so AppLocker + component settings stay consistent across the PSM farm.

## Rollout sequence

1. Lab PSM → compile → package → import → test
2. Peer review window titles / control IDs against production client build
3. Deploy to all PSM nodes (same paths!)
4. Enable on platform for pilot accounts
5. Expand to production platforms

## Operations tips

- Keep one dispatcher build artifact per client version in source control (binary optional) + `.au3` source (required).
- Log with `PSMGenericClient_LogWrite` — never log passwords.
- After client upgrades, re-run UI spy validation before promoting.
