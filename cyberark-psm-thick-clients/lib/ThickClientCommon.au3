#AutoIt3Wrapper_UseX64=n
;============================================================
; ThickClientCommon.au3
; Shared helpers for CyberArk PSM Universal Connectors.
; Include this AFTER PSMGenericClientWrapper.au3 in your dispatcher.
;============================================================

#include-once

;---------------------------------------
; Timing defaults (override in connector)
;---------------------------------------
Global $TC_DefaultTimeoutMs = 30000
Global $TC_PollIntervalMs = 250
Global $TC_PostLoginSettleMs = 1500

; #FUNCTION# ====================================================================================================================
; Name...........: TC_RequireProperty
; Description ...: Fetch a session property or fail the dispatcher.
; ===============================================================================================================================
Func TC_RequireProperty($sName, ByRef $sOut, $sLogPrefix = "ThickClient")
	If (PSMGenericClient_GetSessionProperty($sName, $sOut) <> $PSM_ERROR_SUCCESS) Then
		TC_Fail($sLogPrefix & " - missing session property: " & $sName & " / " & PSMGenericClient_PSMGetLastErrorString())
	EndIf
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_TryProperty
; Description ...: Optional property; returns True if retrieved.
; ===============================================================================================================================
Func TC_TryProperty($sName, ByRef $sOut)
	Local $rc = PSMGenericClient_GetSessionProperty($sName, $sOut)
	If $rc <> $PSM_ERROR_SUCCESS Then
		$sOut = ""
		Return False
	EndIf
	Return True
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_Log
; Description ...: Write to PSM dispatcher log with a prefix.
; ===============================================================================================================================
Func TC_Log($sPrefix, $sMessage, $iLevel = $LOG_LEVEL_TRACE)
	Return PSMGenericClient_LogWrite($sPrefix & " - " & $sMessage, $iLevel)
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_Fail
; Description ...: Log, terminate wrapper, show error, kill client PID if known.
; ===============================================================================================================================
Func TC_Fail($sMessage, ByRef $iClientPid, $sTitle = "PSM Thick Client Dispatcher Error", $iCode = -1)
	If (PSMGenericClient_IsInitialized()) Then
		PSMGenericClient_LogWrite($sMessage, $LOG_LEVEL_ERROR)
		PSMGenericClient_Term()
	EndIf

	Local $flags = BitOR(0, 16, 262144) ; OK + Stop + TopMost
	MsgBox($flags, $sTitle, $sMessage)

	If $iClientPid <> 0 Then
		ProcessClose($iClientPid)
		$iClientPid = 0
	EndIf

	Exit $iCode
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_FailSimple
; Description ...: Fail without PID cleanup (startup failures).
; ===============================================================================================================================
Func TC_FailSimple($sMessage, $sTitle = "PSM Thick Client Dispatcher Error", $iCode = -1)
	If (PSMGenericClient_IsInitialized()) Then
		PSMGenericClient_LogWrite($sMessage, $LOG_LEVEL_ERROR)
		PSMGenericClient_Term()
	EndIf
	MsgBox(BitOR(0, 16, 262144), $sTitle, $sMessage)
	Exit $iCode
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_WaitWindow
; Description ...: Wait for a window by title (and optional text). Returns hwnd or 0.
; ===============================================================================================================================
Func TC_WaitWindow($sTitle, $sText = "", $iTimeoutMs = -1)
	If $iTimeoutMs < 0 Then $iTimeoutMs = $TC_DefaultTimeoutMs
	Local $hWnd = WinWait($sTitle, $sText, Int($iTimeoutMs / 1000))
	If $hWnd = 0 Then Return 0
	WinActivate($hWnd)
	WinWaitActive($hWnd, "", 5)
	Return $hWnd
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_WaitControl
; Description ...: Poll until a control exists on a window.
; ===============================================================================================================================
Func TC_WaitControl($sTitle, $sText, $sControl, $iTimeoutMs = -1)
	If $iTimeoutMs < 0 Then $iTimeoutMs = $TC_DefaultTimeoutMs
	Local $elapsed = 0
	While $elapsed < $iTimeoutMs
		If ControlGetHandle($sTitle, $sText, $sControl) <> 0 Then Return True
		Sleep($TC_PollIntervalMs)
		$elapsed += $TC_PollIntervalMs
	WEnd
	Return False
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_SetControlText
; Description ...: Focus + set text on a control (preferred over Send for credentials).
; ===============================================================================================================================
Func TC_SetControlText($sTitle, $sText, $sControl, $sValue)
	If Not TC_WaitControl($sTitle, $sText, $sControl) Then Return False
	ControlFocus($sTitle, $sText, $sControl)
	ControlSetText($sTitle, $sText, $sControl, "")
	Sleep(50)
	Return ControlSetText($sTitle, $sText, $sControl, $sValue) = 1
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_ClickControl
; Description ...: Click a control when ready.
; ===============================================================================================================================
Func TC_ClickControl($sTitle, $sText, $sControl)
	If Not TC_WaitControl($sTitle, $sText, $sControl) Then Return False
	ControlFocus($sTitle, $sText, $sControl)
	Return ControlClick($sTitle, $sText, $sControl) = 1
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_SecureType
; Description ...: Type into the active control; use only when ControlSetText is not possible.
;                 Sends password characters with SendKeepActive where useful.
; ===============================================================================================================================
Func TC_SecureType($hWnd, $sValue, $bRaw = True)
	If $hWnd <> 0 Then
		WinActivate($hWnd)
		SendKeepActive($hWnd)
	EndIf
	If $bRaw Then
		Send($sValue, 1) ; raw mode reduces special-key interpretation
	Else
		Send($sValue)
	EndIf
	SendKeepActive("")
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_BuildCommandLine
; Description ...: Replace {Address} {Username} {Port} tokens in a command template.
;                 Password should NOT be placed on command line when avoidable.
; ===============================================================================================================================
Func TC_BuildCommandLine($sTemplate, $sAddress, $sUsername, $sPort = "")
	Local $s = $sTemplate
	$s = StringReplace($s, "{Address}", $sAddress)
	$s = StringReplace($s, "{Username}", $sUsername)
	$s = StringReplace($s, "{Port}", $sPort)
	Return $s
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_LaunchAndRegister
; Description ...: Run client, validate PID, send PID to PSM.
; ===============================================================================================================================
Func TC_LaunchAndRegister($sCmd, ByRef $iPid, $sLogPrefix = "ThickClient")
	TC_Log($sLogPrefix, "Launching: " & TC_RedactCommand($sCmd))
	$iPid = Run($sCmd, "", @SW_SHOW)
	If $iPid = 0 Then
		TC_FailSimple($sLogPrefix & " - Failed to execute: " & TC_RedactCommand($sCmd) & " err=" & @error)
	EndIf
	If (PSMGenericClient_SendPID($iPid) <> $PSM_ERROR_SUCCESS) Then
		TC_Fail($sLogPrefix & " - SendPID failed: " & PSMGenericClient_PSMGetLastErrorString(), $iPid)
	EndIf
	TC_Log($sLogPrefix, "Client PID registered with PSM: " & $iPid)
	Return $iPid
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_RedactCommand
; Description ...: Best-effort redaction of password-like tokens in logs.
; ===============================================================================================================================
Func TC_RedactCommand($sCmd)
	Local $s = $sCmd
	$s = StringRegExpReplace($s, "(?i)(/P\s+|PASSWORD=|-Password\s+|pwd=)\S+", "$1***")
	Return $s
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_ClearSecret
; Description ...: Overwrite and clear a secret string variable.
; ===============================================================================================================================
Func TC_ClearSecret(ByRef $sSecret)
	If IsString($sSecret) Then
		$sSecret = ""
	EndIf
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: TC_ResolveClientPath
; Description ...: Return first existing path from a pipe-separated candidate list.
; ===============================================================================================================================
Func TC_ResolveClientPath($sCandidates)
	Local $a = StringSplit($sCandidates, "|", 1)
	Local $i
	For $i = 1 To $a[0]
		Local $p = StringStripWS($a[$i], 3)
		If $p <> "" And FileExists($p) Then Return $p
	Next
	Return ""
EndFunc
