# CyberArk PSM Thick Client Connection Component Kit

Reusable **AutoIt-based PSM Universal Connectors** for thick clients that the out-of-box web framework (PSM Generic / Web Application) does not cover.

| Client | OOB option | This kit |
|--------|------------|----------|
| Browser / web apps | PSM Web Application / Generic Web | Not needed |
| RDP (`mstsc`) | `PSM-RDP` (preferred) | Custom only if you need special UI flow / jump host / locked-down client |
| SQL Server Management Studio | Limited / platform-dependent | Custom AutoIt launcher + login |
| IBM Content Manager OnDemand (CMOD) | None | Custom AutoIt |
| Any other Win32/WinForms/WPF thick client | None | Start from `generic` template |

## Why AutoIt (not the web connector)

CyberArk’s web connection components drive browsers (HTML form fill, SPA login). Thick clients expose **native windows/controls**, not DOM. PSM Universal Connectors use:

1. **PSM** launches your compiled AutoIt dispatcher on the PSM server  
2. Dispatcher reads session secrets via `PSMGenericClientWrapper` (`Username`, `Password`, `Address`, custom properties)  
3. Dispatcher starts the client, automates login, then `SendPID` so PSM can monitor/record the session  

## Kit layout

```
cyberark-psm-thick-client-kit/
├── README.md
├── docs/
│   ├── architecture.md
│   ├── develop-and-test.md
│   ├── pvwa-platform-config.md
│   └── applocker-checklist.md
├── templates/
│   ├── shared/
│   │   ├── ThickClientHelpers.au3
│   │   └── PSMGenericClientWrapper.au3.PLACEHOLDER.md
│   ├── generic/PSM-GenericThickClient.au3
│   ├── mstsc/PSM-MSTSC.au3
│   ├── ssms/PSM-SSMS.au3
│   └── ibm-cmod/PSM-IBM-CMOD.au3
├── config/
│   ├── PSMGenericClientDriver.sample.xml
│   └── connection-component.sample.json
└── scripts/
    ├── compile-dispatcher.ps1
    └── deploy-to-psm.ps1
```

## Quick start

1. On a Windows **dev** machine, install [AutoIt3](https://www.autoitscript.com/site/autoit/) and the target client (SSMS, CMOD, etc.).
2. Copy from each PSM server’s `PSM\Components` folder:
   - `PSMGenericClientWrapper.au3` (do **not** modify)
   - `PSMGenericClientDriver.dll`
   - `PSMGenericClientDriver.xml`
3. Place `PSMGenericClientWrapper.au3` next to the template you are building (or adjust `#include`).
4. Edit `CHANGE_ME` markers: executable path, window titles, control IDs.
5. Fill `config/PSMGenericClientDriver.sample.xml` session properties and test with AutoIt.
6. Compile to `.exe` (x86 recommended unless your client requires x64 — match `#AutoIt3Wrapper_UseX64`).
7. Deploy per `docs/pvwa-platform-config.md` and allow binaries in AppLocker.

## Security notes

- Compile AutoIt to `.exe`; do not run raw `.au3` via `AutoIt3.exe` on PSM (CyberArk guidance).
- Never hardcode passwords in scripts; always use `PSMGenericClient_GetSessionProperty`.
- Clear password variables after use where practical; avoid writing secrets to disk/logs.
- Keep client install paths consistent across all PSM servers.

## Official CyberArk references

- [Custom Universal Connectors](https://docs.cyberark.com/pam-self-hosted/latest/en/content/pasimp/psm_develop_universal_connector.htm)
- [Configure a Custom Universal Connector](https://docs.cyberark.com/pam-self-hosted/latest/en/content/pasimp/psm_configure_universal_connector.htm)
