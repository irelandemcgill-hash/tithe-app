// Tithe — three states as editorial, image-led screens.
// Two "covers" (spare type over a full-bleed image) + one full "spread".
// Color carries state: soft blue world · deep blue focus · warm cream landing.
// Imagery is real: drop your own photography onto any slot; the toned
// striped fields are on-brand placeholders until you do.

const T = {
  mist:'#eaf0f7', blue:'#a8c8e6', blueDeep:'#6f97bd', butter:'#fff6d0',
  ink:'#271b1b', ink62:'rgba(39,27,27,0.62)', ink40:'rgba(39,27,27,0.40)',
  hair:'rgba(39,27,27,0.14)', oxblood:'#840016',
  cream:'#fff6d0', cream72:'rgba(255,246,208,0.72)', cream40:'rgba(255,246,208,0.40)', cream22:'rgba(255,246,208,0.22)',
  serif:'"Libre Caslon Text", "Big Caslon", "Hoefler Text", Georgia, serif', sans:'"Helvetica Neue", Helvetica, Arial, sans-serif', fig:'"Figtree", sans-serif',
  display:'"Helvetica Neue", "Archivo", Helvetica, Arial, sans-serif', red:'#e62a1e',
};

// on-brand striped placeholder (data-URI SVG) used as the slot's src fallback
function stripe(base, line, label, labelCol) {
  const svg =
    `<svg xmlns='http://www.w3.org/2000/svg' width='820' height='1520' preserveAspectRatio='xMidYMid slice'>` +
    `<defs><pattern id='p' width='17' height='17' patternTransform='rotate(135)' patternUnits='userSpaceOnUse'>` +
    `<rect width='17' height='17' fill='${base}'/><line x1='0' y1='0' x2='0' y2='17' stroke='${line}' stroke-width='7'/>` +
    `</pattern></defs><rect width='100%' height='100%' fill='url(%23p)'/>` +
    `<text x='50%' y='34%' font-family='ui-monospace, Menlo, monospace' font-size='21' letter-spacing='3' fill='${labelCol}' text-anchor='middle'>${label}</text></svg>`;
  return 'data:image/svg+xml;utf8,' + encodeURIComponent(svg);
}
const SRC_COOL = stripe('#9db7d3', '#8aa8c8', 'your still life', 'rgba(39,27,27,0.42)');
const SRC_DEEP = stripe('#88a6c6', '#769ac0', 'your image',      'rgba(39,27,27,0.40)');
const SRC_WARM = stripe('#e7d7ad', '#ddca97', 'your image',      'rgba(39,27,27,0.38)');

function Over({ children, color = T.ink40, style = {} }) {
  return (
    <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 11, letterSpacing: '0.2em', textTransform: 'uppercase', color, ...style }}>{children}</div>
  );
}

function Slot({ id, src, label }) {
  return React.createElement('image-slot', {
    id, src, placeholder: label || 'Drop an image', shape: 'rect', fit: 'cover',
    style: { position: 'absolute', inset: 0, width: '100%', height: '100%' },
  });
}

