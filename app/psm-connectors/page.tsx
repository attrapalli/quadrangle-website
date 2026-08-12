"use client";

import { useState, useTransition } from "react";
import Link from "next/link";
import {
  CONNECTOR_PRESETS,
  generateConnector,
  getPresetDefaults,
  type ConnectorGenerateResult,
  type ConnectorPresetId,
} from "@/lib/psm-connectors";

const COMPONENT_IDS: Record<ConnectorPresetId, string> = {
  generic: "PSM-GenericThickClient",
  ssms: "PSM-SSMS",
  "ibm-cmod": "PSM-IBM-CMOD",
  "mstsc-custom": "PSM-MSTSC-Custom",
};

function downloadText(filename: string, content: string) {
  const blob = new Blob([content], { type: "text/plain;charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const anchor = document.createElement("a");
  anchor.href = url;
  anchor.download = filename;
  anchor.click();
  URL.revokeObjectURL(url);
}

function buildFormState(nextPreset: ConnectorPresetId) {
  const defaults = getPresetDefaults(nextPreset);
  const meta = CONNECTOR_PRESETS.find((item) => item.id === nextPreset);
  return {
    preset: nextPreset,
    componentId: COMPONENT_IDS[nextPreset],
    dispatcherName: meta?.label ?? "ThickClient",
    clientExecutable: defaults.clientExecutable,
    loginWindowTitle: defaults.loginWindowTitle,
    addressControl: defaults.addressControl,
    usernameControl: defaults.usernameControl,
    passwordControl: defaults.passwordControl,
    submitControl: defaults.submitControl,
    includeAddressField: defaults.includeAddressField,
  };
}

export default function PsmConnectorsPage() {
  const initial = buildFormState("ssms");
  const [preset, setPreset] = useState<ConnectorPresetId>(initial.preset);
  const [componentId, setComponentId] = useState(initial.componentId);
  const [dispatcherName, setDispatcherName] = useState(initial.dispatcherName);
  const [clientExecutable, setClientExecutable] = useState(initial.clientExecutable);
  const [loginWindowTitle, setLoginWindowTitle] = useState(initial.loginWindowTitle);
  const [addressControl, setAddressControl] = useState(initial.addressControl);
  const [usernameControl, setUsernameControl] = useState(initial.usernameControl);
  const [passwordControl, setPasswordControl] = useState(initial.passwordControl);
  const [submitControl, setSubmitControl] = useState(initial.submitControl);
  const [includeAddressField, setIncludeAddressField] = useState(
    initial.includeAddressField,
  );
  const [result, setResult] = useState<ConnectorGenerateResult | null>(null);
  const [activeTab, setActiveTab] = useState<"au3" | "json" | "deploy">("au3");
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  function selectPreset(nextPreset: ConnectorPresetId) {
    const next = buildFormState(nextPreset);
    setPreset(next.preset);
    setComponentId(next.componentId);
    setDispatcherName(next.dispatcherName);
    setClientExecutable(next.clientExecutable);
    setLoginWindowTitle(next.loginWindowTitle);
    setAddressControl(next.addressControl);
    setUsernameControl(next.usernameControl);
    setPasswordControl(next.passwordControl);
    setSubmitControl(next.submitControl);
    setIncludeAddressField(next.includeAddressField);
    setResult(null);
    setError(null);
  }

  function onGenerate() {
    setError(null);
    startTransition(() => {
      try {
        const generated = generateConnector({
          preset,
          componentId,
          dispatcherName,
          clientExecutable,
          loginWindowTitle,
          addressControl,
          usernameControl,
          passwordControl,
          submitControl,
          includeAddressField,
        });
        setResult(generated);
        setActiveTab("au3");
      } catch (err) {
        setError(err instanceof Error ? err.message : "Generation failed");
      }
    });
  }

  const selected = CONNECTOR_PRESETS.find((item) => item.id === preset);

  return (
    <main className="psm-shell">
      <style jsx global>{`
        .psm-shell {
          --psm-bg0: #071018;
          --psm-bg1: #0d1b27;
          --psm-panel: rgba(14, 28, 40, 0.78);
          --psm-line: rgba(120, 170, 190, 0.22);
          --psm-text: #e7f0f5;
          --psm-muted: #8aa0ae;
          --psm-accent: #2ec4b6;
          --psm-accent-2: #f0a202;
          --psm-danger: #ff6b6b;
          min-height: 100vh;
          color: var(--psm-text);
          background:
            radial-gradient(1100px 520px at 12% -10%, rgba(46, 196, 182, 0.18), transparent 55%),
            radial-gradient(900px 480px at 90% 0%, rgba(240, 162, 2, 0.12), transparent 50%),
            linear-gradient(165deg, var(--psm-bg0), var(--psm-bg1) 48%, #0a1520);
          font-family: var(--font-psm-sans), "IBM Plex Sans", sans-serif;
        }

        .psm-shell * {
          box-sizing: border-box;
        }

        .psm-grid {
          position: fixed;
          inset: 0;
          background-image:
            linear-gradient(rgba(46, 196, 182, 0.05) 1px, transparent 1px),
            linear-gradient(90deg, rgba(46, 196, 182, 0.05) 1px, transparent 1px);
          background-size: 56px 56px;
          mask-image: radial-gradient(ellipse at center, black 20%, transparent 75%);
          pointer-events: none;
          animation: psmDrift 28s linear infinite;
        }

        @keyframes psmDrift {
          from {
            transform: translateY(0);
          }
          to {
            transform: translateY(56px);
          }
        }

        @keyframes psmRise {
          from {
            opacity: 0;
            transform: translateY(18px);
          }
          to {
            opacity: 1;
            transform: translateY(0);
          }
        }

        @keyframes psmPulse {
          0%,
          100% {
            opacity: 0.55;
          }
          50% {
            opacity: 1;
          }
        }

        .psm-rise {
          animation: psmRise 0.7s ease both;
        }

        .psm-wrap {
          position: relative;
          z-index: 1;
          margin: 0 auto;
          max-width: 1180px;
          padding: 28px 20px 72px;
        }

        .psm-nav {
          display: flex;
          align-items: center;
          justify-content: space-between;
          gap: 16px;
          margin-bottom: 42px;
        }

        .psm-brand {
          font-size: clamp(1.6rem, 3vw, 2.15rem);
          font-weight: 700;
          letter-spacing: -0.03em;
          line-height: 1.05;
        }

        .psm-brand span {
          color: var(--psm-accent);
        }

        .psm-nav a {
          color: var(--psm-muted);
          text-decoration: none;
          font-size: 0.92rem;
          font-weight: 500;
        }

        .psm-nav a:hover {
          color: var(--psm-accent);
        }

        .psm-hero {
          max-width: 720px;
          margin-bottom: 36px;
        }

        .psm-hero h1 {
          margin: 0;
          font-size: clamp(2rem, 5vw, 3.4rem);
          line-height: 1.05;
          letter-spacing: -0.035em;
          font-weight: 700;
        }

        .psm-hero p {
          margin: 16px 0 0;
          color: var(--psm-muted);
          font-size: 1.05rem;
          line-height: 1.65;
          max-width: 54ch;
        }

        .psm-cta-row {
          display: flex;
          flex-wrap: wrap;
          gap: 12px;
          margin-top: 22px;
        }

        .psm-btn {
          appearance: none;
          border: 0;
          cursor: pointer;
          border-radius: 10px;
          padding: 12px 18px;
          font-weight: 600;
          font-size: 0.95rem;
          font-family: inherit;
          transition: transform 160ms ease, background 160ms ease, border-color 160ms ease;
        }

        .psm-btn:hover {
          transform: translateY(-1px);
        }

        .psm-btn-primary {
          background: var(--psm-accent);
          color: #04201c;
        }

        .psm-btn-ghost {
          background: transparent;
          color: var(--psm-text);
          border: 1px solid var(--psm-line);
        }

        .psm-panel {
          background: var(--psm-panel);
          border: 1px solid var(--psm-line);
          border-radius: 18px;
          backdrop-filter: blur(10px);
          padding: 22px;
        }

        .psm-layout {
          display: grid;
          gap: 18px;
        }

        @media (min-width: 960px) {
          .psm-layout {
            grid-template-columns: 1.05fr 0.95fr;
            align-items: start;
          }
        }

        .psm-section-label {
          font-size: 0.72rem;
          letter-spacing: 0.16em;
          text-transform: uppercase;
          color: var(--psm-accent);
          font-weight: 600;
          margin-bottom: 10px;
        }

        .psm-presets {
          display: grid;
          gap: 10px;
        }

        .psm-preset {
          text-align: left;
          width: 100%;
          border-radius: 12px;
          border: 1px solid var(--psm-line);
          background: rgba(7, 16, 24, 0.55);
          color: inherit;
          padding: 14px 14px 12px;
          cursor: pointer;
          font-family: inherit;
          transition: border-color 160ms ease, background 160ms ease;
        }

        .psm-preset[data-active="true"] {
          border-color: rgba(46, 196, 182, 0.7);
          background: rgba(46, 196, 182, 0.1);
        }

        .psm-preset strong {
          display: block;
          font-size: 0.98rem;
        }

        .psm-preset span {
          display: block;
          margin-top: 4px;
          color: var(--psm-muted);
          font-size: 0.86rem;
          line-height: 1.45;
        }

        .psm-fields {
          display: grid;
          gap: 12px;
          margin-top: 18px;
        }

        .psm-field label {
          display: block;
          font-size: 0.8rem;
          color: var(--psm-muted);
          margin-bottom: 6px;
          font-weight: 500;
        }

        .psm-field input {
          width: 100%;
          border-radius: 10px;
          border: 1px solid var(--psm-line);
          background: rgba(4, 12, 18, 0.75);
          color: var(--psm-text);
          padding: 11px 12px;
          font-family: var(--font-psm-mono), "IBM Plex Mono", monospace;
          font-size: 0.84rem;
        }

        .psm-field input:focus {
          outline: 2px solid rgba(46, 196, 182, 0.35);
          border-color: rgba(46, 196, 182, 0.55);
        }

        .psm-check {
          display: flex;
          align-items: center;
          gap: 10px;
          color: var(--psm-muted);
          font-size: 0.9rem;
        }

        .psm-warn {
          margin-top: 14px;
          border-left: 3px solid var(--psm-accent-2);
          padding: 10px 12px;
          color: #f6d58a;
          background: rgba(240, 162, 2, 0.08);
          border-radius: 0 10px 10px 0;
          font-size: 0.9rem;
          line-height: 1.5;
        }

        .psm-tabs {
          display: flex;
          gap: 8px;
          margin-bottom: 12px;
          flex-wrap: wrap;
        }

        .psm-tab {
          border: 1px solid var(--psm-line);
          background: transparent;
          color: var(--psm-muted);
          border-radius: 999px;
          padding: 8px 14px;
          cursor: pointer;
          font-family: inherit;
          font-size: 0.85rem;
          font-weight: 600;
        }

        .psm-tab[data-active="true"] {
          color: #04201c;
          background: var(--psm-accent);
          border-color: transparent;
        }

        .psm-code {
          margin: 0;
          min-height: 360px;
          max-height: 560px;
          overflow: auto;
          border-radius: 12px;
          border: 1px solid var(--psm-line);
          background: #050c12;
          padding: 14px;
          font-family: var(--font-psm-mono), "IBM Plex Mono", monospace;
          font-size: 0.78rem;
          line-height: 1.55;
          white-space: pre;
        }

        .psm-notes {
          margin: 0;
          padding-left: 18px;
          color: var(--psm-muted);
          line-height: 1.7;
        }

        .psm-error {
          color: var(--psm-danger);
          margin-top: 10px;
          font-size: 0.9rem;
        }

        .psm-flow {
          margin-top: 28px;
          display: grid;
          gap: 12px;
        }

        @media (min-width: 800px) {
          .psm-flow {
            grid-template-columns: repeat(4, 1fr);
          }
        }

        .psm-step {
          border: 1px solid var(--psm-line);
          border-radius: 14px;
          padding: 16px;
          background: rgba(7, 16, 24, 0.45);
        }

        .psm-step b {
          display: block;
          color: var(--psm-accent);
          font-size: 0.75rem;
          letter-spacing: 0.12em;
          text-transform: uppercase;
          margin-bottom: 8px;
        }

        .psm-step p {
          margin: 0;
          color: var(--psm-muted);
          font-size: 0.9rem;
          line-height: 1.5;
        }

        .psm-dot {
          display: inline-block;
          width: 8px;
          height: 8px;
          border-radius: 50%;
          background: var(--psm-accent);
          margin-right: 8px;
          animation: psmPulse 2.4s ease-in-out infinite;
        }
      `}</style>

      <div className="psm-grid" aria-hidden />

      <div className="psm-wrap">
        <nav className="psm-nav psm-rise">
          <div className="psm-brand">
            PSM <span>ThickClient</span>
          </div>
          <div style={{ display: "flex", gap: 18 }}>
            <a href="#builder">Builder</a>
            <a href="#flow">PSM flow</a>
            <Link href="/">Site home</Link>
          </div>
        </nav>

        <header className="psm-hero psm-rise" style={{ animationDelay: "80ms" }}>
          <h1>
            <span className="psm-dot" aria-hidden />
            Thick-client connection components for CyberArk
          </h1>
          <p>
            Web apps use CyberArk&apos;s out-of-the-box web form connectors. Desktop
            clients like SSMS, IBM CMOD, and other Win32 tools need AutoIt Universal
            Connectors on PSM — generate a starter dispatcher here, then calibrate with
            Au3Info and deploy through PVWA.
          </p>
          <div className="psm-cta-row">
            <a className="psm-btn psm-btn-primary" href="#builder">
              Open builder
            </a>
            <a
              className="psm-btn psm-btn-ghost"
              href="#flow"
            >
              See PSM flow
            </a>
          </div>
        </header>

        <section id="flow" className="psm-flow psm-rise" style={{ animationDelay: "140ms" }}>
          <div className="psm-step">
            <b>01 · Session</b>
            <p>User connects from PVWA; PSM starts your compiled dispatcher.</p>
          </div>
          <div className="psm-step">
            <b>02 · Secrets</b>
            <p>AutoIt reads Address / Username / Password via PSMGenericClient API.</p>
          </div>
          <div className="psm-step">
            <b>03 · Automate</b>
            <p>Launch the thick client and fill login controls — no DOM required.</p>
          </div>
          <div className="psm-step">
            <b>04 · SendPID</b>
            <p>After login, send the client PID so PSM records and unblocks input.</p>
          </div>
        </section>

        <section
          id="builder"
          className="psm-layout psm-rise"
          style={{ marginTop: 28, animationDelay: "200ms" }}
        >
          <div className="psm-panel">
            <div className="psm-section-label">Client preset</div>
            <div className="psm-presets">
              {CONNECTOR_PRESETS.map((item) => (
                <button
                  key={item.id}
                  type="button"
                  className="psm-preset"
                  data-active={preset === item.id}
                  onClick={() => selectPreset(item.id)}
                >
                  <strong>{item.label}</strong>
                  <span>{item.summary}</span>
                </button>
              ))}
            </div>

            {selected?.preferOotb ? (
              <div className="psm-warn">
                Prefer CyberArk OOTB <strong>{selected.preferOotb}</strong> for standard
                RDP. Use the custom MSTSC preset only for exceptional credential/gateway
                flows.
              </div>
            ) : null}

            <div className="psm-fields">
              <div className="psm-field">
                <label htmlFor="componentId">Connection component ID</label>
                <input
                  id="componentId"
                  value={componentId}
                  onChange={(event) => setComponentId(event.target.value)}
                />
              </div>
              <div className="psm-field">
                <label htmlFor="dispatcherName">Dispatcher display name</label>
                <input
                  id="dispatcherName"
                  value={dispatcherName}
                  onChange={(event) => setDispatcherName(event.target.value)}
                />
              </div>
              <div className="psm-field">
                <label htmlFor="clientExecutable">Client EXE path on PSM</label>
                <input
                  id="clientExecutable"
                  value={clientExecutable}
                  onChange={(event) => setClientExecutable(event.target.value)}
                />
              </div>
              <div className="psm-field">
                <label htmlFor="loginWindowTitle">Login window title</label>
                <input
                  id="loginWindowTitle"
                  value={loginWindowTitle}
                  onChange={(event) => setLoginWindowTitle(event.target.value)}
                />
              </div>
              <div className="psm-field">
                <label htmlFor="addressControl">Address / server control</label>
                <input
                  id="addressControl"
                  value={addressControl}
                  onChange={(event) => setAddressControl(event.target.value)}
                />
              </div>
              <div className="psm-field">
                <label htmlFor="usernameControl">Username control</label>
                <input
                  id="usernameControl"
                  value={usernameControl}
                  onChange={(event) => setUsernameControl(event.target.value)}
                />
              </div>
              <div className="psm-field">
                <label htmlFor="passwordControl">Password control</label>
                <input
                  id="passwordControl"
                  value={passwordControl}
                  onChange={(event) => setPasswordControl(event.target.value)}
                />
              </div>
              <div className="psm-field">
                <label htmlFor="submitControl">Submit / Connect control</label>
                <input
                  id="submitControl"
                  value={submitControl}
                  onChange={(event) => setSubmitControl(event.target.value)}
                />
              </div>
              <label className="psm-check">
                <input
                  type="checkbox"
                  checked={includeAddressField}
                  onChange={(event) => setIncludeAddressField(event.target.checked)}
                />
                Fill address/server field in the login UI
              </label>
            </div>

            <div className="psm-cta-row">
              <button
                type="button"
                className="psm-btn psm-btn-primary"
                onClick={onGenerate}
                disabled={pending}
              >
                {pending ? "Generating…" : "Generate connector"}
              </button>
            </div>
            {error ? <p className="psm-error">{error}</p> : null}
          </div>

          <div className="psm-panel">
            <div className="psm-section-label">Output</div>
            {!result ? (
              <p style={{ color: "var(--psm-muted)", lineHeight: 1.6, margin: 0 }}>
                Choose a preset, confirm Au3Info control IDs, then generate an AutoIt
                dispatcher and <code>package.json</code> ready for PVWA Universal
                Connector packaging. Full samples live under{" "}
                <code>cyberark-psm-thick-clients/</code>.
              </p>
            ) : (
              <>
                <div className="psm-tabs">
                  <button
                    type="button"
                    className="psm-tab"
                    data-active={activeTab === "au3"}
                    onClick={() => setActiveTab("au3")}
                  >
                    AutoIt (.au3)
                  </button>
                  <button
                    type="button"
                    className="psm-tab"
                    data-active={activeTab === "json"}
                    onClick={() => setActiveTab("json")}
                  >
                    package.json
                  </button>
                  <button
                    type="button"
                    className="psm-tab"
                    data-active={activeTab === "deploy"}
                    onClick={() => setActiveTab("deploy")}
                  >
                    Deploy steps
                  </button>
                </div>

                {activeTab === "au3" ? (
                  <pre className="psm-code">{result.autoIt}</pre>
                ) : null}
                {activeTab === "json" ? (
                  <pre className="psm-code">{result.packageJson}</pre>
                ) : null}
                {activeTab === "deploy" ? (
                  <ol className="psm-notes">
                    {result.deployNotes.map((note) => (
                      <li key={note}>{note}</li>
                    ))}
                  </ol>
                ) : null}

                <div className="psm-cta-row">
                  <button
                    type="button"
                    className="psm-btn psm-btn-primary"
                    onClick={() =>
                      downloadText(`${result.componentId}.au3`, result.autoIt)
                    }
                  >
                    Download .au3
                  </button>
                  <button
                    type="button"
                    className="psm-btn psm-btn-ghost"
                    onClick={() =>
                      downloadText("package.json", result.packageJson)
                    }
                  >
                    Download package.json
                  </button>
                </div>
              </>
            )}
          </div>
        </section>
      </div>
    </main>
  );
}
