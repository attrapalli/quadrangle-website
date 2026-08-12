import { NextResponse } from "next/server";
import {
  generateConnector,
  type ConnectorGenerateInput,
  type ConnectorPresetId,
} from "@/lib/psm-connectors";

export const dynamic = "force-dynamic";

const PRESETS: ConnectorPresetId[] = [
  "generic",
  "ssms",
  "ibm-cmod",
  "mstsc-custom",
];

export async function POST(request: Request) {
  let body: Partial<ConnectorGenerateInput>;

  try {
    body = await request.json();
  } catch {
    return NextResponse.json({ error: "Invalid JSON body" }, { status: 400 });
  }

  if (!body.preset || !PRESETS.includes(body.preset)) {
    return NextResponse.json({ error: "Unknown preset" }, { status: 400 });
  }

  if (!body.componentId || !body.clientExecutable) {
    return NextResponse.json(
      { error: "componentId and clientExecutable are required" },
      { status: 400 },
    );
  }

  const result = generateConnector({
    preset: body.preset,
    componentId: body.componentId,
    dispatcherName: body.dispatcherName || body.componentId,
    clientExecutable: body.clientExecutable,
    loginWindowTitle: body.loginWindowTitle || "Login",
    addressControl: body.addressControl || "[CLASS:Edit; INSTANCE:1]",
    usernameControl: body.usernameControl || "[CLASS:Edit; INSTANCE:2]",
    passwordControl: body.passwordControl || "[CLASS:Edit; INSTANCE:3]",
    submitControl: body.submitControl || "[CLASS:Button; INSTANCE:1]",
    includeAddressField: body.includeAddressField ?? true,
  });

  return NextResponse.json(result);
}
