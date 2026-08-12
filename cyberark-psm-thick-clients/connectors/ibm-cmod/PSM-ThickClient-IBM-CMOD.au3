#AutoIt3Wrapper_UseX64=n
#AutoIt3Wrapper_OutFile=PSM-ThickClient-IBM-CMOD.exe
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Thick Client — IBM Content Manager OnDemand (CMOD)
;
; IBM OnDemand thick clients vary by version (Windows client /
; ODWEK wrappers / custom launchers). Capture the exact login
; window with AutoIt Window Info on your PSM golden image and
; update the CHANGE_ME constants below.
;
; Typical flow:
;   Launch OnDemand client → Logon dialog → Server/User/Password → OK
;============================================================

#include "..\PSMGenericClientWrapper.au3"
#include "..\..\lib\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "ThickClient-IBM-CMOD"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " error"
Global Const $LOG_PREFIX = $DISPATCHER_NAME

; CHANGE_ME — install path(s) on PSM
Global Const $CMOD_PATH_CANDIDATES = _
	"C:\Program Files\IBM\OnDemand Client\arsgui.exe|" & _
	"C:\Program Files (x86)\IBM\OnDemand Client\arsgui.exe|" & _
	"C:\Program Files\IBM\OnDemand\bin\arsgui.exe"

; CHANGE_ME — titles/controls from Window Info
Global Const $LOGIN_TITLE = "OnDemand Logon"
Global Const $LOGIN_TEXT = ""
Global Const $CTRL_SERVER = "Edit1"
Global Const $CTRL_USER = "Edit2"
Global Const $CTRL_PASSWORD = "Edit3"
Global Const $CTRL_OK = "Button1"

; Optional folder/library property from account
Global $TargetUsername = ""
Global $TargetPassword = ""
Global $TargetAddress = ""
Global $TargetPort = ""
Global $Folder = ""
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

	Local $exe = TC_ResolveClientPath($CMOD_PATH_CANDIDATES)
	If $exe = "" Then
		TC_FailSimple("IBM CMOD client not found. Update CMOD_PATH_CANDIDATES for your PSM image.", $ERROR_MESSAGE_TITLE)
	EndIf

	; Many CMOD builds accept server via UI only; keep CLI minimal
	Local $cmd = '"' & $exe & '"'
	If $TargetAddress <> "" Then
		; CHANGE_ME if your build supports e.g. -h host -u user
		$cmd &= ' -h ' & $TargetAddress
	EndIf

	ToolTip("Starting IBM CMOD...")
	TC_LaunchAndRegister($cmd, $ConnectionClientPID, $LOG_PREFIX)

	If Not HandleCmodLogon() Then
		TC_Fail("IBM CMOD logon automation failed", $ConnectionClientPID, $ERROR_MESSAGE_TITLE)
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
	TC_TryProperty("Folder", $Folder)
	; Some teams store CMOD library/server in a custom account property:
	Local $lib = ""
	If TC_TryProperty("Library", $lib) And $lib <> "" Then $TargetAddress = $lib
EndFunc

Func HandleCmodLogon()
	TC_Log($LOG_PREFIX, "Waiting for CMOD logon dialog: " & $LOGIN_TITLE)
	Local $hWnd = TC_WaitWindow($LOGIN_TITLE, $LOGIN_TEXT, 45000)
	If $hWnd = 0 Then
		; Fallback titles seen in some releases
		$hWnd = TC_WaitWindow("Logon", "", 10000)
		If $hWnd = 0 Then
			TC_Log($LOG_PREFIX, "Logon window not found", $LOG_LEVEL_ERROR)
			Return False
		EndIf
	EndIf

	Local $server = $TargetAddress
	If $TargetPort <> "" Then $server &= ":" & $TargetPort

	If $CTRL_SERVER <> "" Then
		If Not TC_SetControlText($LOGIN_TITLE, $LOGIN_TEXT, $CTRL_SERVER, $server) Then
			; try fallback title
			TC_SetControlText("Logon", "", $CTRL_SERVER, $server)
		EndIf
	EndIf

	If Not TC_SetControlText($LOGIN_TITLE, $LOGIN_TEXT, $CTRL_USER, $TargetUsername) Then
		If Not TC_SetControlText("Logon", "", $CTRL_USER, $TargetUsername) Then
			TC_Log($LOG_PREFIX, "Failed to set username", $LOG_LEVEL_ERROR)
			Return False
		EndIf
	EndIf

	If Not TC_SetControlText($LOGIN_TITLE, $LOGIN_TEXT, $CTRL_PASSWORD, $TargetPassword) Then
		If Not TC_SetControlText("Logon", "", $CTRL_PASSWORD, $TargetPassword) Then
			ControlFocus($LOGIN_TITLE, $LOGIN_TEXT, $CTRL_PASSWORD)
			TC_SecureType($hWnd, $TargetPassword, True)
		EndIf
	EndIf

	If Not TC_ClickControl($LOGIN_TITLE, $LOGIN_TEXT, $CTRL_OK) Then
		If Not TC_ClickControl("Logon", "", $CTRL_OK) Then Send("{ENTER}")
	EndIf

	Return True
EndFunc
