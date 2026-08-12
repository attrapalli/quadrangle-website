#AutoIt3Wrapper_UseX64=n
#AutoIt3Wrapper_OutFile=PSM-ThickClient-SSMS.exe
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Thick Client — SQL Server Management Studio (SSMS)
;
; Flow:
;   1) Launch SSMS
;   2) Wait for Connect to Server dialog
;   3) Set server / auth / login / password
;   4) Connect
;
; Validate control class NNs with AutoIt Window Info on the
; SSMS version installed on your PSM image (they differ by release).
;============================================================

#include "..\PSMGenericClientWrapper.au3"
#include "..\..\lib\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "ThickClient-SSMS"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " error"
Global Const $LOG_PREFIX = $DISPATCHER_NAME

; SSMS 18 / 19 / 20 common paths — first match wins
Global Const $SSMS_PATH_CANDIDATES = _
	"C:\Program Files (x86)\Microsoft SQL Server Management Studio 20\Common7\IDE\Ssms.exe|" & _
	"C:\Program Files (x86)\Microsoft SQL Server Management Studio 19\Common7\IDE\Ssms.exe|" & _
	"C:\Program Files (x86)\Microsoft SQL Server Management Studio 18\Common7\IDE\Ssms.exe|" & _
	"C:\Program Files (x86)\Microsoft SQL Server\150\Tools\Binn\ManagementStudio\Ssms.exe"

Global Const $CONNECT_TITLE = "Connect to Server"
Global Const $CONNECT_TEXT = ""

; CHANGE_ME after Window Info capture for your SSMS build
Global Const $CTRL_SERVER = "Edit1"
Global Const $CTRL_AUTH_COMBO = "ComboBox2"   ; Authentication dropdown
Global Const $CTRL_LOGIN = "Edit2"
Global Const $CTRL_PASSWORD = "Edit3"
Global Const $CTRL_CONNECT = "Button1"

; Authentication mode written into the combo: "SQL Server Authentication" or "Windows Authentication"
Global Const $AUTH_MODE_SQL = "SQL Server Authentication"
Global Const $AUTH_MODE_WINDOWS = "Windows Authentication"

Global $TargetUsername = ""
Global $TargetPassword = ""
Global $TargetAddress = ""
Global $TargetPort = ""
Global $Database = ""
Global $AuthType = "SQL" ; SQL | Windows — can be overridden by account property Authtype / ConnectionType
Global $ConnectionClientPID = 0

Exit Main()

Func Main()
	ToolTip("Initializing " & $DISPATCHER_NAME & "...")
	If (PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS) Then
		TC_FailSimple(PSMGenericClient_PSMGetLastErrorString(), $ERROR_MESSAGE_TITLE)
	EndIf
	TC_Log($LOG_PREFIX, "Initialized")

	FetchSessionProperties()
	If (PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS) Then
		TC_Fail("MapTSDrives failed: " & PSMGenericClient_PSMGetLastErrorString(), $ConnectionClientPID, $ERROR_MESSAGE_TITLE)
	EndIf

	Local $ssms = TC_ResolveClientPath($SSMS_PATH_CANDIDATES)
	If $ssms = "" Then
		TC_FailSimple("SSMS executable not found on PSM. Install SSMS or update SSMS_PATH_CANDIDATES.", $ERROR_MESSAGE_TITLE)
	EndIf

	; -S can prefill server; credentials still go through UI for safety
	Local $server = $TargetAddress
	If $TargetPort <> "" Then $server &= "," & $TargetPort

	Local $cmd = '"' & $ssms & '"'
	If $server <> "" Then $cmd &= ' -S "' & $server & '"'
	If $Database <> "" Then $cmd &= ' -d "' & $Database & '"'

	ToolTip("Starting SSMS...")
	TC_LaunchAndRegister($cmd, $ConnectionClientPID, $LOG_PREFIX)

	If Not HandleSsmsConnect($server) Then
		TC_Fail("SSMS Connect dialog automation failed", $ConnectionClientPID, $ERROR_MESSAGE_TITLE)
	EndIf

	TC_ClearSecret($TargetPassword)
	Sleep($TC_PostLoginSettleMs)
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func FetchSessionProperties()
	TC_RequireProperty("Username", $TargetUsername, $LOG_PREFIX)
	TC_RequireProperty("Password", $TargetPassword, $LOG_PREFIX)
	TC_RequireProperty("Address", $TargetAddress, $LOG_PREFIX)
	TC_TryProperty("Port", $TargetPort)
	TC_TryProperty("Database", $Database)

	Local $tmp = ""
	If TC_TryProperty("Authtype", $tmp) Or TC_TryProperty("ConnectionType", $tmp) Then
		If StringInStr($tmp, "Win") > 0 Then
			$AuthType = "Windows"
		Else
			$AuthType = "SQL"
		EndIf
	EndIf
EndFunc

Func HandleSsmsConnect($server)
	TC_Log($LOG_PREFIX, "Waiting for SSMS connect dialog")
	Local $hWnd = TC_WaitWindow($CONNECT_TITLE, $CONNECT_TEXT, 45000)
	If $hWnd = 0 Then
		TC_Log($LOG_PREFIX, "Connect to Server window not found", $LOG_LEVEL_ERROR)
		Return False
	EndIf

	If Not TC_SetControlText($CONNECT_TITLE, $CONNECT_TEXT, $CTRL_SERVER, $server) Then
		TC_Log($LOG_PREFIX, "Failed to set server name", $LOG_LEVEL_ERROR)
		Return False
	EndIf

	; Authentication dropdown — ControlCommand is more reliable than typing
	Local $authLabel = $AUTH_MODE_SQL
	If $AuthType = "Windows" Then $authLabel = $AUTH_MODE_WINDOWS

	If ControlCommand($CONNECT_TITLE, $CONNECT_TEXT, $CTRL_AUTH_COMBO, "SelectString", $authLabel) = 0 Then
		TC_Log($LOG_PREFIX, "SelectString auth failed — trying click/type fallback")
		ControlClick($CONNECT_TITLE, $CONNECT_TEXT, $CTRL_AUTH_COMBO)
		Sleep(150)
		Send($authLabel)
		Send("{ENTER}")
	EndIf

	If $AuthType = "SQL" Then
		If Not TC_SetControlText($CONNECT_TITLE, $CONNECT_TEXT, $CTRL_LOGIN, $TargetUsername) Then
			TC_Log($LOG_PREFIX, "Failed to set login", $LOG_LEVEL_ERROR)
			Return False
		EndIf
		If Not TC_SetControlText($CONNECT_TITLE, $CONNECT_TEXT, $CTRL_PASSWORD, $TargetPassword) Then
			ControlFocus($CONNECT_TITLE, $CONNECT_TEXT, $CTRL_PASSWORD)
			TC_SecureType($hWnd, $TargetPassword, True)
		EndIf
	EndIf

	If Not TC_ClickControl($CONNECT_TITLE, $CONNECT_TEXT, $CTRL_CONNECT) Then
		Send("{ENTER}")
	EndIf

	; Dismiss common certificate / encryption prompts if present
	Local $trust = TC_WaitWindow("Connection Security", "", 4000)
	If $trust = 0 Then $trust = TC_WaitWindow("Microsoft SQL Server", "certificate", 2000)
	If $trust <> 0 Then
		TC_Log($LOG_PREFIX, "Accepting SQL connection security prompt")
		Send("!y") ; Alt+Y / Yes — CHANGE_ME if button differs
	EndIf

	Return True
EndFunc
