// Tithe — Act 3 · per-path money/goal setup.
// Future path (compliance, cannot be cut): 09a Verify identity (KYC) → 09b Link & authorize.
// Fitness path (no money staked): 10 Connect Apple Health → 10b Fitness goals.
// Radical transparency about what's collected and where it goes. The institution is named only
// once it's linked (09b: Chase ···· 4471, consistent with the Receipt). No money-oxblood in the
// Fitness screens (nothing is staked). Reuses T, IOSDevice, AuditMist, SolidPill, SetupBack.

// a form field row — label + filled/placeholder value, hairline-separated
function Field({ label, value, placeholder, mask, first }) {
  return (
    <div style={{ padding: '13px 0', borderTop: first ? 'none' : `1px solid ${T.hair}`, display: 'flex', alignItems: 'baseline', justifyContent: 'space-between', gap: 16 }}>
      <span style={{ flex: 'none', fontFamily: T.sans, fontWeight: 500, fontSize: 12.5, letterSpacing: '0.03em', textTransform: 'uppercase', color: T.ink40 }}>{label}</span>
      <span style={{ fontFamily: T.sans, fontWeight: value ? 500 : 400, fontSize: 15.5, color: value ? T.ink : T.ink40, fontVariantNumeric: 'tabular-nums', textAlign: 'right', letterSpacing: mask ? '0.18em' : 0 }}>{value || placeholder}</span>
    </div>
  );
}

// ── 09a · Verify identity (KYC) — Future path, compliance ──────────────────
function KYCVerify() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <SetupBack />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 32, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: '24px 0 0' }}>Verify it’s you.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '13px 0 18px', maxWidth: '23em' }}>Real money is about to move to a real account. By law, that means confirming who you are.</p>
        <div>
          <Field first label="Legal name" value="Jordan A. Reyes" />
          <Field label="Date of birth" value="04 / 18 / 1991" />
          <Field label="Home address" placeholder="Tap to enter" />
          <Field label="SSN (last 4)" value="1 1 4 9" mask />
        </div>
        <div style={{ marginTop: 18, padding: '14px 16px', borderRadius: 12, background: 'rgba(39,27,27,0.04)', border: `1px solid ${T.hair}` }}>
          <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13, lineHeight: 1.5, color: T.ink }}>Your SSN is sent once to our payments partner to verify you. It is never stored on your phone, or by Tithe.</div>
        </div>
        <div style={{ flex: 1 }} />
        <SolidPill label="Continue" />
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 11.5, color: T.ink40, margin: '13px 0 0', textAlign: 'center' }}>Identity checks meet U.S. financial regulations.</p>
      </div>
    </IOSDevice>
  );
}

// ── 09b · Link & authorize — Future path; the institution is named here ────
function LinkAuthorize() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <SetupBack />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 31, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: '24px 0 0' }}>Link where it lands.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '13px 0 22px', maxWidth: '23em' }}>Connect the account your money moves to. This is the only screen where Tithe sees your bank.</p>
        {/* linked-account card — post-Plaid state */}
        <div style={{ display: 'flex', alignItems: 'center', gap: 14, padding: '16px 18px', borderRadius: 14, background: 'rgba(255,251,244,0.6)', border: `1px solid ${T.hair}` }}>
          <div style={{ width: 38, height: 38, borderRadius: 9, background: '#1a3a6b', display: 'flex', alignItems: 'center', justifyContent: 'center', color: '#fff', fontFamily: T.sans, fontWeight: 700, fontSize: 15 }}>C</div>
          <div style={{ flex: 1 }}>
            <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 16, color: T.ink }}>Chase checking</div>
            <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13, color: T.ink62, fontVariantNumeric: 'tabular-nums', letterSpacing: '0.04em' }}>···· 4471</div>
          </div>
          <span style={{ width: 22, height: 22, borderRadius: 99, background: T.oxblood, color: T.cream, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 12, fontWeight: 700 }}>✓</span>
        </div>
        {/* authorization */}
        <div style={{ display: 'flex', gap: 13, marginTop: 18 }}>
          <span style={{ flex: 'none', width: 22, height: 22, borderRadius: 6, background: T.ink, color: T.cream, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 12, fontWeight: 700, marginTop: 1 }}>✓</span>
          <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, lineHeight: 1.5, color: T.ink, margin: 0 }}>You authorize Tithe to transfer your set amount to this account each time you step away from a session. You can turn this off anytime in Settings.</p>
        </div>
        <div style={{ flex: 1 }} />
        <SolidPill label="Authorize and continue" />
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 11.5, color: T.ink40, margin: '13px 0 0', textAlign: 'center' }}>Linked securely by Plaid. Tithe never stores your login.</p>
      </div>
    </IOSDevice>
  );
}

