# Build and deploy

## Development machine

1. Install **AutoIt3 (x86)** and SciTE (or AutoIt Wrapper).
2. Copy from a PSM server into `lib/`:
   - `PSMGenericClientWrapper.au3` (replace the stub)
   - `PSMDispatcherUtils.dll`
3. Install the target thick client (SSMS / CMOD / etc.) if you will dry-run UI automation locally.
4. Use **Au3Info.exe** against the real login dialogs; update `CHANGE_ME` constants.

## Compile

For each connector:

```text
SciTE → Tools → Compile
```

Or CLI:

```bat
"C:\Program Files (x86)\AutoIt3\Aut2Exe\Aut2exe.exe" /in PSM-SSMS-Dispatcher.au3 /out PSM-SSMS-Dispatcher.exe /x86
```

Requirements:

- **x86** output (`#AutoIt3Wrapper_UseX64=n`)
- No password material baked into the binary
- Version the EXE name when you break compatibility (`PSM-SSMS-Dispatcher-v2.exe`) and update PVWA + AppLocker together

## Local test (Generic Client Driver)

1. Configure `test/PSMGenericClientDriver.xml` with lab values.
2. Run via CyberArk’s Generic Client Driver as documented for Universal Connectors.
3. Confirm: window appears, fields fill, no password in logs, process stays up after SendPID simulation.

## Deploy to PSM

On each PSM node:

1. Install thick client silently (same path everywhere).
2. Copy `PSM-*-Dispatcher.exe` → `C:\Program Files (x86)\CyberArk\PSM\Components\`.
3. Update AppLocker (`applocker/ALLOWLIST.md`).
4. Create/update PVWA Connection Component (`pvwa/CONNECTION-COMPONENTS.md`).
5. Link component on the platform.
6. Smoke-test Connect from PVWA with a lab account.
7. Review PSM logs under the Components log folder for dispatcher trace lines.

## Rollout tips

- Pilot on one PSM in a pool before fleet-wide copy.
- Keep the `.au3` source in source control; deploy only compiled EXE.
- When the vendor UI changes (SSMS major version, CMOD upgrade), re-capture control IDs before production upgrade.
