import type { Metadata } from "next";
import { IBM_Plex_Mono, IBM_Plex_Sans } from "next/font/google";

const plexSans = IBM_Plex_Sans({
  subsets: ["latin"],
  weight: ["400", "500", "600", "700"],
  variable: "--font-psm-sans",
});

const plexMono = IBM_Plex_Mono({
  subsets: ["latin"],
  weight: ["400", "500", "600"],
  variable: "--font-psm-mono",
});

export const metadata: Metadata = {
  title: "CyberArk PSM Thick-Client Connector Builder",
  description:
    "Build AutoIt Universal Connectors for SSMS, IBM CMOD, MSTSC, and other thick clients.",
};

export default function PsmConnectorsLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <div
      className={`${plexSans.variable} ${plexMono.variable}`}
      style={{
        fontFamily: "var(--font-psm-sans), 'IBM Plex Sans', sans-serif",
      }}
    >
      {children}
    </div>
  );
}
