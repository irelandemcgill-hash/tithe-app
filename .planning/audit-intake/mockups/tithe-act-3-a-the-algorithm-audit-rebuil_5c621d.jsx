// Tithe — Act 3 · A — the ALGORITHM AUDIT, rebuilt as the SWIPE quiz (June 2026 spec).
// Binary swipe mechanic: right = yes/this-one, left = no/not-this. Card tilts into the drag;
// the edge BLUSHES — warm (cream) on a right-hold, cool (deep blue) on a left-hold. No
// progress bar, no step counter, no "3 of 9": each card is complete in itself. Back arrow
// top-left only. Q5 (apps) and the path-resolution screen break to a TAP grid. Ends on the
// plan confirmation.
//
// SYSTEM NOTE — the spec asks for red-left / green-blush. The Tithe palette has no green and
// reserves red (campaign + oxblood = money). So the affordance is translated into the app's
// own temperature metaphor: right warms toward cream (affirm/land), left cools toward deep
// blue (recede). Two-option cards (1.4 / 2.2 / 4.3) warm on BOTH sides — neither cools —
// matching the spec's "neither blushes red, both green-leaning."
//
// Reuses T, Over, Slot, SRC_DEEP, IOSDevice, Brand, SolidPill (shared window scope).

// warm-paper card surface on the cool mist canvas — elevation by tone + hairline, never shadow
const CARD_PAPER = '#fcfbf9'; // clean warm-white (reads cream, not yellow)
const WARM_EDGE  = 'rgba(255,246,208,0.96)'; // brand-cream blush — the "yes / this one" temperature
const COOL_EDGE  = 'rgba(111,151,189,0.62)'; // deep-blue blush — the "no / not this" temperature
const WARM_LINE  = 'rgba(198,168,92,0.45)';
const COOL_LINE  = 'rgba(79,108,142,0.65)';

// ── the mist working canvas (matches the rest of the audit) ─────────────────
function SwipeMist() {
  return (
    <React.Fragment>
      <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(120% 80% at 50% 0%, #dde7f4 0%, #eaf0f7 58%)' }} />
      <div style={{ position: 'absolute', inset: 0, opacity: 0.5, backgroundImage: 'radial-gradient(rgba(39,27,27,0.022) 1px, transparent 1px)', backgroundSize: '3px 3px' }} />
    </React.Fragment>
  );
}

function BackOnly({ color = T.ink62 }) {
  return <span style={{ color, fontSize: 23, lineHeight: 1, alignSelf: 'flex-start' }}>‹</span>;
}

// ── the resting cards behind the active one — a deck read by tone + hairline ──
function DeckBehind() {
  return (
    <React.Fragment>
      <div style={{ position: 'absolute', left: 16, right: 16, top: 26, bottom: 0, borderRadius: 22, background: '#e7eaef', border: `1px solid ${T.hair}` }} />
      <div style={{ position: 'absolute', left: 8, right: 8, top: 13, bottom: 0, borderRadius: 22, background: '#f1f3f6', border: `1px solid ${T.hair}` }} />
    </React.Fragment>
  );
}

// ── the swipe card ──────────────────────────────────────────────────────────
// state: 'rest' | 'right' | 'left'    twoOption: both sides warm, no cool edge
function SwipeCard({ cluster, question, hint, state = 'rest', yes, no, twoOption = false }) {
  const swiping = state === 'right' || state === 'left';
  const right = state === 'right';
  // two-option cards warm on either side; binary cards cool on the left
  const edgeWarm = right || (twoOption && state === 'left');
  const tx = right ? 40 : state === 'left' ? -40 : 0;
  const rot = right ? 6 : state === 'left' ? -6 : 0;
  const committed = right ? yes : no;

  return (
    <div style={{ position: 'relative', flex: 1, display: 'flex', alignItems: 'stretch' }}>
      <DeckBehind />
      <div style={{
        position: 'relative', flex: 1, borderRadius: 22, background: CARD_PAPER,
        border: `1px solid ${swiping ? (edgeWarm ? WARM_LINE : COOL_LINE) : T.hair}`,
        transform: `translateX(${tx}px) rotate(${rot}deg)`, transformOrigin: '50% 120%',
        overflow: 'hidden', display: 'flex', flexDirection: 'column', padding: '30px 28px 26px', boxSizing: 'border-box',
      }}>
        {/* edge blush — the temperature reveal */}
        {swiping && (
          <div style={{
            position: 'absolute', top: 0, bottom: 0, width: '52%',
            ...(edgeWarm ? { right: 0, background: `linear-gradient(to left, ${WARM_EDGE} 0%, rgba(255,246,208,0) 100%)` }
                         : { left: 0, background: `linear-gradient(to right, ${COOL_EDGE} 0%, rgba(111,151,189,0) 100%)` }),
          }} />
        )}

        {/* stamp — the committed direction, rotated like a hand-marked card */}
        {swiping && (
          <div style={{
            position: 'absolute', top: 26, ...(edgeWarm ? { right: 24 } : { left: 24 }),
            transform: `rotate(${edgeWarm ? -9 : 9}deg)`, padding: '7px 14px', borderRadius: 9,
            border: `2px solid ${T.ink}`, background: 'rgba(253,250,243,0.7)',
            fontFamily: T.display, fontWeight: 900, fontSize: 17, letterSpacing: '0.04em', textTransform: 'uppercase', color: T.ink,
          }}>{twoOption ? committed.stamp : (right ? 'Yes' : 'No')}</div>
        )}

        <div style={{ position: 'relative' }}>
          <Over color={T.ink40} style={{ fontSize: 10 }}>{cluster}</Over>
        </div>
        <div style={{ position: 'relative', flex: 1, display: 'flex', alignItems: 'center' }}>
          <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 31, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: 0, textWrap: 'balance' }}>{question}</h1>
        </div>

        {/* revealed committed answer (mid-gesture) OR the resting hint */}
        <div style={{ position: 'relative', minHeight: 22 }}>
          {swiping ? (
            <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 15.5, color: T.ink, lineHeight: 1.35 }}>{committed.copy}</div>
          ) : (
            <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, color: T.ink40, lineHeight: 1.4 }}>{hint}</div>
          )}
        </div>
      </div>
    </div>
  );
}

