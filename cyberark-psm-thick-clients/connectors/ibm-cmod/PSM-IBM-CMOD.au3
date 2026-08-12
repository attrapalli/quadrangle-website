#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM Universal Connector — IBM Content Manager OnDemand (CMOD) client
;
; The OnDemand Windows client login dialog varies by CMOD version
; (V9.5 / V10.x). Capture exact titles and ClassNN with Au3Info on
; the build installed on your PSM image before production use.
;============================================================
#include "..\..\shared\PSMGenericClientWrapper.au3"
#include "..\..\shared\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "IBM-CMOD"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $TargetPort
Global $TargetFolder ; optional OnDemand folder / server alias
Global $ConnectionClientPID = 0

; CHANGE_ME — typical OnDemand client path on PSM
Global Const $CLIENT_EXECUTABLE = "C:\Program Files (x86)\IBM\OnDemand Client\arswww.exe"
; Alternate common binary names: arsgui.exe, OnDemand.exe — confirm on your image

; CHANGE_ME — verify with Au3Info
Global Const $LOGIN_TITLE = "Logon"
Global Const $CTRL_SERVER = "[CLASS:Edit; INSTANCE:1]"
Global Const $CTRL_USER = "[CLASS:Edit; INSTANCE:2]"
Global Const $CTRL_PASSWORD = "[CLASS:Edit; INSTANCE:3]"
Global Const $CTRL_OK = "[CLASS:Button; TEXT:OK]"

Exit Main()

Func Main()
	ToolTip("Initializing IBM CMOD connector...")
	If PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	LogWrite("initialized")
	FetchSessionProperties()

	If PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	ToolTip("Starting OnDemand client...")
	$ConnectionClientPID = Run('"' & $CLIENT_EXECUTABLE & '"')
	If $ConnectionClientPID = 0 Then
		Error("Failed to launch CMOD client: " & $CLIENT_EXECUTABLE)
	EndIf

	HandleCMODLogin()

	If PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleCMODLogin()
	LogWrite("Waiting for OnDemand logon dialog")
	If TC_WaitWindow($LOGIN_TITLE) = 0 Then
		; Some builds use "OnDemand Logon" / "Logon to server"
		If TC_WaitWindow("OnDemand", "", 15000) = 0 Then
			Error("CMOD logon window not found — update LOGIN_TITLE via Au3Info")
		EndIf
	EndIf

	Local $sServer = $TargetAddress
	If StringLen($TargetPort) > 0 Then
		; Only append if your client expects host:port in one field
		If StringInStr($sServer, ":") = 0 Then
			$sServer = $sServer & ":" & $TargetPort
		EndIf
	EndIf
	If StringLen($TargetFolder) > 0 Then
		; Some environments store a named server alias instead of host
		$sServer = $TargetFolder
	EndIf

	If Not TC_SetControlText($LOGIN_TITLE, "", $CTRL_SERVER, $sServer) Then
		Error("Failed to set CMOD server/host field")
	EndIf
	If Not TC_SetControlText($LOGIN_TITLE, "", $CTRL_USER, $TargetUsername) Then
		Error("Failed to set CMOD userid field")
	EndIf
	If Not TC_SendToControl($LOGIN_TITLE, "", $CTRL_PASSWORD, $TargetPassword, True) Then
		Error("Failed to set CMOD password field")
	EndIf

	If Not TC_Click($LOGIN_TITLE, "", $CTRL_OK) Then
		If Not TC_Click($LOGIN_TITLE, "", "[CLASS:Button; INSTANCE:1]") Then
			Send("{ENTER}")
		EndIf
	EndIf

	LogWrite("CMOD logon submitted")
EndFunc

Func FetchSessionProperties()
	If PSMGenericClient_GetSessionProperty("Username", $TargetUsername) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
	If PSMGenericClient_GetSessionProperty("Password", $TargetPassword) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
	If PSMGenericClient_GetSessionProperty("Address", $TargetAddress) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
	TC_GetOptionalProperty("Port", $TargetPort, "")
	TC_GetOptionalProperty("Folder", $TargetFolder, "")
	TC_GetOptionalProperty("ExtraInfo", $TargetFolder, $TargetFolder)
EndFunc

Func Error($ErrorMessage, $Code = -1)
	If PSMGenericClient_IsInitialized() Then
		LogWrite($ErrorMessage, $LOG_LEVEL_ERROR)
		PSMGenericClient_Term()
	EndIf
	MsgBox(BitOR(16, 262144), $ERROR_MESSAGE_TITLE, $ErrorMessage)
	If $ConnectionClientPID <> 0 Then
		ProcessClose($ConnectionClientPID)
		$ConnectionClientPID = 0
	EndIf
	Exit $Code
EndFunc

Func LogWrite($sMessage, $LogLevel = $LOG_LEVEL_TRACE)
	Return PSMGenericClient_LogWrite($LOG_MESSAGE_PREFIX & $sMessage, $LogLevel)
EndFunc
