export type ConnectorPresetId =
  | "generic"
  | "ssms"
  | "ibm-cmod"
  | "mstsc-custom";

export type ConnectorGenerateInput = {
  preset: ConnectorPresetId;
  componentId: string;
  dispatcherName: string;
  clientExecutable: string;
  loginWindowTitle: string;
  addressControl: string;
  usernameControl: string;
  passwordControl: string;
  submitControl: string;
  includeAddressField: boolean;
};

export type ConnectorGenerateResult = {
  componentId: string;
  autoIt: string;
  packageJson: string;
  deployNotes: string[];
};

const PRESET_DEFAULTS: Record<
  ConnectorPresetId,
  Omit<ConnectorGenerateInput, "preset" | "componentId" | "dispatcherName">
> = {
  generic: {
    clientExecutable: "C:\\Program Files\\Vendor\\Product\\client.exe",
    loginWindowTitle: "Login",
    addressControl: "[CLASS:Edit; INSTANCE:1]",
    usernameControl: "[CLASS:Edit; INSTANCE:2]",
    passwordControl: "[CLASS:Edit; INSTANCE:3]",
    submitControl: "[CLASS:Button; INSTANCE:1]",
    includeAddressField: true,
  },
  ssms: {
    clientExecutable:
      "C:\\Program Files (x86)\\Microsoft SQL Server Management Studio 19\\Common7\\IDE\\Ssms.exe",
    loginWindowTitle: "Connect to Server",
    addressControl: "[NAME:serverComboBox]",
    usernameControl: "[NAME:userNameComboBox]",
    passwordControl: "[NAME:passwordTextBox]",
    submitControl: "[NAME:connect]",
    includeAddressField: true,
  },
  "ibm-cmod": {
    clientExecutable:
      "C:\\Program Files (x86)\\IBM\\OnDemand Client\\arswww.exe",
    loginWindowTitle: "Logon",
    addressControl: "[CLASS:Edit; INSTANCE:1]",
    usernameControl: "[CLASS:Edit; INSTANCE:2]",
    passwordControl: "[CLASS:Edit; INSTANCE:3]",
    submitControl: "[CLASS:Button; TEXT:OK]",
    includeAddressField: true,
  },
  "mstsc-custom": {
    clientExecutable: "C:\\Windows\\System32\\mstsc.exe",
    loginWindowTitle: "Windows Security",
    addressControl: "",
    usernameControl: "[CLASS:Edit; INSTANCE:1]",
    passwordControl: "[CLASS:Edit; INSTANCE:2]",
    submitControl: "[CLASS:Button; TEXT:OK]",
    includeAddressField: false,
  },
};

export const CONNECTOR_PRESETS: {
  id: ConnectorPresetId;
  label: string;
  summary: string;
  preferOotb?: string;
}[] = [
  {
    id: "generic",
    label: "Generic thick client",
    summary: "Blank AutoIt Universal Connector for any Win32/WinForms EXE.",
  },
  {
    id: "ssms",
    label: "SQL Server Management Studio",
    summary: "Automates the SSMS Connect to Server dialog on PSM.",
  },
  {
    id: "ibm-cmod",
    label: "IBM CMOD OnDemand",
    summary: "Thick OnDemand client logon (not the web portal).",
  },
  {
    id: "mstsc-custom",
    label: "Custom MSTSC",
    summary: "Exception path only — prefer OOTB PSM-RDP for normal RDP.",
    preferOotb: "PSM-RDP",
  },
];

export function getPresetDefaults(preset: ConnectorPresetId) {
  return PRESET_DEFAULTS[preset];
}

function sanitizeComponentId(raw: string) {
  const cleaned = raw
    .trim()
    .replace(/[^A-Za-z0-9_-]/g, "-")
    .replace(/-+/g, "-");
  if (!cleaned) return "PSM-ThickClient";
  return cleaned.startsWith("PSM-") ? cleaned : `PSM-${cleaned}`;
}

