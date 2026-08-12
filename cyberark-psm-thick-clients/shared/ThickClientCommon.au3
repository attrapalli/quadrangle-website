;===============================================================================
; ThickClientCommon.au3
; Shared helpers for CyberArk PSM Universal Connector (AutoIt) thick clients.
; Include AFTER PSMGenericClientWrapper.au3
;===============================================================================

#include-once

Global Const $TC_DEFAULT_TIMEOUT_MS = 60000
Global Const $TC_POLL_MS = 250

;-------------------------------------------------------------------------------
; Wait until a window matching title (substring/exact per WinTitleMatchMode) exists
;-------------------------------------------------------------------------------
Func TC_WaitWindow($sTitle, $sText = "", $iTimeoutMs = $TC_DEFAULT_TIMEOUT_MS)
	Local $iElapsed = 0
	While $iElapsed < $iTimeoutMs
		If WinExists($sTitle, $sText) Then
			Local $hWnd = WinGetHandle($sTitle, $sText)
			WinActivate($hWnd)
			WinWaitActive($hWnd, "", 5)
			Return $hWnd
		EndIf
		Sleep($TC_POLL_MS)
		$iElapsed += $TC_POLL_MS
	WEnd
	Return 0
EndFunc

;-------------------------------------------------------------------------------
; Wait for a control to exist inside a window
;-------------------------------------------------------------------------------
Func TC_WaitControl($sTitle, $sText, $sControl, $iTimeoutMs = $TC_DEFAULT_TIMEOUT_MS)
	Local $iElapsed = 0
	While $iElapsed < $iTimeoutMs
		If ControlGetHandle($sTitle, $sText, $sControl) <> 0 Then
			Return True
		EndIf
		Sleep($TC_POLL_MS)
		$iElapsed += $TC_POLL_MS
	WEnd
	Return False
EndFunc

;-------------------------------------------------------------------------------
; Focus + set text on an Edit/Combo control (clears existing text first)
;-------------------------------------------------------------------------------
Func TC_SetControlText($sTitle, $sText, $sControl, $sValue)
	If Not TC_WaitControl($sTitle, $sText, $sControl) Then
		Return False
	EndIf
	ControlFocus($sTitle, $sText, $sControl)
	Sleep(100)
	ControlSetText($sTitle, $sText, $sControl, "")
	Sleep(50)
	Return ControlSetText($sTitle, $sText, $sControl, $sValue) = 1
EndFunc

;-------------------------------------------------------------------------------
; Send raw keystrokes to a control (useful for password fields that reject SetText)
;-------------------------------------------------------------------------------
Func TC_SendToControl($sTitle, $sText, $sControl, $sValue, $bPassword = False)
	If Not TC_WaitControl($sTitle, $sText, $sControl) Then
		Return False
	EndIf
	ControlFocus($sTitle, $sText, $sControl)
	Sleep(100)
	; Select-all then type
	Send("^a")
	Sleep(50)
	If $bPassword Then
		ControlSend($sTitle, $sText, $sControl, $sValue, 1) ; raw mode
	Else
		ControlSend($sTitle, $sText, $sControl, $sValue)
	EndIf
	Return True
EndFunc

;-------------------------------------------------------------------------------
; Click a button/control
;-------------------------------------------------------------------------------
Func TC_Click($sTitle, $sText, $sControl)
	If Not TC_WaitControl($sTitle, $sText, $sControl) Then
		Return False
	EndIf
	Return ControlClick($sTitle, $sText, $sControl) = 1
EndFunc

;-------------------------------------------------------------------------------
; Select combo item by visible text when possible
;-------------------------------------------------------------------------------
Func TC_SelectCombo($sTitle, $sText, $sControl, $sItem)
	If Not TC_WaitControl($sTitle, $sText, $sControl) Then
		Return False
	EndIf
	ControlFocus($sTitle, $sText, $sControl)
	Sleep(80)
	ControlCommand($sTitle, $sText, $sControl, "SelectString", $sItem)
	If @error Then
		ControlSetText($sTitle, $sText, $sControl, $sItem)
	EndIf
	Return True
EndFunc

;-------------------------------------------------------------------------------
; Resolve optional session properties without failing the connector
;-------------------------------------------------------------------------------
Func TC_GetOptionalProperty($sName, ByRef $sOut, $sDefault = "")
	Local $sTmp = ""
	If PSMGenericClient_GetSessionProperty($sName, $sTmp) = $PSM_ERROR_SUCCESS Then
		If StringLen($sTmp) > 0 Then
			$sOut = $sTmp
			Return True
		EndIf
	EndIf
	$sOut = $sDefault
	Return False
EndFunc

;-------------------------------------------------------------------------------
; Build "DOMAIN\user" when LogonDomain is present
;-------------------------------------------------------------------------------
Func TC_FormatUser($sUsername, $sDomain = "")
	If StringLen($sDomain) > 0 And StringInStr($sUsername, "\") = 0 Then
		Return $sDomain & "\" & $sUsername
	EndIf
	Return $sUsername
EndFunc
