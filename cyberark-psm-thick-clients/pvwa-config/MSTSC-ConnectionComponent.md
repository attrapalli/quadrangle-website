# PVWA Connection Component — Custom MSTSC

**Use OOB `PSM-RDP` first.** Create a custom CC only for nonstandard RDP clients, fixed `.rdp` templates, or UI flows OOB cannot express.

| Setting | Value |
|---|---|
| Id | `PSM-MSTSC-Custom` |
| `ClientApp` | `...\Components\PSM-ThickClient-MSTSC.exe` |

## Properties

| Property | Required |
|---|---|
| `Address` | Yes |
| `Port` | No (default 3389) |
| `Username` | Yes |
| `Password` | Yes |
| `LogonDomain` | No |
