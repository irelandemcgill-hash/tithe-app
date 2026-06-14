// Tithe — Act 3 · the close: +1 Notifications · +2 Paywall · +3 Starting schedule → (11 Ready).
// +2 is the COPY PASS the chart flagged: the live paywall's first-person CTAs ("Accept my
// invitation", "begin the practice") break v2's no-first-person rule — replaced with
// "Start the free trial". The paywall sits in the espresso COMMITMENT register (matches 06 The
// Deal): T.blue Helvetica-Black headline on espresso, cream body. Anti-gamify line on +1 is
// on-brand (motion rules: never gamify). Reuses T, IOSDevice, AuditMist, SolidPill, SetupBack.

// ── +1 · Notifications priming (can be skipped; anti-gamify) ───────────────
function NotificationsPriming() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 40px', boxSizing: 'border-box' }}>
        <SetupBack />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 32, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.ink, margin: '24px 0 0' }}>Two reminders. That’s all.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '14px 0 22px', maxWidth: '23em' }}>Tithe will tell you when a scheduled session is about to start, and once before your trial ends.</p>
        <div style={{ borderTop: `1px solid ${T.hair}`, borderBottom: `1px solid ${T.hair}` }}>
          <div style={{ display: 'flex', gap: 14, padding: '15px 0' }}>
            <span style={{ flex: 'none', width: 7, height: 7, borderRadius: 99, background: T.ink, marginTop: 7 }} />
            <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14.5, lineHeight: 1.45, color: T.ink }}>A session is starting soon.</div>
          </div>
          <div style={{ display: 'flex', gap: 14, padding: '15px 0', borderTop: `1px solid ${T.hair}` }}>
            <span style={{ flex: 'none', width: 7, height: 7, borderRadius: 99, background: T.ink, marginTop: 7 }} />
            <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 14.5, lineHeight: 1.45, color: T.ink }}>Your free trial ends tomorrow.</div>
          </div>
        </div>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, lineHeight: 1.5, color: T.ink40, margin: '18px 0 0', maxWidth: '23em' }}>No streaks. No badges. No nudge to come back for its own sake.</p>
        <div style={{ flex: 1 }} />
        <SolidPill label="Continue" />
        <div style={{ textAlign: 'center', marginTop: 16 }}>
          <button style={{ background: 'none', border: 'none', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 14, color: T.ink40 }}>Not now</button>
        </div>
      </div>
    </IOSDevice>
  );
}

// ── +2 · Paywall (espresso commitment register; CTA fixed to v2) ───────────
function PlanCard({ name, price, per, note, selected }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 14, padding: '16px 18px', borderRadius: 16, background: selected ? 'rgba(255,247,220,0.1)' : 'transparent', border: selected ? `1px solid ${T.oxblood}` : '1px solid rgba(255,246,208,0.22)' }}>
      <div style={{ flex: 'none', width: 22, height: 22, borderRadius: 99, border: selected ? 'none' : '1.5px solid rgba(255,246,208,0.4)', background: selected ? T.oxblood : 'transparent', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        {selected && <span style={{ width: 7, height: 7, borderRadius: 99, background: T.cream }} />}
      </div>
      <div style={{ flex: 1 }}>
        <div style={{ fontFamily: T.sans, fontWeight: 700, fontSize: 17, color: T.cream, letterSpacing: '-0.01em' }}>{name}</div>
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 12.5, color: T.cream72, marginTop: 3 }}>{note}</div>
      </div>
      <div style={{ textAlign: 'right' }}>
        <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 17, color: T.cream, fontVariantNumeric: 'tabular-nums' }}>{price}</div>
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 11.5, color: T.cream40 }}>{per}</div>
      </div>
    </div>
  );
}
function Paywall() {
  return (
    <IOSDevice width={402} height={874} dark>
      <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(168deg, #34251f 0%, #271b1b 56%, #1d1413 120%)' }} />
      <div style={{ position: 'absolute', inset: 0, background: 'radial-gradient(80% 50% at 75% 8%, rgba(168,200,230,0.08) 0%, rgba(168,200,230,0) 60%)' }} />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 38px', boxSizing: 'border-box' }}>
        <SetupBack light />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 34, lineHeight: 1, letterSpacing: '-0.02em', textTransform: 'uppercase', color: T.blue, margin: '22px 0 0' }}>Fourteen days, free.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: 'rgba(255,246,208,0.9)', margin: '14px 0 22px', maxWidth: '22em' }}>Try the whole practice for two weeks. Keep it after, or step away before then and pay nothing.</p>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 11 }}>
          <PlanCard selected name="Yearly" price="$79" per="/year" note="Works out to $6.58 a month" />
          <PlanCard name="Monthly" price="$9.99" per="/month" note="Cancel anytime" />
        </div>
        <div style={{ marginTop: 22, borderTop: '1px solid rgba(255,246,208,0.18)', paddingTop: 14 }}>
          {[['Today','Full access begins'],['Day 12','A reminder, in case'],['Day 14','Billed, unless you’ve stepped away']].map(([d, t]) => (
            <div key={d} style={{ display: 'flex', gap: 16, padding: '6px 0' }}>
              <span style={{ flex: 'none', width: 52, fontFamily: T.sans, fontWeight: 500, fontSize: 12.5, color: T.cream72, fontVariantNumeric: 'tabular-nums' }}>{d}</span>
              <span style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13, color: 'rgba(255,246,208,0.78)' }}>{t}</span>
            </div>
          ))}
        </div>
        <div style={{ flex: 1 }} />
        <button style={{ width: '100%', background: T.cream, color: T.ink, border: 'none', borderRadius: 999, padding: '17px 0', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 13, letterSpacing: '0.18em', textTransform: 'uppercase' }}>Start the free trial</button>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 11.5, color: T.cream40, margin: '13px 0 0', textAlign: 'center' }}>Restore purchase · Terms · Privacy</p>
      </div>
    </IOSDevice>
  );
}

