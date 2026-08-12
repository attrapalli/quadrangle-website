;============================================================
; ThickClientCommon.au3
; Shared helpers for CyberArk PSM thick-client Universal Connectors
;
; Requires (from PSM Components — copy into this lib/ folder):
;   #include "PSMGenericClientWrapper.au3"
;============================================================

#include-once
#include "PSMGenericClientWrapper.au3"

;---------------------------------------
; Defaults (connectors may override)
;---------------------------------------
Global Const $TC_DEFAULT_WIN_TIMEOUT_MS = 30000
Global Const $TC_DEFAULT_CONTROL_TIMEOUT_MS = 15000
Global Const $TC_POLL_MS = 250

; Session properties populated by TC_FetchStandardSessionProperties()
Global $TargetUsername = ""
Global $TargetPassword = ""
Global $TargetAddress = ""
Global $TargetPort = ""
Global $LogonDomain = ""
Global $ConnectionClientPID = 0

;---------------------------------------
; Init / Term
;---------------------------------------
Func TC_Init($DispatcherName)
	ToolTip("Initializing " & $DispatcherName & "...")
	If (PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS) Then
		TC_Error($DispatcherName, PSMGenericClient_PSMGetLastErrorString())
	EndIf
	TC_Log($DispatcherName, "Dispatcher initialized")
EndFunc

Func TC_Term($DispatcherName)
	TC_WipeSecrets()
	TC_Log($DispatcherName, "Terminating dispatcher wrapper")
	PSMGenericClient_Term()
EndFunc

;---------------------------------------
; Session properties
;---------------------------------------
; Fetches the common account properties used by most thick clients.
; Optional properties (Port, LogonDomain) are best-effort and do not fail the session.
Func TC_FetchStandardSessionProperties($DispatcherName)
	If (PSMGenericClient_GetSessionProperty("Username", $TargetUsername) <> $PSM_ERROR_SUCCESS) Then
		TC_Error($DispatcherName, PSMGenericClient_PSMGetLastErrorString())
	EndIf
	If (PSMGenericClient_GetSessionProperty("Password", $TargetPassword) <> $PSM_ERROR_SUCCESS) Then
		TC_Error($DispatcherName, PSMGenericClient_PSMGetLastErrorString())
	EndIf
	If (PSMGenericClient_GetSessionProperty("Address", $TargetAddress) <> $PSM_ERROR_SUCCESS) Then
		TC_Error($DispatcherName, PSMGenericClient_PSMGetLastErrorString())
	EndIf

	; Optional — ignore failures
	PSMGenericClient_GetSessionProperty("Port", $TargetPort)
	PSMGenericClient_GetSessionProperty("LogonDomain", $LogonDomain)

	TC_Log($DispatcherName, "Session properties loaded for user=[" & $TargetUsername & "] address=[" & $TargetAddress & "]")
EndFunc

; Fetch any extra named property; fails the session on error when $Required = True
Func TC_GetProperty($DispatcherName, $PropertyName, ByRef $OutValue, $Required = True)
	Local $rc = PSMGenericClient_GetSessionProperty($PropertyName, $OutValue)
	If ($rc <> $PSM_ERROR_SUCCESS) Then
		If ($Required) Then
			TC_Error($DispatcherName, "Missing session property [" & $PropertyName & "]: " & PSMGenericClient_PSMGetLastErrorString())
		EndIf
		Return False
	EndIf
	Return True
EndFunc

;---------------------------------------
; Drive mapping / PID handoff
;---------------------------------------
Func TC_MapDrives($DispatcherName)
	TC_Log($DispatcherName, "Mapping TS drives")
	If (PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS) Then
		TC_Error($DispatcherName, PSMGenericClient_PSMGetLastErrorString())
	EndIf
EndFunc

; Call EXACTLY once after the client process is started (and ideally after login UI is ready).
Func TC_SendPID($DispatcherName, $Pid)
	If ($Pid = 0) Then
		TC_Error($DispatcherName, "Cannot SendPID — process id is 0")
	EndIf
	TC_Log($DispatcherName, "Sending PID [" & $Pid & "] to PSM")
	If (PSMGenericClient_SendPID($Pid) <> $PSM_ERROR_SUCCESS) Then
		TC_Error($DispatcherName, PSMGenericClient_PSMGetLastErrorString())
	EndIf
EndFunc

;---------------------------------------
; Process launch
;---------------------------------------
Func TC_RunClient($DispatcherName, $CommandLine, $WorkingDir = "")
	TC_Log($DispatcherName, "Starting client: " & TC_RedactCommand($CommandLine))
	ToolTip("Starting " & $DispatcherName & "...")

	Local $pid
	If ($WorkingDir = "") Then
		$pid = Run($CommandLine, "", @SW_SHOW)
	Else
		$pid = Run($CommandLine, $WorkingDir, @SW_SHOW)
	EndIf

	If ($pid = 0) Then
		TC_Error($DispatcherName, "Failed to execute: " & TC_RedactCommand($CommandLine) & " (AutoIt @error=" & @error & ")")
	EndIf

	$ConnectionClientPID = $pid
	Return $pid
EndFunc

