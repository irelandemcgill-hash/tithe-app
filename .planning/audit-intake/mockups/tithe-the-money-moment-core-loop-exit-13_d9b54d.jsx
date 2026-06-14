// Tithe — the money moment (core loop exit): 13 Exit Warning → 14 Exit Confirm → 16 Receipt.
// Locked v2 copy, Future path. "Consequence without red": oxblood (one per screen) + the
// temperature arc (deep blue = still in session, deciding → warm cream = value lands → mist =
// settled record), now carried by ATMOSPHERIC fields (radial light + vignette) rather than flat
// fills — depth without the breathing motion, which the system reserves for the active session.
// No vibrant red, no em dashes, no first-person CTAs. Vocabulary: "step away", never "leave".
// Institution named only where linked (Receipt: Chase ···· 4471, matching 09b). Reuses T.

function SolidPill({ label }) {
  return <button style={{ width: '100%', background: T.ink, color: T.cream, border: 'none', borderRadius: 999, padding: '17px 0', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 13, letterSpacing: '0.18em', textTransform: 'uppercase' }}>{label}</button>;
}
function GhostPill({ label }) {
  return <button style={{ width: '100%', background: 'transparent', border: '1px solid rgba(39,27,27,0.4)', color: T.ink, borderRadius: 999, padding: '16px 0', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 13, letterSpacing: '0.18em', textTransform: 'uppercase' }}>{label}</button>;
}
function QuietAction({ label }) {
  return (
    <div style={{ textAlign: 'center', marginTop: 16 }}>
      <button style={{ background: 'none', border: 'none', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 14.5, color: T.ink62, letterSpacing: '0.02em' }}>{label}</button>
    </div>);

}

// ── 13 · Exit Warning (deep-blue temperature — still in session, deciding) ──
function ExitWarning() {
  return (
    <IOSDevice width={402} height={874}>
      <div style={{ position: 'absolute', inset: 0, background: '#a8c8e6' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '56px 28px 30px', boxSizing: 'border-box' }}>
        {/* top-left mark, like the reference logo */}
        <Brand mark="word" h={12} color={T.ink} />

        {/* big empty field */}
        <div style={{ flex: 1 }} data-comment-anchor="3334e205c8-div-33-9" />

        {/* lower-left content block */}
        <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 11, letterSpacing: '0.2em', textTransform: 'uppercase', color: T.ink40, marginBottom: 14 }}>You’re about to step away</div>
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 50, lineHeight: 0.9, letterSpacing: '-0.025em', textTransform: 'uppercase', color: T.ink, margin: 0 }}>7 minutes<br />left.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 16.5, lineHeight: 1.5, color: T.ink, margin: '18px 0 0', maxWidth: '20em' }}>Go now and <span style={{ color: T.oxblood, fontWeight: 500 }}>$5 moves to your Future.</span> Stay with it, and nothing moves.</p>

        {/* session progress — the dash glyph, nearly full */}
        <div style={{ display: 'flex', gap: 6, marginTop: 24 }}>
          {Array.from({ length: 11 }).map((_, i) => (
            <span key={i} style={{ height: 3, flex: 1, borderRadius: 2, background: i < 9 ? T.ink : 'rgba(39,27,27,0.22)' }} />
          ))}
        </div>

        {/* bottom nav pill — circular primary + label, step away stays available */}
        <div style={{ marginTop: 24, display: 'flex', alignItems: 'center', gap: 15, padding: '10px 14px 10px 10px', borderRadius: 999, background: 'rgba(255,255,255,0.34)', backdropFilter: 'blur(14px) saturate(160%)', WebkitBackdropFilter: 'blur(14px) saturate(160%)', border: '1px solid rgba(255,255,255,0.5)' }}>
          <button style={{ width: 54, height: 54, borderRadius: 999, background: '#fff', border: 'none', cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center', flex: 'none', boxShadow: '0 1px 3px rgba(39,27,27,0.12)' }}>
            <span style={{ fontSize: 22, color: T.ink, lineHeight: 1, marginTop: -1 }}>→</span>
          </button>
          <span style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 15.5, color: T.ink, letterSpacing: '0.02em' }}>Keep going</span>
          <div style={{ flex: 1 }} />
          <button style={{ background: 'none', border: 'none', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 14, color: 'rgba(39,27,27,0.6)', letterSpacing: '0.02em', paddingRight: 6 }}>Step away</button>
        </div>
      </div>
    </IOSDevice>);

}