// faint, off-card gesture teacher (not a progress bar) — both warm on two-option cards
function GestureHint({ leftLabel = 'No', rightLabel = 'Yes', twoOption = false }) {
  const dot = (warm) => ({ width: 7, height: 7, borderRadius: 999, background: warm ? '#d9b94e' : T.blueDeep, opacity: 0.8 });
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', margin: '20px 4px 0' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 9 }}>
        <span style={{ color: T.ink40, fontSize: 17, lineHeight: 1 }}>‹</span>
        <div style={dot(twoOption)} />
        <span style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 12, letterSpacing: '0.02em', color: T.ink62 }}>{leftLabel}</span>
      </div>
      <div style={{ display: 'flex', alignItems: 'center', gap: 9 }}>
        <span style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 12, letterSpacing: '0.02em', color: T.ink62 }}>{rightLabel}</span>
        <div style={dot(true)} />
        <span style={{ color: T.ink40, fontSize: 17, lineHeight: 1 }}>›</span>
      </div>
    </div>
  );
}

function SwipeFrame({ children, hint }) {
  return (
    <IOSDevice width={402} height={874}>
      <SwipeMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '56px 26px 40px', boxSizing: 'border-box' }}>
        <BackOnly />
        <div style={{ height: 18 }} />
        {children}
        {hint}
      </div>
    </IOSDevice>
  );
}

// ════════════════════════════════════════════════════════════════════════════
// INTRO — image-led cover · single tap to begin (no swipe)
// ════════════════════════════════════════════════════════════════════════════
function SwipeIntro() {
  return (
    <IOSDevice width={402} height={874}>
      <Slot id="swipe-audit-cover" src={SRC_DEEP} label="Drop an image" />
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(168deg, rgba(79,108,142,0.46) 0%, rgba(60,86,118,0.64) 60%, rgba(46,68,96,0.80) 120%)', mixBlendMode: 'multiply' }} />
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(to top, rgba(20,24,33,0.88) 0%, rgba(20,24,33,0.10) 52%, rgba(20,24,33,0.30) 100%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '56px 28px 44px', boxSizing: 'border-box' }}>
        <BackOnly color={T.cream72} />
        <div style={{ flex: 1 }} />
        <Over color={T.cream40} style={{ fontSize: 10, marginBottom: 18 }}>The Algorithm Audit</Over>
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 38, lineHeight: 0.98, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.red, margin: 0 }}>Most apps know<br />what your time<br />is worth.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 16.5, lineHeight: 1.5, color: T.cream72, margin: '20px 0 0', maxWidth: '20em' }}>This is where you decide what to do about it. A few questions. A plan that’s already yours when you’re done.</p>
        <div style={{ flex: 1 }} />
        <div style={{ textAlign: 'center', fontFamily: T.sans, fontWeight: 500, fontSize: 13, letterSpacing: '0.04em', color: T.cream72 }}>Tap anywhere to begin</div>
      </div>
    </IOSDevice>
  );
}

// ════════════════════════════════════════════════════════════════════════════
// 1.1 — binary card, at REST (the deck the user meets)
// ════════════════════════════════════════════════════════════════════════════
function SwipeRest() {
  return (
    <SwipeFrame hint={<GestureHint />}>
      <SwipeCard
        cluster="Time + Life Shape"
        question="Does your week follow a clear structure?"
        hint="Swipe to answer. Right for yes, left for no."
        state="rest"
      />
    </SwipeFrame>
  );
}

