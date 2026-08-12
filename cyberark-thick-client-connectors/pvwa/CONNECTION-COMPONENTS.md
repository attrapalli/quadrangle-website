# PVWA Connection Component settings

Create one **PSM Connection Component** per thick client under:

**Administration → Configuration Options → Connection Components**

Use the values below. Paths must match what you deploy under `PSM\Components`.

---

## Shared Target Settings pattern

| Parameter | Typical value |
| --- | --- |
| `TargetSettings` → `ClientApp` | Full path to compiled dispatcher EXE **or** leave blank and set `Dispatcher` only (see CyberArk version guidance) |
| `TargetSettings` → `ClientDispatcher` | `{PSMComponentsFolder}\PSM-XXXX-Dispatcher.exe` |
| `TargetSettings` → `ClientInvokeType` | `Internal` (Universal Connector / AutoIt) |
| `TargetSettings` → `ConnectionComponentInitTimeout` | `60000` (raise for slow thick clients) |

Exact parameter names can vary slightly by PAM version — align with your existing OOTB component (e.g. sample VNC) in the same PVWA.

---

## PSM-MSTSC-ThickClient

| Field | Value |
| --- | --- |
| Id | `PSM-MSTSC-ThickClient` |
| Display Name | `MSTSC (Thick Client)` |
| Dispatcher | `{PSMComponentsFolder}\PSM-MSTSC-Dispatcher.exe` |
| Protocol | RDP (session still recorded via PSM) |

**Platform:** attach to Windows / Domain platforms where native PSM-RDP is insufficient.

**Account properties used:** `Address`, `Username`, `Password`, optional `Port`, `LogonDomain`

---

## PSM-SSMS

| Field | Value |
| --- | --- |
| Id | `PSM-SSMS` |
| Display Name | `SQL Server Management Studio` |
| Dispatcher | `{PSMComponentsFolder}\PSM-SSMS-Dispatcher.exe` |

**Platform:** SQL / Database platforms (or Windows with SQL accounts).

**Account properties used:** `Address`, `Username`, `Password`, optional `Port`, optional `Database`

Add `Database` as a platform property if you want initial catalog support later.

---

## PSM-IBM-CMOD

| Field | Value |
| --- | --- |
| Id | `PSM-IBM-CMOD` |
| Display Name | `IBM Content Manager OnDemand` |
| Dispatcher | `{PSMComponentsFolder}\PSM-IBMCMOD-Dispatcher.exe` |

**Platform:** dedicated CMOD platform recommended.

**Account properties used:** `Address` (or `HostName`), `Username`, `Password`, optional `Port`

---

## Platform linkage checklist

1. Connection Component created and saved.
2. Platform → **UI & Workflows** → **Privileged Session Management** → Connection Components → add Id.
3. End-user Safe / account has the platform.
4. PSM server(s) have client software + dispatcher EXE + AppLocker allow rules.
5. PVWA Connect shows the new component on the account.

## Capability flags (recommended)

Mirror an existing Universal Connector sample in your environment for:

- Full screen / windowed
- Allow mapping local drives (if required by the thick client)
- Recording / audit flags per policy
