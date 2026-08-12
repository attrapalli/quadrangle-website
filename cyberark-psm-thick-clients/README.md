# CyberArk PSM Thick-Client Connection Components

Solution kit for building **PSM Universal Connectors** (AutoIt) for thick clients such as **SSMS**, **IBM CMOD (OnDemand)**, custom **MSTSC** flows, and other Win32/WinForms clients.

CyberArk’s out-of-the-box **Secure Web Application Connectors / Web Form Fill** path covers browser-based apps. Thick clients need a **custom Universal Connector** that launches the desktop app on the PSM server and automates login with AutoIt.

## What this kit provides

| Path | Purpose |
|------|---------|
| `templates/` | Official-style dispatcher skeleton |
| `shared/` | Common wait/control helpers + wrapper notes |
| `connectors/ssms/` | SQL Server Management Studio sample |
| `connectors/ibm-cmod/` | IBM Content Manager OnDemand client sample |
| `connectors/mstsc-custom/` | Custom RDP client automation (prefer OOTB `PSM-RDP` when possible) |
| `connectors/generic/` | Blank thick-client pattern for any EXE |
| `docs/` | Architecture, development, and PVWA deployment |
| `config/` | Connection-component / AppLocker checklist |

Interactive builder UI (this repo): **`/psm-connectors`**

## High-level flow

```
User (PVWA / RDP) → PSM → AutoIt dispatcher.exe
                              ├─ PSMGenericClient_Init / GetSessionProperty
                              ├─ Launch thick client (SSMS / CMOD / …)
                              ├─ Automate login UI (ControlSend / ControlClick)
                              ├─ PSMGenericClient_SendPID  ← after login
                              └─ Session recording + AppLocker isolation
```

## Quick start (developer machine)

1. Install **AutoIt3** (and SciTE) on a Windows build machine.
2. Copy from your PSM server (`C:\Program Files (x86)\CyberArk\PSM\Components`):
   - `PSMGenericClientWrapper.au3` ← **do not modify**
   - `PSMDispatcherUtils.dll` (and x64 variant if required)
   - `PSMAutoItDispatcherSkeleton.au3` (optional reference)
3. Place `PSMGenericClientWrapper.au3` next to your connector `.au3` (or keep using `shared/` helpers and `#include` the official wrapper).
4. Pick a connector under `connectors/`, set `CLIENT_EXECUTABLE` and UI Control IDs (`CHANGE_ME`).
5. Compile to `.exe` with Aut2Exe (**prefer compiled binary** over `AutoIt3.exe` + script).
6. Build a ZIP package:
   - `package.json` (root of ZIP)
   - Your compiled dispatcher `.exe`
   - `PSMDispatcherUtils.dll`
7. Import / deploy via PVWA **Connection Components** (shared Universal Connector) and attach to a platform.

## Important CyberArk rules

- Call **`PSMGenericClient_SendPID` only after login completes** so PSM unblocks input at the right time.
- Prefer **Control\*** APIs over mouse/keyboard coordinates (resolution / DPI safe).
- Provide **main window title + class** to PSM admins so recording does not hide the app.
- Every EXE path the connector launches must be allowed in **AppLocker** (`package.json` `ClientAppPaths` + PSM AppLocker policy).
- Never hard-code passwords; always use `PSMGenericClient_GetSessionProperty`.

## Web vs thick client

| App type | Recommended approach |
|----------|----------------------|
| Browser / HTML forms | OOTB Web Application connection component |
| MSTSC / standard RDP | OOTB `PSM-RDP` |
| SSMS, Toad, CMOD, SmartConsole, custom Win32 | **This kit** — Universal Connector + AutoIt |
| CLI-only tools | Often dispatcher with command-line args (still Universal Connector) |

## Repo UI

Open `/psm-connectors` in this Next.js app to generate a starter `.au3` + `package.json` for a new client.
