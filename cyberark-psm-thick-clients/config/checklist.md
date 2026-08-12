# Connection component & AppLocker checklist

## Per connector

| Item | Example |
|------|---------|
| Connection Component ID | `PSM-SSMS` |
| Dispatcher EXE | `...\Connectors\PSM-SSMS\PSM-SSMS.exe` |
| Client EXE | `...\Ssms.exe` |
| Platform | SQL Server / Windows / custom |
| Main window title/class | Capture after login |
| BlockUserInput | Yes (default) unless interactive MFA needed |

## AppLocker / package.json paths to allow

- Dispatcher EXE
- Thick client EXE (+ any updater/helper started at login)
- Optional: `cmdkey.exe`, Java `javaw.exe` for Java clients
- Never allow broad `*` paths in production

## Client Specific parameters (common)

| Parameter | Purpose |
|-----------|---------|
| BlockUserInput | Allow user input during login if MFA prompt required |
| Dispatcher parameters | Extra CLI flags for your EXE |

## Test matrix

| Test | Expected |
|------|----------|
| Valid SQL auth (SSMS) | Object Explorer opens; session recorded |
| Bad password | Controlled error; process closed |
| CMOD slow start | No premature timeout |
| Shared deploy to 2nd PSM | Identical package version |
