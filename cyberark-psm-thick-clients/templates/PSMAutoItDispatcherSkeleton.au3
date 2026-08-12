#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2) ; partial match — tighten to 3 after Au3Info validation

;============================================================
; PSM AutoIt Dispatcher Skeleton (thick client)
; Areas marked CHANGE_ME must be adapted per application.
;============================================================
#include "..\shared\PSMGenericClientWrapper.au3"
#include "..\shared\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "GenericThickClient" ; CHANGE_ME
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $TargetPort
Global $TargetDomain
Global $ConnectionClientPID = 0

; CHANGE_ME — absolute path on the PSM server
Global Const $CLIENT_EXECUTABLE = "C:\Program Files\Vendor\App\app.exe"

; CHANGE_ME — window / control identifiers from AutoIt Window Info (Au3Info)
Global Const $LOGIN_WINDOW_TITLE = "Login"
Global Const $CTRL_ADDRESS = "[CLASS:Edit; INSTANCE:1]"
Global Const $CTRL_USERNAME = "[CLASS:Edit; INSTANCE:2]"
Global Const $CTRL_PASSWORD = "[CLASS:Edit; INSTANCE:3]"
Global Const $CTRL_OK = "[CLASS:Button; INSTANCE:1]"

Exit Main()

Func Main()
	ToolTip("Initializing...")
	If PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	LogWrite("Dispatcher Utils initialized")
	FetchSessionProperties()

	If PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	ToolTip("Starting " & $DISPATCHER_NAME & "...")
	$ConnectionClientPID = Run('"' & $CLIENT_EXECUTABLE & '"')
	If $ConnectionClientPID = 0 Then
		Error(StringFormat("Failed to start [%s]", $CLIENT_EXECUTABLE))
	EndIf

	HandleLogin()

	; SendPID AFTER successful login (CyberArk blocks input until this call)
	If PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	LogWrite("Login complete — terminating dispatcher wrapper")
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLogin() ; CHANGE_ME
	LogWrite("Waiting for login window")
	If TC_WaitWindow($LOGIN_WINDOW_TITLE) = 0 Then
		Error("Login window did not appear: " & $LOGIN_WINDOW_TITLE)
	EndIf

	Local $sUser = TC_FormatUser($TargetUsername, $TargetDomain)

	If StringLen($TargetAddress) > 0 Then
		If Not TC_SetControlText($LOGIN_WINDOW_TITLE, "", $CTRL_ADDRESS, $TargetAddress) Then
			Error("Failed to set address control")
		EndIf
	EndIf

	If Not TC_SetControlText($LOGIN_WINDOW_TITLE, "", $CTRL_USERNAME, $sUser) Then
		Error("Failed to set username control")
	EndIf

	If Not TC_SendToControl($LOGIN_WINDOW_TITLE, "", $CTRL_PASSWORD, $TargetPassword, True) Then
		Error("Failed to set password control")
	EndIf

	If Not TC_Click($LOGIN_WINDOW_TITLE, "", $CTRL_OK) Then
		Error("Failed to click OK/Connect")
	EndIf

	LogWrite("Login actions submitted")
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
	TC_GetOptionalProperty("Port", $TargetPort, "")
	TC_GetOptionalProperty("LogonDomain", $TargetDomain, "")
	If $TargetDomain = "" Then
		TC_GetOptionalProperty("PSMRemoteMachine", $TargetDomain, "")
	EndIf
EndFunc

Func Error($ErrorMessage, $Code = -1)
	If PSMGenericClient_IsInitialized() Then
		LogWrite($ErrorMessage, $LOG_LEVEL_ERROR)
		PSMGenericClient_Term()
	EndIf
	MsgBox(BitOR(16, 262144), $ERROR_MESSAGE_TITLE, $ErrorMessage)
	If $ConnectionClientPID <> 0 Then
		ProcessClose($ConnectionClientPID)
		$ConnectionClientPID = 0
	EndIf
	Exit $Code
EndFunc

Func LogWrite($sMessage, $LogLevel = $LOG_LEVEL_TRACE)
	Return PSMGenericClient_LogWrite($LOG_MESSAGE_PREFIX & $sMessage, $LogLevel)
EndFunc
