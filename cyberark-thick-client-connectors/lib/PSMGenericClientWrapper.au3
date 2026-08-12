;============================================================
; PLACEHOLDER — copy real file from PSM Components
;
; Source: C:\Program Files (x86)\CyberArk\PSM\Components\PSMGenericClientWrapper.au3
;
; This stub exists so repository layout and #include paths are clear.
; Connectors will not run until the real CyberArk wrapper + DLL are present.
;============================================================

#include-once

Global Const $PSM_ERROR_SUCCESS = 0
Global Const $LOG_LEVEL_TRACE = 0
Global Const $LOG_LEVEL_ERROR = 1

Func PSMGenericClient_Init()
	ConsoleWrite("ERROR: Replace lib/PSMGenericClientWrapper.au3 with the CyberArk-supplied file." & @CRLF)
	Return -1
EndFunc

Func PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func PSMGenericClient_IsInitialized()
	Return False
EndFunc

Func PSMGenericClient_MapTSDrives()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func PSMGenericClient_SendPID($Pid)
	Return $PSM_ERROR_SUCCESS
EndFunc

Func PSMGenericClient_GetSessionProperty($Name, ByRef $Value)
	$Value = ""
	Return -1
EndFunc

Func PSMGenericClient_LogWrite($Message, $Level = $LOG_LEVEL_TRACE)
	ConsoleWrite($Message & @CRLF)
	Return $PSM_ERROR_SUCCESS
EndFunc

Func PSMGenericClient_PSMGetLastErrorString()
	Return "PSMGenericClientWrapper.au3 stub in use — copy the real file from PSM Components"
EndFunc
