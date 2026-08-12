# PSM-MSTSC (custom)

Prefer CyberArk **PSM-RDP** for normal remote desktop through PSM.

Use this connector only when MSTSC must run as a thick client on the PSM host (nested RDP, special client flags, or non-standard credential UI).

## Files

- `PSM-MSTSC-Dispatcher.au3` — dispatcher source
- `package.json` — AppLocker paths

## Customize

1. Copy `PSMGenericClientWrapper.au3` + `CommonHelpers.au3` beside this script (or adjust `#include` paths).
2. Validate Windows Security / CredUI window titles with AutoIt Window Info on your PSM OS image.
3. Compile x86 → `PSM-MSTSC-Dispatcher.exe`.
4. Deploy per `docs/DEPLOYMENT.md`.

## PVWA Id suggestion

`PSM-MSTSC-Custom`
