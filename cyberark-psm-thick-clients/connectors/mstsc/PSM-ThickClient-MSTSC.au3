#AutoIt3Wrapper_UseX64=n
#AutoIt3Wrapper_OutFile=PSM-ThickClient-MSTSC.exe
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Thick Client — Custom MSTSC / RDP Dispatcher
;
; Prefer CyberArk OOB PSM-RDP whenever it meets requirements.
; Use this connector only when you need custom RDP flags,
; alternate RDP clients, or nonstandard credential UI flows.
;============================================================

#include "..\PSMGenericClientWrapper.au3"
#include "..\..\lib\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "ThickClient-MSTSC"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " error"
Global Const $LOG_PREFIX = $DISPATCHER_NAME

; Standard Windows path — override via session property ClientPath if needed
Global Const $DEFAULT_MSTSC = @SystemDir & "\mstsc.exe"

; Optional: pre-created .rdp template on PSM (no secrets inside)
; Tokens supported in generated cmdline: address/port only.
Global Const $USE_RDP_FILE = False
Global Const $RDP_TEMPLATE_PATH = "C:\Program Files (x86)\CyberArk\PSM\Components\templates\custom.rdp"

Global $TargetUsername = ""
Global $TargetPassword = ""
Global $TargetAddress = ""
Global $TargetPort = "3389"
Global $LogonDomain = ""
Global $ConnectionClientPID = 0
Global $ClientPath = ""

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

	If $ClientPath = "" Or Not FileExists($ClientPath) Then $ClientPath = $DEFAULT_MSTSC
	If Not FileExists($ClientPath) Then
		TC_FailSimple("mstsc not found: " & $ClientPath, $ERROR_MESSAGE_TITLE)
	EndIf

	Local $target = $TargetAddress
	If $TargetPort <> "" And $TargetPort <> "3389" Then $target &= ":" & $TargetPort

	Local $cmd = ""
	If $USE_RDP_FILE And FileExists($RDP_TEMPLATE_PATH) Then
		$cmd = '"' & $ClientPath & '" "' & $RDP_TEMPLATE_PATH & '" /v:' & $target
	Else
		; /v only — credentials injected via UI / CredUI to avoid password on cmdline
		$cmd = '"' & $ClientPath & '" /v:' & $target
	EndIf

	ToolTip("Starting Remote Desktop...")
	TC_LaunchAndRegister($cmd, $ConnectionClientPID, $LOG_PREFIX)

	If Not HandleRdpLogin() Then
		TC_Fail("RDP credential UI automation failed", $ConnectionClientPID, $ERROR_MESSAGE_TITLE)
	EndIf

	TC_ClearSecret($TargetPassword)
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func FetchSessionProperties()
	TC_RequireProperty("Username", $TargetUsername, $LOG_PREFIX)
	TC_RequireProperty("Password", $TargetPassword, $LOG_PREFIX)
	TC_RequireProperty("Address", $TargetAddress, $LOG_PREFIX)
	TC_TryProperty("Port", $TargetPort)
	TC_TryProperty("LogonDomain", $LogonDomain)
	TC_TryProperty("PSMClientApp", $ClientPath)
	If $TargetPort = "" Then $TargetPort = "3389"
EndFunc

Func HandleRdpLogin()
	; Windows credential / RDP security prompts vary by OS build and NLA.
	; Capture exact titles with AutoIt Window Info on your PSM image and adjust.

	Local $userToSend = $TargetUsername
	If $LogonDomain <> "" And StringInStr($TargetUsername, "\") = 0 Then
		$userToSend = $LogonDomain & "\" & $TargetUsername
	EndIf

	; Common Windows Security / CredUI window
	Local $credTitle = "Windows Security"
	Local $hCred = TC_WaitWindow($credTitle, "", 20000)
	If $hCred = 0 Then
		; Some builds show "Enter your credentials"
		$hCred = TC_WaitWindow("Enter your credentials", "", 10000)
		If $hCred = 0 Then
			TC_Log($LOG_PREFIX, "No credential prompt detected — session may use SSO/NLA already", $LOG_LEVEL_TRACE)
			Return True
		EndIf
		$credTitle = "Enter your credentials"
	EndIf

	; Prefer control IDs from Window Info on the target PSM OS
	If Not TC_SetControlText($credTitle, "", "Edit1", $userToSend) Then
		TC_Log($LOG_PREFIX, "Username control set failed — using SecureType")
		TC_SecureType($hCred, $userToSend, True)
		Send("{TAB}")
	Else
		Send("{TAB}")
	EndIf

	Sleep(200)
	If Not TC_SetControlText($credTitle, "", "Edit2", $TargetPassword) Then
		TC_SecureType($hCred, $TargetPassword, True)
	EndIf

	Send("{ENTER}")

	; Optional: accept certificate warning
	Local $cert = TC_WaitWindow("Remote Desktop Connection", "certificate", 5000)
	If $cert <> 0 Then
		TC_Log($LOG_PREFIX, "Accepting RDP certificate warning")
		ControlClick("Remote Desktop Connection", "", "Button1") ; CHANGE_ME — verify Yes/Connect button
	EndIf

	Return True
EndFunc