// ─────────────────────────────────────────────────────────────
// SCREEN 1 — Cover: set the session  (full-bleed image · soft blue)
// ─────────────────────────────────────────────────────────────
function ScreenWorld() {
  return (
    <IOSDevice width={402} height={874}>
      <Slot id="tithe-cover" src={SRC_COOL} label="Drop a still life" />
      {/* soft-blue world tint + legibility scrim */}
      <div style={{ position: 'absolute', inset: 0, background: 'rgba(111,151,189,0.20)' }} />
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(to top, rgba(31,22,22,0.78) 0%, rgba(31,22,22,0.12) 44%, rgba(31,22,22,0.34) 100%)' }} />

      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '60px 28px 44px', boxSizing: 'border-box' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <Brand mark="word" h={12} color={T.cream} />
          <Over color={T.cream72} style={{ fontSize: 10 }}>Thu 12 Jun</Over>
        </div>

        <div style={{ flex: 1 }} />

        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 38, lineHeight: 0.96, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.cream, margin: 0 }}>
          45 minutes for<br />deep work.
        </h1>

        {/* destination — quiet, over the image */}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', borderTop: `1px solid ${T.cream22}`, borderBottom: `1px solid ${T.cream22}`, padding: '15px 0', margin: '22px 0 24px' }}>
          <div>
            <Over color={T.cream40} style={{ fontSize: 9.5, marginBottom: 5 }}>If you step away</Over>
            <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 18, color: T.cream }}>$5 to your Future</div>
          </div>
          <span style={{ color: T.cream72, fontSize: 22, lineHeight: 1 }}>›</span>
        </div>

        <div style={{ display: 'flex', justifyContent: 'center' }}>
          <button style={{ border: 'none', cursor: 'pointer', background: T.cream, color: T.ink, fontFamily: T.sans, fontWeight: 500, fontSize: 16, letterSpacing: '0.02em', padding: '17px 40px', borderRadius: 999, display: 'flex', alignItems: 'center', gap: 12 }}>
            Begin <span style={{ fontSize: 17, opacity: 0.7 }}>→</span>
          </button>
        </div>
      </div>
    </IOSDevice>
  );
}

// ─────────────────────────────────────────────────────────────
// SCREEN 2 — Cover: holding  (full-bleed image · deep-blue, breathing)
// ─────────────────────────────────────────────────────────────
function ScreenSession() {
  return (
    <IOSDevice width={402} height={874}>
      <Slot id="tithe-hold" src={SRC_DEEP} label="Drop an image" />
      {/* the temperature wash — deep blue, layered over the image, breathing */}
      <div className="tithe-breathe" style={{ position: 'absolute', inset: 0, mixBlendMode: 'multiply', background: 'linear-gradient(168deg, rgba(120,150,182,0.62) 0%, rgba(98,128,162,0.82) 60%, rgba(79,108,142,0.92) 118%)' }} />
      <div className="tithe-breathe tithe-breathe-2" style={{ position: 'absolute', inset: 0, background: 'radial-gradient(85% 55% at 32% 76%, rgba(168,200,230,0.34) 0%, rgba(168,200,230,0) 60%)' }} />
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(to bottom, rgba(31,22,22,0.18) 0%, rgba(31,22,22,0) 30%, rgba(31,22,22,0.22) 100%)' }} />

      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', alignItems: 'center', padding: '64px 30px 44px', textAlign: 'center', boxSizing: 'border-box' }}>
        <Over color={T.cream72}>Deep work</Over>
        <div style={{ flex: 1 }} />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 46, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.cream, margin: 0 }}>38 minutes in.</h1>
        <div style={{ flex: 1 }} />
        <div style={{ marginBottom: 28, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 7 }}>
          <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 19, color: T.cream }}>$5 to your Future</div>
          <Over color={T.cream40} style={{ fontSize: 10 }}>if you step away now</Over>
        </div>
        <button style={{ background: 'transparent', cursor: 'pointer', border: `1px solid ${T.cream72}`, color: T.cream, fontFamily: T.sans, fontWeight: 500, fontSize: 15, letterSpacing: '0.02em', padding: '15px 32px', borderRadius: 999 }}>Step away</button>
      </div>
    </IOSDevice>
  );
}

