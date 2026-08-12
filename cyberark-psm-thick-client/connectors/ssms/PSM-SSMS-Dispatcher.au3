#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Dispatcher — SQL Server Management Studio (SSMS)
; Automates the "Connect to Server" dialog (SQL authentication).
;
; Tested pattern: SSMS 18/19 — ALWAYS re-spy controls after upgrades.
;============================================================
#include "PSMGenericClientWrapper.au3"
#include "CommonHelpers.au3"

Global Const $DISPATCHER_NAME = "SSMS"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error message"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $ConnectionClientPID = 0

; CHANGE_ME — set to your PSM-installed SSMS path (or override via ClientExecutable)
Global $CLIENT_EXECUTABLE = "C:\Program Files (x86)\Microsoft SQL Server Management Studio 19\Common7\IDE\Ssms.exe"
Global $AUTH_MODE = "SQL" ; SQL | WINDOWS
Global Const $CONNECT_WINDOW_TITLE = "Connect to Server"
Global Const $WINDOW_TIMEOUT_SEC = 45

; Control identifiers — CHANGE_ME after Window Info validation
Global Const $CTRL_SERVER = "[NAME:serverInstance]"
Global Const $CTRL_AUTH = "[NAME:comboBoxAuthentication]"
Global Const $CTRL_USER = "[NAME:userName]"
Global Const $CTRL_PASS = "[NAME:password]"
Global Const $CTRL_CONNECT = "[NAME:connect]"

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

	LogWrite("starting SSMS")
	ToolTip("Starting SSMS...")
	$ConnectionClientPID = Run(BuildClientCommand($CLIENT_EXECUTABLE))
	If ($ConnectionClientPID == 0) Then
		Error(StringFormat("Failed to execute [%s]", $CLIENT_EXECUTABLE))
	EndIf

	If (PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	HandleConnectDialog()

	LogWrite("dispatcher complete")
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleConnectDialog()
	WaitForWindow($CONNECT_WINDOW_TITLE, $WINDOW_TIMEOUT_SEC, "SSMS Connect dialog did not appear")

	; Server / instance
	SetControlTextReliable($CONNECT_WINDOW_TITLE, "", $CTRL_SERVER, $TargetAddress)
	Sleep(200)

	If StringUpper($AUTH_MODE) = "SQL" Then
		; Select SQL Server Authentication — control behavior varies by SSMS version
		ControlFocus($CONNECT_WINDOW_TITLE, "", $CTRL_AUTH)
		ControlSend($CONNECT_WINDOW_TITLE, "", $CTRL_AUTH, "{HOME}")
		; Often two down-arrows lands on SQL Server Authentication; adjust if needed
		ControlSend($CONNECT_WINDOW_TITLE, "", $CTRL_AUTH, "{DOWN}{DOWN}")
		Sleep(200)

		SetControlTextReliable($CONNECT_WINDOW_TITLE, "", $CTRL_USER, $TargetUsername)
		SetControlTextReliable($CONNECT_WINDOW_TITLE, "", $CTRL_PASS, $TargetPassword)
	Else
		LogWrite("WINDOWS auth selected — leaving integrated security controls default")
	EndIf

	WinActivate($CONNECT_WINDOW_TITLE)
	If Not ControlClick($CONNECT_WINDOW_TITLE, "", $CTRL_CONNECT) Then
		Send("{ENTER}")
	EndIf

	LogWrite("Connect submitted")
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
	GetOptionalSessionProperty("Authentication", $AUTH_MODE)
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
