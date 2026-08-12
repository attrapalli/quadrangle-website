#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

;============================================================
; PSM IBM Content Manager OnDemand (CMOD) client dispatcher
;
; CMOD Windows client UI differs by version (ODWEK / Windows
; client). Treat every CHANGE_ME as mandatory validation with
; Au3Info against your exact client build on the PSM image.
;============================================================
#include "..\shared\PSMGenericClientWrapper.au3"
#include "..\shared\ThickClientHelpers.au3"

Global Const $DISPATCHER_NAME = "IBM-CMOD"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

; CHANGE_ME: path to OnDemand client on PSM
Global Const $CLIENT_EXECUTABLE = "C:\Program Files (x86)\IBM\OnDemand Clients\V*\ondemand.exe"
; If wildcard paths are inconvenient at Run-time, resolve a fixed path, e.g.:
; Global Const $CLIENT_EXECUTABLE = "C:\Program Files (x86)\IBM\OnDemand Clients\V10.5\ondemand.exe"

Global Const $WIN_LOGIN = "Logon"           ; CHANGE_ME — often "OnDemand Logon" / "Logon to server"
Global Const $CTRL_SERVER = "[CLASS:Edit; INSTANCE:1]"
Global Const $CTRL_USER = "[CLASS:Edit; INSTANCE:2]"
Global Const $CTRL_PASSWORD = "[CLASS:Edit; INSTANCE:3]"
Global Const $CTRL_FOLDER = "[CLASS:Edit; INSTANCE:4]" ; optional folder / library field
Global Const $CTRL_OK = "[CLASS:Button; INSTANCE:1]"

Global $TargetUsername
Global $TargetPassword
Global $TargetAddress
Global $TargetFolder
Global $ConnectionClientPID = 0

Exit Main()

Func Main()
	ToolTip("Initializing...")
	If PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	LogWrite("initialized")
	FetchSessionProperties()

	If PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	Local $exe = ResolveClientPath($CLIENT_EXECUTABLE)
	ToolTip("Starting IBM CMOD...")
	$ConnectionClientPID = Run(TC_Quote($exe), "", @SW_SHOW)
	If $ConnectionClientPID = 0 Then
		Error(StringFormat("Failed to start [%s]", $exe))
	EndIf

	If PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	HandleLogin()

	TC_ClearSecret($TargetPassword)
	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func HandleLogin()
	TC_WaitWindow($WIN_LOGIN, 60)

	TC_SetControlText($WIN_LOGIN, $CTRL_SERVER, $TargetAddress)
	TC_SetControlText($WIN_LOGIN, $CTRL_USER, $TargetUsername)
	TC_SetControlText($WIN_LOGIN, $CTRL_PASSWORD, $TargetPassword)

	If $TargetFolder <> "" Then
		; Only if your logon dialog exposes a folder/library field
		TC_SetControlText($WIN_LOGIN, $CTRL_FOLDER, $TargetFolder)
	EndIf

	TC_Click($WIN_LOGIN, $CTRL_OK)

	; Common follow-ups — enable only after confirming titles:
	; TC_DismissIfPresent("Security Alert", "Yes", 5)
	; TC_DismissIfPresent("IBM OnDemand", "OK", 5)
EndFunc

; Expand a single * segment in a path if needed (basic helper).
Func ResolveClientPath($PathPattern)
	If StringInStr($PathPattern, "*") = 0 Then
		If FileExists($PathPattern) Then Return $PathPattern
		Error(StringFormat("CMOD client not found: %s", $PathPattern))
	EndIf

	Local $parts = StringSplit($PathPattern, "\", 1)
	Local $built = $parts[1]
	Local $i
	For $i = 2 To $parts[0]
		If StringInStr($parts[$i], "*") > 0 Then
			Local $search = $built & "\" & $parts[$i]
			Local $found = DirGetFirst($search)
			If $found = "" Then
				Error(StringFormat("No match for path segment [%s]", $search))
			EndIf
			$built &= "\" & $found
		Else
			$built &= "\" & $parts[$i]
		EndIf
	Next

	If Not FileExists($built) Then
		Error(StringFormat("Resolved CMOD path missing: %s", $built))
	EndIf
	Return $built
EndFunc

Func DirGetFirst($Pattern)
	Local $h = FileFindFirstFile($Pattern)
	If $h = -1 Then Return ""
	Local $name = FileFindNextFile($h)
	FileClose($h)
	If @error Then Return ""
	Return $name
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

	$TargetFolder = ""
	PSMGenericClient_GetSessionProperty("CMODFolder", $TargetFolder)
EndFunc

Func Error($ErrorMessage, $Code = -1)
	If PSMGenericClient_IsInitialized() Then
		LogWrite($ErrorMessage, True)
		PSMGenericClient_Term()
	EndIf
	MsgBox(BitOR(0, 16, 262144), $ERROR_MESSAGE_TITLE, $ErrorMessage)
	If $ConnectionClientPID <> 0 Then
		ProcessClose($ConnectionClientPID)
		$ConnectionClientPID = 0
	EndIf
	Exit $Code
EndFunc

Func LogWrite($sMessage, $LogLevel = $LOG_LEVEL_TRACE)
	Return PSMGenericClient_LogWrite($LOG_MESSAGE_PREFIX & $sMessage, $LogLevel)
EndFunc