// ─────────────────────────────────────────────────────────────
// SCREEN 3 — Spread: landed  (full editorial composition · warm)
// ─────────────────────────────────────────────────────────────
function LedgerRow({ name, day, value, status, accent, last }) {
  return (
    <div style={{ display: 'flex', alignItems: 'baseline', justifyContent: 'space-between', padding: '15px 0', borderTop: `1px solid ${T.hair}`, ...(last ? { borderBottom: `1px solid ${T.hair}` } : {}) }}>
      <div>
        <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 17, color: T.ink, lineHeight: 1.1 }}>{name}</div>
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 12, color: T.ink40, marginTop: 4, letterSpacing: '0.02em' }}>{day}</div>
      </div>
      <div style={{ textAlign: 'right' }}>
        <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 17, color: accent ? T.oxblood : T.ink, fontVariantNumeric: 'tabular-nums', lineHeight: 1.1 }}>{value}</div>
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 11.5, color: accent ? T.oxblood : T.ink40, marginTop: 5, letterSpacing: '0.02em' }}>{status}</div>
      </div>
    </div>
  );
}

function ScreenMoved() {
  return (
    <IOSDevice width={402} height={874}>
      <div style={{ position: 'absolute', inset: 0, background: '#ece6dc' }} />
      {/* warm landing glow — value has settled here */}
      <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(120% 56% at 50% 82%, rgba(250,247,240,0.92) 0%, rgba(236,230,220,0) 62%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', boxSizing: 'border-box' }}>
        {/* image band — the statement lives over it for editorial weight */}
        <div style={{ position: 'relative', height: 258, flex: 'none' }}>
          <Slot id="tithe-land" src={SRC_WARM} label="Drop an image" />
          <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(to top, rgba(28,20,20,0.62) 0%, rgba(28,20,20,0.04) 56%, rgba(28,20,20,0.22) 100%)' }} />
          <div style={{ position: 'absolute', left: 28, right: 28, top: 60, display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
            <Over color={T.cream72} style={{ fontSize: 10 }}>Where it went</Over>
            <Over color={T.cream72} style={{ fontSize: 10 }}>Future</Over>
          </div>
          <h1 style={{ position: 'absolute', left: 28, right: 28, bottom: 22, fontFamily: T.display, fontWeight: 900, fontSize: 31, lineHeight: 0.98, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.cream, margin: 0, maxWidth: '8.5em' }}>$5 moved to your Future.</h1>
        </div>

        {/* content */}
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', padding: '24px 28px 40px' }}>
          <Over style={{ marginBottom: 4 }}>This week</Over>
          <LedgerRow name="Deep work" day="Today" value="$5.00" status="Stepped away" accent />
          <LedgerRow name="Deep work" day="Wednesday" value="45 min" status="Completed" />
          <LedgerRow name="Morning pages" day="Tuesday" value="30 min" status="Completed" last />

          <div style={{ flex: 1 }} />

          {/* running total — the screen's quiet anchor */}
          <div style={{ display: 'flex', alignItems: 'flex-end', justifyContent: 'space-between', borderTop: `1px solid ${T.hair}`, paddingTop: 16 }}>
            <div>
              <Over color={T.ink40} style={{ fontSize: 9.5, marginBottom: 7 }}>Future to date</Over>
              <div style={{ fontFamily: T.display, fontWeight: 900, fontSize: 31, lineHeight: 1, letterSpacing: '-0.01em', color: T.ink, fontVariantNumeric: 'tabular-nums' }}>$255.00</div>
            </div>
            <button style={{ background: 'transparent', border: 'none', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 14, color: T.ink, letterSpacing: '0.04em', display: 'flex', alignItems: 'center', gap: 9, paddingBottom: 4 }}>Done <span style={{ fontSize: 16 }}>→</span></button>
          </div>
        </div>
      </div>
    </IOSDevice>
  );
}

// ─────────────────────────────────────────────────────────────
// ONBOARDING — the three-beat manifesto (Welcome · Problem · Intent)
// Shared chrome: full-bleed image · Caslon voice · ghost CTA · wordmark
// ─────────────────────────────────────────────────────────────
function Wordmark({ color = '#fff6d0' }) {
  return <div style={{ display: 'flex', justifyContent: 'center' }}><Brand mark="word" h={13} color={color} /></div>;
}

function GhostCTA({ label }) {
  return (
    <button style={{ width: '100%', background: 'transparent', cursor: 'pointer', border: `1px solid ${T.cream72}`, color: T.cream, fontFamily: T.sans, fontWeight: 500, fontSize: 13, letterSpacing: '0.18em', textTransform: 'uppercase', padding: '17px 0', borderRadius: 999 }}>{label}</button>
  );
}

const onbScrim = 'linear-gradient(to top, rgba(31,22,22,0.82) 0%, rgba(31,22,22,0.10) 46%, rgba(31,22,22,0.30) 100%)';

// 00 · Welcome — brand + the hook
function OnbWelcome() {
  return (
    <IOSDevice width={402} height={874}>
      <Slot id="tithe-onb-welcome" src={SRC_WARM} label="Drop a still life" />
      <div style={{ position: 'absolute', inset: 0, background: onbScrim }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '60px 28px 44px', boxSizing: 'border-box' }}>
        <div style={{ display: 'flex', justifyContent: 'center' }}><Brand mark="lock" h={60} color={T.cream} /></div>
        <div style={{ flex: 1 }} />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 40, lineHeight: 0.98, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.cream, margin: 0 }}>Your attention<br />has a price.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, color: T.cream72, margin: '16px 0 28px', letterSpacing: '0.01em' }}>For once, you get to set it.</p>
        <GhostCTA label="Begin" />
        <div style={{ textAlign: 'center', marginTop: 16 }}>
          <Over color={T.cream40} style={{ fontSize: 10, letterSpacing: '0.14em' }}>No account needed yet</Over>
        </div>
      </div>
    </IOSDevice>
  );
}

