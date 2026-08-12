# Deploy & harden

## Package contents (typical)

| File | Purpose |
|---|---|
| `PSM-ThickClient-<APP>.exe` | Compiled dispatcher |
| `PSMDispatcherUtils.dll` | PSM Universal Connector API runtime |
| `package.json` | Package metadata (see `../packages`) |

Place artifacts on **all PSM servers** under the Components folder (or import using your PAM version’s Universal Connector packaging flow).

## Hardening checklist

- [ ] Compiled EXE only on PSM (no AutoIt compiler on production if avoidable)  
- [ ] Thick client installed silently; license accepted; no first-run wizards  
- [ ] App updates controlled — UI automation breaks on control changes  
- [ ] Password never written to logs or `.rdp` / config files on disk  
- [ ] Dispatcher MsgBox only on hard failures  
- [ ] Run as the PSM remote user context expected by your architecture  
- [ ] Antivirus exclusions only if vendor-required; prefer allowlisting the Components path  
- [ ] Session isolation / recording validated after each app upgrade  

## Farm rollout

1. Lab PSM → 2. Canary PSM → 3. Remaining PSM nodes  
4. Document exact thick-client version + dispatcher version together  
5. Keep previous EXE for rollback (`PSM-ThickClient-SSMS.exe.bak`)
