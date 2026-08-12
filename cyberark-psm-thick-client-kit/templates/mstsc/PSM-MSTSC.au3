#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM MSTSC (Remote Desktop Connection) custom dispatcher
;
; Prefer CyberArk OOB PSM-RDP whenever possible.
; Use this only for custom flows (extra prompts, fixed .rdp
; flags, nonstandard gateways, locked-down UI automation).
;============================================================
#include "..\shared\PSMGenericClientWrapper.au3"
#include "..\shared\ThickClientHelpers.au3"

Global Const $DISPATCHER_NAME = "MSTSC-Custom"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "
Global Const $CLIENT_EXECUTABLE = @SystemDir & "\mstsc.exe"

Global Const $WIN_MSTSC = "Remote Desktop Connection"
Global Const $WIN_SECURITY = "Windows Security"

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $TargetDomain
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

	; Launch mstsc pointed at the target — still may show credential UI
	Local $cmd = TC_Quote($CLIENT_EXECUTABLE) & " /v:" & $TargetAddress
	ToolTip("Starting MSTSC...")
	$ConnectionClientPID = Run($cmd, "", @SW_SHOW)
	If $ConnectionClientPID = 0 Then
		Error("Failed to start mstsc.exe")
	EndIf

	If PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	HandleLogin()

	TC_ClearSecret($TargetPassword)
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLogin()
	; Certificate / identity mismatch prompts vary by OS — adjust titles via Au3Info
	TC_DismissIfPresent("Remote Desktop Connection", "[CLASS:Button; INSTANCE:1]", 5) ; example Continue

	; Windows Security credential prompt
	If WinWait($WIN_SECURITY, "", 20) = 0 Then
		; Some builds use the classic MSTSC dialog instead
		If WinExists($WIN_MSTSC) Then
			Local $user = TC_DomainUser($TargetUsername, $TargetDomain)
			; CHANGE_ME: confirm Edit instances with Au3Info on your PSM OS image
			TC_SetControlText($WIN_MSTSC, "[CLASS:Edit; INSTANCE:1]", $TargetAddress)
			TC_Click($WIN_MSTSC, "[CLASS:Button; INSTANCE:1]")
			WinWait($WIN_SECURITY, "", 20)
		EndIf
	EndIf

	If WinExists($WIN_SECURITY) Then
		Local $login = TC_DomainUser($TargetUsername, $TargetDomain)
		; CHANGE_ME: control IDs differ across Windows builds
		TC_SetControlText($WIN_SECURITY, "[CLASS:Edit; INSTANCE:1]", $login)
		TC_SetControlText($WIN_SECURITY, "[CLASS:Edit; INSTANCE:2]", $TargetPassword)
		TC_Click($WIN_SECURITY, "[CLASS:Button; INSTANCE:1]")
	EndIf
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
	; Optional platform property — empty if not defined
	$TargetDomain = ""
	PSMGenericClient_GetSessionProperty("LogonDomain", $TargetDomain)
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
