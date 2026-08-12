#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2) ; partial match — tighten to 3 after Au3Info validation

;============================================================
; PSM Generic Thick Client Dispatcher
; Template for any Win32 / WinForms / WPF login dialog.
; Replace CHANGE_ME markers after capturing controls with Au3Info.
;============================================================
#include "..\shared\PSMGenericClientWrapper.au3"
#include "..\shared\ThickClientHelpers.au3"

Global Const $DISPATCHER_NAME = "GenericThickClient" ; CHANGE_ME
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

; CHANGE_ME: absolute path on PSM servers
Global Const $CLIENT_EXECUTABLE = "C:\Program Files\Vendor\App\App.exe"

; CHANGE_ME: window / control identifiers from Au3Info
Global Const $LOGIN_WINDOW_TITLE = "Login"
Global Const $CTRL_USERNAME = "[NAME:txtUser]"      ; or "[CLASS:Edit; INSTANCE:1]"
Global Const $CTRL_PASSWORD = "[NAME:txtPassword]"  ; or "[CLASS:Edit; INSTANCE:2]"
Global Const $CTRL_CONNECT = "[NAME:btnConnect]"    ; or "[CLASS:Button; INSTANCE:1]"

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $ConnectionClientPID = 0

Exit Main()

Func Main()
	ToolTip("Initializing...")
	If PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	LogWrite("initialized")
	FetchSessionProperties()

	If PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	ToolTip("Starting " & $DISPATCHER_NAME & "...")
	; Prefer launching with address on CLI when the app supports it
	Local $cmd = TC_Quote($CLIENT_EXECUTABLE)
	; $cmd &= " " & TC_Quote($TargetAddress) ; CHANGE_ME if supported

	$ConnectionClientPID = Run($cmd, "", @SW_SHOW)
	If $ConnectionClientPID = 0 Then
		Error(StringFormat("Failed to start [%s]", $CLIENT_EXECUTABLE))
	EndIf

	If PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	HandleLogin()

	TC_ClearSecret($TargetPassword)
	LogWrite("login automation finished")
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLogin()
	TC_WaitWindow($LOGIN_WINDOW_TITLE, 45)
	TC_SetControlText($LOGIN_WINDOW_TITLE, $CTRL_USERNAME, $TargetUsername)
	TC_SetControlText($LOGIN_WINDOW_TITLE, $CTRL_PASSWORD, $TargetPassword)
	; Optional: server/address field
	; TC_SetControlText($LOGIN_WINDOW_TITLE, "[NAME:txtServer]", $TargetAddress)
	TC_Click($LOGIN_WINDOW_TITLE, $CTRL_CONNECT)
EndFunc

Func FetchSessionProperties()
	If PSMGenericClient_GetSessionProperty("Username", $TargetUsername) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
	If PSMGenericClient_GetSessionProperty("Password", $TargetPassword) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
	If PSMGenericClient_GetSessionProperty("Address", $TargetAddress) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
EndFunc

Func Error($ErrorMessage, $Code = -1)
	If PSMGenericClient_IsInitialized() Then
		LogWrite($ErrorMessage, True)
		PSMGenericClient_Term()
	EndIf
	MsgBox(BitOR(0, 16, 262144), $ERROR_MESSAGE_TITLE, $ErrorMessage)
	If $ConnectionClientPID <> 0 Then
		ProcessClose($ConnectionClientPID)
		$ConnectionClientPID = 0
	EndIf
	Exit $Code
EndFunc

Func LogWrite($sMessage, $LogLevel = $LOG_LEVEL_TRACE)
	Return PSMGenericClient_LogWrite($LOG_MESSAGE_PREFIX & $sMessage, $LogLevel)
EndFunc