export function generateConnector(
  input: ConnectorGenerateInput,
): ConnectorGenerateResult {
  const componentId = sanitizeComponentId(input.componentId);
  const name = input.dispatcherName.trim() || componentId;
  const exe = input.clientExecutable.trim();
  const title = input.loginWindowTitle.trim() || "Login";

  const addressBlock = input.includeAddressField
    ? `
	If StringLen($TargetAddress) > 0 Then
		If Not TC_SetControlText($LOGIN_WINDOW_TITLE, "", $CTRL_ADDRESS, $TargetAddress) Then
			Error("Failed to set address/server control")
		EndIf
	EndIf`
    : `
	; Address applied via client launch arguments / cmdkey — not a login field`;

  const mstscLaunch =
    input.preset === "mstsc-custom"
      ? `
	Local $sTarget = "TERMSRV/" & $TargetAddress
	Local $sUser = TC_FormatUser($TargetUsername, $TargetDomain)
	RunWait('cmdkey /generic:"' & $sTarget & '" /user:"' & $sUser & '" /pass:"' & $TargetPassword & '"', @SystemDir, @SW_HIDE)
	$ConnectionClientPID = Run('"' & $CLIENT_EXECUTABLE & '" /v:' & $TargetAddress)
	If $ConnectionClientPID = 0 Then
		Error("Failed to start client")
	EndIf
	If TC_WaitWindow($LOGIN_WINDOW_TITLE, "", 8000) <> 0 Then
		TC_SetControlText($LOGIN_WINDOW_TITLE, "", $CTRL_USERNAME, $sUser)
		TC_SendToControl($LOGIN_WINDOW_TITLE, "", $CTRL_PASSWORD, $TargetPassword, True)
		If Not TC_Click($LOGIN_WINDOW_TITLE, "", $CTRL_OK) Then
			Send("{ENTER}")
		EndIf
	EndIf
	RunWait('cmdkey /delete:"' & $sTarget & '"', @SystemDir, @SW_HIDE)`
      : `
	$ConnectionClientPID = Run('"' & $CLIENT_EXECUTABLE & '"')
	If $ConnectionClientPID = 0 Then
		Error("Failed to start client")
	EndIf

	If TC_WaitWindow($LOGIN_WINDOW_TITLE) = 0 Then
		Error("Login window did not appear: " & $LOGIN_WINDOW_TITLE)
	EndIf

	Local $sUser = TC_FormatUser($TargetUsername, $TargetDomain)
${addressBlock}

	If Not TC_SetControlText($LOGIN_WINDOW_TITLE, "", $CTRL_USERNAME, $sUser) Then
		Error("Failed to set username control")
	EndIf
	If Not TC_SendToControl($LOGIN_WINDOW_TITLE, "", $CTRL_PASSWORD, $TargetPassword, True) Then
		Error("Failed to set password control")
	EndIf
	If Not TC_Click($LOGIN_WINDOW_TITLE, "", $CTRL_OK) Then
		Error("Failed to click submit/connect")
	EndIf`;

  const autoIt = `#AutoIt3Wrapper_UseX64=n
Opt("MustDeclareVars", 1)
AutoItSetOption("WinTitleMatchMode", 2)

; Generated by Quadrangle / CyberArk PSM thick-client builder
; Replace shared/PSMGenericClientWrapper.au3 with CyberArk's official file before compile.
#include "PSMGenericClientWrapper.au3"
#include "ThickClientCommon.au3"

Global Const $DISPATCHER_NAME = "${name.replace(/"/g, "'")}"
Global Const $ERROR_MESSAGE_TITLE = "PSM " & $DISPATCHER_NAME & " Dispatcher error"
Global Const $LOG_MESSAGE_PREFIX = $DISPATCHER_NAME & " Dispatcher - "

Global $TargetUsername, $TargetPassword, $TargetAddress, $TargetDomain
Global $ConnectionClientPID = 0

Global Const $CLIENT_EXECUTABLE = "${exe.replace(/"/g, "'")}"
Global Const $LOGIN_WINDOW_TITLE = "${title.replace(/"/g, "'")}"
Global Const $CTRL_ADDRESS = "${input.addressControl.replace(/"/g, "'")}"
Global Const $CTRL_USERNAME = "${input.usernameControl.replace(/"/g, "'")}"
Global Const $CTRL_PASSWORD = "${input.passwordControl.replace(/"/g, "'")}"
Global Const $CTRL_OK = "${input.submitControl.replace(/"/g, "'")}"

Exit Main()

Func Main()
	ToolTip("Initializing...")
	If PSMGenericClient_Init() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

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

	If PSMGenericClient_MapTSDrives() <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf
${mstscLaunch}

	; IMPORTANT: SendPID after login completes
	If PSMGenericClient_SendPID($ConnectionClientPID) <> $PSM_ERROR_SUCCESS Then
		Error(PSMGenericClient_PSMGetLastErrorString())
	EndIf

	PSMGenericClient_Term()
	Return $PSM_ERROR_SUCCESS
EndFunc

Func Error($ErrorMessage, $Code = -1)
	If PSMGenericClient_IsInitialized() Then
		PSMGenericClient_LogWrite($LOG_MESSAGE_PREFIX & $ErrorMessage, $LOG_LEVEL_ERROR)
		PSMGenericClient_Term()
	EndIf
	MsgBox(BitOR(16, 262144), $ERROR_MESSAGE_TITLE, $ErrorMessage)
	If $ConnectionClientPID <> 0 Then
		ProcessClose($ConnectionClientPID)
		$ConnectionClientPID = 0
	EndIf
	Exit $Code
EndFunc
`;

  const clientPaths = [
    { Path: exe },
    {
      Path: `C:\\Program Files (x86)\\CyberArk\\PSM\\Components\\Connectors\\${componentId}\\${componentId}.exe`,
    },
  ];
  if (input.preset === "mstsc-custom") {
    clientPaths.splice(1, 0, { Path: "C:\\Windows\\System32\\cmdkey.exe" });
  }

  const packageJson = JSON.stringify(
    {
      PackageName: componentId,
      ClientAppPaths: clientPaths,
    },
    null,
    2,
  );

  const deployNotes = [
    `Copy ThickClientCommon.au3 and the official PSMGenericClientWrapper.au3 beside the generated .au3.`,
    `Compile to ${componentId}.exe with Aut2Exe (prefer compiled binary over AutoIt3.exe).`,
    `ZIP package.json + ${componentId}.exe + PSMDispatcherUtils.dll (package.json at ZIP root).`,
    `Import as Universal Connector in PVWA; Connection Component ID = ${componentId}.`,
    `Attach ${componentId} to the account platform and enable it.`,
    `Validate window/control IDs with Au3Info on the exact client build installed on PSM.`,
  ];

  if (input.preset === "mstsc-custom") {
    deployNotes.unshift(
      "Prefer OOTB PSM-RDP for standard Remote Desktop — use this only for exceptional flows.",
    );
  }

  return { componentId, autoIt, packageJson, deployNotes };
}