// ── 14 · Exit Confirm (warm cream — value lands; the transparent charge) ───
function ExitConfirm() {
  return (
    <IOSDevice width={402} height={874}>
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(180deg, #efe9df 0%, #ebe5da 52%, #e6dfd2 100%)' }} />
      {/* warm light pools where the amount sits */}
      <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(78% 42% at 50% 52%, rgba(250,248,242,0.95) 0%, rgba(236,230,220,0) 64%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 30px 40px', boxSizing: 'border-box' }}>
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: 0 }}>Your tithe is due.</h1>
        <div style={{ flex: 1 }} />
        {/* the hero amount */}
        <div style={{ padding: '4px 0 0' }}>
          <div style={{ display: 'flex', alignItems: 'flex-end', gap: 15 }}>
            <span style={{ fontFamily: T.display, fontWeight: 900, fontSize: 72, lineHeight: 0.82, letterSpacing: '-0.025em', color: T.oxblood, fontVariantNumeric: 'tabular-nums' }}>$5.00</span>
            <span style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 15, lineHeight: 1.2, color: T.ink, paddingBottom: 7 }}>to your<br />Future</span>
          </div>
          <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14, lineHeight: 1.5, color: T.ink62, margin: '24px 0 0', maxWidth: '24em' }}>Settles to your linked account in 1 to 3 business days. You’ll get a confirmation when it does.</p>
        </div>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15.5, lineHeight: 1.5, color: T.ink, margin: '24px 0 0', maxWidth: '21em' }}>You set this consequence. We’re just keeping your word.</p>
        <div style={{ flex: 1 }} />
        <SolidPill label="Confirm and step away" />
        <QuietAction label="Go back" />
      </div>
    </IOSDevice>);

}

// ── 16 · Receipt (mist — the settled record, as an artifact) ───────────────
const MONO = 'ui-monospace, "SF Mono", Menlo, monospace';
function ReceiptRow({ label, value, mono, accent, status, last }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '14px 0', borderTop: `1px solid ${T.hair}`, ...(last ? { borderBottom: `1px solid ${T.hair}` } : {}) }}>
      <span style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 12, letterSpacing: '0.06em', textTransform: 'uppercase', color: T.ink40 }}>{label}</span>
      {status ?
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, fontFamily: T.sans, fontWeight: 500, fontSize: 15, color: T.ink }}>
          <span style={{ width: 7, height: 7, borderRadius: 99, background: T.ink40 }} />{status}
        </span> :

      <span style={{ fontFamily: mono ? MONO : T.sans, fontWeight: 500, fontSize: mono ? 14 : 15, color: accent ? T.oxblood : T.ink, fontVariantNumeric: 'tabular-nums', letterSpacing: mono ? '0.02em' : 0 }}>{value}</span>
      }
    </div>);

}
function Receipt() {
  return (
    <IOSDevice width={402} height={874}>
      <div style={{ position: 'absolute', inset: 0, background: '#eaf0f7' }} />
      <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(120% 64% at 50% 0%, #dde7f4 0%, #eaf0f7 56%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 36, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: 0 }}>What moved.</h1>
        <div style={{ fontFamily: MONO, fontSize: 11, letterSpacing: '0.08em', color: T.ink40, marginTop: 12, textTransform: 'uppercase' }}>Recorded · Jun 13, 2026 · 2:47 PM</div>
        <div style={{ marginTop: 22 }}>
          <ReceiptRow label="Amount" value="$5.00" accent />
          <ReceiptRow label="Destination" value="Your Future" />
          <ReceiptRow label="Account" value="Chase ···· 4471" mono />
          <ReceiptRow label="Reference" value="TX 8829-0461" mono />
          <ReceiptRow label="Status" status="Pending · settles by Jun 16" last />
        </div>
        <div style={{ flex: 1 }} />
        <div style={{ display: 'flex', alignItems: 'flex-end', justifyContent: 'space-between', borderTop: `1px solid ${T.hair}`, paddingTop: 15 }}>
          <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 11, letterSpacing: '0.06em', textTransform: 'uppercase', color: T.ink40 }}>Future to date</div>
          <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 17, color: T.ink, fontVariantNumeric: 'tabular-nums' }}>$255.00</div>
        </div>
        <div style={{ margin: '20px 0 16px' }}>
          <span style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, color: T.ink62 }}>Something look wrong? </span>
          <button style={{ background: 'none', border: 'none', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 13.5, color: T.ink, textDecoration: 'underline', textUnderlineOffset: '2px' }}>Contact support</button>
        </div>
        <GhostPill label="Back to History" />
      </div>
    </IOSDevice>);

}

Object.assign(window, { ExitWarning, ExitConfirm, Receipt });