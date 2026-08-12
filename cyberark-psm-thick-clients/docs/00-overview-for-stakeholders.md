# Thick-client PSM connectors — stakeholder overview

## Today

- **Web applications**: CyberArk out-of-the-box / PVWA-oriented connection components automate browser logins.
- **Thick clients** (MSTSC custom flows, SSMS, IBM CMOD, other desktop apps): not covered the same way, so teams write **AutoIt Universal Connectors** per application.

## Target operating model

1. **Standard framework** (this repository folder) for every new thick client.  
2. **Templates** for common apps (SSMS, CMOD, MSTSC-custom, generic).  
3. **Repeatable PVWA + PSM packaging** so each new app is configuration + UI mapping, not a from-scratch project.  
4. **Test gate** with CyberArk Generic Client Driver before production PSM deploy.

## Deliverables in this kit

- Shared AutoIt library  
- Ready dispatcher templates  
- PVWA parameter cheatsheets  
- Package JSON samples  
- Scaffold script for the next application  
- Build / test / deploy / troubleshoot runbooks  

## Effort per new application (technical)

| Workstream | What changes |
|---|---|
| UI automation | Window titles + control IDs on the PSM image |
| Client packaging | Silent install of the thick client onto PSM |
| PVWA | New Connection Component + platform binding |
| PSM farm | Deploy compiled dispatcher + DLL to all nodes |
| Validation | Driver test + recorded session + failure cases |

Risk concentrates in **UI fragility** after vendor upgrades — mitigate by pinning client versions and re-running Window Info after patches.
