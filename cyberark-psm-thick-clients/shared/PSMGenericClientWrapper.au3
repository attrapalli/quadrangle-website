;===============================================================================
; PSMGenericClientWrapper.au3 — PLACEHOLDER ONLY
;
; DO NOT invent or modify the real CyberArk wrapper in production.
; Copy the official file from your PSM server:
;
;   C:\Program Files (x86)\CyberArk\PSM\Components\PSMGenericClientWrapper.au3
;
; Also copy PSMDispatcherUtils.dll from the same folder (or Components\x64).
;
; This stub documents the API surface used by the sample connectors so the
; scripts are readable offline. Replace this file with CyberArk's original
; before compiling for PSM.
;===============================================================================

#include-once

Global Const $PSM_ERROR_SUCCESS = 0
Global Const $LOG_LEVEL_TRACE = 0
Global Const $LOG_LEVEL_ERROR = 1

; --- Documented API (implemented by official wrapper + PSMDispatcherUtils.dll) ---
;
; PSMGenericClient_Init()
; PSMGenericClient_Term()
; PSMGenericClient_IsInitialized()
; PSMGenericClient_GetSessionProperty($sName, ByRef $sValue)
; PSMGenericClient_MapTSDrives()
; PSMGenericClient_SendPID($iPID)
; PSMGenericClient_LogWrite($sMessage, $iLogLevel = $LOG_LEVEL_TRACE)
; PSMGenericClient_PSMGetLastErrorString()
;
; Common session property names:
;   Username, Password, Address, LogonDomain, Port, Database,
;   PSMRemoteMachine, ConnectionComponent, TicketingInfo (env-specific)

Func PSMGenericClient_Init()
	; STUB — replace with official wrapper
	Return $PSM_ERROR_SUCCESS
EndFunc

Func PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func PSMGenericClient_IsInitialized()
	Return True
EndFunc

Func PSMGenericClient_GetSessionProperty($sName, ByRef $sValue)
	$sValue = EnvGet("PSM_TEST_" & StringUpper($sName))
	If $sValue = "" Then
		Return 1
	EndIf
	Return $PSM_ERROR_SUCCESS
EndFunc

Func PSMGenericClient_MapTSDrives()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func PSMGenericClient_SendPID($iPID)
	#forceref $iPID
	Return $PSM_ERROR_SUCCESS
EndFunc

Func PSMGenericClient_LogWrite($sMessage, $iLogLevel = $LOG_LEVEL_TRACE)
	#forceref $iLogLevel
	ConsoleWrite($sMessage & @CRLF)
	Return $PSM_ERROR_SUCCESS
EndFunc

Func PSMGenericClient_PSMGetLastErrorString()
	Return "PSMGenericClientWrapper stub in use — replace with CyberArk official file"
EndFunc
