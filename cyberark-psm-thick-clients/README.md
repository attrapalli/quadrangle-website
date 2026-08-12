# CyberArk PSM Thick-Client Connection Components

Reusable kit for building **PSM Universal Connectors** (AutoIt) for thick clients that CyberArk does not cover out of the box.

| Capability | Web apps (OOB) | Thick clients (this kit) |
|---|---|---|
| Login automation | PVWA / WebFormFill / WebApp CC | Custom AutoIt dispatcher |
| Examples | Browser-based apps | MSTSC variants, SSMS, IBM CMOD, custom EXE |
| Credential handling | Vault → web form | Vault → `PSMGenericClient_*` → UI automation |

Out-of-box CyberArk connection components cover many web and standard protocols. For desktop apps (SSMS, IBM CMOD, custom thick clients), you build a **Universal Connector**: AutoIt script + compiled dispatcher + PVWA Connection Component settings.

## What’s included

```
cyberark-psm-thick-clients/
├── lib/                         Shared AutoIt helpers (do not put secrets here)
├── connectors/
│   ├── generic/                 Blank thick-client template
│   ├── mstsc/                   Custom RDP / mstsc patterns
│   ├── ssms/                    SQL Server Management Studio
│   └── ibm-cmod/                IBM Content Manager OnDemand
├── pvwa-config/                 Connection Component parameter samples
├── packages/                    package.json samples for PSM packaging
├── docs/                        Build, test, deploy, troubleshooting
└── tools/                       Local dry-run helpers
```

## How a thick-client session works

```
User (PVWA/PSM) → PSM creates session properties
                → Dispatcher EXE (your AutoIt)
                → PSMGenericClient_Init / GetSessionProperty
                → Launch thick client (mstsc / ssms / cmod …)
                → Automate login UI (Send / ControlSetText / ControlClick)
                → PSMGenericClient_SendPID → PSM monitors / records session
```

## Quick start

1. On a **dev machine**, install [AutoIt3](https://www.autoitscript.com/site/autoit/).
2. From the PSM server `Components` folder, copy into each connector you will build:
   - `PSMGenericClientWrapper.au3` (**do not modify**)
   - `PSMDispatcherUtils.dll` (for packaging / runtime)
3. Pick a template under `connectors/` and set `CHANGE_ME` markers (exe path, window titles, controls).
4. Test with the CyberArk **Generic Client Driver** before PSM deploy (see `docs/02-local-testing.md`).
5. Compile to EXE (recommended by CyberArk), package, deploy to all PSM servers, configure PVWA Connection Component.

## Prefer OOB when it exists

| Client | Recommendation |
|---|---|
| Standard RDP | Use OOB **PSM-RDP** first |
| SSH / WinSCP / SQL\*Plus / Toad / etc. | Prefer OOB CC if it fits |
| Custom login UI / nonstandard flags | Use this kit |
| SSMS / IBM CMOD / proprietary thick client | Use this kit |

## Prerequisites (PSM host)

- Target thick client installed under a fixed path (same on every PSM)
- AutoIt runtime **not** required if you deploy a compiled `.exe`
- App runs under the PSM remote desktop session (visible windows / controls)
- Avoid UAC prompts and interactive license dialogs on PSM images

## Security notes

- Never hardcode passwords; always use `PSMGenericClient_GetSessionProperty("Password", ...)`.
- Prefer `ControlSetText` / `ControlSend` over raw `Send()` when possible.
- Compile dispatchers; CyberArk recommends not shipping raw `.au3` + AutoItX on production PSM.
- Clear password variables after login when practical.

## Docs map

1. [Architecture & decision guide](docs/01-architecture.md)
2. [Local testing](docs/02-local-testing.md)
3. [PVWA configuration](docs/03-pvwa-configuration.md)
4. [Deploy & hardening](docs/04-deploy-and-harden.md)
5. [Troubleshooting](docs/05-troubleshooting.md)
6. [New connector checklist](docs/06-new-connector-checklist.md)
