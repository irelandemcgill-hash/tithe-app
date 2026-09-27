/* @ds-bundle: {"format":4,"namespace":"TitheDesignSystem_dd83cb","components":[{"name":"Avatar","sourcePath":"components/display/Avatar.jsx"},{"name":"Badge","sourcePath":"components/display/Badge.jsx"},{"name":"Card","sourcePath":"components/display/Card.jsx"},{"name":"ProgressRing","sourcePath":"components/display/ProgressRing.jsx"},{"name":"Stat","sourcePath":"components/display/Stat.jsx"},{"name":"Tag","sourcePath":"components/display/Tag.jsx"},{"name":"Banner","sourcePath":"components/feedback/Banner.jsx"},{"name":"Dialog","sourcePath":"components/feedback/Dialog.jsx"},{"name":"Tooltip","sourcePath":"components/feedback/Tooltip.jsx"},{"name":"Button","sourcePath":"components/forms/Button.jsx"},{"name":"Checkbox","sourcePath":"components/forms/Checkbox.jsx"},{"name":"IconButton","sourcePath":"components/forms/IconButton.jsx"},{"name":"Input","sourcePath":"components/forms/Input.jsx"},{"name":"Radio","sourcePath":"components/forms/Radio.jsx"},{"name":"Select","sourcePath":"components/forms/Select.jsx"},{"name":"Switch","sourcePath":"components/forms/Switch.jsx"},{"name":"Textarea","sourcePath":"components/forms/Textarea.jsx"},{"name":"Tabs","sourcePath":"components/navigation/Tabs.jsx"}],"sourceHashes":{"components/display/Avatar.jsx":"a8933735dd1e","components/display/Badge.jsx":"a37dde5941b6","components/display/Card.jsx":"f65608487ef5","components/display/ProgressRing.jsx":"6e367be2f26e","components/display/Stat.jsx":"bd8d82fad1ce","components/display/Tag.jsx":"d99fb7a40d77","components/feedback/Banner.jsx":"30a4f509e820","components/feedback/Dialog.jsx":"d0fb14da0612","components/feedback/Tooltip.jsx":"b863e0a08a76","components/forms/Button.jsx":"da2378abad9d","components/forms/Checkbox.jsx":"f381b8cd79bb","components/forms/IconButton.jsx":"18ebad68c2be","components/forms/Input.jsx":"4b95e626bcbc","components/forms/Radio.jsx":"a4c1cb898590","components/forms/Select.jsx":"c76366cadcd3","components/forms/Switch.jsx":"95e62e9a8601","components/forms/Textarea.jsx":"a67ac2653f79","components/navigation/Tabs.jsx":"19be1fcac405","ui_kits/app/FutureScreen.jsx":"d94bd9309afd","ui_kits/app/HomeScreen.jsx":"65888d946667","ui_kits/app/PhoneFrame.jsx":"05fe78f21a85","ui_kits/app/SessionScreen.jsx":"e5c3e4908caf","ui_kits/app/WelcomeScreen.jsx":"bcaae8610aa1","ui_kits/app/YouScreen.jsx":"2fdf7485d89a","ui_kits/site/SiteSections.jsx":"d9cc469c02f0"},"inlinedExternals":[],"unexposedExports":[]} */

(() => {

const __ds_ns = (window.TitheDesignSystem_dd83cb = window.TitheDesignSystem_dd83cb || {});

const __ds_scope = {};

(__ds_ns.__errors = __ds_ns.__errors || []);

// components/display/Avatar.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-avatar {
  display: inline-flex; align-items: center; justify-content: center;
  border-radius: 50%; overflow: hidden; flex: none;
  font-family: var(--font-display); font-weight: var(--fw-bold);
  background: var(--tithe-blue); color: var(--espresso-800);
  user-select: none;
}
.tithe-avatar img { width: 100%; height: 100%; object-fit: cover; display: block; }
.tithe-avatar--xs { width: 28px; height: 28px; font-size: 11px; }
.tithe-avatar--sm { width: 36px; height: 36px; font-size: 13px; }
.tithe-avatar--md { width: 44px; height: 44px; font-size: 16px; }
.tithe-avatar--lg { width: 60px; height: 60px; font-size: 22px; }
.tithe-avatar--xl { width: 88px; height: 88px; font-size: 32px; }
.tithe-avatar--ring { box-shadow: 0 0 0 2px var(--paper), 0 0 0 4px var(--border-default); }
.tithe-avatar--butter { background: var(--tithe-butter); }
.tithe-avatar--ink { background: var(--espresso-800); color: var(--paper); }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'avatar');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function initials(name = '') {
  return name.trim().split(/\s+/).slice(0, 2).map(w => w[0]).join('').toUpperCase();
}
function Avatar({
  src,
  name = '',
  size = 'md',
  tone = 'blue',
  ring = false,
  className = '',
  ...rest
}) {
  ensureCSS();
  const cls = ['tithe-avatar', `tithe-avatar--${size}`, `tithe-avatar--${tone}`, ring ? 'tithe-avatar--ring' : '', className].filter(Boolean).join(' ');
  return /*#__PURE__*/React.createElement("span", _extends({
    className: cls,
    title: name
  }, rest), src ? /*#__PURE__*/React.createElement("img", {
    src: src,
    alt: name
  }) : /*#__PURE__*/React.createElement("span", null, initials(name)));
}
Object.assign(__ds_scope, { Avatar });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/display/Avatar.jsx", error: String((e && e.message) || e) }); }

// components/display/Badge.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-badge {
  display: inline-flex; align-items: center; gap: 5px;
  font-family: var(--font-body); font-weight: var(--fw-medium);
  font-size: var(--text-2xs); line-height: 1;
  padding: 5px 10px; border-radius: var(--radius-pill);
  white-space: nowrap;
}
.tithe-badge--dot::before { content: ''; width: 6px; height: 6px; border-radius: 50%; background: currentColor; }
.tithe-badge--neutral { background: var(--bone-100); color: var(--espresso-700); }
.tithe-badge--ink { background: var(--espresso-800); color: var(--paper); }
.tithe-badge--blue { background: var(--blue-100); color: var(--blue-600); }
.tithe-badge--butter { background: var(--butter-200); color: var(--espresso-700); }
.tithe-badge--accent { background: var(--red-100); color: var(--red-700); }
.tithe-badge--solid-accent { background: var(--accent); color: #fff; }
.tithe-badge--outline { background: transparent; color: var(--text-secondary); box-shadow: inset 0 0 0 1px var(--border-strong); }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'badge');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Badge({
  children,
  variant = 'neutral',
  dot = false,
  className = '',
  ...rest
}) {
  ensureCSS();
  const cls = ['tithe-badge', `tithe-badge--${variant}`, dot ? 'tithe-badge--dot' : '', className].filter(Boolean).join(' ');
  return /*#__PURE__*/React.createElement("span", _extends({
    className: cls
  }, rest), children);
}
Object.assign(__ds_scope, { Badge });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/display/Badge.jsx", error: String((e && e.message) || e) }); }

// components/display/Card.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-card {
  background: var(--surface-card);
  border: var(--border-width) solid var(--border-subtle);
  border-radius: var(--radius-lg);
  overflow: hidden;
  font-family: var(--font-body);
  color: var(--text-primary);
  transition: box-shadow var(--dur-base) var(--ease-standard),
              transform var(--dur-base) var(--ease-out),
              border-color var(--dur-base) var(--ease-standard);
}
.tithe-card--flat { box-shadow: none; }
.tithe-card--raised { box-shadow: var(--shadow-md); border-color: transparent; }
.tithe-card--interactive { cursor: pointer; }
.tithe-card--interactive:hover { box-shadow: var(--shadow-lg); transform: translateY(-2px); border-color: transparent; }
.tithe-card--ink { background: var(--surface-ink); color: var(--paper); border-color: transparent; }
.tithe-card--blue { background: var(--tithe-blue); color: var(--espresso-800); border-color: transparent; }
.tithe-card--butter { background: var(--tithe-butter); color: var(--espresso-800); border-color: transparent; }

.tithe-card__media { display: block; width: 100%; object-fit: cover; }
.tithe-card__body { padding: var(--card-pad); }
.tithe-card--pad-lg .tithe-card__body { padding: var(--space-8); }
.tithe-card--pad-sm .tithe-card__body { padding: var(--space-4); }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'card');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Card({
  children,
  variant = 'flat',
  tone = 'default',
  pad = 'md',
  interactive = false,
  media = null,
  mediaHeight,
  className = '',
  ...rest
}) {
  ensureCSS();
  const toneClass = tone !== 'default' ? `tithe-card--${tone}` : '';
  const cls = ['tithe-card', `tithe-card--${variant}`, toneClass, `tithe-card--pad-${pad}`, interactive ? 'tithe-card--interactive' : '', className].filter(Boolean).join(' ');
  return /*#__PURE__*/React.createElement("div", _extends({
    className: cls
  }, rest), media && (typeof media === 'string' ? /*#__PURE__*/React.createElement("img", {
    className: "tithe-card__media",
    src: media,
    alt: "",
    style: mediaHeight ? {
      height: mediaHeight
    } : undefined
  }) : /*#__PURE__*/React.createElement("div", {
    className: "tithe-card__media",
    style: mediaHeight ? {
      height: mediaHeight
    } : undefined
  }, media)), /*#__PURE__*/React.createElement("div", {
    className: "tithe-card__body"
  }, children));
}
Object.assign(__ds_scope, { Card });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/display/Card.jsx", error: String((e && e.message) || e) }); }

