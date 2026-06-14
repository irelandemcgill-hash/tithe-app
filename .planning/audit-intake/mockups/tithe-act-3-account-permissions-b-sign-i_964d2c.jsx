// Tithe — Act 3 · account & permissions: B Sign in with Apple · 07 Permission priming
// (with the iOS Screen Time consent sheet) · 07b Denied recovery · 08 Select apps (with the
// FamilyActivityPicker). The OS surfaces can't be restyled, so we design the FRAMING and show
// the real system sheet faithfully (default iOS chrome, never our brand). Diagnostic/setup, so
// oxblood is the single accent (one per screen). Institution still unnamed here.
// Reuses T, IOSDevice, AuditMist, SolidPill, Over (shared scope).

const SF = '-apple-system, "SF Pro Text", system-ui, sans-serif';

function SetupBack({ light }) {
  return <span style={{ color: light ? T.cream72 : T.ink62, fontSize: 22, lineHeight: 1, display: 'inline-block' }}>‹</span>;
}

// a hairline-framed "what it does / can't see" block — radical transparency, no decoration
function NoteBlock({ items }) {
  return (
    <div style={{ borderTop: `1px solid ${T.hair}`, borderBottom: `1px solid ${T.hair}` }}>
      {items.map((it, i) => (
        <div key={i} style={{ display: 'flex', gap: 14, padding: '14px 0', borderTop: i ? `1px solid ${T.hair}` : 'none' }}>
          <div style={{ flex: 'none', width: 92, fontFamily: T.sans, fontWeight: 500, fontSize: 11.5, letterSpacing: '0.04em', textTransform: 'uppercase', color: T.ink40, paddingTop: 2 }}>{it.k}</div>
          <div style={{ flex: 1, fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, lineHeight: 1.45, color: T.ink }}>{it.v}</div>
        </div>
      ))}
    </div>
  );
}

// official-style Apple sign-in button (the button IS the OS surface; rendered in system style)
function AppleButton({ label }) {
  return (
    <button style={{ width: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 9, background: '#000', color: '#fff', border: 'none', borderRadius: 12, padding: '16px 0', cursor: 'pointer', fontFamily: SF, fontWeight: 600, fontSize: 17, letterSpacing: '-0.01em' }}>
      <svg viewBox="0 0 24 24" width="18" height="18" style={{ marginTop: -2 }}><path fill="#fff" d="M17.05 12.04c-.03-2.6 2.12-3.85 2.22-3.91-1.21-1.77-3.09-2.01-3.76-2.04-1.6-.16-3.12.94-3.93.94-.81 0-2.06-.92-3.39-.89-1.74.03-3.35 1.01-4.25 2.57-1.81 3.14-.46 7.79 1.3 10.34.86 1.25 1.88 2.65 3.22 2.6 1.29-.05 1.78-.83 3.34-.83 1.56 0 1.99.83 3.35.81 1.38-.03 2.26-1.27 3.11-2.53.98-1.45 1.38-2.85 1.4-2.93-.03-.01-2.69-1.03-2.72-4.09M14.6 4.4c.71-.86 1.19-2.06 1.06-3.25-1.02.04-2.26.68-2.99 1.54-.66.76-1.23 1.98-1.08 3.15 1.14.09 2.3-.58 3.01-1.44"/></svg>
      {label}
    </button>
  );
}

// the iOS Screen Time consent alert — system chrome, light dim so our framing still reads
function IOSConsentAlert() {
  return (
    <div style={{ position: 'absolute', inset: 0, zIndex: 45, background: 'rgba(20,18,18,0.34)', display: 'flex', alignItems: 'center', justifyContent: 'center', padding: '0 38px' }}>
      <div style={{ width: '100%', maxWidth: 270, background: 'rgba(249,249,249,0.97)', backdropFilter: 'blur(20px)', WebkitBackdropFilter: 'blur(20px)', borderRadius: 14, overflow: 'hidden', boxShadow: '0 20px 60px rgba(0,0,0,0.3)', fontFamily: SF, textAlign: 'center' }}>
        <div style={{ padding: '19px 16px 16px' }}>
          <div style={{ fontWeight: 600, fontSize: 17, color: '#000', letterSpacing: '-0.01em' }}>“Tithe” Would Like to Access Screen Time</div>
          <div style={{ fontSize: 13, lineHeight: 1.38, color: '#000', marginTop: 5 }}>Providing “Tithe” access to Screen Time may allow it to see your activity data, restrict content, and limit the usage of apps and websites.</div>
        </div>
        <div style={{ display: 'flex', borderTop: '0.5px solid rgba(60,60,67,0.29)' }}>
          <div style={{ flex: 1, padding: '11px 0', fontSize: 17, color: '#007aff', borderRight: '0.5px solid rgba(60,60,67,0.29)' }}>Don’t Allow</div>
          <div style={{ flex: 1, padding: '11px 0', fontSize: 17, fontWeight: 600, color: '#007aff' }}>Continue</div>
        </div>
      </div>
    </div>
  );
}

