#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 3) ; EXACT_MATCH by default

;============================================================
; PSM AutoIt Dispatcher Skeleton (thick client)
; Areas marked CHANGE_ME must be customized per application.
;============================================================
#include "PSMGenericClientWrapper.au3"
; Optionally: #include "CommonHelpers.au3"

;=======================================
; Consts & Globals
;=======================================
Global Const $DISPATCHER_NAME = "GenericThickClient" ; CHANGE_ME
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error message"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $ConnectionClientPID = 0

Global Const $CLIENT_EXECUTABLE = "C:\path\to\client.exe" ; CHANGE_ME
Global Const $LOGIN_WINDOW_TITLE = "Login" ; CHANGE_ME
Global Const $WINDOW_TIMEOUT_SEC = 30

;=======================================
; Code
;=======================================
Exit Main()

Func Main()
	ToolTip("Initializing...")
	If (PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	LogWrite("successfully initialized Dispatcher Utils Wrapper")
	FetchSessionProperties()

	LogWrite("mapping local drives")
	If (PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	LogWrite("starting client application")
	ToolTip("Starting " & $DISPATCHER_NAME & "...")
	$ConnectionClientPID = Run('"' & $CLIENT_EXECUTABLE & '"')
	If ($ConnectionClientPID == 0) Then
		Error(StringFormat("Failed to execute process [%s]", $CLIENT_EXECUTABLE, @error))
	EndIf

	LogWrite("sending PID to PSM")
	If (PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	; ------------------
	; Handle login here!  CHANGE_ME
	; Example:
	;   WinWait($LOGIN_WINDOW_TITLE, "", $WINDOW_TIMEOUT_SEC)
	;   ControlSetText($LOGIN_WINDOW_TITLE, "", "[NAME:user]", $TargetUsername)
	;   ControlSetText($LOGIN_WINDOW_TITLE, "", "[NAME:pass]", $TargetPassword)
	;   ControlClick($LOGIN_WINDOW_TITLE, "", "[NAME:ok]")
	; ------------------

	LogWrite("Terminating Dispatcher Utils Wrapper")
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func Error($ErrorMessage, $Code = -1)
	If (PSMGenericClient_IsInitialized()) Then
		LogWrite($ErrorMessage, True)
		PSMGenericClient_Term()
	EndIf

	Local $MessageFlags = BitOR(0, 16, 262144)
	MsgBox($MessageFlags, $ERROR_MESSAGE_TITLE, $ErrorMessage)

	If ($ConnectionClientPID <> 0) Then
		ProcessClose($ConnectionClientPID)
		$ConnectionClientPID = 0
	EndIf

	Exit $Code
EndFunc

Func LogWrite($sMessage, $LogLevel = $LOG_LEVEL_TRACE)
	Return PSMGenericClient_LogWrite($LOG_MESSAGE_PREFIX & $sMessage, $LogLevel)
EndFunc

Func FetchSessionProperties()
	If (PSMGenericClient_GetSessionProperty("Username", $TargetUsername) <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
	If (PSMGenericClient_GetSessionProperty("Password", $TargetPassword) <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
	If (PSMGenericClient_GetSessionProperty("Address", $TargetAddress) <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
EndFunc