// ════════════════════════════════════════════════════════════════════════════
// 1.1 — mid-swipe RIGHT (warms · "yes")
// ════════════════════════════════════════════════════════════════════════════
function SwipeRight() {
  return (
    <SwipeFrame hint={<GestureHint />}>
      <SwipeCard
        cluster="Time + Life Shape"
        question="Does your week follow a clear structure?"
        state="right"
        yes={{ copy: 'Yes, most days follow a pattern.' }}
        no={{ copy: 'No, not really.' }}
      />
    </SwipeFrame>
  );
}

// ════════════════════════════════════════════════════════════════════════════
// 1.1 — mid-swipe LEFT (cools · "no")
// ════════════════════════════════════════════════════════════════════════════
function SwipeLeft() {
  return (
    <SwipeFrame hint={<GestureHint />}>
      <SwipeCard
        cluster="Time + Life Shape"
        question="Does your week follow a clear structure?"
        state="left"
        yes={{ copy: 'Yes, most days follow a pattern.' }}
        no={{ copy: 'No, not really.' }}
      />
    </SwipeFrame>
  );
}

// ════════════════════════════════════════════════════════════════════════════
// 1.4 — TWO-OPTION card (both affirmative · neither cools)
// ════════════════════════════════════════════════════════════════════════════
function SwipeTwoOption() {
  return (
    <SwipeFrame hint={<GestureHint leftLabel="Afternoons" rightLabel="Evenings" twoOption />}>
      <SwipeCard
        cluster="Time + Life Shape"
        question="Afternoons, or evenings?"
        state="left"
        twoOption
        yes={{ copy: 'Evenings. Once the day clears.', stamp: 'Evenings' }}
        no={{ copy: 'Afternoons. That’s when I’m moving.', stamp: 'Afternoons' }}
      />
    </SwipeFrame>
  );
}

// ════════════════════════════════════════════════════════════════════════════
// 3.2 — WHAT MATTERS values card (Cluster 2 · direct register), at rest
// ════════════════════════════════════════════════════════════════════════════
function SwipeValues() {
  return (
    <SwipeFrame hint={<GestureHint />}>
      <SwipeCard
        cluster="What Matters"
        question="Is building financial ground something you’re working on?"
        hint="What’s true for you right now."
        state="rest"
      />
    </SwipeFrame>
  );
}

// ════════════════════════════════════════════════════════════════════════════
// PATH RESOLUTION — tap-to-select (shown when 2–3 paths flag)
// ════════════════════════════════════════════════════════════════════════════
function PathRow({ name, line, on, first }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 16, padding: '20px 2px', borderTop: first ? 'none' : `1px solid ${T.hair}` }}>
      <div style={{ flex: 1 }}>
        <div style={{ fontFamily: T.display, fontWeight: 900, fontSize: 24, letterSpacing: '-0.01em', textTransform: 'uppercase', color: T.ink, lineHeight: 1 }}>{name}</div>
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14, color: T.ink62, lineHeight: 1.4, marginTop: 7 }}>{line}</div>
      </div>
      <div style={{ flex: 'none', width: 22, height: 22, borderRadius: 999, border: on ? 'none' : '1.5px solid rgba(39,27,27,0.26)', background: on ? T.oxblood : 'transparent', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        {on && <span style={{ color: T.cream, fontSize: 12, fontWeight: 700, lineHeight: 1, marginTop: -1 }}>✓</span>}
      </div>
    </div>
  );
}

function SwipePathResolve() {
  return (
    <IOSDevice width={402} height={874}>
      <SwipeMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '56px 28px 40px', boxSizing: 'border-box' }}>
        <BackOnly />
        <div style={{ flex: 1 }} />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: 0 }}>A couple of things<br />came up.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15.5, lineHeight: 1.5, color: T.ink62, margin: '14px 0 26px', maxWidth: '22em' }}>Pick the one that’s most true right now. You can always change it later.</p>
        <div>
          <PathRow first name="Future" line="Money to your savings." on />
          <PathRow name="Philanthropy" line="Money to something you believe in." />
        </div>
        <div style={{ flex: 1 }} />
        <SolidPill label="Continue" />
      </div>
    </IOSDevice>
  );
}

