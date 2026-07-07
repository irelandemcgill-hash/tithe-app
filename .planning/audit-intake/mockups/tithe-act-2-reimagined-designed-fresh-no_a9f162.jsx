// Tithe — Act 2, REIMAGINED (designed fresh, not from the screenshots).
// Concept: the path choice is "choosing a chapter," not filling a form.
// No progress bar (→ quiet Caslon chapter numeral) · no icon-cards (→ full-bleed
// bands, Roman numerals, big Caslon) · 05.5 becomes a dusk-suede COVER.
// Reuses T, Over, Brand, SUEDE, SuedeBG from earlier scripts (shared scope).

// quiet editorial chrome — a back tick + a Caslon chapter numeral, no progress bar
function ChapterTop({ light }) {
  const c = light ? T.cream72 : T.ink62;
  return (
    <div style={{ display: 'flex', alignItems: 'center' }}>
      <span style={{ color: c, fontSize: 22, lineHeight: 1, marginTop: -3 }}>‹</span>
    </div>
  );
}

function InkGhostCTA({ label }) {
  return <button style={{ width: '100%', background: 'transparent', cursor: 'pointer', border: '1px solid rgba(39,27,27,0.4)', color: T.ink, fontFamily: T.sans, fontWeight: 500, fontSize: 13, letterSpacing: '0.18em', textTransform: 'uppercase', padding: '16px 0', borderRadius: 999 }}>{label}</button>;
}
function CreamGhostCTA({ label }) {
  return <button style={{ width: '100%', background: 'transparent', cursor: 'pointer', border: `1px solid ${T.cream72}`, color: T.cream, fontFamily: T.sans, fontWeight: 500, fontSize: 13, letterSpacing: '0.18em', textTransform: 'uppercase', padding: '16px 0', borderRadius: 999 }}>{label}</button>;
}

// ── glass surfaces (Ireland) ──
function GlassCard({ name, essence, selected }) {
  return (
    <div style={{
      display: 'flex', alignItems: 'center', gap: 14, padding: '17px 18px', borderRadius: 16,
      background: selected ? 'rgba(255,247,220,0.5)' : 'rgba(255,255,255,0.4)',
      backdropFilter: 'blur(16px) saturate(180%)', WebkitBackdropFilter: 'blur(16px) saturate(180%)',
      border: selected ? '1px solid rgba(132,0,22,0.22)' : '1px solid rgba(255,255,255,0.6)',
      boxShadow: '0 1px 3px rgba(39,27,27,0.06), inset 0 1px 0 rgba(255,255,255,0.6)',
    }}>
      <div style={{ flex: 1 }}>
        <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 22, color: T.ink, lineHeight: 1.05 }}>{name}</div>
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13, color: T.ink62, lineHeight: 1.4, marginTop: 6 }}>{essence}</div>
      </div>
      <div style={{ flex: 'none', width: 22, height: 22, borderRadius: 99, border: selected ? 'none' : '1.5px solid rgba(39,27,27,0.26)', background: selected ? T.oxblood : 'transparent', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        {selected && <span style={{ width: 7, height: 7, borderRadius: 99, background: T.cream }} />}
      </div>
    </div>
  );
}
function GlassCTA({ label }) {
  return (
    <button style={{ width: '100%', borderRadius: 999, padding: '16px 0', cursor: 'pointer', color: T.ink, fontFamily: T.sans, fontWeight: 500, fontSize: 13, letterSpacing: '0.18em', textTransform: 'uppercase',
      background: 'rgba(255,255,255,0.42)', backdropFilter: 'blur(16px) saturate(180%)', WebkitBackdropFilter: 'blur(16px) saturate(180%)',
      border: '1px solid rgba(255,255,255,0.65)', boxShadow: '0 1px 3px rgba(39,27,27,0.07), inset 0 1px 0 rgba(255,255,255,0.7)' }}>{label}</button>
  );
}