// the iOS FamilyActivityPicker — bottom sheet, system grouped style
function PickerSheet() {
  const rows = [
    { name: 'Social', sub: '4 apps', on: true },
    { name: 'Instagram', sub: 'App', on: true },
    { name: 'TikTok', sub: 'App', on: true },
    { name: 'YouTube', sub: 'App', on: false },
    { name: 'Entertainment', sub: '11 apps', on: false },
  ];
  return (
    <div style={{ position: 'absolute', inset: 0, zIndex: 45, background: 'rgba(20,18,18,0.3)', display: 'flex', flexDirection: 'column', justifyContent: 'flex-end' }}>
      <div style={{ background: '#f2f2f7', borderTopLeftRadius: 14, borderTopRightRadius: 14, overflow: 'hidden', fontFamily: SF, paddingBottom: 28 }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '15px 18px 12px' }}>
          <span style={{ fontSize: 17, color: '#007aff' }}>Cancel</span>
          <span style={{ fontSize: 16, fontWeight: 600, color: '#000' }}>Apps &amp; Websites</span>
          <span style={{ fontSize: 17, fontWeight: 600, color: '#007aff' }}>Done</span>
        </div>
        <div style={{ background: '#fff', borderRadius: 12, margin: '4px 12px 0', overflow: 'hidden' }}>
          {rows.map((r, i) => (
            <div key={r.name} style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '12px 14px', borderTop: i ? '0.5px solid rgba(60,60,67,0.14)' : 'none' }}>
              <div style={{ width: 22, height: 22, borderRadius: 5, background: r.on ? '#007aff' : 'transparent', border: r.on ? 'none' : '1.5px solid rgba(60,60,67,0.3)', display: 'flex', alignItems: 'center', justifyContent: 'center', color: '#fff', fontSize: 13 }}>{r.on ? '✓' : ''}</div>
              <div style={{ width: 30, height: 30, borderRadius: 7, background: 'linear-gradient(135deg,#c7c7cc,#aeaeb2)', flex: 'none' }} />
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 16, color: '#000' }}>{r.name}</div>
                <div style={{ fontSize: 12.5, color: 'rgba(60,60,67,0.6)' }}>{r.sub}</div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

// ── B · Sign in with Apple — honoring "no account needed, until now" ───────
function SignInApple() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <SetupBack />
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, color: T.ink40, margin: '26px 0 0', letterSpacing: '0.01em' }}>No account needed — until now.</p>
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 34, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: '12px 0 0' }}>Keep what you’ve built.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '14px 0 24px', maxWidth: '22em' }}>You’ve come this far without one. From here, an account keeps it together.</p>
        <NoteBlock items={[
          { k: 'Your audit', v: 'The feeds you named and the changes you chose.' },
          { k: 'Your path', v: 'Future, Philanthropy, or Fitness — and your stake.' },
          { k: 'Your schedule', v: 'Sessions, on every device you sign in to.' },
        ]} />
        <div style={{ flex: 1 }} />
        <AppleButton label="Sign in with Apple" />
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 12, color: T.ink40, margin: '14px 0 0', textAlign: 'center' }}>Apple won’t share your name or email unless you choose to.</p>
      </div>
    </IOSDevice>
  );
}

// ── 07 · Permission priming (the iOS consent sheet appears on Continue) ─────
function PermissionPriming() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <SetupBack />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 31, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: '26px 0 0' }}>Let Tithe quiet your apps.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '14px 0 22px', maxWidth: '23em' }}>To pause the apps you choose during a session, Tithe needs Screen Time access.</p>
        <NoteBlock items={[
          { k: 'What it does', v: 'Pauses the apps you pick, only while a session is running.' },
          { k: 'What it can’t', v: 'Read your messages, your content, or anything you do elsewhere.' },
        ]} />
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, color: T.ink40, margin: '18px 0 0' }}>One quick step. iOS will ask next.</p>
        <div style={{ flex: 1 }} />
        <SolidPill label="Continue" />
      </div>
      <IOSConsentAlert />
    </IOSDevice>
  );
}

// ── 07b · Denied recovery (never a dead end; the one oxblood accent) ────────
function PermissionDenied() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <SetupBack />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: '26px 0 0', maxWidth: '11em' }}>Without access, there’s nothing to hold.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '16px 0 0', maxWidth: '23em' }}>This is the one permission Tithe can’t work without. It’s how a commitment makes your apps go quiet. <span style={{ color: T.oxblood, fontWeight: 500 }}>No access, no commitment</span> — and nothing charged.</p>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14, lineHeight: 1.5, color: T.ink40, margin: '20px 0 0' }}>Turn on Screen Time in Settings, and you’re right back here.</p>
        <div style={{ flex: 1 }} />
        <SolidPill label="Open Settings" />
        <div style={{ textAlign: 'center', marginTop: 16 }}>
          <button style={{ background: 'none', border: 'none', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 14, color: T.ink62 }}>Try again</button>
        </div>
      </div>
    </IOSDevice>
  );
}

// ── 08 · Select apps (priming + the FamilyActivityPicker) ──────────────────
function SelectApps() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <SetupBack />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 31, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: '26px 0 0' }}>Which apps take more than they give?</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '14px 0 0', maxWidth: '23em' }}>Choose what goes quiet when a commitment starts. Change it anytime.</p>
        <div style={{ flex: 1 }} />
        <SolidPill label="Choose apps" />
      </div>
      <PickerSheet />
    </IOSDevice>
  );
}

Object.assign(window, { SignInApple, PermissionPriming, PermissionDenied, SelectApps });