// ── +3 · Starting schedule (a draft built from a few answers) ──────────────
function ScheduleRow({ when, time, dur, first }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 14, padding: '16px 0', borderTop: first ? 'none' : `1px solid ${T.hair}` }}>
      <div style={{ flex: 1 }}>
        <div style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 16, color: T.ink, lineHeight: 1.1 }}>{when}</div>
        <div style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 12.5, color: T.ink40, marginTop: 3, fontVariantNumeric: 'tabular-nums' }}>{time} · {dur}</div>
      </div>
      <span style={{ fontFamily: T.sans, fontWeight: 500, fontSize: 13, color: T.ink62, letterSpacing: '0.02em' }}>Edit</span>
    </div>
  );
}
function StartingSchedule() {
  return (
    <IOSDevice width={402} height={874}>
      <AuditMist />
      <div style={{ position: 'relative', height: '100%', display: 'flex', flexDirection: 'column', padding: '58px 28px 38px', boxSizing: 'border-box' }}>
        <SetupBack />
        <h1 style={{ fontFamily: T.display, fontWeight: 900, fontSize: 30, lineHeight: 1.02, letterSpacing: '-0.018em', textTransform: 'uppercase', color: T.ink, margin: '24px 0 0' }}>A schedule to start from.</h1>
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 15, lineHeight: 1.5, color: T.ink62, margin: '13px 0 12px', maxWidth: '23em' }}>Built from your answers. Keep it, or change anything.</p>
        <div style={{ marginTop: 6 }}>
          <ScheduleRow first when="Weekday mornings" time="9:00 AM" dur="45 min" />
          <ScheduleRow when="Weekday afternoons" time="2:00 PM" dur="30 min" />
          <ScheduleRow when="Sunday evening" time="7:00 PM" dur="30 min" />
        </div>
        <button style={{ alignSelf: 'flex-start', marginTop: 14, background: 'none', border: 'none', cursor: 'pointer', fontFamily: T.sans, fontWeight: 500, fontSize: 14, color: T.ink, letterSpacing: '0.02em', display: 'flex', alignItems: 'center', gap: 8 }}><span style={{ fontSize: 18, lineHeight: 1 }}>+</span> Add a session</button>
        <div style={{ flex: 1 }} />
        <p style={{ fontFamily: T.sans, fontWeight: 400, fontSize: 13.5, color: T.ink40, margin: '0 0 16px' }}>Nothing here is fixed. You can change your schedule anytime.</p>
        <SolidPill label="Use this schedule" />
      </div>
    </IOSDevice>
  );
}

Object.assign(window, { NotificationsPriming, Paywall, StartingSchedule });
