;============================================================
; PSMGenericClientWrapper.au3 — PLACEHOLDER NOTICE
;
; Copy the real file from your PSM installation:
;   C:\Program Files (x86)\CyberArk\PSM\Components\PSMGenericClientWrapper.au3
;
; Also copy the matching DLL:
;   PSM\Components\PSMDispatcherUtils.dll        (x86)
;   PSM\Components\x64\PSMDispatcherUtils.dll    (x64)
;
; Do NOT modify the official wrapper.
;============================================================

; Expected public API used by connectors in this kit:
;   PSMGenericClient_Init()
;   PSMGenericClient_Term()
;   PSMGenericClient_IsInitialized()
;   PSMGenericClient_MapTSDrives()
;   PSMGenericClient_SendPID($iPID)
;   PSMGenericClient_GetSessionProperty($sName, ByRef $sValue)
;   PSMGenericClient_LogWrite($sMessage, $iLevel = $LOG_LEVEL_TRACE)
;   PSMGenericClient_PSMGetLastErrorString()
;   Constants: $PSM_ERROR_SUCCESS, $LOG_LEVEL_TRACE, …
