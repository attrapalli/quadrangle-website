# PVWA connection component configuration

Base the new component on **`PSM-VNCClientSample`** (Universal Connector sample) or another AutoIt-based sample — not on `PSM-WebAppSample`.

## Create the connection component

1. PVWA → **Administration** → **Options** → **Connection Components**
2. Right-click a Universal Connector sample → **Copy** → Paste under Connection Components
3. Set:

| Property | Example |
| --- | --- |
| `Id` | `PSM-SSMS` |
| `DisplayName` | `SQL Server Management Studio` |
| Target Settings → `ClientApp` | Path to thick client **or** leave empty if dispatcher launches it |
| Target Settings → `ClientDispatcher` | `C:\Program Files (x86)\CyberArk\PSM\Components\PSM-SSMS-Dispatcher.exe` |
| Target Settings → `ClientInvokeType` | Internal / as required by your sample baseline |
| Target Settings → `Protocol` | Often left blank or app-specific |

4. Under **Client Specific**, add parameters your AutoIt script will read:

### SSMS example

| Name | Value |
| --- | --- |
| `ClientExecutable` | `C:\Program Files (x86)\Microsoft SQL Server Management Studio 19\Common7\IDE\Ssms.exe` |
| `Authentication` | `SQL` |
| `WindowTimeout` | `30` |

### IBM CMOD example

| Name | Value |
| --- | --- |
| `ClientExecutable` | `C:\Program Files\IBM\OnDemand Client\V10.5\arsw32.exe` |
| `AuthMode` | `CLI` (`CLI` or `UI`) |
| `WindowTimeout` | `30` |

### MSTSC custom example

Prefer OOB **`PSM-RDP`** for standard remote desktop. Use a custom MSTSC dispatcher only for special nested / vendor RDP clients.

| Name | Value |
| --- | --- |
| `ClientExecutable` | `C:\Windows\System32\mstsc.exe` |
| `Port` | `3389` |

## Attach to platform

1. **Platform Management** → select platform → **Edit**
2. **UI & Workflows** → **Connection Components** → **Add Connection Component**
3. Set `Id` = your component Id, `Enable` = Yes
4. Apply / Save

## Account properties

Ensure target accounts expose at least:

- Address (server / instance)
- Username
- Password

Optional extras (create as platform properties if needed): Port, Database, Domain, CMOD Server list name.

## Verification checklist

- [ ] Dispatcher EXE present on all PSM hosts
- [ ] Thick client installed on all PSM hosts at same path
- [ ] AppLocker allows dispatcher + client
- [ ] Connection component linked to platform
- [ ] Test connect from PVWA with a non-prod account
- [ ] Session recording / audit events appear as expected
- [ ] Failed-login path shows dispatcher error MsgBox / PSM log entry