// ── 04 · How it works — an editorial opener + a contents preview ──
function IndexRow({ name, essence, last }) {
  return (
    <div style={{ padding: '14px 0', borderTop: `1px solid ${T.hair}`, ...(last ? { borderBottom: `1px solid ${T.hair}` } : {}) }}>
      <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 20, color: T.ink, lineHeight: 1.1 }}>{name}</div>
      <div style={{ fontFamily: T.sans, fontSize: 12.5, color: T.ink62, lineHeight: 1.42, marginTop: 4 }}>{essence}</div>
    </div>
  );
}

// scrolling widget card — full-bleed image (fillable), big Caslon name, glass affordance
function WidgetCard({ id, src, name, essence, selected }) {
  return (
    <div style={{ position: 'relative', height: 208, borderRadius: 22, overflow: 'hidden', flex: 'none', boxShadow: selected ? `0 0 0 2px ${T.oxblood}` : '0 1px 3px rgba(39,27,27,0.10)' }}>
      <Slot id={id} src={src} label="Drop an image" />
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(to top, rgba(24,18,22,0.74) 0%, rgba(24,18,22,0.04) 58%, rgba(24,18,22,0.18) 100%)' }} />
      <div style={{ position: 'absolute', top: 13, right: 13, width: 36, height: 36, borderRadius: 99, background: 'rgba(255,255,255,0.2)', backdropFilter: 'blur(10px)', WebkitBackdropFilter: 'blur(10px)', border: '1px solid rgba(255,255,255,0.3)', display: 'flex', alignItems: 'center', justifyContent: 'center', color: T.cream, fontSize: 16 }}>↗</div>
      {selected && <div style={{ position: 'absolute', top: 17, left: 17, fontFamily: T.sans, fontWeight: 600, fontSize: 10, letterSpacing: '0.14em', textTransform: 'uppercase', color: T.cream, background: 'rgba(132,0,22,0.88)', padding: '5px 11px', borderRadius: 99 }}>Chosen</div>}
      <div style={{ position: 'absolute', left: 18, right: 18, bottom: 16 }}>
        <div style={{ fontFamily: T.sans, fontWeight: 700, fontSize: 27, color: T.cream, lineHeight: 1, letterSpacing: '-0.01em' }}>{name}</div>
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 12.5, color: T.cream72, lineHeight: 1.4, marginTop: 6 }}>{essence}</div>
      </div>
    </div>
  );
}

// big, airy Move/Save/Give entry — no PowerPoint dividers
function VerbEntry({ name, essence }) {
  return (
    <div>
      <div style={{ fontFamily: T.sans, fontWeight: 700, fontSize: 27, color: T.ink, lineHeight: 1, letterSpacing: '-0.01em' }}>{name}</div>
      <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, color: T.ink62, lineHeight: 1.45, marginTop: 8 }}>{essence}</div>
    </div>
  );
}

function AltAct04() {
  return (
    <IOSDevice width={402} height={874}>
      <div style={{ minHeight: '100%', background: '#eaf0f7', padding: '58px 20px 28px', boxSizing: 'border-box' }}>
        <div style={{ padding: '0 4px' }}>
          <ChapterTop />
          <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 25, lineHeight: 1.04, letterSpacing: '-0.015em', textTransform: 'uppercase', color: T.ink, margin: '22px 0 0' }}>Your attention has always had a price. Now you decide what it’s worth.</h1>
          <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '12px 0 22px' }}>Choose where your attention goes if you step away. Three destinations, all yours.</p>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
          <WidgetCard id="w04-move" src={SRC_COOL} name="Move" essence="Your body doesn’t negotiate with your feed." />
          <WidgetCard id="w04-save" src={SRC_DEEP} name="Save" essence="See it through, or fund your future either way." />
          <WidgetCard id="w04-give" src={SRC_WARM} name="Give" essence="See it through, or fund something worth leaving for." />
        </div>
        <div style={{ marginTop: 18 }}><InkGhostCTA label="Continue" /></div>
      </div>
    </IOSDevice>
  );
}