// components/display/ProgressRing.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-ring { display: inline-flex; align-items: center; justify-content: center; position: relative; }
.tithe-ring svg { transform: rotate(-90deg); display: block; }
.tithe-ring__track { stroke: var(--border-subtle); }
.tithe-ring__fill { transition: stroke-dashoffset var(--dur-slow) var(--ease-out); stroke-linecap: round; }
.tithe-ring__label { position: absolute; display: flex; flex-direction: column; align-items: center; gap: 2px; font-family: var(--font-body); }
.tithe-ring__value { font-family: var(--font-display); font-weight: var(--fw-black); line-height: 1; color: var(--text-primary); letter-spacing: var(--ls-tight); }
.tithe-ring__cap { font-size: var(--text-2xs); letter-spacing: var(--ls-eyebrow); text-transform: uppercase; color: var(--text-muted); }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'ring');
  s.textContent = CSS;
  document.head.appendChild(s);
}
const COLORS = {
  accent: 'var(--accent)',
  blue: 'var(--blue-400)',
  ink: 'var(--espresso-800)'
};
function ProgressRing({
  value = 0,
  size = 140,
  stroke = 10,
  color = 'accent',
  label,
  caption,
  children,
  className = '',
  ...rest
}) {
  ensureCSS();
  const v = Math.max(0, Math.min(100, value));
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  const offset = c * (1 - v / 100);
  return /*#__PURE__*/React.createElement("div", _extends({
    className: ['tithe-ring', className].filter(Boolean).join(' '),
    style: {
      width: size,
      height: size
    }
  }, rest), /*#__PURE__*/React.createElement("svg", {
    width: size,
    height: size
  }, /*#__PURE__*/React.createElement("circle", {
    className: "tithe-ring__track",
    cx: size / 2,
    cy: size / 2,
    r: r,
    fill: "none",
    strokeWidth: stroke
  }), /*#__PURE__*/React.createElement("circle", {
    className: "tithe-ring__fill",
    cx: size / 2,
    cy: size / 2,
    r: r,
    fill: "none",
    stroke: COLORS[color] || color,
    strokeWidth: stroke,
    strokeDasharray: c,
    strokeDashoffset: offset
  })), /*#__PURE__*/React.createElement("div", {
    className: "tithe-ring__label"
  }, children || /*#__PURE__*/React.createElement(React.Fragment, null, label != null && /*#__PURE__*/React.createElement("span", {
    className: "tithe-ring__value",
    style: {
      fontSize: size * 0.26
    }
  }, label), caption && /*#__PURE__*/React.createElement("span", {
    className: "tithe-ring__cap"
  }, caption))));
}
Object.assign(__ds_scope, { ProgressRing });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/display/ProgressRing.jsx", error: String((e && e.message) || e) }); }

// components/display/Stat.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-stat { font-family: var(--font-body); display: flex; flex-direction: column; gap: 4px; }
.tithe-stat__label { font-size: var(--text-2xs); font-weight: var(--fw-medium); letter-spacing: var(--ls-eyebrow); text-transform: uppercase; color: var(--text-muted); }
.tithe-stat__value { font-family: var(--font-display); font-weight: var(--fw-black); line-height: 1; letter-spacing: var(--ls-tight); color: var(--text-primary); display: flex; align-items: baseline; gap: 6px; }
.tithe-stat__value--sm { font-size: var(--text-2xl); }
.tithe-stat__value--md { font-size: var(--text-4xl); }
.tithe-stat__value--lg { font-size: var(--text-5xl); }
.tithe-stat__unit { font-family: var(--font-body); font-weight: var(--fw-medium); font-size: .42em; letter-spacing: 0; color: var(--text-secondary); }
.tithe-stat__delta { font-size: var(--text-2xs); font-weight: var(--fw-medium); display: inline-flex; align-items: center; gap: 3px; }
.tithe-stat__delta--up { color: var(--success); }
.tithe-stat__delta--down { color: var(--accent); }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'stat');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Stat({
  label,
  value,
  unit,
  size = 'md',
  delta,
  deltaDir = 'up',
  className = '',
  ...rest
}) {
  ensureCSS();
  return /*#__PURE__*/React.createElement("div", _extends({
    className: ['tithe-stat', className].filter(Boolean).join(' ')
  }, rest), label && /*#__PURE__*/React.createElement("span", {
    className: "tithe-stat__label"
  }, label), /*#__PURE__*/React.createElement("span", {
    className: `tithe-stat__value tithe-stat__value--${size}`
  }, value, unit && /*#__PURE__*/React.createElement("span", {
    className: "tithe-stat__unit"
  }, unit)), delta != null && /*#__PURE__*/React.createElement("span", {
    className: `tithe-stat__delta tithe-stat__delta--${deltaDir}`
  }, deltaDir === 'up' ? '↑' : '↓', " ", delta));
}
Object.assign(__ds_scope, { Stat });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/display/Stat.jsx", error: String((e && e.message) || e) }); }

// components/display/Tag.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-tag {
  display: inline-flex; align-items: center; gap: 7px;
  font-family: var(--font-body); font-weight: var(--fw-medium); font-size: var(--text-xs); line-height: 1;
  padding: 7px 12px; border-radius: var(--radius-pill);
  background: var(--surface-card); color: var(--text-secondary);
  box-shadow: inset 0 0 0 1px var(--border-default);
  cursor: default;
  transition: box-shadow var(--dur-fast) var(--ease-standard), background var(--dur-fast) var(--ease-standard), color var(--dur-fast) var(--ease-standard);
}
.tithe-tag--selectable { cursor: pointer; }
.tithe-tag--selectable:hover { box-shadow: inset 0 0 0 1px var(--espresso-800); }
.tithe-tag--selected { background: var(--espresso-800); color: var(--paper); box-shadow: none; }
.tithe-tag__close {
  display: inline-flex; cursor: pointer; margin: -2px -4px -2px 0;
  border: 0; background: transparent; color: inherit; padding: 2px; border-radius: 50%; opacity: .6;
}
.tithe-tag__close:hover { opacity: 1; }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'tag');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Tag({
  children,
  selectable = false,
  selected = false,
  onRemove,
  className = '',
  ...rest
}) {
  ensureCSS();
  const cls = ['tithe-tag', selectable ? 'tithe-tag--selectable' : '', selected ? 'tithe-tag--selected' : '', className].filter(Boolean).join(' ');
  return /*#__PURE__*/React.createElement("span", _extends({
    className: cls
  }, rest), children, onRemove && /*#__PURE__*/React.createElement("button", {
    className: "tithe-tag__close",
    "aria-label": "Remove",
    onClick: e => {
      e.stopPropagation();
      onRemove(e);
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: "12",
    height: "12",
    viewBox: "0 0 24 24",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "2.2",
    strokeLinecap: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M18 6 6 18M6 6l12 12"
  }))));
}
Object.assign(__ds_scope, { Tag });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/display/Tag.jsx", error: String((e && e.message) || e) }); }