;---------------------------------------
; Window / control helpers
;---------------------------------------
Func TC_WaitWindow($DispatcherName, $Title, $Text = "", $TimeoutMs = $TC_DEFAULT_WIN_TIMEOUT_MS)
	TC_Log($DispatcherName, "Waiting for window title=[" & $Title & "]")
	Local $handle = WinWait($Title, $Text, Int($TimeoutMs / 1000))
	If ($handle = 0) Then
		TC_Error($DispatcherName, "Timed out waiting for window [" & $Title & "]")
	EndIf
	WinActivate($Title, $Text)
	WinWaitActive($Title, $Text, 5)
	Return $handle
EndFunc

Func TC_WaitControl($DispatcherName, $Title, $Text, $ControlId, $TimeoutMs = $TC_DEFAULT_CONTROL_TIMEOUT_MS)
	Local $elapsed = 0
	While ($elapsed < $TimeoutMs)
		If (ControlCommand($Title, $Text, $ControlId, "IsVisible", "") = 1) Or (ControlGetHandle($Title, $Text, $ControlId) <> "") Then
			Return True
		EndIf
		Sleep($TC_POLL_MS)
		$elapsed += $TC_POLL_MS
	WEnd
	TC_Error($DispatcherName, "Timed out waiting for control [" & $ControlId & "] in window [" & $Title & "]")
EndFunc

; Prefer ControlSetText for editable fields (passwords included when the control supports it).
Func TC_SetControlText($DispatcherName, $Title, $Text, $ControlId, $Value, $Secret = False)
	TC_WaitControl($DispatcherName, $Title, $Text, $ControlId)
	If (ControlSetText($Title, $Text, $ControlId, $Value) = 0) Then
		; Fallback for some WinForms / WPF hosts
		ControlFocus($Title, $Text, $ControlId)
		Send("^a")
		If ($Secret) Then
			ControlSend($Title, $Text, $ControlId, $Value, 1) ; raw
		Else
			ControlSend($Title, $Text, $ControlId, $Value)
		EndIf
	EndIf
	If (Not $Secret) Then
		TC_Log($DispatcherName, "Set control [" & $ControlId & "]")
	Else
		TC_Log($DispatcherName, "Set secret control [" & $ControlId & "]")
	EndIf
EndFunc

Func TC_ClickControl($DispatcherName, $Title, $Text, $ControlId)
	TC_WaitControl($DispatcherName, $Title, $Text, $ControlId)
	If (ControlClick($Title, $Text, $ControlId) = 0) Then
		TC_Error($DispatcherName, "Failed to click control [" & $ControlId & "]")
	EndIf
	TC_Log($DispatcherName, "Clicked control [" & $ControlId & "]")
EndFunc

; Combo / dropdown by visible text when ControlCommand supports SelectString
Func TC_SelectComboString($DispatcherName, $Title, $Text, $ControlId, $ItemText)
	TC_WaitControl($DispatcherName, $Title, $Text, $ControlId)
	ControlCommand($Title, $Text, $ControlId, "SelectString", $ItemText)
	TC_Log($DispatcherName, "Selected combo [" & $ControlId & "] => " & $ItemText)
EndFunc

;---------------------------------------
; Logging / errors / secrets
;---------------------------------------
Func TC_Log($DispatcherName, $Message, $IsError = False)
	Local $prefix = $DispatcherName & " Dispatcher - "
	Local $level = $LOG_LEVEL_TRACE
	If ($IsError) Then
		$level = $LOG_LEVEL_ERROR
	EndIf
	Return PSMGenericClient_LogWrite($prefix & $Message, $level)
EndFunc

Func TC_Error($DispatcherName, $ErrorMessage, $Code = -1)
	If (PSMGenericClient_IsInitialized()) Then
		TC_Log($DispatcherName, $ErrorMessage, True)
		TC_WipeSecrets()
		PSMGenericClient_Term()
	EndIf

	Local $flags = BitOR(0, 16, 262144) ; OK + Stop + Topmost
	MsgBox($flags, "PSM " & $DispatcherName & " Dispatcher error", $ErrorMessage)

	If ($ConnectionClientPID <> 0) Then
		ProcessClose($ConnectionClientPID)
		$ConnectionClientPID = 0
	EndIf

	Exit $Code
EndFunc

Func TC_WipeSecrets()
	$TargetPassword = ""
EndFunc

; Strip obvious password= segments from command lines before logging
Func TC_RedactCommand($CommandLine)
	Local $redacted = $CommandLine
	$redacted = StringRegExpReplace($redacted, "(?i)(/pass\s+|password=|pwd=)\S+", "$1***")
	Return $redacted
EndFunc

; Build DOMAIN\user when LogonDomain is present
Func TC_QualifiedUsername()
	If ($LogonDomain <> "") Then
		Return $LogonDomain & "\" & $TargetUsername
	EndIf
	Return $TargetUsername
EndFunc

; Address with optional port (host,port or host:port — caller chooses format)
Func TC_AddressWithPort($Separator = ",")
	If ($TargetPort <> "") Then
		Return $TargetAddress & $Separator & $TargetPort
	EndIf
	Return $TargetAddress
EndFunc
