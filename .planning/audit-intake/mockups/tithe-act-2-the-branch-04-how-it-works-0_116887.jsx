// Tithe — Act 2 · The branch (04 How it works → 05 Choose your path → 05.5 made concrete)
// Re-treated into the system: Caslon voice · Helvetica plumbing · no UI red ·
// real blue suede as the material · locked v2 copy · method-aware in three faces.
// Reuses T / Over from tithe-screens.jsx (shared babel scope).

const SUEDE = 'suede-blue.png';

// misted suede — the brand's blue lightened into a tactile working canvas
function SuedeBG({ veil = 0.64 }) {
  const v = veil, vt = Math.min(veil + 0.10, 0.93);
  return (
    <React.Fragment>
      <div style={{ position: 'absolute', inset: 0, backgroundImage: `url('${SUEDE}')`, backgroundSize: 'cover', backgroundPosition: 'center' }} />
      <div style={{ position: 'absolute', inset: 0, background: `linear-gradient(180deg, rgba(236,242,248,${vt}) 0%, rgba(232,239,247,${v}) 52%, rgba(221,232,243,${v}) 100%)` }} />
    </React.Fragment>
  );
}

// the calm working canvas — mist (brand blue, lightened) with a faint paper tooth
function MistBG() {
  return (
    <React.Fragment>
      <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(120% 80% at 75% 6%, #dde7f4 0%, #eaf0f7 56%)' }} />
      <div style={{ position: 'absolute', inset: 0, opacity: 0.5, backgroundImage: 'radial-gradient(rgba(39,27,27,0.022) 1px, transparent 1px)', backgroundSize: '3px 3px' }} />
    </React.Fragment>
  );
}

function TopBar({ pct }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
      <span style={{ color: T.ink62, fontSize: 24, lineHeight: 1, marginLeft: -2, marginTop: -3 }}>‹</span>
      <div style={{ flex: 1, height: 3, borderRadius: 2, background: 'rgba(39,27,27,0.14)' }}>
        <div style={{ width: pct, height: '100%', borderRadius: 2, background: T.ink }} />
      </div>
    </div>
  );
}

function PathMarker({ path, light }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 13 }}>
      <span style={{ fontFamily: T.serif, fontSize: 16, color: light ? T.cream : T.ink }}>{path}</span>
      <div style={{ flex: 1, height: 1, background: light ? 'rgba(255,246,208,0.32)' : 'rgba(39,27,27,0.18)' }} />
    </div>
  );
}

function PrimaryCTA({ label }) {
  return (
    <button style={{ width: '100%', background: T.ink, color: T.cream, border: 'none', borderRadius: 999, padding: '17px 0', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 13, letterSpacing: '0.18em', textTransform: 'uppercase' }}>{label}</button>
  );
}

// one path/destination card — verb or path name in Caslon, line in Helvetica
function Card({ name, desc, token = false, selected = false }) {
  return (
    <div style={{
      display: 'flex', alignItems: 'center', gap: 14, textAlign: 'left',
      background: selected ? T.butter : 'rgba(255,251,244,0.58)',
      border: selected ? '1px solid rgba(132,0,22,0.28)' : '1px solid rgba(39,27,27,0.10)',
      borderRadius: 16, padding: '16px 18px',
    }}>
      <div style={{ flex: 1 }}>
        <div style={{ fontFamily: T.serif, fontWeight: 400, fontSize: 20, color: T.ink, lineHeight: 1.1 }}>{name}</div>
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 12.5, color: T.ink62, lineHeight: 1.42, marginTop: 6 }}>{desc}</div>
      </div>
      {token && (
        <div style={{ flex: 'none', width: 22, height: 22, borderRadius: 99, border: selected ? 'none' : '1.5px solid rgba(39,27,27,0.26)', background: selected ? T.oxblood : 'transparent', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          {selected && <span style={{ width: 7, height: 7, borderRadius: 99, background: T.cream }} />}
        </div>
      )}
    </div>
  );
}

