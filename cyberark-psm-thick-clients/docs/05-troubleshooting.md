# Troubleshooting

| Symptom | Likely cause | Action |
|---|---|---|
| Dispatcher MsgBox: Init failed | Missing / wrong `PSMDispatcherUtils.dll` or bitness | Copy DLL from same PAM version; match x86/x64 |
| Client not found | Path constants wrong | Fix candidates; install app on PSM |
| Login window timeout | Title mismatch / slow start | Au3Info titles; raise timeout; partial title match |
| Password not accepted | Wrong control / Send vs ControlSetText | Recapture ClassNN; try SecureType fallback |
| Session ends immediately | SendPID missing / wrong PID / app spawned child | Send PID of long-lived UI process; may need to wait for child |
| Works in driver, fails via PVWA | Property names / platform mapping | Compare driver XML props vs account properties |
| Breaks after app upgrade | Control IDs changed | Re-run Window Info; bump dispatcher version |
| Certificate / security prompt hangs | Extra dialog not handled | Add accept branch (see SSMS/MSTSC samples) |
| Recording blank | Wrong process / app uses GPU overlay | Confirm PID; check PSM app locker / recording settings |

## Log locations

PSM component / dispatcher logs are under the PSM logs folders for your version (often under `PSM\Logs` or component log path from `PSMComponentsLogFolder`). Search for your `$LOG_PREFIX` string (`ThickClient-SSMS`, etc.).

## Debug tips

1. Temporarily add `TC_Log` around each UI step.  
2. Do **not** log password values.  
3. Test interactively on the PSM image with the same Windows theme / DPI used in production.  
4. Disable competing overlays (endpoint tools) that steal focus during Send().
