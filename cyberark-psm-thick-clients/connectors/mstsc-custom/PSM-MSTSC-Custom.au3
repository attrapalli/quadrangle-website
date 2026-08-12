#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Universal Connector — custom MSTSC helper
;
; PREFER CyberArk OOTB PSM-RDP for standard remote desktop.
; Use this only for non-standard RDP flows (gateway prompts,
; custom credential dialogs, or restricted jump hosts).
;============================================================
#include "..\..\shared\PSMGenericClientWrapper.au3"
#include "..\..\shared\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "MSTSC-Custom"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $TargetDomain
Global $ConnectionClientPID = 0

Global Const $CLIENT_EXECUTABLE = @SystemDir & "\mstsc.exe"
Global Const $CRED_TITLE = "Windows Security"
Global Const $CTRL_USER = "[CLASS:Edit; INSTANCE:1]"
Global Const $CTRL_PASSWORD = "[CLASS:Edit; INSTANCE:2]"
Global Const $CTRL_OK = "[CLASS:Button; TEXT:OK]"

Exit Main()

Func Main()
	ToolTip("Initializing custom MSTSC connector...")
	If PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	FetchSessionProperties()

	If PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	; Prefer cmdkey for credential injection when policy allows
	Local $sTarget = "TERMSRV/" & $TargetAddress
	Local $sUser = TC_FormatUser($TargetUsername, $TargetDomain)
	RunWait('cmdkey /generic:"' & $sTarget & '" /user:"' & $sUser & '" /pass:"' & $TargetPassword & '"', @SystemDir, @SW_HIDE)

	Local $sCmd = '"' & $CLIENT_EXECUTABLE & '" /v:' & $TargetAddress
	$ConnectionClientPID = Run($sCmd)
	If $ConnectionClientPID = 0 Then
		Error("Failed to launch mstsc.exe")
	EndIf

	; If credential prompt still appears, automate it
	If TC_WaitWindow($CRED_TITLE, "", 8000) <> 0 Then
		TC_SetControlText($CRED_TITLE, "", $CTRL_USER, $sUser)
		TC_SendToControl($CRED_TITLE, "", $CTRL_PASSWORD, $TargetPassword, True)
		If Not TC_Click($CRED_TITLE, "", $CTRL_OK) Then
			Send("{ENTER}")
		EndIf
	EndIf

	; Cleanup stored creds after connect attempt
	RunWait('cmdkey /delete:"' & $sTarget & '"', @SystemDir, @SW_HIDE)

	If PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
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
	TC_GetOptionalProperty("LogonDomain", $TargetDomain, "")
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
