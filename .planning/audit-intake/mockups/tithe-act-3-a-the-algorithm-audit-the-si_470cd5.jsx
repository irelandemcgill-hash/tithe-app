// Tithe — Act 3 · A — the ALGORITHM AUDIT (the signature sub-flow).
// A linear, self-contained instrument that runs after "06 The deal" and before the stake.
// It is purely diagnostic: NOT a money moment, so no money-oxblood — oxblood is used only as
// the single selection accent ("the one element in view"). The arc is editorial RANGE:
// an image-led COVER opens it · three mist "instrument" screens do the work · a spare mist
// screen closes it on "Noted." Chart-faithful details: its own back nav, a step counter, and
// a quiet "Skip for now" on every working step.
// Reuses T, Over, Slot, SRC_DEEP, IOSDevice, Brand, SolidPill, CreamGhostCTA (shared scope).

// ── shared chrome for the working (mist) steps ──────────────────────────────
function AuditMist() {
  return (
    <React.Fragment>
      <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(120% 80% at 75% 6%, #dde7f4 0%, #eaf0f7 56%)' }} />
      <div style={{ position: 'absolute', inset: 0, opacity: 0.5, backgroundImage: 'radial-gradient(rgba(39,27,27,0.022) 1px, transparent 1px)', backgroundSize: '3px 3px' }} />
    </React.Fragment>
  );
}

function AuditTop({ step }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
      <span style={{ color: T.ink62, fontSize: 22, lineHeight: 1, marginTop: -3 }}>‹</span>
      <span style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 11.5, letterSpacing: '0.16em', color: T.ink40, fontVariantNumeric: 'tabular-nums' }}>0{step} / 04</span>
    </div>
  );
}

function SkipRow() {
  return (
    <div style={{ textAlign: 'center', marginTop: 16 }}>
      <button style={{ background: 'none', border: 'none', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 13, color: T.ink40, letterSpacing: '0.02em' }}>Skip for now</button>
    </div>
  );
}

// a multi-select row — name + grounded line, oxblood token when on
function PickRow({ name, line, on, first }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 16, padding: '17px 2px', borderTop: first ? 'none' : `1px solid ${T.hair}` }}>
      <div style={{ flex: 1 }}>
        <div style={{ fontFamily: T.sans, fontWeight: 700, fontSize: 17.5, color: T.ink, lineHeight: 1.1, letterSpacing: '-0.01em' }}>{name}</div>
        {line && <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 12.5, color: T.ink62, lineHeight: 1.4, marginTop: 4 }}>{line}</div>}
      </div>
      <div style={{ flex: 'none', width: 23, height: 23, borderRadius: 6, border: on ? 'none' : '1.5px solid rgba(39,27,27,0.26)', background: on ? T.oxblood : 'transparent', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        {on && <span style={{ color: T.cream, fontSize: 13, fontWeight: 700, lineHeight: 1, marginTop: -1 }}>✓</span>}
      </div>
    </div>
  );
}

// ── A1 · Intro — the COVER that opens the audit (image-led, deep/cool) ──────
function AuditIntro() {
  return (
    <IOSDevice width={402} height={874}>
      <Slot id="audit-cover" src={SRC_DEEP} label="Drop an image" />
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(168deg, rgba(79,108,142,0.46) 0%, rgba(60,86,118,0.62) 60%, rgba(46,68,96,0.78) 120%)', mixBlendMode: 'multiply' }} />
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(to top, rgba(20,24,33,0.86) 0%, rgba(20,24,33,0.10) 50%, rgba(20,24,33,0.34) 100%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '56px 28px 40px', boxSizing: 'border-box' }}>
        <span style={{ color: T.cream72, fontSize: 22, lineHeight: 1 }}>‹</span>
        <div style={{ flex: 1 }} />
        <Over color={T.cream40} style={{ fontSize: 10, marginBottom: 18 }}>The Algorithm Audit</Over>
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 40, lineHeight: 0.98, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.cream, margin: 0 }}>A clear look<br />at your feeds.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15.5, lineHeight: 1.55, color: T.cream72, margin: '18px 0 30px', maxWidth: '21em' }}>The platforms you use are built to hold your attention. Before you commit, you should see exactly how. Four minutes, honestly answered.</p>
        <CreamGhostCTA label="Begin the audit" />
      </div>
    </IOSDevice>
  );
}

