# AppLocker checklist (PSM)

PSM hardens execution with AppLocker. Custom Universal Connectors fail silently or with access-denied if binaries are blocked.

## Allow (typical)

On each PSM, allow:

1. Your compiled dispatcher: `PSM-SSMS.exe`, `PSM-IBM-CMOD.exe`, …
2. The thick client executable and any helpers it spawns:
   - SSMS: `Ssms.exe` and related SQL tools under Microsoft SQL Server install paths
   - MSTSC: `mstsc.exe` (usually already allowed for `PSM-RDP`)
   - IBM CMOD: client exe + Java runtime if the client is Java-based
3. Any DLLs side-by-side with the client that AppLocker publisher/path rules must cover

## How to update

Follow your CyberArk version’s procedure (often `PSMConfigureAppLocker.ps1` or package.json path entries under Components). After changes:

1. Validate XML / script syntax
2. Restart AppLocker / relevant services if required
3. Test connect from PVWA with a non-admin end-user role

## Debugging blocked launches

- Windows Event Viewer → Applications and Services Logs → Microsoft → Windows → AppLocker
- PSM logs under the PSM installation `Logs` folder
- Your dispatcher `LogWrite` lines (if Init succeeded before the blocked Run)

## Least privilege

- Path rules: lock to `PSM\Components` and known client install directories
- Prefer publisher rules when the vendor signs the client
- Do not broadly allow `%ProgramFiles%\*` unless required for POC