// components/feedback/Banner.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-banner {
  display: flex; align-items: flex-start; gap: 12px;
  font-family: var(--font-body); font-size: var(--text-sm); line-height: 1.45;
  padding: 14px 16px; border-radius: var(--radius-md);
  border: 1px solid transparent;
}
.tithe-banner__icon { flex: none; margin-top: 1px; display: flex; }
.tithe-banner__body { flex: 1; }
.tithe-banner__title { font-weight: var(--fw-semibold); color: var(--text-primary); margin-bottom: 2px; }
.tithe-banner__text { color: var(--text-secondary); }
.tithe-banner__close { flex: none; border: 0; background: transparent; cursor: pointer; color: var(--text-muted); padding: 2px; margin: -2px -4px -2px 0; border-radius: 50%; }
.tithe-banner__close:hover { color: var(--text-primary); }
.tithe-banner--info { background: var(--blue-50); border-color: color-mix(in oklch, var(--tithe-blue) 50%, transparent); }
.tithe-banner--info .tithe-banner__icon { color: var(--blue-600); }
.tithe-banner--success { background: oklch(0.95 0.04 150); border-color: color-mix(in oklch, var(--success) 35%, transparent); }
.tithe-banner--success .tithe-banner__icon { color: var(--success); }
.tithe-banner--warning { background: var(--butter-100); border-color: var(--butter-300); }
.tithe-banner--warning .tithe-banner__icon { color: var(--espresso-600); }
.tithe-banner--accent { background: var(--red-100); border-color: color-mix(in oklch, var(--accent) 35%, transparent); }
.tithe-banner--accent .tithe-banner__icon { color: var(--accent); }
.tithe-banner--ink { background: var(--espresso-800); border-color: transparent; }
.tithe-banner--ink .tithe-banner__title { color: var(--paper); }
.tithe-banner--ink .tithe-banner__text { color: var(--espresso-300); }
.tithe-banner--ink .tithe-banner__icon { color: var(--tithe-blue); }
`;
const ICONS = {
  info: 'M12 16v-5M12 8h.01M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z',
  success: 'M20 6 9 17l-5-5',
  warning: 'M12 9v4M12 17h.01M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0Z',
  accent: 'M12 9v4M12 17h.01M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0Z',
  ink: 'M12 16v-5M12 8h.01M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z'
};
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'banner');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Banner({
  variant = 'info',
  title,
  children,
  onClose,
  icon,
  className = '',
  ...rest
}) {
  ensureCSS();
  return /*#__PURE__*/React.createElement("div", _extends({
    className: ['tithe-banner', `tithe-banner--${variant}`, className].filter(Boolean).join(' '),
    role: "status"
  }, rest), /*#__PURE__*/React.createElement("span", {
    className: "tithe-banner__icon",
    "aria-hidden": "true"
  }, icon || /*#__PURE__*/React.createElement("svg", {
    width: "18",
    height: "18",
    viewBox: "0 0 24 24",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "1.7",
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: ICONS[variant] || ICONS.info
  }))), /*#__PURE__*/React.createElement("div", {
    className: "tithe-banner__body"
  }, title && /*#__PURE__*/React.createElement("div", {
    className: "tithe-banner__title"
  }, title), children && /*#__PURE__*/React.createElement("div", {
    className: "tithe-banner__text"
  }, children)), onClose && /*#__PURE__*/React.createElement("button", {
    className: "tithe-banner__close",
    "aria-label": "Dismiss",
    onClick: onClose
  }, /*#__PURE__*/React.createElement("svg", {
    width: "16",
    height: "16",
    viewBox: "0 0 24 24",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "2",
    strokeLinecap: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M18 6 6 18M6 6l12 12"
  }))));
}
Object.assign(__ds_scope, { Banner });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/feedback/Banner.jsx", error: String((e && e.message) || e) }); }

// components/feedback/Dialog.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-dialog__scrim {
  position: fixed; inset: 0; z-index: 100;
  background: color-mix(in oklch, var(--espresso-900) 55%, transparent);
  backdrop-filter: blur(3px);
  display: flex; align-items: center; justify-content: center; padding: var(--space-6);
  opacity: 0; transition: opacity var(--dur-base) var(--ease-standard);
}
.tithe-dialog__scrim[data-open="true"] { opacity: 1; }
.tithe-dialog {
  background: var(--surface-card); color: var(--text-primary);
  border-radius: var(--radius-xl); box-shadow: var(--shadow-xl);
  width: 100%; max-width: var(--dlg-w, 460px); max-height: 90vh; overflow: auto;
  font-family: var(--font-body);
  transform: translateY(8px) scale(.98); opacity: 0;
  transition: transform var(--dur-base) var(--ease-out), opacity var(--dur-base) var(--ease-out);
}
.tithe-dialog__scrim[data-open="true"] .tithe-dialog { transform: none; opacity: 1; }
.tithe-dialog__head { display: flex; align-items: flex-start; gap: 16px; padding: var(--space-6) var(--space-6) 0; }
.tithe-dialog__titles { flex: 1; }
.tithe-dialog__title { font-family: var(--font-display); font-weight: var(--fw-black); font-size: var(--text-2xl); letter-spacing: var(--ls-tight); margin: 0; }
.tithe-dialog__desc { font-size: var(--text-sm); color: var(--text-secondary); margin: 6px 0 0; line-height: 1.5; }
.tithe-dialog__close { flex: none; border: 0; background: transparent; cursor: pointer; color: var(--text-muted); padding: 4px; border-radius: 50%; }
.tithe-dialog__close:hover { color: var(--text-primary); background: rgba(30,21,21,.06); }
.tithe-dialog__body { padding: var(--space-5) var(--space-6); }
.tithe-dialog__foot { display: flex; justify-content: flex-end; gap: var(--space-3); padding: 0 var(--space-6) var(--space-6); }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'dialog');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Dialog({
  open = true,
  onClose,
  title,
  description,
  children,
  footer,
  width,
  className = '',
  ...rest
}) {
  ensureCSS();
  if (!open) return null;
  return /*#__PURE__*/React.createElement("div", {
    className: "tithe-dialog__scrim",
    "data-open": open,
    onClick: onClose
  }, /*#__PURE__*/React.createElement("div", _extends({
    className: ['tithe-dialog', className].filter(Boolean).join(' '),
    role: "dialog",
    "aria-modal": "true",
    style: width ? {
      ['--dlg-w']: typeof width === 'number' ? `${width}px` : width
    } : undefined,
    onClick: e => e.stopPropagation()
  }, rest), (title || onClose) && /*#__PURE__*/React.createElement("div", {
    className: "tithe-dialog__head"
  }, /*#__PURE__*/React.createElement("div", {
    className: "tithe-dialog__titles"
  }, title && /*#__PURE__*/React.createElement("h2", {
    className: "tithe-dialog__title"
  }, title), description && /*#__PURE__*/React.createElement("p", {
    className: "tithe-dialog__desc"
  }, description)), onClose && /*#__PURE__*/React.createElement("button", {
    className: "tithe-dialog__close",
    "aria-label": "Close",
    onClick: onClose
  }, /*#__PURE__*/React.createElement("svg", {
    width: "20",
    height: "20",
    viewBox: "0 0 24 24",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "1.8",
    strokeLinecap: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M18 6 6 18M6 6l12 12"
  })))), children && /*#__PURE__*/React.createElement("div", {
    className: "tithe-dialog__body"
  }, children), footer && /*#__PURE__*/React.createElement("div", {
    className: "tithe-dialog__foot"
  }, footer)));
}
Object.assign(__ds_scope, { Dialog });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/feedback/Dialog.jsx", error: String((e && e.message) || e) }); }

// components/feedback/Tooltip.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-tip { position: relative; display: inline-flex; }
.tithe-tip__bubble {
  position: absolute; z-index: 50; pointer-events: none;
  background: var(--espresso-800); color: var(--paper);
  font-family: var(--font-body); font-size: var(--text-2xs); font-weight: var(--fw-medium); line-height: 1.3;
  padding: 7px 10px; border-radius: var(--radius-sm); white-space: nowrap;
  box-shadow: var(--shadow-md);
  opacity: 0; transform: translateY(2px) scale(.96);
  transition: opacity var(--dur-fast) var(--ease-out), transform var(--dur-fast) var(--ease-out);
}
.tithe-tip:hover .tithe-tip__bubble, .tithe-tip:focus-within .tithe-tip__bubble { opacity: 1; transform: translateY(0) scale(1); }
.tithe-tip__bubble::after { content: ''; position: absolute; width: 7px; height: 7px; background: var(--espresso-800); transform: rotate(45deg); }
.tithe-tip--top .tithe-tip__bubble { bottom: calc(100% + 8px); left: 50%; translate: -50% 0; }
.tithe-tip--top .tithe-tip__bubble::after { bottom: -3px; left: 50%; margin-left: -3px; }
.tithe-tip--bottom .tithe-tip__bubble { top: calc(100% + 8px); left: 50%; translate: -50% 0; }
.tithe-tip--bottom .tithe-tip__bubble::after { top: -3px; left: 50%; margin-left: -3px; }
.tithe-tip--left .tithe-tip__bubble { right: calc(100% + 8px); top: 50%; translate: 0 -50%; }
.tithe-tip--left .tithe-tip__bubble::after { right: -3px; top: 50%; margin-top: -3px; }
.tithe-tip--right .tithe-tip__bubble { left: calc(100% + 8px); top: 50%; translate: 0 -50%; }
.tithe-tip--right .tithe-tip__bubble::after { left: -3px; top: 50%; margin-top: -3px; }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'tooltip');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Tooltip({
  label,
  side = 'top',
  children,
  className = '',
  ...rest
}) {
  ensureCSS();
  return /*#__PURE__*/React.createElement("span", _extends({
    className: ['tithe-tip', `tithe-tip--${side}`, className].filter(Boolean).join(' ')
  }, rest), children, /*#__PURE__*/React.createElement("span", {
    className: "tithe-tip__bubble",
    role: "tooltip"
  }, label));
}
Object.assign(__ds_scope, { Tooltip });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/feedback/Tooltip.jsx", error: String((e && e.message) || e) }); }

// components/forms/Button.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-btn {
  font-family: var(--font-body);
  font-weight: var(--fw-medium);
  font-size: var(--text-sm);
  line-height: 1;
  display: inline-flex; align-items: center; justify-content: center;
  gap: var(--space-2);
  border: var(--border-width-strong) solid transparent;
  border-radius: var(--radius-pill);
  cursor: pointer;
  white-space: nowrap;
  text-decoration: none;
  transition: background var(--dur-fast) var(--ease-standard),
              color var(--dur-fast) var(--ease-standard),
              border-color var(--dur-fast) var(--ease-standard),
              transform var(--dur-fast) var(--ease-standard),
              box-shadow var(--dur-fast) var(--ease-standard);
  -webkit-tap-highlight-color: transparent;
}
.tithe-btn:focus-visible { outline: none; box-shadow: var(--shadow-focus); }
.tithe-btn:active { transform: translateY(1px); }
.tithe-btn[disabled] { opacity: .45; cursor: not-allowed; transform: none; }

/* sizes */
.tithe-btn--sm { padding: 8px 16px; font-size: var(--text-xs); }
.tithe-btn--md { padding: 12px 22px; }
.tithe-btn--lg { padding: 16px 30px; font-size: var(--text-md); }
.tithe-btn--block { width: 100%; }

/* variants */
.tithe-btn--primary { background: var(--accent); color: #fff; }
.tithe-btn--primary:hover:not([disabled]) { background: var(--accent-hover); }
.tithe-btn--primary:active:not([disabled]) { background: var(--accent-press); }

.tithe-btn--ink { background: var(--espresso-800); color: var(--paper); }
.tithe-btn--ink:hover:not([disabled]) { background: var(--espresso-700); }

.tithe-btn--blue { background: var(--tithe-blue); color: var(--espresso-800); }
.tithe-btn--blue:hover:not([disabled]) { background: var(--blue-400); color: #fff; }

.tithe-btn--secondary { background: transparent; color: var(--espresso-800); border-color: var(--border-strong); }
.tithe-btn--secondary:hover:not([disabled]) { border-color: var(--espresso-800); background: rgba(30,21,21,0.04); }

.tithe-btn--ghost { background: transparent; color: var(--espresso-700); }
.tithe-btn--ghost:hover:not([disabled]) { background: rgba(30,21,21,0.06); }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'button');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Button({
  children,
  variant = 'primary',
  size = 'md',
  block = false,
  as = 'button',
  iconLeft = null,
  iconRight = null,
  className = '',
  ...rest
}) {
  ensureCSS();
  const Tag = as;
  const cls = ['tithe-btn', `tithe-btn--${variant}`, `tithe-btn--${size}`, block ? 'tithe-btn--block' : '', className].filter(Boolean).join(' ');
  return /*#__PURE__*/React.createElement(Tag, _extends({
    className: cls
  }, rest), iconLeft, children, iconRight);
}
Object.assign(__ds_scope, { Button });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Button.jsx", error: String((e && e.message) || e) }); }

// components/forms/Checkbox.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-check { display: inline-flex; align-items: flex-start; gap: 10px; font-family: var(--font-body); font-size: var(--text-sm); color: var(--text-primary); cursor: pointer; }
.tithe-check input { position: absolute; opacity: 0; width: 0; height: 0; }
.tithe-check__box {
  flex: none; width: 20px; height: 20px; margin-top: 1px;
  border: var(--border-width-strong) solid var(--border-strong);
  border-radius: 6px; background: var(--surface-card);
  display: flex; align-items: center; justify-content: center;
  transition: background var(--dur-fast) var(--ease-standard), border-color var(--dur-fast) var(--ease-standard);
}
.tithe-check__box svg { width: 13px; height: 13px; opacity: 0; transform: scale(.6); transition: opacity var(--dur-fast) var(--ease-out), transform var(--dur-fast) var(--ease-out); color: #fff; }
.tithe-check:hover .tithe-check__box { border-color: var(--espresso-700); }
.tithe-check input:checked + .tithe-check__box { background: var(--espresso-800); border-color: var(--espresso-800); }
.tithe-check input:checked + .tithe-check__box svg { opacity: 1; transform: scale(1); }
.tithe-check input:focus-visible + .tithe-check__box { box-shadow: var(--shadow-focus); }
.tithe-check input:disabled ~ * { opacity: .5; }
.tithe-check--accent input:checked + .tithe-check__box { background: var(--accent); border-color: var(--accent); }
.tithe-check__text { line-height: 1.4; }
.tithe-check__sub { display: block; font-size: var(--text-2xs); color: var(--text-muted); margin-top: 2px; }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'checkbox');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Checkbox({
  label,
  description,
  accent = false,
  className = '',
  ...rest
}) {
  ensureCSS();
  return /*#__PURE__*/React.createElement("label", {
    className: ['tithe-check', accent ? 'tithe-check--accent' : '', className].filter(Boolean).join(' ')
  }, /*#__PURE__*/React.createElement("input", _extends({
    type: "checkbox"
  }, rest)), /*#__PURE__*/React.createElement("span", {
    className: "tithe-check__box",
    "aria-hidden": "true"
  }, /*#__PURE__*/React.createElement("svg", {
    viewBox: "0 0 24 24",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "3.2",
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M20 6 9 17l-5-5"
  }))), (label || description) && /*#__PURE__*/React.createElement("span", {
    className: "tithe-check__text"
  }, label, description && /*#__PURE__*/React.createElement("span", {
    className: "tithe-check__sub"
  }, description)));
}
Object.assign(__ds_scope, { Checkbox });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Checkbox.jsx", error: String((e && e.message) || e) }); }

// components/forms/IconButton.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-iconbtn {
  display: inline-flex; align-items: center; justify-content: center;
  border: var(--border-width-strong) solid transparent;
  border-radius: var(--radius-pill);
  cursor: pointer; padding: 0;
  color: var(--espresso-700); background: transparent;
  transition: background var(--dur-fast) var(--ease-standard),
              color var(--dur-fast) var(--ease-standard),
              border-color var(--dur-fast) var(--ease-standard),
              transform var(--dur-fast) var(--ease-standard);
  -webkit-tap-highlight-color: transparent;
}
.tithe-iconbtn:focus-visible { outline: none; box-shadow: var(--shadow-focus); }
.tithe-iconbtn:active { transform: translateY(1px); }
.tithe-iconbtn[disabled] { opacity: .45; cursor: not-allowed; transform: none; }
.tithe-iconbtn svg { width: 1.25em; height: 1.25em; stroke-width: 1.6; }

.tithe-iconbtn--sm { width: 34px; height: 34px; font-size: 14px; }
.tithe-iconbtn--md { width: 42px; height: 42px; font-size: 16px; }
.tithe-iconbtn--lg { width: 50px; height: 50px; font-size: 19px; }

.tithe-iconbtn--ghost:hover:not([disabled]) { background: rgba(30,21,21,0.07); }
.tithe-iconbtn--outline { border-color: var(--border-default); }
.tithe-iconbtn--outline:hover:not([disabled]) { border-color: var(--espresso-800); }
.tithe-iconbtn--solid { background: var(--espresso-800); color: var(--paper); }
.tithe-iconbtn--solid:hover:not([disabled]) { background: var(--espresso-700); }
.tithe-iconbtn--accent { background: var(--accent); color: #fff; }
.tithe-iconbtn--accent:hover:not([disabled]) { background: var(--accent-hover); }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'iconbutton');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function IconButton({
  children,
  variant = 'ghost',
  size = 'md',
  label,
  className = '',
  ...rest
}) {
  ensureCSS();
  const cls = ['tithe-iconbtn', `tithe-iconbtn--${variant}`, `tithe-iconbtn--${size}`, className].filter(Boolean).join(' ');
  return /*#__PURE__*/React.createElement("button", _extends({
    className: cls,
    "aria-label": label,
    title: label
  }, rest), children);
}
Object.assign(__ds_scope, { IconButton });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/IconButton.jsx", error: String((e && e.message) || e) }); }

// components/forms/Input.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-field { display: flex; flex-direction: column; gap: 7px; font-family: var(--font-body); }
.tithe-field__label { font-size: var(--text-xs); font-weight: var(--fw-medium); color: var(--text-primary); }
.tithe-field__opt { color: var(--text-muted); font-weight: var(--fw-regular); }
.tithe-field__control {
  font-family: var(--font-body); font-size: var(--text-sm); color: var(--text-primary);
  background: var(--surface-card);
  border: var(--border-width) solid var(--border-default);
  border-radius: var(--radius-md);
  padding: 12px 14px; width: 100%;
  transition: border-color var(--dur-fast) var(--ease-standard), box-shadow var(--dur-fast) var(--ease-standard);
}
.tithe-field__control::placeholder { color: var(--text-muted); }
.tithe-field__control:hover { border-color: var(--border-strong); }
.tithe-field__control:focus { outline: none; border-color: var(--tithe-blue); box-shadow: var(--shadow-focus); }
.tithe-field__control[disabled] { opacity: .55; cursor: not-allowed; background: var(--surface-sunken); }
.tithe-field--invalid .tithe-field__control { border-color: var(--accent); }
.tithe-field--invalid .tithe-field__control:focus { box-shadow: 0 0 0 3px var(--red-100); }
.tithe-field__hint { font-size: var(--text-2xs); color: var(--text-muted); }
.tithe-field--invalid .tithe-field__hint { color: var(--accent); }
.tithe-field__wrap { position: relative; display: flex; align-items: center; }
.tithe-field__icon { position: absolute; left: 14px; display: flex; color: var(--text-muted); pointer-events: none; }
.tithe-field__icon ~ .tithe-field__control { padding-left: 40px; }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'input');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Input({
  label,
  optional = false,
  hint,
  error,
  iconLeft = null,
  id,
  className = '',
  ...rest
}) {
  ensureCSS();
  const fid = id || (label ? `f-${label.replace(/\s+/g, '-').toLowerCase()}` : undefined);
  const invalid = Boolean(error);
  return /*#__PURE__*/React.createElement("label", {
    className: ['tithe-field', invalid ? 'tithe-field--invalid' : '', className].filter(Boolean).join(' '),
    htmlFor: fid
  }, label && /*#__PURE__*/React.createElement("span", {
    className: "tithe-field__label"
  }, label, optional && /*#__PURE__*/React.createElement("span", {
    className: "tithe-field__opt"
  }, "  \xB7  optional")), /*#__PURE__*/React.createElement("span", {
    className: "tithe-field__wrap"
  }, iconLeft && /*#__PURE__*/React.createElement("span", {
    className: "tithe-field__icon"
  }, iconLeft), /*#__PURE__*/React.createElement("input", _extends({
    id: fid,
    className: "tithe-field__control",
    "aria-invalid": invalid
  }, rest))), (error || hint) && /*#__PURE__*/React.createElement("span", {
    className: "tithe-field__hint"
  }, error || hint));
}
Object.assign(__ds_scope, { Input });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Input.jsx", error: String((e && e.message) || e) }); }

// components/forms/Radio.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-radio { display: inline-flex; align-items: flex-start; gap: 10px; font-family: var(--font-body); font-size: var(--text-sm); color: var(--text-primary); cursor: pointer; }
.tithe-radio input { position: absolute; opacity: 0; width: 0; height: 0; }
.tithe-radio__dot {
  flex: none; width: 20px; height: 20px; margin-top: 1px;
  border: var(--border-width-strong) solid var(--border-strong);
  border-radius: 50%; background: var(--surface-card);
  display: flex; align-items: center; justify-content: center;
  transition: border-color var(--dur-fast) var(--ease-standard);
}
.tithe-radio__dot::after { content: ''; width: 9px; height: 9px; border-radius: 50%; background: var(--espresso-800); transform: scale(0); transition: transform var(--dur-fast) var(--ease-out); }
.tithe-radio:hover .tithe-radio__dot { border-color: var(--espresso-700); }
.tithe-radio input:checked + .tithe-radio__dot { border-color: var(--espresso-800); }
.tithe-radio input:checked + .tithe-radio__dot::after { transform: scale(1); }
.tithe-radio input:focus-visible + .tithe-radio__dot { box-shadow: var(--shadow-focus); }
.tithe-radio input:disabled ~ * { opacity: .5; }
.tithe-radio__text { line-height: 1.4; }
.tithe-radio__sub { display: block; font-size: var(--text-2xs); color: var(--text-muted); margin-top: 2px; }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'radio');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Radio({
  label,
  description,
  className = '',
  ...rest
}) {
  ensureCSS();
  return /*#__PURE__*/React.createElement("label", {
    className: ['tithe-radio', className].filter(Boolean).join(' ')
  }, /*#__PURE__*/React.createElement("input", _extends({
    type: "radio"
  }, rest)), /*#__PURE__*/React.createElement("span", {
    className: "tithe-radio__dot",
    "aria-hidden": "true"
  }), (label || description) && /*#__PURE__*/React.createElement("span", {
    className: "tithe-radio__text"
  }, label, description && /*#__PURE__*/React.createElement("span", {
    className: "tithe-radio__sub"
  }, description)));
}
Object.assign(__ds_scope, { Radio });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Radio.jsx", error: String((e && e.message) || e) }); }

// components/forms/Select.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-sel { display: flex; flex-direction: column; gap: 7px; font-family: var(--font-body); }
.tithe-sel__label { font-size: var(--text-xs); font-weight: var(--fw-medium); color: var(--text-primary); }
.tithe-sel__wrap { position: relative; display: flex; align-items: center; }
.tithe-sel__control {
  appearance: none; -webkit-appearance: none;
  font-family: var(--font-body); font-size: var(--text-sm); color: var(--text-primary);
  background: var(--surface-card);
  border: var(--border-width) solid var(--border-default);
  border-radius: var(--radius-md); padding: 12px 38px 12px 14px; width: 100%; cursor: pointer;
  transition: border-color var(--dur-fast) var(--ease-standard), box-shadow var(--dur-fast) var(--ease-standard);
}
.tithe-sel__control:hover { border-color: var(--border-strong); }
.tithe-sel__control:focus { outline: none; border-color: var(--tithe-blue); box-shadow: var(--shadow-focus); }
.tithe-sel__control[disabled] { opacity: .55; cursor: not-allowed; background: var(--surface-sunken); }
.tithe-sel__chev { position: absolute; right: 14px; pointer-events: none; color: var(--text-muted); display: flex; }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'select');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Select({
  label,
  options = [],
  placeholder,
  id,
  className = '',
  children,
  ...rest
}) {
  ensureCSS();
  const fid = id || (label ? `s-${label.replace(/\s+/g, '-').toLowerCase()}` : undefined);
  return /*#__PURE__*/React.createElement("label", {
    className: ['tithe-sel', className].filter(Boolean).join(' '),
    htmlFor: fid
  }, label && /*#__PURE__*/React.createElement("span", {
    className: "tithe-sel__label"
  }, label), /*#__PURE__*/React.createElement("span", {
    className: "tithe-sel__wrap"
  }, /*#__PURE__*/React.createElement("select", _extends({
    id: fid,
    className: "tithe-sel__control"
  }, rest), placeholder && /*#__PURE__*/React.createElement("option", {
    value: "",
    disabled: true
  }, placeholder), options.map(o => {
    const val = typeof o === 'string' ? o : o.value;
    const lab = typeof o === 'string' ? o : o.label;
    return /*#__PURE__*/React.createElement("option", {
      key: val,
      value: val
    }, lab);
  }), children), /*#__PURE__*/React.createElement("span", {
    className: "tithe-sel__chev",
    "aria-hidden": "true"
  }, /*#__PURE__*/React.createElement("svg", {
    width: "16",
    height: "16",
    viewBox: "0 0 24 24",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "1.7",
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: "m6 9 6 6 6-6"
  })))));
}
Object.assign(__ds_scope, { Select });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Select.jsx", error: String((e && e.message) || e) }); }

// components/forms/Switch.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-switch { display: inline-flex; align-items: center; gap: 12px; font-family: var(--font-body); font-size: var(--text-sm); color: var(--text-primary); cursor: pointer; }
.tithe-switch input { position: absolute; opacity: 0; width: 0; height: 0; }
.tithe-switch__track {
  flex: none; width: 46px; height: 27px; border-radius: var(--radius-pill);
  background: var(--bone-300); position: relative;
  transition: background var(--dur-base) var(--ease-standard);
}
.tithe-switch__thumb {
  position: absolute; top: 3px; left: 3px; width: 21px; height: 21px; border-radius: 50%;
  background: #fff; box-shadow: var(--shadow-sm);
  transition: transform var(--dur-base) var(--ease-out);
}
.tithe-switch input:checked + .tithe-switch__track { background: var(--accent); }
.tithe-switch input:checked + .tithe-switch__track .tithe-switch__thumb { transform: translateX(19px); }
.tithe-switch--blue input:checked + .tithe-switch__track { background: var(--blue-400); }
.tithe-switch--ink input:checked + .tithe-switch__track { background: var(--espresso-800); }
.tithe-switch input:focus-visible + .tithe-switch__track { box-shadow: var(--shadow-focus); }
.tithe-switch input:disabled ~ * { opacity: .5; }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'switch');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Switch({
  label,
  color = 'accent',
  className = '',
  ...rest
}) {
  ensureCSS();
  return /*#__PURE__*/React.createElement("label", {
    className: ['tithe-switch', `tithe-switch--${color}`, className].filter(Boolean).join(' ')
  }, /*#__PURE__*/React.createElement("input", _extends({
    type: "checkbox",
    role: "switch"
  }, rest)), /*#__PURE__*/React.createElement("span", {
    className: "tithe-switch__track",
    "aria-hidden": "true"
  }, /*#__PURE__*/React.createElement("span", {
    className: "tithe-switch__thumb"
  })), label && /*#__PURE__*/React.createElement("span", null, label));
}
Object.assign(__ds_scope, { Switch });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Switch.jsx", error: String((e && e.message) || e) }); }

// components/forms/Textarea.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-ta { display: flex; flex-direction: column; gap: 7px; font-family: var(--font-body); }
.tithe-ta__label { font-size: var(--text-xs); font-weight: var(--fw-medium); color: var(--text-primary); }
.tithe-ta__control {
  font-family: var(--font-body); font-size: var(--text-sm); line-height: var(--lh-relaxed);
  color: var(--text-primary); background: var(--surface-card);
  border: var(--border-width) solid var(--border-default);
  border-radius: var(--radius-md); padding: 12px 14px; width: 100%; resize: vertical; min-height: 96px;
  transition: border-color var(--dur-fast) var(--ease-standard), box-shadow var(--dur-fast) var(--ease-standard);
}
.tithe-ta__control::placeholder { color: var(--text-muted); }
.tithe-ta__control:hover { border-color: var(--border-strong); }
.tithe-ta__control:focus { outline: none; border-color: var(--tithe-blue); box-shadow: var(--shadow-focus); }
.tithe-ta__hint { font-size: var(--text-2xs); color: var(--text-muted); }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'textarea');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Textarea({
  label,
  hint,
  id,
  className = '',
  ...rest
}) {
  ensureCSS();
  const fid = id || (label ? `t-${label.replace(/\s+/g, '-').toLowerCase()}` : undefined);
  return /*#__PURE__*/React.createElement("label", {
    className: ['tithe-ta', className].filter(Boolean).join(' '),
    htmlFor: fid
  }, label && /*#__PURE__*/React.createElement("span", {
    className: "tithe-ta__label"
  }, label), /*#__PURE__*/React.createElement("textarea", _extends({
    id: fid,
    className: "tithe-ta__control"
  }, rest)), hint && /*#__PURE__*/React.createElement("span", {
    className: "tithe-ta__hint"
  }, hint));
}
Object.assign(__ds_scope, { Textarea });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Textarea.jsx", error: String((e && e.message) || e) }); }

// components/navigation/Tabs.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const CSS = `
.tithe-tabs { font-family: var(--font-body); }
.tithe-tabs__list { display: inline-flex; gap: 2px; position: relative; }
.tithe-tabs--underline .tithe-tabs__list { border-bottom: 1px solid var(--hairline); gap: 22px; }
.tithe-tabs--pill .tithe-tabs__list { background: var(--surface-sunken); padding: 4px; border-radius: var(--radius-pill); }
.tithe-tab {
  appearance: none; border: 0; background: transparent; cursor: pointer;
  font-family: var(--font-body); font-weight: var(--fw-medium); font-size: var(--text-sm);
  color: var(--text-muted); padding: 10px 4px; position: relative;
  transition: color var(--dur-fast) var(--ease-standard);
}
.tithe-tab:hover { color: var(--text-secondary); }
.tithe-tab[aria-selected="true"] { color: var(--text-primary); }
.tithe-tabs--underline .tithe-tab::after {
  content: ''; position: absolute; left: 0; right: 0; bottom: -1px; height: 2px;
  background: var(--accent); border-radius: 2px; transform: scaleX(0);
  transition: transform var(--dur-base) var(--ease-out);
}
.tithe-tabs--underline .tithe-tab[aria-selected="true"]::after { transform: scaleX(1); }
.tithe-tabs--pill .tithe-tab { padding: 8px 18px; border-radius: var(--radius-pill); }
.tithe-tabs--pill .tithe-tab[aria-selected="true"] { background: var(--surface-card); box-shadow: var(--shadow-sm); }
.tithe-tab:focus-visible { outline: none; box-shadow: var(--shadow-focus); border-radius: var(--radius-sm); }
.tithe-tab__count { font-size: var(--text-2xs); color: var(--text-muted); margin-left: 6px; }
`;
let injected = false;
function ensureCSS() {
  if (injected || typeof document === 'undefined') return;
  injected = true;
  const s = document.createElement('style');
  s.setAttribute('data-tithe', 'tabs');
  s.textContent = CSS;
  document.head.appendChild(s);
}
function Tabs({
  tabs = [],
  value,
  defaultValue,
  onChange,
  variant = 'underline',
  className = '',
  ...rest
}) {
  ensureCSS();
  const isControlled = value !== undefined;
  const [internal, setInternal] = React.useState(defaultValue ?? (tabs[0] && (tabs[0].value ?? tabs[0])));
  const active = isControlled ? value : internal;
  const select = v => {
    if (!isControlled) setInternal(v);
    onChange && onChange(v);
  };
  return /*#__PURE__*/React.createElement("div", _extends({
    className: ['tithe-tabs', `tithe-tabs--${variant}`, className].filter(Boolean).join(' ')
  }, rest), /*#__PURE__*/React.createElement("div", {
    className: "tithe-tabs__list",
    role: "tablist"
  }, tabs.map(t => {
    const v = typeof t === 'string' ? t : t.value;
    const label = typeof t === 'string' ? t : t.label;
    const count = typeof t === 'object' ? t.count : undefined;
    return /*#__PURE__*/React.createElement("button", {
      key: v,
      role: "tab",
      "aria-selected": active === v,
      className: "tithe-tab",
      onClick: () => select(v)
    }, label, count != null && /*#__PURE__*/React.createElement("span", {
      className: "tithe-tab__count"
    }, count));
  })));
}
Object.assign(__ds_scope, { Tabs });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/navigation/Tabs.jsx", error: String((e && e.message) || e) }); }

// ui_kits/app/FutureScreen.jsx
try { (() => {
/* TITHE — Future / ledger screen. */
function FutureScreen() {
  const {
    Tabs,
    Stat,
    Badge,
    Card
  } = window.TitheDesignSystem_dd83cb;
  const [range, setRange] = React.useState('Month');
  const entries = [{
    day: 'Today',
    items: [{
      t: 'Morning hour',
      d: 'My Future',
      m: 42,
      c: 'blue'
    }]
  }, {
    day: 'Yesterday',
    items: [{
      t: 'Evening hour',
      d: 'My body',
      m: 36,
      c: 'butter'
    }, {
      t: 'Midday pause',
      d: 'A greater purpose',
      m: 18,
      c: 'accent'
    }]
  }, {
    day: 'Sunday',
    items: [{
      t: 'Long session',
      d: 'My Future',
      m: 60,
      c: 'blue'
    }]
  }];
  const cmap = {
    blue: ['var(--blue-100)', 'var(--blue-600)'],
    butter: ['var(--butter-200)', 'var(--espresso-700)'],
    accent: ['var(--red-100)', 'var(--red-700)']
  };
  return /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--paper)',
      minHeight: 0
    }
  }, /*#__PURE__*/React.createElement(StatusBar, {
    tone: "dark"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      overflow: 'auto',
      padding: '6px 22px 24px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-eyebrow)',
      fontSize: 11,
      fontWeight: 500,
      letterSpacing: '.22em',
      textTransform: 'uppercase',
      color: 'var(--text-muted)'
    }
  }, "Your ledger"), /*#__PURE__*/React.createElement("h1", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 30,
      letterSpacing: '-.025em',
      margin: '6px 0 18px'
    }
  }, "Where it went"), /*#__PURE__*/React.createElement(Card, {
    tone: "blue",
    pad: "lg",
    style: {
      marginBottom: 20
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      alignItems: 'flex-end'
    }
  }, /*#__PURE__*/React.createElement(Stat, {
    label: "Reclaimed this month",
    value: "42",
    unit: "hrs",
    size: "md"
  }), /*#__PURE__*/React.createElement("img", {
    src: "../../assets/logos/tithe-icon-espresso.svg",
    alt: "",
    style: {
      height: 46,
      opacity: .9
    }
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      marginBottom: 18
    }
  }, /*#__PURE__*/React.createElement(Tabs, {
    variant: "pill",
    tabs: ['Week', 'Month', 'Year'],
    value: range,
    onChange: setRange
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 18
    }
  }, entries.map(grp => /*#__PURE__*/React.createElement("div", {
    key: grp.day
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 12,
      fontWeight: 500,
      color: 'var(--text-muted)',
      textTransform: 'uppercase',
      letterSpacing: '.1em',
      marginBottom: 8
    }
  }, grp.day), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 8
    }
  }, grp.items.map((it, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 14,
      background: 'var(--surface-card)',
      border: '1px solid var(--border-subtle)',
      borderRadius: 'var(--radius-lg)',
      padding: '13px 16px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 'none',
      width: 8,
      height: 8,
      borderRadius: '50%',
      background: cmap[it.c][1]
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-body)',
      fontWeight: 500,
      fontSize: 14.5
    }
  }, it.t), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 12.5,
      color: 'var(--text-muted)'
    }
  }, it.d)), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 15
    }
  }, "+", it.m, "m")))))))));
}
Object.assign(window, {
  FutureScreen
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/app/FutureScreen.jsx", error: String((e && e.message) || e) }); }

// ui_kits/app/HomeScreen.jsx
try { (() => {
/* TITHE — Home / Today screen. */
function HomeScreen({
  onBegin,
  onOpenFuture
}) {
  const {
    Card,
    Stat,
    Badge,
    ProgressRing,
    Button
  } = window.TitheDesignSystem_dd83cb;
  const dests = [{
    label: 'My Future',
    sub: 'Saved forward',
    mins: 320,
    icon: 'M12 7v5l3 2M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z'
  }, {
    label: 'My body',
    sub: 'Walks & rest',
    mins: 145,
    icon: 'M12 5a2 2 0 1 0 0-4 2 2 0 0 0 0 4ZM9 22l1.5-7L8 13V9l4-1 4 3 3 1M10.5 15 12 12'
  }, {
    label: 'A greater purpose',
    sub: 'Time given',
    mins: 88,
    icon: 'M12 21s-7-4.5-7-10a4 4 0 0 1 7-2 4 4 0 0 1 7 2c0 5.5-7 10-7 10Z'
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--paper)',
      minHeight: 0
    }
  }, /*#__PURE__*/React.createElement(StatusBar, {
    tone: "dark"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      overflow: 'auto',
      padding: '6px 22px 24px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      alignItems: 'flex-start',
      marginBottom: 22
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-eyebrow)',
      fontSize: 11,
      fontWeight: 500,
      letterSpacing: '.22em',
      textTransform: 'uppercase',
      color: 'var(--text-muted)'
    }
  }, "Tuesday \xB7 morning"), /*#__PURE__*/React.createElement("h1", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 30,
      letterSpacing: '-.025em',
      color: 'var(--text-primary)',
      margin: '6px 0 0'
    }
  }, "Good morning, Maya.")), /*#__PURE__*/React.createElement("img", {
    src: "https://i.pravatar.cc/120?img=47",
    alt: "",
    style: {
      width: 44,
      height: 44,
      borderRadius: '50%',
      objectFit: 'cover',
      flex: 'none'
    }
  })), /*#__PURE__*/React.createElement(Card, {
    tone: "ink",
    pad: "lg",
    style: {
      marginBottom: 16
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 18,
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement(ProgressRing, {
    value: 0,
    size: 92,
    stroke: 8,
    color: "blue"
  }, /*#__PURE__*/React.createElement("img", {
    src: "../../assets/logos/tithe-icon-blue.svg",
    alt: "",
    style: {
      width: 40,
      height: 40,
      objectFit: 'contain'
    }
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-eyebrow)',
      fontSize: 11,
      fontWeight: 500,
      letterSpacing: '.2em',
      textTransform: 'uppercase',
      color: 'var(--tithe-blue)',
      marginBottom: 6
    }
  }, "Today's hour"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-body)',
      fontWeight: 400,
      fontSize: 15,
      lineHeight: 1.4,
      color: 'var(--espresso-300)'
    }
  }, "One hour, set aside. Begin when you're ready."))), /*#__PURE__*/React.createElement(Button, {
    variant: "primary",
    size: "md",
    block: true,
    onClick: onBegin,
    style: {
      marginTop: 18
    }
  }, "Begin a session")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'grid',
      gridTemplateColumns: '1fr 1fr',
      gap: 12,
      marginBottom: 22
    }
  }, /*#__PURE__*/React.createElement(Card, {
    variant: "flat",
    pad: "md"
  }, /*#__PURE__*/React.createElement(Stat, {
    label: "Reclaimed",
    value: "42",
    unit: "hrs",
    size: "sm",
    delta: "12%",
    deltaDir: "up"
  })), /*#__PURE__*/React.createElement(Card, {
    variant: "flat",
    pad: "md"
  }, /*#__PURE__*/React.createElement(Stat, {
    label: "Streak",
    value: "9",
    unit: "days",
    size: "sm"
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      alignItems: 'baseline',
      marginBottom: 12
    }
  }, /*#__PURE__*/React.createElement("h2", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 18,
      letterSpacing: '-.01em',
      margin: 0
    }
  }, "Where it went"), /*#__PURE__*/React.createElement("button", {
    onClick: onOpenFuture,
    style: {
      border: 0,
      background: 'transparent',
      color: 'var(--accent)',
      fontFamily: 'var(--font-body)',
      fontSize: 13,
      fontWeight: 500,
      cursor: 'pointer'
    }
  }, "See all")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 10
    }
  }, dests.map(d => /*#__PURE__*/React.createElement("div", {
    key: d.label,
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 14,
      background: 'var(--surface-card)',
      border: '1px solid var(--border-subtle)',
      borderRadius: 'var(--radius-lg)',
      padding: '14px 16px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 'none',
      width: 40,
      height: 40,
      borderRadius: '50%',
      background: 'var(--blue-100)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      color: 'var(--blue-600)'
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: "20",
    height: "20",
    viewBox: "0 0 24 24",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "1.6",
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: d.icon
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-body)',
      fontWeight: 500,
      fontSize: 15,
      color: 'var(--text-primary)'
    }
  }, d.label), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 12.5,
      color: 'var(--text-muted)'
    }
  }, d.sub)), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 16,
      color: 'var(--text-primary)'
    }
  }, Math.floor(d.mins / 60), "h ", d.mins % 60, "m"))))));
}
Object.assign(window, {
  HomeScreen
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/app/HomeScreen.jsx", error: String((e && e.message) || e) }); }

// ui_kits/app/PhoneFrame.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
/* TITHE app — device frame, status bar, and bottom tab bar.
   Brand-faithful recreation (no source build was provided). */

function StatusBar({
  tone = 'dark'
}) {
  const color = tone === 'dark' ? 'var(--espresso-800)' : 'var(--paper)';
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: 54,
      padding: '0 26px',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      color,
      fontFamily: 'var(--font-body)',
      fontWeight: 500,
      fontSize: 15,
      flex: 'none',
      position: 'relative',
      zIndex: 3
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      letterSpacing: '.02em'
    }
  }, "9:41"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 7,
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: "18",
    height: "12",
    viewBox: "0 0 18 12",
    fill: color
  }, /*#__PURE__*/React.createElement("rect", {
    x: "0",
    y: "7",
    width: "3",
    height: "5",
    rx: "1"
  }), /*#__PURE__*/React.createElement("rect", {
    x: "5",
    y: "4",
    width: "3",
    height: "8",
    rx: "1"
  }), /*#__PURE__*/React.createElement("rect", {
    x: "10",
    y: "1.5",
    width: "3",
    height: "10.5",
    rx: "1"
  }), /*#__PURE__*/React.createElement("rect", {
    x: "15",
    y: "0",
    width: "3",
    height: "12",
    rx: "1",
    opacity: "0.35"
  })), /*#__PURE__*/React.createElement("svg", {
    width: "17",
    height: "12",
    viewBox: "0 0 17 12",
    fill: "none",
    stroke: color,
    strokeWidth: "1.4"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M1 4.5C4.5 1 12.5 1 16 4.5M3.5 7C6 4.7 11 4.7 13.5 7M6 9.4c1.4-1.2 3.6-1.2 5 0",
    strokeLinecap: "round"
  })), /*#__PURE__*/React.createElement("svg", {
    width: "26",
    height: "12",
    viewBox: "0 0 26 12",
    fill: "none"
  }, /*#__PURE__*/React.createElement("rect", {
    x: "1",
    y: "1",
    width: "21",
    height: "10",
    rx: "2.6",
    stroke: color,
    strokeOpacity: "0.4"
  }), /*#__PURE__*/React.createElement("rect", {
    x: "2.6",
    y: "2.6",
    width: "16",
    height: "6.8",
    rx: "1.4",
    fill: color
  }), /*#__PURE__*/React.createElement("rect", {
    x: "23.5",
    y: "4",
    width: "1.6",
    height: "4",
    rx: "0.8",
    fill: color,
    fillOpacity: "0.5"
  }))));
}
function TabBar({
  active,
  onChange
}) {
  const items = [{
    id: 'today',
    label: 'Today',
    icon: 'M3 11.5 12 4l9 7.5M5.5 9.7V20h13V9.7'
  }, {
    id: 'future',
    label: 'Future',
    icon: 'M12 7v5l3.5 2M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z'
  }, {
    id: 'you',
    label: 'You',
    icon: 'M5 20a7 7 0 0 1 14 0M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8Z'
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 'none',
      display: 'flex',
      alignItems: 'stretch',
      justifyContent: 'space-around',
      padding: '10px 18px 26px',
      background: 'var(--paper)',
      borderTop: '1px solid var(--hairline)',
      position: 'relative',
      zIndex: 3
    }
  }, items.slice(0, 1).map(it => /*#__PURE__*/React.createElement(Tab, _extends({
    key: it.id
  }, it, {
    active: active === it.id,
    onClick: () => onChange(it.id)
  }))), /*#__PURE__*/React.createElement("button", {
    onClick: () => onChange('session'),
    "aria-label": "Begin session",
    style: {
      flex: 'none',
      width: 58,
      height: 58,
      marginTop: -22,
      borderRadius: '50%',
      border: 0,
      background: 'var(--accent)',
      color: '#fff',
      cursor: 'pointer',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      boxShadow: '0 10px 24px rgba(211,41,41,.35)'
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: "26",
    height: "26",
    viewBox: "0 0 24 24",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "2",
    strokeLinecap: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M12 5v14M5 12h14"
  }))), items.slice(1).map(it => /*#__PURE__*/React.createElement(Tab, _extends({
    key: it.id
  }, it, {
    active: active === it.id,
    onClick: () => onChange(it.id)
  }))));
}
function Tab({
  label,
  icon,
  active,
  onClick
}) {
  const c = active ? 'var(--espresso-800)' : 'var(--text-muted)';
  return /*#__PURE__*/React.createElement("button", {
    onClick: onClick,
    style: {
      flex: 1,
      border: 0,
      background: 'transparent',
      cursor: 'pointer',
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 5,
      color: c,
      padding: '4px 0'
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: "23",
    height: "23",
    viewBox: "0 0 24 24",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "1.7",
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: icon
  })), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 11,
      fontWeight: 500
    }
  }, label));
}
function PhoneFrame({
  children
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      width: 390,
      height: 844,
      borderRadius: 54,
      background: '#000',
      padding: 12,
      boxShadow: 'var(--shadow-xl), 0 0 0 2px rgba(30,21,21,.18)',
      position: 'relative',
      flex: 'none'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      top: 22,
      left: '50%',
      transform: 'translateX(-50%)',
      width: 122,
      height: 34,
      background: '#000',
      borderRadius: 20,
      zIndex: 5
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      width: '100%',
      height: '100%',
      borderRadius: 43,
      overflow: 'hidden',
      display: 'flex',
      flexDirection: 'column',
      position: 'relative',
      background: 'var(--paper)'
    }
  }, children));
}
Object.assign(window, {
  StatusBar,
  TabBar,
  PhoneFrame
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/app/PhoneFrame.jsx", error: String((e && e.message) || e) }); }

// ui_kits/app/SessionScreen.jsx
try { (() => {
/* TITHE — Active session screen + end-early redirect dialog. */
function SessionScreen({
  onComplete,
  onCancel
}) {
  const {
    ProgressRing,
    Button,
    Dialog,
    Radio
  } = window.TitheDesignSystem_dd83cb;
  const TOTAL = 60 * 60;
  const [left, setLeft] = React.useState(41 * 60 + 12);
  const [paused, setPaused] = React.useState(false);
  const [asking, setAsking] = React.useState(false);
  const [dest, setDest] = React.useState('future');
  React.useEffect(() => {
    if (paused || asking) return;
    const id = setInterval(() => setLeft(l => Math.max(0, l - 1)), 1000);
    return () => clearInterval(id);
  }, [paused, asking]);
  const mm = String(Math.floor(left / 60)).padStart(2, '0');
  const ss = String(left % 60).padStart(2, '0');
  const pct = (TOTAL - left) / TOTAL * 100;
  const reclaimed = Math.round(left / 60);
  return /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--tithe-blue)',
      position: 'relative',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement(StatusBar, {
    tone: "dark"
  }), /*#__PURE__*/React.createElement("img", {
    src: "../../assets/imagery/blue-gradient.png",
    alt: "",
    style: {
      position: 'absolute',
      inset: 0,
      width: '100%',
      height: '100%',
      objectFit: 'cover',
      opacity: 0.55,
      mixBlendMode: 'soft-light',
      pointerEvents: 'none'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      justifyContent: 'center',
      padding: '0 30px',
      position: 'relative'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-eyebrow)',
      fontSize: 12,
      fontWeight: 500,
      letterSpacing: '.24em',
      textTransform: 'uppercase',
      color: 'var(--espresso-700)',
      marginBottom: 38
    }
  }, "Stay with it"), /*#__PURE__*/React.createElement(ProgressRing, {
    value: pct,
    size: 236,
    stroke: 5,
    color: "ink"
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 60,
      letterSpacing: '-.04em',
      color: 'var(--espresso-800)',
      lineHeight: 1,
      fontVariantNumeric: 'tabular-nums'
    }
  }, mm, ":", ss), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 13,
      color: 'var(--espresso-600)',
      marginTop: 6
    }
  }, "of one hour reclaimed"))), /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 44,
      display: 'flex',
      gap: 12,
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement("button", {
    onClick: () => setPaused(p => !p),
    "aria-label": paused ? 'Resume' : 'Pause',
    style: {
      width: 56,
      height: 56,
      borderRadius: '50%',
      border: '1.5px solid var(--espresso-800)',
      background: 'transparent',
      color: 'var(--espresso-800)',
      cursor: 'pointer',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center'
    }
  }, paused ? /*#__PURE__*/React.createElement("svg", {
    width: "22",
    height: "22",
    viewBox: "0 0 24 24",
    fill: "currentColor"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M8 5v14l11-7z"
  })) : /*#__PURE__*/React.createElement("svg", {
    width: "20",
    height: "20",
    viewBox: "0 0 24 24",
    fill: "currentColor"
  }, /*#__PURE__*/React.createElement("rect", {
    x: "6",
    y: "5",
    width: "4",
    height: "14",
    rx: "1"
  }), /*#__PURE__*/React.createElement("rect", {
    x: "14",
    y: "5",
    width: "4",
    height: "14",
    rx: "1"
  }))))), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '0 30px 32px',
      position: 'relative'
    }
  }, /*#__PURE__*/React.createElement(Button, {
    variant: "ink",
    size: "lg",
    block: true,
    onClick: () => setAsking(true)
  }, "End early \u2014 redirect it")), /*#__PURE__*/React.createElement(Dialog, {
    open: asking,
    onClose: () => setAsking(false),
    title: "Where should it go?",
    description: `${reclaimed} minutes are yours to redirect. Nothing is lost.`,
    footer: /*#__PURE__*/React.createElement(React.Fragment, null, /*#__PURE__*/React.createElement(Button, {
      variant: "secondary",
      size: "md",
      onClick: () => setAsking(false)
    }, "Keep going"), /*#__PURE__*/React.createElement(Button, {
      variant: "primary",
      size: "md",
      onClick: () => onComplete && onComplete(dest, reclaimed)
    }, "Redirect it"))
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 12
    }
  }, [{
    id: 'future',
    label: 'My Future',
    sub: 'Save the hour forward'
  }, {
    id: 'body',
    label: 'My body',
    sub: 'A walk, water, rest'
  }, {
    id: 'purpose',
    label: 'A greater purpose',
    sub: 'Give the time away'
  }].map(o => /*#__PURE__*/React.createElement("label", {
    key: o.id,
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 12,
      padding: '12px 14px',
      borderRadius: 'var(--radius-md)',
      border: `1.5px solid ${dest === o.id ? 'var(--espresso-800)' : 'var(--border-subtle)'}`,
      cursor: 'pointer'
    }
  }, /*#__PURE__*/React.createElement(Radio, {
    name: "redir",
    checked: dest === o.id,
    onChange: () => setDest(o.id)
  }), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-body)',
      fontWeight: 500,
      fontSize: 15
    }
  }, o.label), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 12.5,
      color: 'var(--text-muted)'
    }
  }, o.sub)))))));
}
Object.assign(window, {
  SessionScreen
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/app/SessionScreen.jsx", error: String((e && e.message) || e) }); }

// ui_kits/app/WelcomeScreen.jsx
try { (() => {
/* TITHE — Welcome / onboarding screen (manifesto). */
function WelcomeScreen({
  onBegin
}) {
  const {
    Button
  } = window.TitheDesignSystem_dd83cb;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--espresso-800)',
      position: 'relative',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement(StatusBar, {
    tone: "light"
  }), /*#__PURE__*/React.createElement("img", {
    src: "../../assets/imagery/blue-gradient.png",
    alt: "",
    style: {
      position: 'absolute',
      top: 0,
      left: 0,
      width: '100%',
      height: '46%',
      objectFit: 'cover',
      opacity: 0.5,
      mixBlendMode: 'soft-light',
      pointerEvents: 'none'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      flexDirection: 'column',
      justifyContent: 'flex-end',
      padding: '0 30px 30px',
      position: 'relative'
    }
  }, /*#__PURE__*/React.createElement("img", {
    src: "../../assets/logos/tithe-icon-blue.svg",
    alt: "Tithe",
    style: {
      height: 76,
      width: 'auto',
      objectFit: 'contain',
      objectPosition: 'left',
      marginBottom: 28,
      filter: 'drop-shadow(0 6px 20px rgba(0,0,0,.3))'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-eyebrow)',
      fontSize: 12,
      fontWeight: 500,
      letterSpacing: '.22em',
      textTransform: 'uppercase',
      color: 'var(--tithe-blue)',
      marginBottom: 18
    }
  }, "The hour that profits you"), /*#__PURE__*/React.createElement("h1", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 46,
      lineHeight: 1.0,
      letterSpacing: '-.035em',
      color: 'var(--paper)',
      margin: 0
    }
  }, "Attention,", /*#__PURE__*/React.createElement("br", null), "reclaimed."), /*#__PURE__*/React.createElement("p", {
    style: {
      fontFamily: 'var(--font-body)',
      fontWeight: 400,
      fontSize: 17,
      lineHeight: 1.5,
      color: 'var(--espresso-300)',
      margin: '20px 0 30px',
      maxWidth: 300
    }
  }, "The world profits from your attention every day. This is the hour it profits you."), /*#__PURE__*/React.createElement(Button, {
    variant: "primary",
    size: "lg",
    block: true,
    onClick: onBegin
  }, "Begin your first hour"), /*#__PURE__*/React.createElement("button", {
    onClick: onBegin,
    style: {
      marginTop: 14,
      border: 0,
      background: 'transparent',
      color: 'var(--espresso-300)',
      fontFamily: 'var(--font-body)',
      fontSize: 14,
      fontWeight: 500,
      cursor: 'pointer'
    }
  }, "I already have an account")));
}
Object.assign(window, {
  WelcomeScreen
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/app/WelcomeScreen.jsx", error: String((e && e.message) || e) }); }

// ui_kits/app/YouScreen.jsx
try { (() => {
/* TITHE — You / profile & protections screen. */
function YouScreen() {
  const {
    Switch,
    Avatar,
    Badge,
    Tag
  } = window.TitheDesignSystem_dd83cb;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--paper)',
      minHeight: 0
    }
  }, /*#__PURE__*/React.createElement(StatusBar, {
    tone: "dark"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      overflow: 'auto',
      padding: '6px 22px 24px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 16,
      margin: '6px 0 24px'
    }
  }, /*#__PURE__*/React.createElement("img", {
    src: "https://i.pravatar.cc/120?img=47",
    alt: "",
    style: {
      width: 64,
      height: 64,
      borderRadius: '50%',
      objectFit: 'cover'
    }
  }), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("h1", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 24,
      letterSpacing: '-.02em',
      margin: 0
    }
  }, "Maya Okonkwo"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 6,
      marginTop: 6
    }
  }, /*#__PURE__*/React.createElement(Badge, {
    variant: "blue",
    dot: true
  }, "9-day streak"), /*#__PURE__*/React.createElement(Badge, {
    variant: "neutral"
  }, "Member")))), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-eyebrow)',
      fontSize: 11,
      fontWeight: 500,
      letterSpacing: '.2em',
      textTransform: 'uppercase',
      color: 'var(--text-muted)',
      marginBottom: 12
    }
  }, "Protections"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 2,
      background: 'var(--surface-card)',
      border: '1px solid var(--border-subtle)',
      borderRadius: 'var(--radius-lg)',
      padding: '4px 16px',
      marginBottom: 24
    }
  }, [{
    label: 'Block the feed during sessions',
    on: true
  }, {
    label: 'Quiet mode after 9pm',
    on: true
  }, {
    label: 'Weekly reflection email',
    on: false
  }].map((r, i, a) => /*#__PURE__*/React.createElement("div", {
    key: r.label,
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      alignItems: 'center',
      padding: '14px 0',
      borderBottom: i < a.length - 1 ? '1px solid var(--hairline)' : 'none'
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 15,
      color: 'var(--text-primary)'
    }
  }, r.label), /*#__PURE__*/React.createElement(Switch, {
    defaultChecked: r.on,
    color: "accent"
  })))), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-eyebrow)',
      fontSize: 11,
      fontWeight: 500,
      letterSpacing: '.2em',
      textTransform: 'uppercase',
      color: 'var(--text-muted)',
      marginBottom: 12
    }
  }, "Default destinations"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexWrap: 'wrap',
      gap: 8
    }
  }, /*#__PURE__*/React.createElement(Tag, {
    selectable: true,
    selected: true
  }, "My Future"), /*#__PURE__*/React.createElement(Tag, {
    selectable: true
  }, "My body"), /*#__PURE__*/React.createElement(Tag, {
    selectable: true
  }, "A greater purpose"), /*#__PURE__*/React.createElement(Tag, {
    selectable: true
  }, "Reading"))));
}
Object.assign(window, {
  YouScreen
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/app/YouScreen.jsx", error: String((e && e.message) || e) }); }

// ui_kits/site/SiteSections.jsx
try { (() => {
/* TITHE — marketing site sections (desktop editorial landing). */
const {
  Button,
  Badge,
  Card,
  Stat
} = window.TitheDesignSystem_dd83cb;
function SiteNav() {
  return /*#__PURE__*/React.createElement("nav", {
    style: {
      position: 'sticky',
      top: 0,
      zIndex: 20,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      padding: '20px 56px',
      background: 'color-mix(in oklch, var(--paper) 82%, transparent)',
      backdropFilter: 'blur(10px)',
      borderBottom: '1px solid var(--hairline)'
    }
  }, /*#__PURE__*/React.createElement("img", {
    src: "../../assets/logos/tithe-wordmark-espresso.svg",
    alt: "TITHE",
    style: {
      height: 18
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 36
    }
  }, ['The idea', 'How it works', 'The ledger'].map(l => /*#__PURE__*/React.createElement("a", {
    key: l,
    href: "#",
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 15,
      fontWeight: 500,
      color: 'var(--text-secondary)',
      textDecoration: 'none'
    }
  }, l)), /*#__PURE__*/React.createElement(Button, {
    variant: "ink",
    size: "sm"
  }, "Begin")));
}
function Hero() {
  return /*#__PURE__*/React.createElement("header", {
    style: {
      padding: '72px 56px 40px',
      display: 'grid',
      gridTemplateColumns: '1.05fr 0.95fr',
      gap: 48,
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-eyebrow)',
      fontSize: 13,
      fontWeight: 500,
      letterSpacing: '.24em',
      textTransform: 'uppercase',
      color: 'var(--text-muted)',
      marginBottom: 22
    }
  }, "The hour that profits you"), /*#__PURE__*/React.createElement("h1", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 76,
      lineHeight: 0.98,
      letterSpacing: '-.04em',
      color: 'var(--text-primary)',
      margin: 0
    }
  }, "Attention,", /*#__PURE__*/React.createElement("br", null), "reclaimed."), /*#__PURE__*/React.createElement("p", {
    style: {
      fontFamily: 'var(--font-body)',
      fontWeight: 400,
      fontSize: 21,
      lineHeight: 1.5,
      color: 'var(--text-secondary)',
      margin: '28px 0 34px',
      maxWidth: 460
    }
  }, "Every platform profits from where your attention goes. Tithe is the first product built to make sure ", /*#__PURE__*/React.createElement("em", {
    style: {
      fontStyle: 'normal',
      color: 'var(--text-primary)',
      fontWeight: 500
    }
  }, "you"), " do too."), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 14,
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement(Button, {
    variant: "primary",
    size: "lg"
  }, "Begin your first hour"), /*#__PURE__*/React.createElement(Button, {
    variant: "ghost",
    size: "lg"
  }, "Watch the idea \u2192"))), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative',
      borderRadius: 'var(--radius-2xl)',
      overflow: 'hidden',
      aspectRatio: '4 / 5',
      boxShadow: 'var(--shadow-lg)'
    }
  }, /*#__PURE__*/React.createElement("img", {
    src: "../../assets/imagery/convertible-cream.png",
    alt: "",
    style: {
      width: '100%',
      height: '100%',
      objectFit: 'cover'
    }
  })));
}
function Manifesto() {
  return /*#__PURE__*/React.createElement("section", {
    style: {
      padding: '80px 56px',
      maxWidth: 1000,
      margin: '0 auto',
      textAlign: 'center'
    }
  }, /*#__PURE__*/React.createElement("p", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 44,
      lineHeight: 1.16,
      letterSpacing: '-.025em',
      color: 'var(--text-primary)',
      margin: 0
    }
  }, "This is not productivity. Not wellness. Not self-improvement. This is a new standard for living with your ", /*#__PURE__*/React.createElement("span", {
    style: {
      color: 'var(--accent)'
    }
  }, "own attention"), "."), /*#__PURE__*/React.createElement("p", {
    style: {
      fontFamily: 'var(--font-body)',
      fontWeight: 400,
      fontSize: 19,
      lineHeight: 1.6,
      color: 'var(--text-secondary)',
      margin: '28px auto 0',
      maxWidth: 620
    }
  }, "Step away from the feed early, and the time doesn't go back. It goes to your Future. To your body. To a greater purpose. Nothing is lost. Everything goes somewhere worthy."));
}
function HowItWorks() {
  const steps = [{
    n: '01',
    t: 'Set the hour aside',
    d: 'One hour a day, protected. The feed goes quiet the moment you begin.',
    img: '../../assets/imagery/journaling-blue-sofa.png'
  }, {
    n: '02',
    t: 'Stay, or step away early',
    d: 'Step away before the hour ends and the time you saved is still yours.',
    img: '../../assets/imagery/tennis-court.png'
  }, {
    n: '03',
    t: 'Redirect what you reclaimed',
    d: 'Send it to your Future, your body, or a greater purpose. It always lands somewhere worthy.',
    img: '../../assets/imagery/convertible-cream.png'
  }];
  return /*#__PURE__*/React.createElement("section", {
    style: {
      padding: '40px 56px 80px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-eyebrow)',
      fontSize: 13,
      fontWeight: 500,
      letterSpacing: '.24em',
      textTransform: 'uppercase',
      color: 'var(--text-muted)',
      marginBottom: 28
    }
  }, "How the hour works"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'grid',
      gridTemplateColumns: 'repeat(3, 1fr)',
      gap: 24
    }
  }, steps.map(s => /*#__PURE__*/React.createElement(Card, {
    key: s.n,
    variant: "flat",
    pad: "md",
    media: s.img,
    mediaHeight: 200
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 15,
      color: 'var(--accent)',
      letterSpacing: '.1em',
      marginBottom: 8
    }
  }, s.n), /*#__PURE__*/React.createElement("h3", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 23,
      letterSpacing: '-.015em',
      margin: '0 0 8px'
    }
  }, s.t), /*#__PURE__*/React.createElement("p", {
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 15.5,
      lineHeight: 1.55,
      color: 'var(--text-secondary)',
      margin: 0
    }
  }, s.d)))));
}
function StatBand() {
  return /*#__PURE__*/React.createElement("section", {
    style: {
      margin: '0 56px',
      borderRadius: 'var(--radius-2xl)',
      background: 'var(--espresso-800)',
      padding: '64px 56px',
      position: 'relative',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("img", {
    src: "../../assets/imagery/blue-gradient.png",
    alt: "",
    style: {
      position: 'absolute',
      inset: 0,
      width: '100%',
      height: '100%',
      objectFit: 'cover',
      opacity: .35,
      mixBlendMode: 'soft-light'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative',
      display: 'grid',
      gridTemplateColumns: '1.4fr 1fr 1fr',
      gap: 40,
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-eyebrow)',
      fontSize: 12,
      fontWeight: 500,
      letterSpacing: '.22em',
      textTransform: 'uppercase',
      color: 'var(--tithe-blue)',
      marginBottom: 14
    }
  }, "The world's hour, returned"), /*#__PURE__*/React.createElement("p", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 30,
      letterSpacing: '-.02em',
      lineHeight: 1.1,
      color: 'var(--paper)',
      margin: 0
    }
  }, "An hour a day is fifteen days a year \u2014 reclaimed.")), [['42', 'hrs', 'Reclaimed / month'], ['9', 'days', 'Average streak']].map(([v, u, l]) => /*#__PURE__*/React.createElement("div", {
    key: l
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 64,
      letterSpacing: '-.03em',
      color: 'var(--paper)',
      lineHeight: 1
    }
  }, v, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'var(--font-body)',
      fontWeight: 500,
      fontSize: 22,
      color: 'var(--tithe-blue)',
      marginLeft: 6
    }
  }, u)), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 14,
      color: 'var(--espresso-300)',
      marginTop: 8
    }
  }, l)))));
}
function CTA() {
  return /*#__PURE__*/React.createElement("section", {
    style: {
      padding: '96px 56px',
      textAlign: 'center'
    }
  }, /*#__PURE__*/React.createElement("img", {
    src: "../../assets/logos/tithe-icon-espresso.svg",
    alt: "",
    style: {
      height: 72,
      marginBottom: 28
    }
  }), /*#__PURE__*/React.createElement("h2", {
    style: {
      fontFamily: 'var(--font-display)',
      fontWeight: 700,
      fontSize: 56,
      letterSpacing: '-.035em',
      margin: 0
    }
  }, "This is the hour it profits you."), /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 34
    }
  }, /*#__PURE__*/React.createElement(Button, {
    variant: "primary",
    size: "lg"
  }, "Begin your first hour")));
}
function SiteFooter() {
  return /*#__PURE__*/React.createElement("footer", {
    style: {
      padding: '40px 56px',
      borderTop: '1px solid var(--hairline)',
      display: 'flex',
      justifyContent: 'space-between',
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement("img", {
    src: "../../assets/logos/tithe-wordmark-espresso.svg",
    alt: "TITHE",
    style: {
      height: 15
    }
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'var(--font-body)',
      fontSize: 13,
      color: 'var(--text-muted)'
    }
  }, "\xA9 2026 Tithe \u2014 the hour that profits you."));
}
Object.assign(window, {
  SiteNav,
  Hero,
  Manifesto,
  HowItWorks,
  StatBand,
  CTA,
  SiteFooter
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/site/SiteSections.jsx", error: String((e && e.message) || e) }); }

__ds_ns.Avatar = __ds_scope.Avatar;

__ds_ns.Badge = __ds_scope.Badge;

__ds_ns.Card = __ds_scope.Card;

__ds_ns.ProgressRing = __ds_scope.ProgressRing;

__ds_ns.Stat = __ds_scope.Stat;

__ds_ns.Tag = __ds_scope.Tag;

__ds_ns.Banner = __ds_scope.Banner;

__ds_ns.Dialog = __ds_scope.Dialog;

__ds_ns.Tooltip = __ds_scope.Tooltip;

__ds_ns.Button = __ds_scope.Button;

__ds_ns.Checkbox = __ds_scope.Checkbox;

__ds_ns.IconButton = __ds_scope.IconButton;

__ds_ns.Input = __ds_scope.Input;

__ds_ns.Radio = __ds_scope.Radio;

__ds_ns.Select = __ds_scope.Select;

__ds_ns.Switch = __ds_scope.Switch;

__ds_ns.Textarea = __ds_scope.Textarea;

__ds_ns.Tabs = __ds_scope.Tabs;

})();
