#AutoIt3Wrapper_UseX64=n
#AutoIt3Wrapper_OutFile=PSM-ThickClient-Generic.exe
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2) ; partial match — tighten to 3 for production when titles are stable

;============================================================
; PSM Thick Client — Generic Dispatcher Template
; Copy this file for any new proprietary desktop client.
; Requires (from PSM Components folder):
;   - PSMGenericClientWrapper.au3
;   - PSMDispatcherUtils.dll (runtime / package)
;============================================================

#include "..\PSMGenericClientWrapper.au3"
#include "..\..\lib\ThickClientCommon.au3"

;=======================================
; CHANGE_ME — connector identity
;=======================================
Global Const $DISPATCHER_NAME = "ThickClient-Generic"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " error"
Global Const $LOG_PREFIX = $DISPATCHER_NAME

; Pipe-separated candidate paths (first existing wins)
Global Const $CLIENT_PATH_CANDIDATES = "C:\Program Files\Vendor\App\App.exe|C:\Program Files (x86)\Vendor\App\App.exe"

; Optional command-line template. Prefer NOT putting {Password} on CLI.
; Tokens: {Address} {Username} {Port}
Global Const $CLIENT_CMD_TEMPLATE = '"{ClientPath}" /server:{Address} /user:{Username}'

; Login UI (use AutoIt Window Info tool to capture these)
Global Const $LOGIN_WINDOW_TITLE = "Login"          ; CHANGE_ME
Global Const $LOGIN_WINDOW_TEXT = ""                ; CHANGE_ME optional
Global Const $CTRL_USERNAME = "Edit1"               ; CHANGE_ME
Global Const $CTRL_PASSWORD = "Edit2"               ; CHANGE_ME
Global Const $CTRL_SERVER = ""                      ; CHANGE_ME or leave empty
Global Const $CTRL_OK = "Button1"                   ; CHANGE_ME

Global $TargetUsername = ""
Global $TargetPassword = ""
Global $TargetAddress = ""
Global $TargetPort = ""
Global $ConnectionClientPID = 0

Exit Main()

Func Main()
	ToolTip("Initializing " & $DISPATCHER_NAME & "...")
	If (PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS) Then
		TC_FailSimple(PSMGenericClient_PSMGetLastErrorString(), $ERROR_MESSAGE_TITLE)
	EndIf
	TC_Log($LOG_PREFIX, "Dispatcher utils initialized")

	FetchSessionProperties()

	If (PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS) Then
		TC_Fail("MapTSDrives failed: " & PSMGenericClient_PSMGetLastErrorString(), $ConnectionClientPID, $ERROR_MESSAGE_TITLE)
	EndIf

	Local $clientPath = TC_ResolveClientPath($CLIENT_PATH_CANDIDATES)
	If $clientPath = "" Then
		TC_FailSimple("Client executable not found. Checked: " & $CLIENT_PATH_CANDIDATES, $ERROR_MESSAGE_TITLE)
	EndIf

	Local $cmd = $CLIENT_CMD_TEMPLATE
	$cmd = StringReplace($cmd, "{ClientPath}", $clientPath)
	$cmd = TC_BuildCommandLine($cmd, $TargetAddress, $TargetUsername, $TargetPort)

	ToolTip("Starting " & $DISPATCHER_NAME & "...")
	TC_LaunchAndRegister($cmd, $ConnectionClientPID, $LOG_PREFIX)

	If Not HandleLogin() Then
		TC_Fail("Login automation failed for " & $LOGIN_WINDOW_TITLE, $ConnectionClientPID, $ERROR_MESSAGE_TITLE)
	EndIf

	TC_ClearSecret($TargetPassword)
	Sleep($TC_PostLoginSettleMs)

	TC_Log($LOG_PREFIX, "Login sequence complete — terminating dispatcher wrapper")
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func FetchSessionProperties()
	TC_RequireProperty("Username", $TargetUsername, $LOG_PREFIX)
	TC_RequireProperty("Password", $TargetPassword, $LOG_PREFIX)
	TC_RequireProperty("Address", $TargetAddress, $LOG_PREFIX)
	TC_TryProperty("Port", $TargetPort)
EndFunc

Func HandleLogin()
	TC_Log($LOG_PREFIX, "Waiting for login window: " & $LOGIN_WINDOW_TITLE)
	Local $hWnd = TC_WaitWindow($LOGIN_WINDOW_TITLE, $LOGIN_WINDOW_TEXT)
	If $hWnd = 0 Then
		TC_Log($LOG_PREFIX, "Login window not found", $LOG_LEVEL_ERROR)
		Return False
	EndIf

	If $CTRL_SERVER <> "" Then
		If Not TC_SetControlText($LOGIN_WINDOW_TITLE, $LOGIN_WINDOW_TEXT, $CTRL_SERVER, $TargetAddress) Then
			TC_Log($LOG_PREFIX, "Failed to set server control", $LOG_LEVEL_ERROR)
			Return False
		EndIf
	EndIf

	If Not TC_SetControlText($LOGIN_WINDOW_TITLE, $LOGIN_WINDOW_TEXT, $CTRL_USERNAME, $TargetUsername) Then
		TC_Log($LOG_PREFIX, "Failed to set username control", $LOG_LEVEL_ERROR)
		Return False
	EndIf

	If Not TC_SetControlText($LOGIN_WINDOW_TITLE, $LOGIN_WINDOW_TEXT, $CTRL_PASSWORD, $TargetPassword) Then
		; Fallback for owner-drawn / nonstandard password boxes
		TC_Log($LOG_PREFIX, "ControlSetText failed for password — falling back to SecureType")
		ControlFocus($LOGIN_WINDOW_TITLE, $LOGIN_WINDOW_TEXT, $CTRL_PASSWORD)
		TC_SecureType($hWnd, $TargetPassword, True)
	EndIf

	If Not TC_ClickControl($LOGIN_WINDOW_TITLE, $LOGIN_WINDOW_TEXT, $CTRL_OK) Then
		TC_Log($LOG_PREFIX, "OK click failed — sending ENTER")
		Send("{ENTER}")
	EndIf

	Return True
EndFunc
