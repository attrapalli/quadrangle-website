# lib — CyberArk / AutoIt shared files

## You must copy from PSM (not included)

From each PSM server (or your CyberArk media), copy these into this folder:

| File | Source |
| --- | --- |
| `PSMGenericClientWrapper.au3` | `…\CyberArk\PSM\Components\` |
| `PSMDispatcherUtils.dll` | `…\CyberArk\PSM\Components\` |
| `PSMAutoItDispatcherSkeleton.au3` | Optional reference only |

**Do not modify** `PSMGenericClientWrapper.au3`. CyberArk owns that API surface.

## Bundled

| File | Purpose |
| --- | --- |
| `ThickClientCommon.au3` | Shared thick-client helpers used by every connector in this repo |

## Local testing

While developing, place `PSMDispatcherUtils.dll` next to your script (or on PATH) and use `test/PSMGenericClientDriver.xml` with CyberArk’s Generic Client Driver as described in the Universal Connector docs.
