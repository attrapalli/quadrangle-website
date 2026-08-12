#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Dispatcher — Microsoft Remote Desktop (mstsc.exe)
;
; NOTE: Prefer CyberArk OOB PSM-RDP for standard Windows RDP.
; Use this custom connector only when you must launch MSTSC
; as a thick client on the PSM (nested / special workflows).
;============================================================
#include "PSMGenericClientWrapper.au3"
#include "CommonHelpers.au3"

Global Const $DISPATCHER_NAME = "MSTSC"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error message"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $TargetPort = "3389"
Global $TargetDomain = ""
Global $ConnectionClientPID = 0

; CHANGE_ME — override via Client Specific "ClientExecutable" when configured
Global $CLIENT_EXECUTABLE = "C:\Windows\System32\mstsc.exe"
Global Const $WINDOW_TIMEOUT_SEC = 30
Global Const $RDP_WINDOW_TITLE = "Remote Desktop Connection"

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

	; Launch MSTSC pointed at address (credentials usually via CredSSP/UI)
	Local $sArgs = "/v:" & $TargetAddress
	If StringLen($TargetPort) > 0 And $TargetPort <> "3389" Then
		$sArgs = "/v:" & $TargetAddress & ":" & $TargetPort
	EndIf

	LogWrite("starting mstsc " & $sArgs)
	ToolTip("Starting MSTSC...")
	$ConnectionClientPID = Run(BuildClientCommand($CLIENT_EXECUTABLE, $sArgs))
	If ($ConnectionClientPID == 0) Then
		Error(StringFormat("Failed to execute [%s]", $CLIENT_EXECUTABLE))
	EndIf

	If (PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS) Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	; Optional UI path when /v alone is not enough for your hardening profile.
	; Inspect your Windows build with AutoIt Window Info and adjust control IDs.
	HandleLoginUi()

	LogWrite("dispatcher complete")
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLoginUi()
	; Many environments rely on Windows Security / CredUI prompts.
	; This is a best-effort template — validate against your OS build.
	Local $sUser = $TargetUsername
	If StringLen($TargetDomain) > 0 Then
		$sUser = $TargetDomain & "\" & $TargetUsername
	EndIf

	; Windows Security dialog titles vary by OS language/build
	Local $aTitles[3] = ["Windows Security", "Enter your credentials", $RDP_WINDOW_TITLE]
	Local $i
	For $i = 0 To UBound($aTitles) - 1
		If WinWait($aTitles[$i], "", 8) <> 0 Then
			LogWrite("login UI detected: " & $aTitles[$i])
			WinActivate($aTitles[$i])
			; CHANGE_ME — refine with Window Info tool for your build
			Send($sUser)
			Send("{TAB}")
			Send($TargetPassword, 1)
			Send("{ENTER}")
			Return
		EndIf
	Next

	LogWrite("no interactive credential prompt detected (may already be SSO / CredSSP)")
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

	GetOptionalSessionProperty("Port", $TargetPort)
	GetOptionalSessionProperty("LogonDomain", $TargetDomain)
	GetOptionalSessionProperty("ClientExecutable", $CLIENT_EXECUTABLE)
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