// ── A2 · Choose platforms — multi-select instrument ─────────────────────────
function AuditPlatforms() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 26px 36px', boxSizing: 'border-box' }}>
        <AuditTop step={1} />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 27, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: '26px 0 0' }}>Which platforms compete for your attention?</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14.5, lineHeight: 1.5, color: T.ink62, margin: '12px 0 18px' }}>Choose the ones you reach for without deciding to.</p>
        <div style={{ flex: 1 }}>
          <PickRow first name="Instagram" line="Reels, Stories, the Explore grid" on />
          <PickRow name="TikTok" line="The For You feed" on />
          <PickRow name="YouTube" line="Shorts and recommendations" on />
          <PickRow name="X" line="The timeline" />
          <PickRow name="Reddit" line="Home and r/all" />
        </div>
        <SolidPill label="Continue" />
        <SkipRow />
      </div>
    </IOSDevice>
  );
}

// ── A3 · How each feeds you — the SCALE instrument (heart of the audit) ──────
function ScaleRow({ q, value, first }) {
  const opts = ['Never', 'Rarely', 'Sometimes', 'Often'];
  return (
    <div style={{ padding: '15px 0 16px', borderTop: first ? 'none' : `1px solid ${T.hair}` }}>
      <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14, lineHeight: 1.32, color: T.ink, marginBottom: 11, maxWidth: '23em' }}>{q}</div>
      <div style={{ display: 'flex', gap: 6 }}>
        {opts.map((o) => {
          const sel = o === value;
          return (
            <div key={o} style={{
              flex: 1, textAlign: 'center', padding: '8px 0', borderRadius: 8,
              fontFamily: T.sans, fontWeight: 500, fontSize: 10.5, letterSpacing: '0.01em',
              background: sel ? T.oxblood : 'rgba(39,27,27,0.045)',
              color: sel ? T.cream : T.ink40,
              border: sel ? 'none' : '1px solid rgba(39,27,27,0.10)',
            }}>{o}</div>
          );
        })}
      </div>
    </div>
  );
}

function AuditScale() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 26px 36px', boxSizing: 'border-box' }}>
        <AuditTop step={2} />
        <div style={{ display: 'flex', alignItems: 'flex-end', justifyContent: 'space-between', margin: '26px 0 0' }}>
          <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: 0 }}>Instagram</h1>
          <span style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 12, color: T.ink40, letterSpacing: '0.04em', marginBottom: 3 }}>1 of 3</span>
        </div>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14.5, lineHeight: 1.5, color: T.ink62, margin: '11px 0 8px' }}>How often does it do this to you?</p>
        <div style={{ flex: 1 }}>
          <ScaleRow first q="Plays the next video before you choose to keep watching." value="Often" />
          <ScaleRow q="Puts accounts you don’t follow in front of you." value="Often" />
          <ScaleRow q="Notifies you to come back after you’ve left." value="Sometimes" />
          <ScaleRow q="Keeps the feed loading so there’s no end to reach." value="Often" />
        </div>
        <SolidPill label="Next platform" />
        <SkipRow />
      </div>
    </IOSDevice>
  );
}

// ── A4 · Commitments — concrete changes (multi-select) ──────────────────────
function AuditCommitments() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 26px 36px', boxSizing: 'border-box' }}>
        <AuditTop step={3} />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 28, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: '26px 0 0' }}>What will you change?</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14.5, lineHeight: 1.5, color: T.ink62, margin: '12px 0 16px' }}>Concrete steps, not intentions. Pick the ones you’ll keep.</p>
        <div style={{ flex: 1 }}>
          <PickRow first name="Turn off their notifications" line="No badges, no pulls back in" on />
          <PickRow name="Move them off the home screen" line="One more step to reach them" on />
          <PickRow name="Grayscale during a session" line="The color is part of the hook" />
          <PickRow name="Log out after each session" line="End the autoplay of habit" />
        </div>
        <SolidPill label="Save these" />
        <SkipRow />
      </div>
    </IOSDevice>
  );
}

// ── A5 · Noted — the spare close (reflective counterpoint) ───────────────────
function AuditNoted() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <div style={{ flex: 1 }} />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 52, lineHeight: 0.96, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: 0 }}>Noted.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 16.5, lineHeight: 1.55, color: T.ink62, margin: '20px 0 0', maxWidth: '20em' }}>Your audit is saved. You can revisit it, or run it again, whenever your patterns shift.</p>
        <div style={{ borderTop: `1px solid ${T.hair}`, marginTop: 28, paddingTop: 16 }}>
          <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14.5, lineHeight: 1.5, color: T.ink, maxWidth: '21em' }}>Now the part that holds: choosing what your attention is worth.</div>
        </div>
        <div style={{ flex: 1 }} />
        <SolidPill label="Continue" />
      </div>
    </IOSDevice>
  );
}

Object.assign(window, { AuditIntro, AuditPlatforms, AuditScale, AuditCommitments, AuditNoted });
