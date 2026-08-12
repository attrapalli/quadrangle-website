#AutoIt3Wrapper_UseX64=n
#AutoIt3Wrapper_Outfile=PSM-APPNAME-Dispatcher.exe
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Thick Client Connector — TEMPLATE
;
; 1. Copy this folder to connectors/<app-slug>/
; 2. Rename the .au3 / Outfile / $DISPATCHER_NAME
; 3. Capture window titles + control IDs with Au3Info.exe
; 4. Implement HandleLogin()
; 5. Compile (x86), deploy, AppLocker, PVWA component
;============================================================

#include "..\..\lib\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "APPNAME" ; CHANGE_ME
Global Const $CLIENT_EXECUTABLE = "C:\Path\To\Client.exe" ; CHANGE_ME

Global Const $WIN_LOGIN = "Login" ; CHANGE_ME
Global Const $CTRL_USER = "[CLASSNN:Edit1]" ; CHANGE_ME
Global Const $CTRL_PASS = "[CLASSNN:Edit2]" ; CHANGE_ME
Global Const $CTRL_OK = "[CLASSNN:Button1]" ; CHANGE_ME

Exit Main()

Func Main()
	TC_Init($DISPATCHER_NAME)
	TC_FetchStandardSessionProperties($DISPATCHER_NAME)
	; TC_GetProperty($DISPATCHER_NAME, "CustomProp", $SomeVar, False)
	TC_MapDrives($DISPATCHER_NAME)

	Local $pid = TC_RunClient($DISPATCHER_NAME, '"' & $CLIENT_EXECUTABLE & '"')
	; Optional: pass address on CLI if the client supports it
	; Local $pid = TC_RunClient($DISPATCHER_NAME, '"' & $CLIENT_EXECUTABLE & '" -s ' & $TargetAddress)

	HandleLogin()
	TC_SendPID($DISPATCHER_NAME, $pid)

	TC_Term($DISPATCHER_NAME)
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLogin()
	TC_WaitWindow($DISPATCHER_NAME, $WIN_LOGIN)

	; If the app needs a server/host field:
	; TC_SetControlText($DISPATCHER_NAME, $WIN_LOGIN, "", $CTRL_HOST, $TargetAddress)

	TC_SetControlText($DISPATCHER_NAME, $WIN_LOGIN, "", $CTRL_USER, TC_QualifiedUsername())
	TC_SetControlText($DISPATCHER_NAME, $WIN_LOGIN, "", $CTRL_PASS, $TargetPassword, True)
	TC_WipeSecrets()
	TC_ClickControl($DISPATCHER_NAME, $WIN_LOGIN, "", $CTRL_OK)

	TC_Log($DISPATCHER_NAME, "Login sequence completed")
EndFunc