// ── 04 · How it works ────────────────────────────────────────
function Act04() {
  return (
    <IOSDevice width={402} height={874}>
      <MistBG />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '60px 26px 40px', boxSizing: 'border-box' }}>
        <TopBar pct="20%" />
        <h1 style={{ fontFamily: T.serif, fontWeight: 400, fontSize: 29, lineHeight: 1.18, letterSpacing: '-0.01em', color: T.ink, margin: '34px 0 0' }}>Your attention has always had a price. Now you decide what it’s worth.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14.5, lineHeight: 1.5, color: T.ink62, margin: '16px 0 0' }}>Set a session. Choose where your attention goes if you step away. Three destinations, all yours.</p>
        <div style={{ flex: 1 }} />
        <div style={{ display: 'flex', flexDirection: 'column', gap: 11, marginBottom: 22 }}>
          <Card name="Move" desc="Your body doesn’t negotiate with your feed." />
          <Card name="Save" desc="See it through, or fund your future either way." />
          <Card name="Give" desc="See it through, or fund something worth leaving for." />
        </div>
        <PrimaryCTA label="Continue" />
      </div>
    </IOSDevice>
  );
}

// ── 05 · What do you value ───────────────────────────────────
function Act05() {
  return (
    <IOSDevice width={402} height={874}>
      <MistBG />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '60px 26px 40px', boxSizing: 'border-box' }}>
        <TopBar pct="32%" />
        <h1 style={{ fontFamily: T.serif, fontWeight: 400, fontSize: 31, lineHeight: 1.12, letterSpacing: '-0.01em', color: T.ink, margin: '34px 0 0' }}>What do you value?</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14.5, lineHeight: 1.5, color: T.ink62, margin: '14px 0 0' }}>Everyone’s answer is different. Choose the one that feels like yours.</p>
        <div style={{ flex: 1 }} />
        <div style={{ display: 'flex', flexDirection: 'column', gap: 11, marginBottom: 22 }}>
          <Card token selected name="Fitness" desc="Your attention protects your health goals. Every distraction becomes a reason to move." />
          <Card token name="Future" desc="Your attention funds your financial future. Every distraction becomes a deposit." />
          <Card token name="Philanthropy" desc="Your attention funds something beyond yourself. Every distraction becomes a contribution." />
        </div>
        <PrimaryCTA label="Continue" />
      </div>
    </IOSDevice>
  );
}

// ── 05.5 · Your path, made concrete (method-aware) ───────────
function PathConcrete({ path, headline, lines, cta }) {
  return (
    <IOSDevice width={402} height={874}>
      <MistBG />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '60px 26px 40px', boxSizing: 'border-box' }}>
        <TopBar pct="46%" />
        <div style={{ margin: '30px 0 16px' }}><PathMarker path={path} /></div>
        <h1 style={{ fontFamily: T.serif, fontWeight: 400, fontSize: 32, lineHeight: 1.14, letterSpacing: '-0.01em', color: T.ink, margin: 0, maxWidth: '12em' }}>{headline}</h1>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 13, marginTop: 20 }}>
          {lines.map((l, i) => (
            <p key={i} style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14.5, lineHeight: 1.5, color: T.ink62, margin: 0 }}>{l}</p>
          ))}
        </div>
        <div style={{ flex: 1 }} />
        <PrimaryCTA label={cta} />
      </div>
    </IOSDevice>
  );
}

function Path055Fitness() {
  return <PathConcrete path="Fitness" headline="Your goals unlock your feed." cta="Connect Health"
    lines={[
      "When you set a Tithe, you’re making a commitment to yourself first.",
      "The apps that fuel your excuses go quiet until you hit your goals.",
      "The feed is yours again once you show up for yourself.",
      "Your goals don’t compete with your screen time anymore. They come before it.",
    ]} />;
}
function Path055Future() {
  return <PathConcrete path="Future" headline="You’ve always paid to scroll. Now scrolling pays you." cta="Connect account"
    lines={[
      "Set an amount before each session. The moment you choose to step away, that amount moves directly into your financial account, whether that’s savings, investments, or both.",
      "The apps still get your attention. But now, so do you.",
    ]} />;
}
function Path055Philanthropy() {
  return <PathConcrete path="Philanthropy" headline="Your attention has always funded someone. Now you choose who." cta="Continue"
    lines={[
      "When you set a Tithe, you decide in advance what your distraction is worth.",
      "The moment you choose to step away, that amount goes directly to a cause you believe in.",
      "Every contribution is real, receipted, and yours to direct.",
    ]} />;
}

Object.assign(window, { Act04, Act05, Path055Fitness, Path055Future, Path055Philanthropy });