// ── 10 · Connect Apple Health — Fitness path (no money) ────────────────────
function ConnectHealth() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <SetupBack />
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, color: T.ink40, margin: '26px 0 0' }}>Fitness path · nothing is staked.</p>
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 31, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: '12px 0 0' }}>Movement unlocks your feed.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '14px 0 22px', maxWidth: '23em' }}>Instead of a charge, your apps stay quiet until you’ve hit your activity goals for the day.</p>
        <NoteBlock items={[
          { k: 'What it reads', v: 'Your steps and active minutes from Apple Health. Read-only.' },
          { k: 'What it can’t', v: 'Write anything back, or see any other health data.' },
        ]} />
        <div style={{ flex: 1 }} />
        <SolidPill label="Connect Apple Health" />
      </div>
    </IOSDevice>
  );
}

// ── 10b · Fitness goals — the benchmark that unlocks attention (ink, no money) ──
function GoalTrack({ pct }) {
  return (
    <div style={{ position: 'relative', height: 3, borderRadius: 2, background: 'rgba(39,27,27,0.14)', margin: '22px 0 0' }}>
      <div style={{ position: 'absolute', left: 0, top: 0, height: '100%', width: pct, borderRadius: 2, background: T.ink }} />
      <div style={{ position: 'absolute', left: pct, top: '50%', transform: 'translate(-50%,-50%)', width: 20, height: 20, borderRadius: 99, background: T.ink, border: '3px solid #eaf0f7' }} />
    </div>
  );
}
function FitnessGoals() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <SetupBack />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: '24px 0 0' }}>Set what unlocks it.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '13px 0 0', maxWidth: '23em' }}>Hit this each day and your apps come back. Miss it, and they stay quiet.</p>
        <div style={{ flex: 0.7 }} />
        <div>
          <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 12, color: T.ink40, letterSpacing: '0.05em', textTransform: 'uppercase' }}>Daily steps</div>
          <div style={{ fontFamily: T.display, fontWeight: 900, fontSize: 56, lineHeight: 1, letterSpacing: '-0.01em', color: T.ink, fontVariantNumeric: 'tabular-nums', marginTop: 4 }}>8,000</div>
          <GoalTrack pct="62%" />
          <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, color: T.ink62, marginTop: 18 }}>A real day on your feet. Adjust it to your normal.</div>
        </div>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginTop: 24, padding: '15px 0', borderTop: `1px solid ${T.hair}`, borderBottom: `1px solid ${T.hair}` }}>
          <div>
            <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 15, color: T.ink }}>Add active minutes</div>
            <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 12.5, color: T.ink40, marginTop: 2 }}>Optional second goal</div>
          </div>
          <div style={{ width: 46, height: 28, borderRadius: 99, background: 'rgba(39,27,27,0.16)', position: 'relative' }}>
            <span style={{ position: 'absolute', top: 3, left: 3, width: 22, height: 22, borderRadius: 99, background: '#fff' }} />
          </div>
        </div>
        <div style={{ flex: 1 }} />
        <SolidPill label="Continue" />
      </div>
    </IOSDevice>
  );
}

Object.assign(window, { KYCVerify, LinkAuthorize, ConnectHealth, FitnessGoals });
