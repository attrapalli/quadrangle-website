# CyberArk Thick Client Connection Components

Reusable **PSM Universal Connector** toolkit for thick/desktop clients (AutoIt).

Out-of-the-box CyberArk web connectors (Web Form Fill / generic web app) cover browser apps. Thick clients such as **MSTSC**, **SSMS**, **IBM CMOD**, and similar Win32/WinForms/WPF apps need a **custom Universal Connector** that launches the client on the PSM server and injects credentials via AutoIt.

## Architecture

```
PVWA Connect → PSM session → YourDispatcher.exe
                                  │
                                  ├─ PSMGenericClient_Init()
                                  ├─ GetSessionProperty (User/Pass/Address/…)
                                  ├─ Launch thick client
                                  ├─ Automate login UI
                                  ├─ SendPID(clientPid)   ← PSM starts monitoring
                                  └─ Term()
```

| Layer | Purpose |
| --- | --- |
| `lib/` | Shared helpers: session props, window waits, secure control fill, errors |
| `connectors/` | One folder per application (login sequence only) |
| `pvwa/` | Connection component / platform settings to paste in PVWA |
| `applocker/` | Allowlist snippets for compiled dispatchers + client binaries |
| `test/` | Local driver XML for `PSMGenericClientDriver` debugging |

## Prerequisites

1. AutoIt v3 (x86) on a **dev workstation** (not production PSM until compiled)
2. From the PSM server `Components` folder, copy into `lib/` (do not commit secrets):
   - `PSMGenericClientWrapper.au3`
   - `PSMDispatcherUtils.dll` (and any CyberArk-supplied companion files)
3. Target thick client installed on every PSM server that will host sessions
4. AppLocker updated before first production connect

## Quick start

1. Copy CyberArk wrapper files into `lib/` (see above).
2. Pick a sample under `connectors/` or clone `_template`.
3. Update window titles / control IDs with AutoIt **Window Info** (`Au3Info.exe`).
4. Compile the connector `.au3` → `.exe` (**x86**).
5. Deploy `.exe` to `C:\Program Files (x86)\CyberArk\PSM\Components\`.
6. Create the PVWA connection component using `pvwa/*.md` settings.
7. Attach the component to the account platform and allowlist via AppLocker.
8. Test from PVWA → Connect.

## Included connectors

| Connector | Client | Notes |
| --- | --- | --- |
| `mstsc` | Remote Desktop Connection | Custom RDP launch + credential UI fill when OOTB PSM-RDP is not enough |
| `ssms` | SQL Server Management Studio | Server/login/password dialog automation |
| `ibm-cmod` | IBM Content Manager OnDemand client | Host / userid / password login dialog |
| `_template` | Any Win32 client | Skeleton for the next app |

## Design rules (production)

- Prefer `ControlSetText` / `ControlSend` over `Send` (focus-safe, less brittle).
- Call `PSMGenericClient_SendPID` **exactly once**, after login automation completes.
- Never log passwords or write them to disk.
- Zero password variables after use (`$TargetPassword = ""`).
- Compile to EXE; do not run raw `.au3` via `AutoIt3.exe` on PSM.
- Keep ClientApp path + AppLocker paths identical across all PSM nodes.

## Official CyberArk references

- [Custom Universal Connectors](https://docs.cyberark.com/pam-self-hosted/latest/en/content/pasimp/psm_develop_universal_connector.htm)
- Skeleton shipped on PSM: `PSMAutoItDispatcherSkeleton.au3`
- Local debug driver: `PSMGenericClientDriver` + `PSMGenericClientDriver.xml`

## Repo layout

```
cyberark-thick-client-connectors/
├── README.md
├── docs/
│   ├── ARCHITECTURE.md
│   ├── BUILD-AND-DEPLOY.md
│   └── ADDING-A-NEW-CLIENT.md
├── lib/
│   ├── ThickClientCommon.au3          ← shared framework
│   ├── PSMGenericClientWrapper.au3    ← COPY FROM PSM (not bundled)
│   └── README.md
├── connectors/
│   ├── _template/
│   ├── mstsc/
│   ├── ssms/
│   └── ibm-cmod/
├── pvwa/
├── applocker/
└── test/
```