// ════════════════════════════════════════════════════════════════════════════
// Q5 — APP SELECTION GRID (tap mechanic · no pre-selection, no hierarchy)
// ════════════════════════════════════════════════════════════════════════════
function AppTile({ name, tint, glyph, on }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 9 }}>
      <div style={{ position: 'relative', width: 64, height: 64, borderRadius: 16, background: tint, border: on ? `2px solid ${T.oxblood}` : `1px solid ${T.hair}`, display: 'flex', alignItems: 'center', justifyContent: 'center', boxSizing: 'border-box' }}>
        <span style={{ fontFamily: T.display, fontWeight: 900, fontSize: 22, color: 'rgba(39,27,27,0.55)' }}>{glyph}</span>
        {on && <div style={{ position: 'absolute', top: -7, right: -7, width: 21, height: 21, borderRadius: 999, background: T.oxblood, border: '2px solid #eaf0f7', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><span style={{ color: T.cream, fontSize: 10, fontWeight: 700, lineHeight: 1 }}>✓</span></div>}
      </div>
      <span style={{ fontFamily: T.sans, fontWeight: on ? 500 : 400, fontSize: 11.5, color: on ? T.ink : T.ink62, letterSpacing: '0.01em' }}>{name}</span>
    </div>
  );
}

function SwipeAppGrid() {
  const apps = [
    { name: 'Instagram', glyph: 'I', tint: '#f0e6ee', on: true },
    { name: 'TikTok', glyph: 'T', tint: '#e6eef0', on: true },
    { name: 'YouTube', glyph: 'Y', tint: '#f0e7e6', on: false },
    { name: 'X', glyph: 'X', tint: '#e8eaec', on: true },
    { name: 'Reddit', glyph: 'R', tint: '#f0e9e3', on: false },
    { name: 'Snapchat', glyph: 'S', tint: '#f0eede', on: false },
    { name: 'Facebook', glyph: 'F', tint: '#e6eaf0', on: false },
    { name: 'News', glyph: 'N', tint: '#ece8e4', on: false },
    { name: 'Safari', glyph: 'W', tint: '#e7ecf0', on: false },
  ];
  return (
    <IOSDevice width={402} height={874}>
      <SwipeMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '56px 28px 40px', boxSizing: 'border-box' }}>
        <BackOnly />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: '22px 0 0' }}>Which apps take<br />the most?</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '12px 0 26px' }}>Select as many as are true.</p>
        <div style={{ flex: 1, display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', rowGap: 22, columnGap: 12, alignContent: 'start' }}>
          {apps.map((a) => <AppTile key={a.name} {...a} />)}
        </div>
        <SolidPill label="These are the ones" />
      </div>
    </IOSDevice>
  );
}

// ════════════════════════════════════════════════════════════════════════════
// CONFIRMATION — the plan, written by someone who paid attention (editorial spread)
// ════════════════════════════════════════════════════════════════════════════
function PlanBlock({ label, children, adjust = true, first = false }) {
  return (
    <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', gap: 14, padding: '17px 0', borderTop: first ? 'none' : `1px solid ${T.hair}` }}>
      <div style={{ flex: 1 }}>
        <Over color={T.ink40} style={{ fontSize: 9.5, marginBottom: 8 }}>{label}</Over>
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15.5, lineHeight: 1.45, color: T.ink }}>{children}</div>
      </div>
      {adjust && <button style={{ flex: 'none', background: 'none', border: 'none', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 12.5, color: T.ink40, letterSpacing: '0.02em', marginTop: 18 }}>Adjust</button>}
    </div>
  );
}

function SwipeConfirm() {
  return (
    <IOSDevice width={402} height={874}>
      <SwipeMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '54px 28px 36px', boxSizing: 'border-box' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <BackOnly />
          <Brand mark="word" h={11} color={T.ink} />
          <span style={{ width: 8 }} />
        </div>
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1.0, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: '22px 0 0' }}>Here’s what<br />you’re setting.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14.5, lineHeight: 1.5, color: T.ink62, margin: '11px 0 18px' }}>Adjust anything before you begin.</p>

        <div style={{ flex: 1 }}>
          <PlanBlock first label="When">Mon–Fri mornings, starting 8:30.</PlanBlock>
          <PlanBlock label="These apps go quiet">Instagram, TikTok, and X, for the length of each session.</PlanBlock>
          <PlanBlock label="Yours" adjust={false}>You have <strong style={{ fontWeight: 500 }}>5 minutes</strong> inside each session that are yours to use however you want. The tithe only moves if you choose to step away.</PlanBlock>
          <PlanBlock label="If you step away">
            <span style={{ color: T.oxblood, fontWeight: 500 }}>$5 moves to your savings.</span>{' '}
            <span style={{ color: T.ink62 }}>Either way, it goes somewhere.</span>
          </PlanBlock>
        </div>

        <SolidPill label="This is my plan" />
      </div>
    </IOSDevice>
  );
}

Object.assign(window, {
  SwipeIntro, SwipeRest, SwipeRight, SwipeLeft, SwipeTwoOption, SwipeValues,
  SwipePathResolve, SwipeAppGrid, SwipeConfirm,
});
