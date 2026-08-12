#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Dispatcher — Generic thick client template
; Copy this folder for any new Win32/WPF/Java Swing client.
;============================================================
#include "PSMGenericClientWrapper.au3"
#include "CommonHelpers.au3"

Global Const $DISPATCHER_NAME = "GenericThickClient" ; CHANGE_ME
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error message"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $ConnectionClientPID = 0

Global $CLIENT_EXECUTABLE = "C:\Program Files\Vendor\App\app.exe" ; CHANGE_ME
Global $CLIENT_ARGS = "" ; optional static args; Address/User/Pass injected below as needed
Global Const $LOGIN_WINDOW_TITLE = "Login" ; CHANGE_ME
Global Const $WINDOW_TIMEOUT_SEC = 30

; CHANGE_ME — replace with Window Info results
Global Const $CTRL_USER = "[NAME:username]"
Global Const $CTRL_PASS = "[NAME:password]"
Global Const $CTRL_HOST = "[NAME:server]"
Global Const $CTRL_OK = "[NAME:ok]"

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

	LogWrite("starting client")
	ToolTip("Starting " & $DISPATCHER_NAME & "...")
	$ConnectionClientPID = Run(BuildClientCommand($CLIENT_EXECUTABLE, $CLIENT_ARGS))
	If ($ConnectionClientPID == 0) Then
		Error(StringFormat("Failed to execute [%s]", $CLIENT_EXECUTABLE))
	EndIf

	If (PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	HandleLogin()

	LogWrite("dispatcher complete")
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLogin()
	WaitForWindow($LOGIN_WINDOW_TITLE, $WINDOW_TIMEOUT_SEC)

	SetControlTextReliable($LOGIN_WINDOW_TITLE, "", $CTRL_HOST, $TargetAddress)
	SetControlTextReliable($LOGIN_WINDOW_TITLE, "", $CTRL_USER, $TargetUsername)
	SetControlTextReliable($LOGIN_WINDOW_TITLE, "", $CTRL_PASS, $TargetPassword)

	WinActivate($LOGIN_WINDOW_TITLE)
	If Not ControlClick($LOGIN_WINDOW_TITLE, "", $CTRL_OK) Then
		Send("{ENTER}")
	EndIf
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
	GetOptionalSessionProperty("ClientArgs", $CLIENT_ARGS)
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
