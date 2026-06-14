// Tithe — Act 3 spine (Future path): 06 The Deal → 09 Your Tithe → 11 Ready.
// Locked v2 copy. Registers: espresso commitment (the deal) · mist setup (your tithe) ·
// soft-blue "your world" (ready). Oxblood = value (one per screen). Institution never named.
// Reuses T, Brand, CreamGhostCTA, SolidPill from earlier scripts (shared scope).

// ── 06 · The Deal (espresso commitment register, matches the 05.5 covers) ──
function TheDeal() {
  return (
    <IOSDevice width={402} height={874}>
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(168deg, #34251f 0%, #271b1b 56%, #1d1413 120%)' }} />
      <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(80% 50% at 75% 10%, rgba(255,246,208,0.06) 0%, rgba(255,246,208,0) 60%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '56px 28px 40px', boxSizing: 'border-box' }}>
        <span style={{ color: T.cream72, fontSize: 22, lineHeight: 1 }}>‹</span>
        <div style={{ flex: 1 }} />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 40, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.blue, margin: 0 }}>Here’s the deal.</h1>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 14, marginTop: 26 }}>
          <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15.5, lineHeight: 1.55, color: 'rgba(255,246,208,0.9)', margin: 0 }}>Before you begin, you make a commitment. You choose which apps go quiet, how long they stay that way, and how much stepping away will cost you.</p>
          <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15.5, lineHeight: 1.55, color: 'rgba(255,246,208,0.9)', margin: 0 }}>That amount moves directly into the financial account you’ve connected. If you see it through, nothing moves.</p>
        </div>
        <p style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 18, lineHeight: 1.35, color: T.blue, margin: '30px 0 0' }}>Either way, you decided.</p>
        <div style={{ flex: 1 }} />
        <CreamGhostCTA label="Continue" />
      </div>
    </IOSDevice>
  );
}

// ── 09 · Your Tithe (mist setup; the stake is the hero, oxblood) ──
function YourTithe() {
  return (
    <IOSDevice width={402} height={874}>
      <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(120% 80% at 75% 6%, #dde7f4 0%, #eaf0f7 56%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '60px 28px 40px', boxSizing: 'border-box' }}>
        <span style={{ color: T.ink62, fontSize: 22, lineHeight: 1 }}>‹</span>
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: '24px 0 0' }}>Set your Tithe.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '12px 0 0', maxWidth: '24em' }}>Your attention has always had a price. This is the first time you’re setting the value.</p>
        <div style={{ flex: 0.6 }} />
        <div>
          <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 12, color: T.ink40, letterSpacing: '0.05em' }}>Amount per session break</div>
          <div style={{ fontFamily: T.display, fontWeight: 900, fontSize: 58, lineHeight: 1, letterSpacing: '-0.01em', color: T.oxblood, fontVariantNumeric: 'tabular-nums', marginTop: 4 }}>$5</div>
          <div style={{ position: 'relative', height: 3, borderRadius: 2, background: 'rgba(39,27,27,0.14)', margin: '24px 0 0' }}>
            <div style={{ position: 'absolute', left: 0, top: 0, height: '100%', width: '11%', borderRadius: 2, background: T.ink }} />
            <div style={{ position: 'absolute', left: '11%', top: '50%', transform: 'translate(-50%,-50%)', width: 20, height: 20, borderRadius: 99, background: T.ink, border: '3px solid #eaf0f7' }} />
          </div>
          <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, color: T.ink62, marginTop: 18 }}>Enough to sting. Not enough to break you.</div>
          <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 12.5, color: T.ink40, marginTop: 5 }}>From $1 to $100.</div>
        </div>
        <div style={{ flex: 1 }} />
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 12.5, color: T.ink40, marginBottom: 16 }}>This is your default. You can adjust it before any commitment.</div>
        <SolidPill label="Continue" />
      </div>
    </IOSDevice>
  );
}

// ── 11 · Ready (soft-blue "your world"; the hand-off into the loop) ──
function Ready() {
  return (
    <IOSDevice width={402} height={874}>
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(168deg, #c6ddf2 0%, #a8c8e6 58%, #8fb4d8 122%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '60px 28px 40px', boxSizing: 'border-box' }}>
        <div style={{ display: 'flex', justifyContent: 'center', marginTop: 200 }}><Brand mark="mono" h={48} color="#aecbe8" style={{ filter: 'drop-shadow(0 -1px 0 rgba(255,255,255,0.7)) drop-shadow(0 2px 1.5px rgba(39,27,27,0.28))' }} /></div>
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 48, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: '26px 0 0' }}>Welcome.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 17, lineHeight: 1.4, color: T.ink, margin: '18px 0 0', maxWidth: '18em' }}>Your attention should always go somewhere worthy. Now it will.</p>
        <div style={{ borderTop: '1px solid rgba(39,27,27,0.18)', marginTop: 30, paddingTop: 16 }}>
          <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 12, color: 'rgba(39,27,27,0.5)', letterSpacing: '0.03em', marginBottom: 8 }}>Step away from your commitment</div>
          <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 17, color: T.ink }}><span style={{ color: T.oxblood }}>$5</span> moves to your Future.</div>
        </div>
        <div style={{ flex: 1 }} />
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, color: T.ink, margin: '0 0 18px' }}>Everything is set. Take your Tithe.</p>
        <SolidPill label="Begin" />
      </div>
    </IOSDevice>
  );
}

Object.assign(window, { TheDeal, YourTithe, Ready });
