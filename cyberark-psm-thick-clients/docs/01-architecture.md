# Architecture & decision guide

## Problem

CyberArk out-of-the-box connection components (and web/PVWA-oriented flows) cover browsers and standard protocols well. Thick clients — **SSMS**, **IBM CMOD**, custom Win32/WPF tools, sometimes specialized **mstsc** flows — need a **PSM Universal Connector** that:

1. Receives vaulted session properties from PSM  
2. Launches the desktop application on the PSM server  
3. Automates the login UI with AutoIt  
4. Hands the process PID back to PSM for monitoring and recording  

## Solution shape

```
┌─────────────┐     ┌─────────────┐     ┌──────────────────────┐
│ PVWA / PSM  │────▶│ Dispatcher  │────▶│ Thick client (SSMS…) │
│  (session)  │     │ AutoIt EXE  │     │ login UI automation  │
└─────────────┘     └─────────────┘     └──────────────────────┘
                           │
                           ▼
                  PSMGenericClient API
                  (Init, GetSessionProperty,
                   SendPID, LogWrite, Term)
```

## When to use which approach

| Scenario | Approach |
|---|---|
| Web app form login | OOB Web application CC / WebFormFill |
| Standard RDP | OOB `PSM-RDP` |
| SSH / SFTP / common DBA tools with OOB CC | OOB |
| SSMS / IBM CMOD / vendor thick client | **This kit (AutoIt Universal Connector)** |
| App supports clean CLI auth without password in logs | Dispatcher may launch with args; still prefer UI for secrets |
| App is Java/custom owner-drawn UI | AutoIt + fallback `Send`; expect longer stabilize time |

## Design principles in this kit

1. **One dispatcher per application family** (SSMS, CMOD, …)  
2. **Shared library** (`lib/ThickClientCommon.au3`) for wait/set/click/PID/log  
3. **No secrets in source** — only session properties  
4. **Compile to EXE** for PSM deployment  
5. **Window Info driven** — control IDs are `CHANGE_ME` until captured on the real PSM image  
6. **Identical client installs** on every PSM node  

## Web (OOB) vs thick (custom)

| | Web / PVWA-oriented OOB | Thick client (AutoIt) |
|---|---|---|
| Surface | Browser DOM / web form | Win32 controls / keys |
| Authoring | Connection Component + web form fields | AutoIt dispatcher |
| Fragility | DOM changes | Window title / control NN changes after app upgrades |
| Testing | Browser + CC config | Generic Client Driver + PSM image |
| Packaging | Usually none beyond CC | EXE + `PSMDispatcherUtils.dll` + package metadata |
