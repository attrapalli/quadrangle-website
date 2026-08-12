#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Universal Connector — Microsoft SQL Server Management Studio (SSMS)
;
; Validate every CLASSNN / title with Au3Info on YOUR SSMS build
; (18.x / 19.x / 20.x dialogs differ). Paths below are common defaults.
;============================================================
#include "..\..\shared\PSMGenericClientWrapper.au3"
#include "..\..\shared\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "SSMS"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $TargetDatabase
Global $TargetAuthMode ; "SQL" or "Windows" via optional Client Specific / property
Global $ConnectionClientPID = 0

; CHANGE_ME — install path on PSM Jump / PSM server
Global Const $CLIENT_EXECUTABLE = "C:\Program Files (x86)\Microsoft SQL Server Management Studio 19\Common7\IDE\Ssms.exe"

; Connect dialog — verify with Au3Info
Global Const $CONNECT_TITLE = "Connect to Server"
Global Const $CTRL_SERVER_NAME = "[NAME:serverComboBox]" ; fallback: [CLASS:Edit; INSTANCE:1]
Global Const $CTRL_AUTH_COMBO = "[NAME:comboBoxAuthentication]"
Global Const $CTRL_LOGIN = "[NAME:userNameComboBox]"
Global Const $CTRL_PASSWORD = "[NAME:passwordTextBox]"
Global Const $CTRL_CONNECT = "[NAME:connect]"

Exit Main()

Func Main()
	ToolTip("Initializing SSMS connector...")
	If PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	LogWrite("initialized")
	FetchSessionProperties()

	If PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	Local $sCmd = '"' & $CLIENT_EXECUTABLE & '"'
	; Optional: open Object Explorer connect dialog immediately
	; $sCmd &= ' -S ' & $TargetAddress

	ToolTip("Starting SSMS...")
	$ConnectionClientPID = Run($sCmd)
	If $ConnectionClientPID = 0 Then
		Error("Failed to launch SSMS: " & $CLIENT_EXECUTABLE)
	EndIf

	HandleSSMSLogin()

	If PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleSSMSLogin()
	LogWrite("Waiting for Connect to Server dialog")
	If TC_WaitWindow($CONNECT_TITLE) = 0 Then
		Error("SSMS connect dialog not found. Confirm SSMS version / titles with Au3Info.")
	EndIf

	; Server name
	If Not TC_SetControlText($CONNECT_TITLE, "", $CTRL_SERVER_NAME, $TargetAddress) Then
		; Fallback classic Edit instance
		If Not TC_SetControlText($CONNECT_TITLE, "", "[CLASS:Edit; INSTANCE:1]", $TargetAddress) Then
			Error("Unable to set Server name")
		EndIf
	EndIf

	; Authentication mode
	Local $sAuth = "SQL Server Authentication"
	If StringLower($TargetAuthMode) = "windows" Then
		$sAuth = "Windows Authentication"
	EndIf
	TC_SelectCombo($CONNECT_TITLE, "", $CTRL_AUTH_COMBO, $sAuth)
	Sleep(300)

	If StringLower($TargetAuthMode) <> "windows" Then
		If Not TC_SetControlText($CONNECT_TITLE, "", $CTRL_LOGIN, $TargetUsername) Then
			TC_SetControlText($CONNECT_TITLE, "", "[CLASS:Edit; INSTANCE:2]", $TargetUsername)
		EndIf
		If Not TC_SendToControl($CONNECT_TITLE, "", $CTRL_PASSWORD, $TargetPassword, True) Then
			TC_SendToControl($CONNECT_TITLE, "", "[CLASS:Edit; INSTANCE:3]", $TargetPassword, True)
		EndIf
	EndIf

	If Not TC_Click($CONNECT_TITLE, "", $CTRL_CONNECT) Then
		If Not TC_Click($CONNECT_TITLE, "", "[CLASS:Button; TEXT:Connect]") Then
			Send("{ENTER}")
		EndIf
	EndIf

	; Optional database context after connect — extend as needed
	If StringLen($TargetDatabase) > 0 Then
		LogWrite("Database property present: " & $TargetDatabase & " (apply via post-login automation if required)")
	EndIf

	LogWrite("SSMS connect submitted")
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
	TC_GetOptionalProperty("Database", $TargetDatabase, "")
	TC_GetOptionalProperty("Authentication", $TargetAuthMode, "SQL")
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
