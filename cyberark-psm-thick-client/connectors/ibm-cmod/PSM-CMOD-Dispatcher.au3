#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Dispatcher — IBM Content Manager OnDemand (CMOD) client
;
; Preferred: CLI auth  arsw32.exe /S server /U user /P password
; Fallback:  UI automation of "Logon to a Server" dialog
;
; Set Client Specific AuthMode = CLI | UI
;============================================================
#include "PSMGenericClientWrapper.au3"
#include "CommonHelpers.au3"

Global Const $DISPATCHER_NAME = "IBM-CMOD"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error message"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $ConnectionClientPID = 0

; CHANGE_ME — typical OnDemand Windows client path
Global $CLIENT_EXECUTABLE = "C:\Program Files\IBM\OnDemand Client\V10.5\arsw32.exe"
Global $AUTH_MODE = "CLI" ; CLI | UI
Global Const $LOGON_WINDOW_TITLE = "Logon to a Server"
Global Const $WINDOW_TIMEOUT_SEC = 45

; UI control placeholders — CHANGE_ME with Window Info if using AuthMode=UI
Global Const $CTRL_SERVER = "[CLASSNN:ComboBox1]"
Global Const $CTRL_USER = "[CLASSNN:Edit1]"
Global Const $CTRL_PASS = "[CLASSNN:Edit2]"
Global Const $CTRL_OK = "[CLASSNN:Button1]"

Exit Main()

Func Main()
	ToolTip("Initializing...")
	If (PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	LogWrite("initialized")
	FetchSessionProperties()

	If (PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	If StringUpper($AUTH_MODE) = "CLI" Then
		LaunchWithCli()
	Else
		LaunchWithUi()
	EndIf

	LogWrite("dispatcher complete")
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func LaunchWithCli()
	; OnDemand client CLI: /S server /U user /P password
	; Password appears on the process cmdline briefly — acceptable inside PSM isolation,
	; but prefer short-lived sessions and hardened PSM hosts.
	Local $sArgs = "/S " & QuoteCmdArg($TargetAddress) & _
		" /U " & QuoteCmdArg($TargetUsername) & _
		" /P " & QuoteCmdArg($TargetPassword)

	LogWrite("starting CMOD via CLI (password not logged)")
	ToolTip("Starting IBM CMOD...")
	$ConnectionClientPID = Run(BuildClientCommand($CLIENT_EXECUTABLE, $sArgs))
	If ($ConnectionClientPID == 0) Then
		Error(StringFormat("Failed to execute [%s]", $CLIENT_EXECUTABLE))
	EndIf

	If (PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
EndFunc

Func LaunchWithUi()
	LogWrite("starting CMOD for UI login")
	ToolTip("Starting IBM CMOD...")
	$ConnectionClientPID = Run(BuildClientCommand($CLIENT_EXECUTABLE))
	If ($ConnectionClientPID == 0) Then
		Error(StringFormat("Failed to execute [%s]", $CLIENT_EXECUTABLE))
	EndIf

	If (PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	WaitForWindow($LOGON_WINDOW_TITLE, $WINDOW_TIMEOUT_SEC, "CMOD Logon dialog did not appear")

	; Server list may already contain the name — set/select Address
	ControlCommand($LOGON_WINDOW_TITLE, "", $CTRL_SERVER, "SelectString", $TargetAddress)
	If @error Then
		SetControlTextReliable($LOGON_WINDOW_TITLE, "", $CTRL_SERVER, $TargetAddress)
	EndIf

	SetControlTextReliable($LOGON_WINDOW_TITLE, "", $CTRL_USER, $TargetUsername)
	SetControlTextReliable($LOGON_WINDOW_TITLE, "", $CTRL_PASS, $TargetPassword)

	WinActivate($LOGON_WINDOW_TITLE)
	If Not ControlClick($LOGON_WINDOW_TITLE, "", $CTRL_OK) Then
		Send("{ENTER}")
	EndIf

	LogWrite("CMOD Logon submitted")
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

	GetOptionalSessionProperty("ClientExecutable", $CLIENT_EXECUTABLE)
	GetOptionalSessionProperty("AuthMode", $AUTH_MODE)
EndFunc

Func Error($ErrorMessage, $Code = -1)
	If (PSMGenericClient_IsInitialized()) Then
		LogWrite($ErrorMessage, True)
		PSMGenericClient_Term()
	EndIf
	MsgBox(BitOR(0, 16, 262144), $ERROR_MESSAGE_TITLE, $ErrorMessage)
	If ($ConnectionClientPID <> 0) Then
		ProcessClose($ConnectionClientPID)
		$ConnectionClientPID = 0
	EndIf
	Exit $Code
EndFunc

Func LogWrite($sMessage, $LogLevel = $LOG_LEVEL_TRACE)
	Return PSMGenericClient_LogWrite($LOG_MESSAGE_PREFIX & $sMessage, $LogLevel)
EndFunc
