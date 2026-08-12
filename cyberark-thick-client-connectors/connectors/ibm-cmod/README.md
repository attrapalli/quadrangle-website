# IBM CMOD thick-client connector

Automates the IBM OnDemand Windows client logon dialog (Content Manager OnDemand).

## PSM image requirements

- Matching OnDemand client version installed on all PSM nodes
- Path in `$CLIENT_EXECUTABLE` verified
- Library server / host reachable from PSM

## UI variance

IBM renames logon window titles across versions (`Logon`, `OnDemand Logon`, etc.). Always re-validate with Au3Info after a client upgrade.