// 01 · Problem — the agitation, with the fade device
function OnbProblem() {
  return (
    <IOSDevice width={402} height={874}>
      {/* the campaign's declarative red — the one vibrant-red field in onboarding */}
      <div style={{ position: 'absolute', inset: 0, background: T.red }} />
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(to top, rgba(120,12,8,0.42) 0%, rgba(120,12,8,0) 52%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '60px 28px 44px', boxSizing: 'border-box' }}>
        <div style={{ display: 'flex', justifyContent: 'center' }}><Brand mark="word" h={13} color="#ffffff" /></div>
        <div style={{ flex: 1 }} />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 27, lineHeight: 1.04, letterSpacing: '-0.01em', textTransform: 'uppercase', margin: '0 0 30px' }}>
          <span style={{ color: '#ffffff' }}>Every app on your phone was designed by someone </span>
          <span style={{ color: 'rgba(255,255,255,0.5)' }}>who knows exactly what your attention is worth.</span>
        </h1>
        <button style={{ width: '100%', background: 'transparent', cursor: 'pointer', border: '1px solid rgba(255,255,255,0.7)', color: '#ffffff', fontFamily: T.sans, fontWeight: 500, fontSize: 13, letterSpacing: '0.18em', textTransform: 'uppercase', padding: '17px 0', borderRadius: 999 }}>Continue</button>
      </div>
    </IOSDevice>
  );
}

// 02 · Intent — the turn toward the user
function OnbIntent() {
  return (
    <IOSDevice width={402} height={874}>
      <Slot id="tithe-onb-intent" src={SRC_COOL} label="Drop an image" />
      <div style={{ position: 'absolute', inset: 0, background: onbScrim }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '60px 28px 44px', boxSizing: 'border-box' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <span style={{ color: T.cream72, fontSize: 24, lineHeight: 1, marginLeft: -2 }}>‹</span>
          <Wordmark />
          <span style={{ width: 12 }} />
        </div>
        <div style={{ flex: 1 }} />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.cream, margin: '0 0 30px', maxWidth: '11em' }}>For those who know what their attention is worth.</h1>
        <GhostCTA label="Continue" />
      </div>
    </IOSDevice>
  );
}

Object.assign(window, { ScreenWorld, ScreenSession, ScreenMoved, OnbWelcome, OnbProblem, OnbIntent });
