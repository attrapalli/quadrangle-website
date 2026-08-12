# New thick-client connector checklist

Use this when adding **any** new client (beyond MSTSC / SSMS / CMOD).

## Discovery

- [ ] Confirm no suitable OOB CyberArk CC exists  
- [ ] Identify EXE path(s) and silent install method for PSM image  
- [ ] Document login sequence (screenshots)  
- [ ] Capture Au3Info titles + controls  

## Build

- [ ] Copy `connectors/generic/PSM-ThickClient-Generic.au3`  
- [ ] Rename dispatcher + `$DISPATCHER_NAME`  
- [ ] Include real `PSMGenericClientWrapper.au3`  
- [ ] Implement `HandleLogin()` only — keep Main() structure  
- [ ] Add `packages/package.<app>.json`  
- [ ] Add `pvwa-config/<APP>-ConnectionComponent.md`  

## Test

- [ ] Generic Client Driver success  
- [ ] Compiled EXE success  
- [ ] PVWA end-to-end on lab PSM  
- [ ] Recording / termination validated  
- [ ] Failure paths (bad password, down server) show clear errors  

## Release

- [ ] Version note: app build + dispatcher build  
- [ ] Deploy to all PSM nodes  
- [ ] Platform + permissions updated  
- [ ] Rollback EXE retained  
