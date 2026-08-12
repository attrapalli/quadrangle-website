#AutoIt3Wrapper_UseX64=n
#AutoIt3Wrapper_Outfile=PSM-IBMCMOD-Dispatcher.exe
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Thick Client Connector — IBM Content Manager OnDemand (CMOD)
;
; Automates the Windows OnDemand client logon dialog.
; Window titles and control IDs differ by CMOD client version
; (V9.5 / V10.x). Capture them with Au3Info on the PSM image.
;
; Optional session properties (add to platform if needed):
;   HostName / Folder / Port  — beyond standard Address/User/Pass
;============================================================

#include "..\..\lib\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "IBMCMOD"

; CHANGE_ME — OnDemand client path on PSM
Global Const $CLIENT_EXECUTABLE = "C:\Program Files (x86)\IBM\OnDemand Clients\V10.5\windows\arfwin.exe"

; CHANGE_ME — verify every ID below with Au3Info
Global Const $WIN_LOGIN = "Logon"                          ; or "OnDemand Logon", "IBM OnDemand"
Global Const $CTRL_HOST = "[CLASSNN:Edit1]"                ; Library server / Host
Global Const $CTRL_USER = "[CLASSNN:Edit2]"                ; User ID
Global Const $CTRL_PASS = "[CLASSNN:Edit3]"                ; Password
Global Const $CTRL_OK = "[CLASSNN:Button1]"                ; OK / Logon

Global $CmodHost = ""

Exit Main()

Func Main()
	TC_Init($DISPATCHER_NAME)
	TC_FetchStandardSessionProperties($DISPATCHER_NAME)

	; Prefer explicit HostName if present; otherwise use Address
	If (Not TC_GetProperty($DISPATCHER_NAME, "HostName", $CmodHost, False)) Or ($CmodHost = "") Then
		$CmodHost = $TargetAddress
	EndIf

	TC_MapDrives($DISPATCHER_NAME)

	Local $pid = TC_RunClient($DISPATCHER_NAME, '"' & $CLIENT_EXECUTABLE & '"')
	HandleLogin()
	TC_SendPID($DISPATCHER_NAME, $pid)

	TC_Term($DISPATCHER_NAME)
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLogin()
	TC_WaitWindow($DISPATCHER_NAME, $WIN_LOGIN, "", 60000)

	TC_SetControlText($DISPATCHER_NAME, $WIN_LOGIN, "", $CTRL_HOST, $CmodHost)
	TC_SetControlText($DISPATCHER_NAME, $WIN_LOGIN, "", $CTRL_USER, $TargetUsername)
	TC_SetControlText($DISPATCHER_NAME, $WIN_LOGIN, "", $CTRL_PASS, $TargetPassword, True)
	TC_WipeSecrets()

	TC_ClickControl($DISPATCHER_NAME, $WIN_LOGIN, "", $CTRL_OK)
	TC_Log($DISPATCHER_NAME, "IBM CMOD login sequence completed")
EndFunc
