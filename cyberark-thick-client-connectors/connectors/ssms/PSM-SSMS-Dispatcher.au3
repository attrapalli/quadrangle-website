#AutoIt3Wrapper_UseX64=n
#AutoIt3Wrapper_Outfile=PSM-SSMS-Dispatcher.exe
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Thick Client Connector — SQL Server Management Studio
;
; Launches SSMS and fills the Connect to Server dialog using
; vaulted account properties (Address, Username, Password).
;
; Supports optional account property:
;   Database   — initial database (if exposed on platform)
;============================================================

#include "..\..\lib\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "SSMS"

; CHANGE_ME — install path differs by SSMS version (18/19/20)
Global Const $CLIENT_EXECUTABLE = "C:\Program Files (x86)\Microsoft SQL Server Management Studio 19\Common7\IDE\Ssms.exe"

; CHANGE_ME — verify with Au3Info on the PSM golden image
Global Const $WIN_CONNECT = "Connect to Server"
Global Const $CTRL_SERVER_TYPE = "[NAME:serverTypeCombo]"      ; often ComboBox
Global Const $CTRL_SERVER_NAME = "[NAME:serverNameCombo]"      ; server name
Global Const $CTRL_AUTH = "[NAME:authenticationCombo]"         ; auth method
Global Const $CTRL_USER = "[NAME:userNameCombo]"               ; login
Global Const $CTRL_PASS = "[NAME:passwordCombo]"               ; password box (verify CLASS/NAME)
Global Const $CTRL_CONNECT_BTN = "[NAME:connect]"              ; Connect button

; Optional session property
Global $TargetDatabase = ""

Exit Main()

Func Main()
	TC_Init($DISPATCHER_NAME)
	TC_FetchStandardSessionProperties($DISPATCHER_NAME)
	TC_GetProperty($DISPATCHER_NAME, "Database", $TargetDatabase, False)
	TC_MapDrives($DISPATCHER_NAME)

	Local $pid = TC_RunClient($DISPATCHER_NAME, '"' & $CLIENT_EXECUTABLE & '"')
	HandleLogin()
	TC_SendPID($DISPATCHER_NAME, $pid)

	TC_Term($DISPATCHER_NAME)
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLogin()
	TC_WaitWindow($DISPATCHER_NAME, $WIN_CONNECT, "", 60000)

	; Server name = Address[,Port]
	TC_SetControlText($DISPATCHER_NAME, $WIN_CONNECT, "", $CTRL_SERVER_NAME, TC_AddressWithPort(","))

	; SQL Server Authentication (index/text varies — verify on your build)
	; Prefer SelectString when the combo exposes it; otherwise ControlSend down-arrows.
	TC_SelectComboString($DISPATCHER_NAME, $WIN_CONNECT, "", $CTRL_AUTH, "SQL Server Authentication")

	TC_SetControlText($DISPATCHER_NAME, $WIN_CONNECT, "", $CTRL_USER, $TargetUsername)
	TC_SetControlText($DISPATCHER_NAME, $WIN_CONNECT, "", $CTRL_PASS, $TargetPassword, True)
	TC_WipeSecrets()

	TC_ClickControl($DISPATCHER_NAME, $WIN_CONNECT, "", $CTRL_CONNECT_BTN)
	TC_Log($DISPATCHER_NAME, "SSMS login sequence completed")
EndFunc
