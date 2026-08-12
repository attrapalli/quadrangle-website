#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM SQL Server Management Studio (SSMS) dispatcher
;
; Install matching SSMS on every PSM. Validate control IDs
; with Au3Info — SSMS versions change dialog layout.
;============================================================
#include "..\shared\PSMGenericClientWrapper.au3"
#include "..\shared\ThickClientHelpers.au3"

Global Const $DISPATCHER_NAME = "SSMS"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

; CHANGE_ME: pin to the SSMS version installed on PSM
Global Const $CLIENT_EXECUTABLE = "C:\Program Files (x86)\Microsoft SQL Server Management Studio 19\Common7\IDE\Ssms.exe"
; Newer SSMS 20+ often lives under:
; "C:\Program Files\Microsoft SQL Server Management Studio 20\Common7\IDE\Ssms.exe"

Global Const $WIN_CONNECT = "Connect to Server"
; CHANGE_ME after Au3Info on your SSMS build
Global Const $CTRL_SERVER = "[CLASS:Edit; INSTANCE:1]"
Global Const $CTRL_USER = "[CLASS:Edit; INSTANCE:2]"
Global Const $CTRL_PASSWORD = "[CLASS:Edit; INSTANCE:3]"
Global Const $CTRL_CONNECT_BTN = "[CLASS:Button; INSTANCE:1]"

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $TargetDatabase
Global $TargetPort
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

	Local $server = $TargetAddress
	If $TargetPort <> "" Then
		$server &= "," & $TargetPort
	EndIf

	; -S server  -U user  (password still usually entered in UI for SQL auth)
	Local $cmd = TC_Quote($CLIENT_EXECUTABLE) & " -S " & TC_Quote($server)
	If $TargetDatabase <> "" Then
		$cmd &= " -d " & TC_Quote($TargetDatabase)
	EndIf

	ToolTip("Starting SSMS...")
	$ConnectionClientPID = Run($cmd, "", @SW_SHOW)
	If $ConnectionClientPID = 0 Then
		Error(StringFormat("Failed to start [%s]", $CLIENT_EXECUTABLE))
	EndIf

	If PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	HandleLogin($server)

	TC_ClearSecret($TargetPassword)
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLogin($Server)
	TC_WaitWindow($WIN_CONNECT, 60)

	; Ensure SQL Server Authentication is selected — CHANGE_ME:
	; ComboBox / radio control varies by SSMS version. Example:
	; ControlCommand($WIN_CONNECT, "", "[CLASS:ComboBox; INSTANCE:2]", "SelectString", "SQL Server Authentication")

	TC_SetControlText($WIN_CONNECT, $CTRL_SERVER, $Server)
	TC_SetControlText($WIN_CONNECT, $CTRL_USER, $TargetUsername)
	TC_SetControlText($WIN_CONNECT, $CTRL_PASSWORD, $TargetPassword)
	TC_Click($WIN_CONNECT, $CTRL_CONNECT_BTN)

	; Optional: trust server certificate / encryption prompts on newer SSMS
	TC_DismissIfPresent("Connection Properties", "OK", 5)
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

	$TargetDatabase = ""
	$TargetPort = ""
	PSMGenericClient_GetSessionProperty("Database", $TargetDatabase)
	PSMGenericClient_GetSessionProperty("Port", $TargetPort)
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
