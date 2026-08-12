#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2) ; substring match — tighten per app if needed

;============================================================
; Shared helpers for CyberArk PSM thick-client dispatchers
; Include after PSMGenericClientWrapper.au3
;============================================================

; #FUNCTION# ====================================================================================================================
; Name...........: WaitForWindow
; Description ...: Wait for a window; error out through caller-supplied Error() if missing
; ===============================================================================================================================
Func WaitForWindow($sTitle, $iTimeoutSec, $sErrorPrefix = "Window did not appear")
	Local $hWnd = WinWait($sTitle, "", $iTimeoutSec)
	If $hWnd = 0 Then
		Error(StringFormat("%s: [%s] within %s seconds", $sErrorPrefix, $sTitle, $iTimeoutSec))
	EndIf
	WinActivate($hWnd)
	WinWaitActive($hWnd, "", 5)
	Return $hWnd
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: SetControlTextReliable
; Description ...: Focus + set text on a control; falls back to ControlSend
; ===============================================================================================================================
Func SetControlTextReliable($sTitle, $sText, $sControlId, $sValue)
	If Not ControlFocus($sTitle, $sText, $sControlId) Then
		LogWrite(StringFormat("WARN: ControlFocus failed for %s", $sControlId))
	EndIf
	If Not ControlSetText($sTitle, $sText, $sControlId, $sValue, 1) Then
		ControlSend($sTitle, $sText, $sControlId, "^a")
		ControlSend($sTitle, $sText, $sControlId, $sValue, 1)
	EndIf
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: QuoteCmdArg
; Description ...: Quote a cmdline argument safely for Run()
; ===============================================================================================================================
Func QuoteCmdArg($sValue)
	Return '"' & StringReplace($sValue, '"', '""') & '"'
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: GetOptionalSessionProperty
; Description ...: Read a session property; leave $sOut unchanged if missing
; ===============================================================================================================================
Func GetOptionalSessionProperty($sName, ByRef $sOut)
	Local $sTmp = ""
	If PSMGenericClient_GetSessionProperty($sName, $sTmp) = $PSM_ERROR_SUCCESS Then
		If StringLen($sTmp) > 0 Then
			$sOut = $sTmp
			Return True
		EndIf
	EndIf
	Return False
EndFunc

; #FUNCTION# ====================================================================================================================
; Name...........: BuildClientCommand
; Description ...: Join executable + args
; ===============================================================================================================================
Func BuildClientCommand($sExe, $sArgs = "")
	If StringLen(StringStripWS($sArgs, 3)) = 0 Then
		Return QuoteCmdArg($sExe)
	EndIf
	Return QuoteCmdArg($sExe) & " " & $sArgs
EndFunc
