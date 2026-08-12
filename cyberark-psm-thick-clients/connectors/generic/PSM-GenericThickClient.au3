#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; Generic thick-client starter — copy this folder for any new EXE
;============================================================
#include "..\..\shared\PSMGenericClientWrapper.au3"
#include "..\..\shared\ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "GenericThickClient"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername, $TargetPassword, $TargetAddress, $TargetDomain
Global $ConnectionClientPID = 0

Global Const $CLIENT_EXECUTABLE = "C:\Program Files\Vendor\Product\client.exe" ; CHANGE_ME
Global Const $LOGIN_TITLE = "Login" ; CHANGE_ME
Global Const $CTRL_USER = "[CLASS:Edit; INSTANCE:1]"
Global Const $CTRL_PASSWORD = "[CLASS:Edit; INSTANCE:2]"
Global Const $CTRL_OK = "[CLASS:Button; INSTANCE:1]"

Exit Main()

Func Main()
	If PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
	FetchSessionProperties()
	If PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	$ConnectionClientPID = Run('"' & $CLIENT_EXECUTABLE & '"')
	If $ConnectionClientPID = 0 Then
		Error("Failed to start client")
	EndIf

	If TC_WaitWindow($LOGIN_TITLE) = 0 Then
		Error("Login window missing")
	EndIf
	TC_SetControlText($LOGIN_TITLE, "", $CTRL_USER, TC_FormatUser($TargetUsername, $TargetDomain))
	TC_SendToControl($LOGIN_TITLE, "", $CTRL_PASSWORD, $TargetPassword, True)
	TC_Click($LOGIN_TITLE, "", $CTRL_OK)

	If PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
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
	TC_GetOptionalProperty("LogonDomain", $TargetDomain, "")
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