// ── 05 · What do you value — the triptych of chapters ──
function ValueBand({ num, name, essence, selected }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 18, padding: '19px 28px', background: selected ? T.butter : 'transparent', borderTop: `1px solid ${T.hair}` }}>
      <span style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 15, color: selected ? T.oxblood : 'rgba(39,27,27,0.30)', width: 28, flex: 'none', letterSpacing: '0.04em' }}>{num}</span>
      <div style={{ flex: 1 }}>
        <div style={{ fontFamily: T.sans, fontWeight: 700, fontSize: 23, color: T.ink, lineHeight: 1.04, letterSpacing: '-0.01em' }}>{name}</div>
        <div style={{ fontFamily: T.sans, fontSize: 12.5, color: T.ink62, lineHeight: 1.4, marginTop: 5 }}>{essence}</div>
      </div>
      {selected && <span style={{ width: 8, height: 8, borderRadius: 99, background: T.oxblood, flex: 'none' }} />}
    </div>
  );
}

function AltAct05() {
  return (
    <IOSDevice width={402} height={874}>
      <div style={{ minHeight: '100%', background: '#eaf0f7', padding: '58px 20px 28px', boxSizing: 'border-box' }}>
        <div style={{ padding: '0 4px' }}>
          <ChapterTop />
          <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: '24px 0 0' }}>What do you value?</h1>
          <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15.5, lineHeight: 1.5, color: T.ink62, margin: '12px 0 22px' }}>Everyone’s answer is different. Choose the one that feels like yours.</p>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
          <WidgetCard id="w05-future" src={SRC_DEEP} name="Future" essence="Every distraction becomes a deposit." selected />
          <WidgetCard id="w05-fitness" src={SRC_COOL} name="Fitness" essence="Every distraction becomes a reason to move." />
          <WidgetCard id="w05-philanthropy" src={SRC_WARM} name="Philanthropy" essence="Every distraction becomes a contribution." />
        </div>
        <div style={{ marginTop: 18 }}><InkGhostCTA label="Continue" /></div>
      </div>
    </IOSDevice>
  );
}

// ── 05.5 · Made concrete — the dusk-suede COVER (method-aware) ──
function AltPath055({ path, headline, lines, cta }) {
  return (
    <IOSDevice width={402} height={874}>
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(168deg, #34251f 0%, #271b1b 56%, #1d1413 120%)' }} />
      <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(80% 50% at 75% 10%, rgba(255,246,208,0.07) 0%, rgba(255,246,208,0) 60%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '56px 28px 40px', boxSizing: 'border-box' }}>
        <ChapterTop light />
        <div style={{ flex: 1 }} />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 32, lineHeight: 1.02, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.blue, margin: 0, maxWidth: '11em' }}>{headline}</h1>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 15, marginTop: 34 }}>
          {lines.map((l, i) => <p key={i} style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 16.5, lineHeight: 1.58, color: 'rgba(255,246,208,0.9)', margin: 0 }}>{l}</p>)}
        </div>
        <div style={{ flex: 1 }} />
        <CreamGhostCTA label={cta} />
      </div>
    </IOSDevice>
  );
}

function AltPath055Future() {
  return <AltPath055 path="Future" headline={<>You’ve always paid to scroll.<br />Now scrolling pays you.</>} cta="Connect account"
    lines={[
      "Set an amount before each session. The moment you choose to step away, that amount moves directly into your financial account, whether that’s savings, investments, or both.",
      "The apps still get your attention. But now, so do you.",
    ]} />;
}
function AltPath055Fitness() {
  return <AltPath055 path="Fitness" headline="Your goals unlock your feed." cta="Connect Health"
    lines={[
      "When you set a Tithe, you’re making a commitment to yourself first. The apps that fuel your excuses go quiet until you hit your goals.",
      "Your goals don’t compete with your screen time anymore. They come before it.",
    ]} />;
}
function AltPath055Philanthropy() {
  return <AltPath055 path="Philanthropy" headline={<>Your attention has always funded someone.<br />Now you choose who.</>} cta="Continue"
    lines={[
      "When you set a Tithe, you decide in advance what your distraction is worth. The moment you choose to step away, that amount goes directly to a cause you believe in.",
      "Every contribution is real, receipted, and yours to direct.",
    ]} />;
}

Object.assign(window, { AltAct04, AltAct05, AltPath055Future, AltPath055Fitness, AltPath055Philanthropy });
