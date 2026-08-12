# PVWA Connection Component — IBM CMOD

| Setting | Value |
|---|---|
| Id | `PSM-IBM-CMOD` |
| Display Name | `IBM Content Manager OnDemand` |

## Client Specific

| Parameter | Example |
|---|---|
| `ClientApp` | `C:\Program Files (x86)\CyberArk\PSM\Components\PSM-ThickClient-IBM-CMOD.exe` |
| `ClientDispatcher` | Same path as ClientApp |

## Account / session properties

| Property | Required | Notes |
|---|---|---|
| `Address` | Yes | CMOD library / server |
| `Port` | No | If non-default |
| `Username` | Yes | |
| `Password` | Yes | |
| `Library` | No | Overrides Address when set |
| `Folder` | No | Optional post-login navigation (extend script if needed) |

## Platform

Clone or extend the platform that represents CMOD application accounts and attach `PSM-IBM-CMOD`.
