#AutoIt3Wrapper_UseX64=n
#AutoIt3Wrapper_Outfile=PSM-MSTSC-Dispatcher.exe
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2) ; partial match — adjust after Au3Info capture

;============================================================
; PSM Thick Client Connector — MSTSC (Remote Desktop Connection)
;
; Use when you need a custom RDP client path on PSM (branded
; gateways, pre-login banners, nonstandard credential UI, etc.).
; Prefer OOTB PSM-RDP when it already meets the requirement.
;
; CHANGE_ME markers: paths, window titles, control IDs
;============================================================

#include "..\..\lib\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "MSTSC"
; CHANGE_ME — path on the PSM server
Global Const $CLIENT_EXECUTABLE = @SystemDir & "\mstsc.exe"

; CHANGE_ME — capture with Au3Info.exe on the PSM image
Global Const $WIN_MSTSC = "Remote Desktop Connection"
Global Const $WIN_CREDENTIALS = "Windows Security" ; may vary by OS / CredUI
Global Const $CTRL_COMPUTER = "[CLASSNN:Edit1]"     ; Computer field on main dialog (verify!)
Global Const $CTRL_CONNECT_BTN = "[CLASSNN:Button5]" ; Connect button (verify!)
Global Const $CTRL_USER = "Edit1"                    ; CredUI username (verify!)
Global Const $CTRL_PASS = "Edit2"                    ; CredUI password (verify!)
Global Const $CTRL_OK = "Button1"                    ; CredUI OK (verify!)

Exit Main()

Func Main()
	TC_Init($DISPATCHER_NAME)
	TC_FetchStandardSessionProperties($DISPATCHER_NAME)
	TC_MapDrives($DISPATCHER_NAME)

	; Launch MSTSC pointed at the target; credentials filled on CredUI prompt
	Local $cmd = '"' & $CLIENT_EXECUTABLE & '" /v:' & $TargetAddress
	If ($TargetPort <> "") Then
		$cmd = '"' & $CLIENT_EXECUTABLE & '" /v:' & $TargetAddress & ":" & $TargetPort
	EndIf

	Local $pid = TC_RunClient($DISPATCHER_NAME, $cmd)
	HandleLogin()
	TC_SendPID($DISPATCHER_NAME, $pid)

	TC_Term($DISPATCHER_NAME)
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLogin()
	; Some builds skip the main dialog when /v: is supplied and go straight to CredUI.
	If (WinWait($WIN_MSTSC, "", 5) <> 0) Then
		; If computer field is empty/editable, ensure address is set then click Connect
		If (ControlGetHandle($WIN_MSTSC, "", $CTRL_COMPUTER) <> "") Then
			TC_SetControlText($DISPATCHER_NAME, $WIN_MSTSC, "", $CTRL_COMPUTER, TC_AddressWithPort(":"))
			TC_ClickControl($DISPATCHER_NAME, $WIN_MSTSC, "", $CTRL_CONNECT_BTN)
		EndIf
	EndIf

	TC_WaitWindow($DISPATCHER_NAME, $WIN_CREDENTIALS, "", 30000)

	Local $user = TC_QualifiedUsername()
	TC_SetControlText($DISPATCHER_NAME, $WIN_CREDENTIALS, "", $CTRL_USER, $user)
	TC_SetControlText($DISPATCHER_NAME, $WIN_CREDENTIALS, "", $CTRL_PASS, $TargetPassword, True)
	TC_WipeSecrets()
	TC_ClickControl($DISPATCHER_NAME, $WIN_CREDENTIALS, "", $CTRL_OK)

	TC_Log($DISPATCHER_NAME, "MSTSC login sequence completed")
EndFunc
