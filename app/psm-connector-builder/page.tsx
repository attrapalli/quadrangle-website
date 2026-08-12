import type { Metadata } from "next";
import { JetBrains_Mono, Syne } from "next/font/google";
import { ConnectorBuilder } from "./ConnectorBuilder";

const display = Syne({
  subsets: ["latin"],
  variable: "--font-psm-display",
  weight: ["600", "700", "800"],
});

const mono = JetBrains_Mono({
  subsets: ["latin"],
  variable: "--font-psm-mono",
});

export const metadata: Metadata = {
  title: "PSM Thick-Client Connector Builder",
  description:
    "Generate CyberArk PSM Universal Connector AutoIt starters for thick clients like SSMS, MSTSC, and IBM CMOD.",
};

export default function PsmConnectorBuilderPage() {
  return (
    <div className={`${display.variable} ${mono.variable} min-h-screen`}>
      <ConnectorBuilder />
    </div>
  );
}
