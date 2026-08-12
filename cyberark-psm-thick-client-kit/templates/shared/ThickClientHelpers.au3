;============================================================
; ThickClientHelpers.au3
; Shared UI helpers for CyberArk PSM Universal Connectors.
; Include after PSMGenericClientWrapper.au3 in your dispatcher.
;============================================================

#include-once

; Wait for a window; Error() must exist in the including script.
Func TC_WaitWindow($Title, $TimeoutSec = 30, $Text = "")
	Local $h = WinWait($Title, $Text, $TimeoutSec)
	If $h = 0 Then
		Error(StringFormat("Timed out waiting for window [%s]", $Title))
	EndIf
	WinActivate($h)
	WinWaitActive($Title, $Text, 5)
	Return $h
EndFunc

Func TC_SetControlText($Title, $ControlId, $Value, $Text = "")
	If ControlSetText($Title, $Text, $ControlId, $Value) <> 1 Then
		Error(StringFormat("Failed to set text on control [%s] in [%s]", $ControlId, $Title))
	EndIf
EndFunc

Func TC_Click($Title, $ControlId, $Text = "")
	If ControlClick($Title, $Text, $ControlId) <> 1 Then
		Error(StringFormat("Failed to click control [%s] in [%s]", $ControlId, $Title))
	EndIf
EndFunc

; Dismiss a optional dialog if it appears (non-fatal).
Func TC_DismissIfPresent($Title, $ControlId, $TimeoutSec = 3, $Text = "")
	If WinWait($Title, $Text, $TimeoutSec) <> 0 Then
		ControlClick($Title, $Text, $ControlId)
		Sleep(300)
		Return True
	EndIf
	Return False
EndFunc

Func TC_Quote($Value)
	Return '"' & StringReplace($Value, '"', '""') & '"'
EndFunc

; Build "user@domain" or DOMAIN\user style strings safely.
Func TC_DomainUser($Username, $Domain = "")
	If $Domain = "" Then
		Return $Username
	EndIf
	If StringInStr($Username, "\") > 0 Or StringInStr($Username, "@") > 0 Then
		Return $Username
	EndIf
	Return $Domain & "\" & $Username
EndFunc

Func TC_ClearSecret(ByRef $Secret)
	$Secret = ""
EndFunc
