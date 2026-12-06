// Flicker · UI round 3: the library (and the reveal, which happens inside it).
// From Noah's notes of Dec 3 on B · Darkroom's library:
//   the first view is by week of development, the film is a filter; a small icon or a swipe goes back to the camera;
//   this week is its own section with a countdown; true sizes with no space to spare, or perfect squares.
// ?grid=sizes|squares   ?s=before|during|waiting   ?count=line|words
// v4 (Noah, Dec 3: "lets move all settings into library"), each setting one line:
// ?settings=top   three dots at the top right open them in a sheet
// ?settings=foot  they sit at the end of the library, after the last roll
// v5, from Noah's notes on Reveal v3 (Dec 3): "how can we make this much more clear?" (the way back to the camera);
// "filtration can become an icon that gives a menu"; "there is so much text on screen - i want it to be much more
// minimal"; "not sure how i feel about the timeline - I don't really like it. maybe if we clean it up?"
// ?week=words  this week in two lines: the film and frames left, then when it develops
// ?week=line   the same, with one clean line for the week between them
// v6, from Noah's note on Library v4 (Dec 3): "what if we center this, give it some space, and it reacts when you
// overscroll? Its elastic, but after a short threshold, you go back to cams". The way back sits in the middle of the
// top, with room around it. Pull down past the top (a drag, or a scroll on a trackpad): the page gives elastically and
// the way back fills as you pull; past a short pull, letting go goes to the camera.
// ?back=icon  the camera icon, with a thin ring that draws round it as you pull
// ?back=word  the word Camera, with a line that grows under it as you pull

const q = new URLSearchParams(location.search);
const GRID = q.get('grid') === 'squares' ? 'squares' : 'sizes';
const MOMENT = MOMENTS[q.get('s')] ? q.get('s') : 'during';
const COUNT = ['words', 'clock'].includes(q.get('count')) ? q.get('count') : 'line';
const REVEAL = !!window.REVEAL;
// inside play.html the library runs on the real roll (play-state.js): this week's countdown opens in the first time you
// come in after your first frame, it keeps time, and after Monday at 8 am the roll develops here as Reveal v11 does
const PLAY = window.PLAY;
// The latest running by default (Noah, Dec 4: "Update everything so that we have the latest version running for every
// screen"): with no setting in the address, the library is the chosen one, Library v10 · C (this week in words, settings
// behind the dots, the pull down to the camera on the rubber band), and so is the library around the latest reveal.
// Older reveal pages keep the old defaults. A setting written as none (week=none, back=none…) turns it off, which is
// how the older versions on the desk keep looking as they did.
const LATEST = !window.REVEAL || window.REVEAL >= 10;
const pick = (k, ok, latest) => (q.has(k) ? (ok.includes(q.get(k)) ? q.get(k) : '') : (LATEST ? latest : ''));
const W = 402 - 16, GAP = 4, TARGET = 112, COLS = 3;
const FROM = /^[a-z]$/.test(q.get('from') || '') ? q.get('from') : 'm';   // the camera you came from; Camera v9 · A, chosen (Noah, Dec 3: "Blush")
const CAMERA = 'camera.html?v=' + FROM + (MOMENT === 'during' && !window.REVEAL ? '&s=during' : '');   // the camera in the same moment as the library
const WEEK = window.WEEK || pick('week', ['words', 'line'], 'words');   // Library v5 · A
const V5 = !!WEEK;
const BACK = pick('back', ['icon', 'word', 'fade', 'stretch'], 'stretch');   // v7: fade (Noah, Dec 3, on Library v6); v8: stretch
const FILTER_ICON = `<svg width="20" height="14" viewBox="0 0 20 14" fill="none" stroke="currentColor" stroke-width="1.2" stroke-linecap="round" aria-hidden="true"><path d="M2 2.5h16M5 7h10M8 11.5h4"/></svg>`;
const CHEVRON = `<svg width="9" height="15" viewBox="0 0 9 15" fill="none" stroke="currentColor" stroke-width="1.3" aria-hidden="true"><path d="M7.5 1.5 1.5 7.5l6 6"/></svg>`;
const SETTINGS = q.has('settings') ? (['top', 'foot'].includes(q.get('settings')) ? q.get('settings') : '') : (window.SETTINGS || (LATEST ? 'top' : ''));   // Library v4 · A
// Library v12 (Dec 6): settings with the privacy policy, which Apple requires inside the app (5.1.1), and the weekly
// page's official rules (5.3), asked for by Technicals while building the store app. Where they go is the atom:
// ?privacy=a  one more line each, in the list as it is
// ?privacy=b  the list in two groups, your photos and Flecker
// ?privacy=c  the list as it is, with the privacy policy, the rules and the version set small at its foot
// The pages they open are in settings.js; ?sheet=open opens settings on load, for the desk.
// A was chosen (Noah, Dec 6: "A, one line each"), so it's the library's default, in Play too; ?privacy=none turns it off.
const PRIV = pick('privacy', ['a', 'b', 'c'], 'a');
const RESTORE = ['none', 'keep'].includes(q.get('restore')) ? q.get('restore') : '';
const ROW = {
  lab: '<li><button type="button" class="tog" aria-pressed="true"><span>Lab Day notification</span><span class="val">On</span></button></li>',
  photos: '<li><button type="button" class="tog" aria-pressed="true"><span>Save to Photos</span><span class="val">On</span></button></li>',
  // Library v13 (Dec 6), ?restore=none|keep: whether Restore purchases stays. Both purchases are consumables, and Apple's
  // 3.1.1 asks for a restore only for purchases that can be restored, so Technicals recommends dropping it (docs/04,
  // lines 39 to 41; the review check, docs/07, flagged that it goes nowhere). none: the row is gone. keep: it stays, and
  // a tap says "Nothing to restore". With no ?restore, the row is as chosen in Library v12.
  restore: RESTORE === 'none' ? '' : RESTORE === 'keep' ? '<li><button type="button" class="restore"><span>Restore purchases</span><span class="val"></span></button></li>' : '<li><a href="#"><span>Restore purchases</span></a></li>',
  about: '<li><a href="#"><span>About Flecker</span><span class="val">1.0</span></a></li>',
  privacy: '<li><a href="#" data-page="privacy"><span>Privacy policy</span></a></li>',
  rules: '<li><a href="#" data-page="rules"><span>Weekly page rules</span></a></li>',
};
const SET_ROWS = PRIV === 'b'
  ? `<p class="set-g">Your photos</p><ul class="set">${ROW.lab}${ROW.photos}</ul><p class="set-g">Flecker</p><ul class="set">${ROW.privacy}${ROW.rules}${ROW.restore}${ROW.about}</ul>`
  : PRIV === 'c'
    ? `<ul class="set">${ROW.lab}${ROW.photos}${ROW.restore}</ul><p class="colophon s"><a href="#" data-page="privacy">Privacy policy</a><a href="#" data-page="rules">Weekly page rules</a><span>Flecker 1.0</span></p>`
    : `<ul class="set">${ROW.lab}${ROW.photos}${ROW.restore}${PRIV === 'a' ? ROW.privacy + ROW.rules : ''}${ROW.about}</ul>`;
const DOTS = `<svg width="20" height="4" viewBox="0 0 20 4" fill="currentColor" aria-hidden="true"><circle cx="2" cy="2" r="1.6"/><circle cx="10" cy="2" r="1.6"/><circle cx="18" cy="2" r="1.6"/></svg>`;

const SB = `<div class="sb"><span class="t">${REVEAL ? '8:00' : MOMENTS[MOMENT].clock}</span><span class="i"><svg width="18" height="12" viewBox="0 0 18 12" fill="currentColor" aria-hidden="true"><rect x="0" y="8" width="3" height="4" rx=".8"/><rect x="5" y="5.5" width="3" height="6.5" rx=".8"/><rect x="10" y="3" width="3" height="9" rx=".8"/><rect x="15" y="0" width="3" height="12" rx=".8"/></svg><svg width="16" height="12" viewBox="0 0 16 12" fill="currentColor" aria-hidden="true"><path d="M8 11.6 10.4 9a3.4 3.4 0 0 0-4.8 0Z"/><path d="M8 5.6c1.6 0 3 .6 4.1 1.6l1.3-1.4A7.7 7.7 0 0 0 8 3.6c-2.1 0-4 .8-5.4 2.2l1.3 1.4C5 6.2 6.4 5.6 8 5.6Z"/><path d="M8 2c2.6 0 5 1 6.7 2.7L16 3.3A11.3 11.3 0 0 0 8 0C4.9 0 2.1 1.3 0 3.3l1.3 1.4A9.4 9.4 0 0 1 8 2Z"/></svg><svg width="27" height="13" viewBox="0 0 27 13" aria-hidden="true"><rect x=".5" y=".5" width="23" height="12" rx="3.6" fill="none" stroke="currentColor" stroke-opacity=".4"/><rect x="2" y="2" width="16" height="9" rx="2.1" fill="currentColor"/><path d="M25 4.4v4.2c.9-.3 1.5-1.1 1.5-2.1s-.6-1.8-1.5-2.1Z" fill="currentColor" fill-opacity=".45"/></svg></span></div>`;

const CAM_ICON = `<svg width="25" height="20" viewBox="0 0 25 20" fill="none" stroke="currentColor" stroke-width="1.15" aria-hidden="true"><path d="M2.6 6.6c0-1.1.9-2 2-2h3.2l1.7-2.3h6l1.7 2.3h3.2c1.1 0 2 .9 2 2v9.6c0 1.1-.9 2-2 2H4.6c-1.1 0-2-.9-2-2Z"/><circle cx="12.5" cy="11.2" r="3.9"/></svg>`;

// ---------- a roll's photos ----------

function gridHTML(frames, stock, key, cls = '') {
  const turns = frames.map((_, i) => getTurn(key + ':' + i));
  const link = (i, inner) => `<a class="cell ${cls}" href="photo-v8.html?r=${key}&i=${i}&grid=${GRID}${PHOTOS ? '&photos=arena' : ''}" data-i="${i}">${inner}</a>`;
  if (GRID === 'squares') {
    const side = (W - GAP * (COLS - 1)) / COLS;
    return `<div class="grid squares">${frames.map((fr, i) => link(i, photoBox(fr[0], stock, side, side, turns[i], true))).join('')}</div>`;
  }
  const rows = justify(frames.map((fr, i) => aspectOf(fr[0], turns[i])), W, TARGET, GAP);
  return `<div class="grid sizes">${rows.map((r) => `<div class="row">${r.widths.map((w, k) => {
    const i = r.from + k;
    return link(i, photoBox(frames[i][0], stock, w, r.h, turns[i], false));
  }).join('')}</div>`).join('')}</div>`;
}

// v11 (Noah, Dec 4: "At the very top of the shelf, along with the dates, maybe there's a small icon that kind of
// explains itself. And when you first click it, it explains what you're doing"): the newest roll carries a small way to
// send a photo to the weekly page, at the end of the line with its date and film. Only the roll that just arrived takes
// submissions (Monday to Thursday at 11:59 pm ET, docs/03), so older rolls have none. The first-tap overlay is the next
// atom; until then the icon does nothing.
// ?submit=mail  an envelope: send a print in, as you'd post one to a magazine
// ?submit=pin   a print with a pin: put one up on the week's wall
// ?submit=word  no icon: the word Submit, set small
// Sending v1 (Dec 5, send.js): ?send=a|b|c, choosing and sending 1 to 3 photos from here. Until one of v11's icons is
// chosen, the envelope stands in for it.
const SEND = ['a', 'b', 'c'].includes(q.get('send')) ? q.get('send') : '';
const SUBMIT = ['mail', 'pin', 'word'].includes(q.get('submit')) ? q.get('submit') : (SEND ? 'mail' : '');
const SUBMIT_MARK = {
  mail: `<svg width="20" height="14" viewBox="0 0 20 14" fill="none" stroke="currentColor" stroke-width="1.15" stroke-linejoin="round" aria-hidden="true"><rect x=".6" y=".6" width="18.8" height="12.8" rx="1.6"/><path d="m1.4 1.6 8.6 6.3 8.6-6.3"/></svg>`,
  pin: `<svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="1.15" aria-hidden="true"><rect x="3" y="3.8" width="12" height="13" rx=".8" transform="rotate(-8 9 10.3)"/><circle cx="8.6" cy="4.2" r="1.9" fill="currentColor" stroke="none"/></svg>`,
  word: `<span>Submit</span>`,
};

function rollHTML(roll, key, i) {
  const sub = SUBMIT && i === 0 ? `<button type="button" class="sub ${SUBMIT}" aria-label="Send a photo to the weekly page">${SUBMIT_MARK[SUBMIT]}</button>` : '';
  return `<section class="roll" data-stock="${roll.stock}">
    <div class="roll-head pad"><span class="hi">${devDay(roll.dev)}</span><span class="rh-end"><span class="mid s">${roll.stock}</span>${sub}</span></div>
    ${gridHTML(roll.frames, roll.stock, key)}
  </section>`;
}

// ---------- this week: its own section, with the countdown to Monday ----------

function lineSVG(m) {
  const L = 362, x = (h) => (h / 168) * L;
  const ticks = THIS_WEEK.frames.slice(0, m.shot).map((fr) => `<line x1="${x(fr[4]).toFixed(1)}" y1="2" x2="${x(fr[4]).toFixed(1)}" y2="12" stroke="#d6d2cb" stroke-width="1.2"/>`).join('');
  const nx = x(m.now);
  return `<svg class="line" width="${L}" height="22" viewBox="0 0 ${L} 22" aria-hidden="true">
    <line x1="0" y1="17" x2="${L}" y2="17" stroke="#33312e" stroke-width="1"/>
    <line x1="0" y1="17" x2="${nx.toFixed(1)}" y2="17" stroke="#8f8b84" stroke-width="1"/>
    ${ticks}
    <circle cx="${Math.max(2.5, Math.min(L - 2.5, nx)).toFixed(1)}" cy="17" r="2.5" fill="#d6d2cb"/>
  </svg>`;
}

// v5: this week with far fewer words; the line, if any, is one thin rule for the week, filled up to now
function weekMin(m, opts) {
  const L = 362, nx = Math.max(0, Math.min(L, (m.now / 168) * L));
  const line = WEEK === 'line' ? `<div class="pad wk-thin"><svg class="line" width="${L}" height="5" viewBox="0 0 ${L} 5" aria-hidden="true"><line x1="0" y1="2.5" x2="${L}" y2="2.5" stroke="#33312e"/><line x1="0" y1="2.5" x2="${nx.toFixed(1)}" y2="2.5" stroke="#8f8b84"/></svg></div>` : '';
  return `<div class="wk-head pad"><span class="hi">${opts.stock || THIS_WEEK.stock}</span><span class="mid">${m.left}</span></div>
    ${line}<p class="wk-when pad mid s"${PLAY && !opts.develop ? ' data-play="wait"' : ''}>${opts.develop || `Develops in ${m.wait}`}</p>`;
}

function weekHTML(m, opts = {}) {
  if (V5) return weekMin(m, opts);
  const where = opts.where || m.where;
  const wait = opts.develop || `Develops in ${m.wait}`;
  const head = `<div class="wk-head pad"><span class="hi">${opts.stock || THIS_WEEK.stock}</span><span class="mid s">${where}</span></div>`;
  if (COUNT === 'clock') {
    // the Lab's clock, carried into the library (Noah, Dec 3: "the library should essentially become the lab - how
    // do we show the timer there?"): it runs to the second, down to Monday at 8 am
    return `${head}<p class="wk-clock pad" data-secs="${opts.develop ? 0 : m.secs}">${opts.develop ? opts.develop : clockText(m.secs)}</p>
      <div class="wk-foot pad"><span>${m.left}</span><span class="mid s">Develops Monday at 8 am</span></div>`;
  }
  if (COUNT === 'words') {
    return `${head}<p class="wk-big pad">${m.left}</p>
      <p class="wk-wait pad mid s">${opts.develop || `Develops Monday at 8 am, in ${m.wait}`}</p>`;
  }
  return `${head}
    <div class="pad wk-line">${lineSVG(m)}<div class="ends xs dim"><span>${opts.from || THIS_WEEK.from}</span><span>${opts.to || THIS_WEEK.to}</span></div></div>
    <div class="wk-foot pad"><span>${m.left}</span><span class="mid s">${wait}</span></div>`;
}

function clockText(t) {
  const d = Math.floor(t / 86400), h = Math.floor(t % 86400 / 3600), mi = Math.floor(t % 3600 / 60), se = t % 60, p = (x) => String(x).padStart(2, '0');
  return `${d} ${d === 1 ? 'day' : 'days'}, ${p(h)}:${p(mi)}:${p(se)}`;
}
setInterval(() => document.querySelectorAll('.wk-clock').forEach((el) => {
  const t = +el.dataset.secs; if (t > 0) { el.dataset.secs = t - 1; el.textContent = clockText(t - 1); }
}), 1000);

// ---------- the page ----------

// in play: a roll back from the lab shows Developing until it opens; this week shows once you've taken a frame
const playLeft = (n) => { const l = (12 - n % 12) % 12; return l === 0 ? 'All 12 taken' : `${l} of 12 left`; };
const PLAY_WEEK = !PLAY ? null
  : PLAY.pending ? `<section class="week" id="week" data-stock="${PLAY.pending.stock}"><a class="wk" href="${CAMERA}" id="wk">${weekHTML({ ...PLAY.m, left: playLeft(PLAY.pending.frames.length) }, { develop: 'Developing', stock: PLAY.pending.stock })}</a></section>`
  : PLAY.taken ? `<section class="week" id="week" data-stock="${THIS_WEEK.stock}"><a class="wk" href="${CAMERA}" id="wk">${weekHTML(PLAY.m)}</a>${PLAY.left === 0 ? `<a class="more pad s dim" id="more" href="#">Out of film? One more roll</a>` : ''}</section>`
  : '';

document.body.insertAdjacentHTML('afterbegin', `${SB}
<div class="page" id="page">
  <nav class="bar${BACK ? ' back6' : ''}">${BACK
    ? `<span></span><a class="cam6 ${BACK}" id="cam6" href="${CAMERA}" aria-label="Back to the camera">${BACK === 'fade' || BACK === 'stretch' ? `<span class="solo">${CAM_ICON}</span>` : BACK === 'icon' ? `<span class="ring"><svg width="46" height="46" viewBox="0 0 46 46" aria-hidden="true"><circle cx="23" cy="23" r="21" fill="none" stroke="#1f1e1c"/><circle id="ringp" cx="23" cy="23" r="21" fill="none" stroke="#d6d2cb" stroke-width="1.2" stroke-dasharray="131.95" stroke-dashoffset="131.95" transform="rotate(-90 23 23)"/></svg>${CAM_ICON}</span>` : `<span class="cw">Camera</span><span class="cl" id="cl"></span>`}</a>`
    : V5 ? `<a class="cam word" href="${CAMERA}">${CHEVRON}<span>Camera</span></a>` : `<a class="cam" href="${CAMERA}" aria-label="Back to the camera">${CAM_ICON}</a>`}${SETTINGS === 'top' ? `<button type="button" class="dots" id="dots" aria-label="Settings">${DOTS}</button>` : BACK ? '<span></span>' : ''}</nav>
  ${V5 ? `<div class="title-row pad"><h1 class="title">Library</h1>
    <div class="fwrap"><span class="fnow s mid" id="fnow"></span><button type="button" class="ficon" id="ficon" aria-label="Show one film" aria-haspopup="menu" aria-expanded="false">${FILTER_ICON}</button>
      <div class="fmenu" id="fmenu" role="menu">${['All', 'Blush', 'Mono', 'Color'].map((s, i) => `<button type="button" role="menuitemradio" aria-checked="${i === 0}" data-f="${s}">${s}</button>`).join('')}</div></div>
  </div>` : `<h1 class="title pad">Library</h1>
  <div class="filter pad" role="tablist" aria-label="Film">
    ${['All', 'Blush', 'Mono', 'Color'].map((s, i) => `<button role="tab" aria-selected="${i === 0}" data-f="${s}">${s}</button>`).join('')}
  </div>`}
  ${PLAY_WEEK ?? `<section class="week" id="week" data-stock="${THIS_WEEK.stock}">
    <a class="wk" href="${CAMERA}" id="wk">${REVEAL
      ? weekHTML({ ...MOMENTS.waiting, now: 168 }, { develop: 'Developing' })
      : weekHTML(MOMENTS[MOMENT])}</a>${!REVEAL && MOMENT === 'waiting' ? `<a class="more pad s dim" href="../b/more.html">Out of film? One more roll</a>` : ''}
  </section>`}
  <div id="rolls">${ROLLS.map((r, i) => rollHTML(r, r.key ?? i, i)).join('')}</div>
  ${SETTINGS === 'foot' ? `<section class="settings pad"><p class="set-k">Settings</p>${SET_ROWS}</section>` : ''}
</div>${SETTINGS === 'top' ? `<div class="sscrim" id="sscrim"><div class="ssheet" role="dialog" aria-label="Settings"><p class="set-k">Settings</p>${SET_ROWS}</div></div>` : ''}`);

// v7 (Noah, Dec 3, on Library v6: "not loving the circle animation - instead could we have the library fade out into
// the camera smoothly when you overscroll subtly?" and, on the centred way back, "i like that this exists though"):
// the camera waits behind the library, and a small pull fades the library away into it
if ((BACK === 'fade' || BACK === 'stretch') && !REVEAL) {
  document.body.classList.add('fadeback');
  document.body.insertAdjacentHTML('beforeend', `<iframe class="behind" id="behind" src="${CAMERA}" tabindex="-1" aria-hidden="true" title="Camera"></iframe>`);
}

// settings, moved here from the camera: two switches and two links, one line each
document.querySelectorAll('.set .tog').forEach((b) => b.addEventListener('click', () => {
  const on = b.getAttribute('aria-pressed') !== 'true';
  b.setAttribute('aria-pressed', on); b.querySelector('.val').textContent = on ? 'On' : 'Off';
}));
document.querySelectorAll('.set a').forEach((a) => a.addEventListener('click', (e) => e.preventDefault()));
// Library v13 · B: Restore purchases finds nothing, since both purchases are used up when they're bought
document.querySelectorAll('.set .restore').forEach((b) => { let t = 0; b.addEventListener('click', () => {
  const v = b.querySelector('.val'); v.textContent = 'Nothing to restore'; clearTimeout(t); t = setTimeout(() => { v.textContent = ''; }, 3000);
}); });
if (SETTINGS === 'top') {
  const sc = document.getElementById('sscrim');
  document.getElementById('dots').addEventListener('click', () => sc.classList.add('open'));
  sc.addEventListener('click', (e) => { if (e.target === sc) sc.classList.remove('open'); });
}

// v5: the films are a menu behind an icon; the film you picked shows by it
if (V5) {
  const icon = document.getElementById('ficon'), menu = document.getElementById('fmenu'), now = document.getElementById('fnow');
  const show = (v) => { menu.classList.toggle('open', v); icon.setAttribute('aria-expanded', v); };
  icon.addEventListener('click', (e) => { e.stopPropagation(); show(!menu.classList.contains('open')); });
  menu.addEventListener('click', (e) => {
    const b = e.target.closest('button'); if (!b) return;
    const f = b.dataset.f;
    menu.querySelectorAll('button').forEach((x) => x.setAttribute('aria-checked', x === b));
    document.querySelectorAll('.roll').forEach((r) => { r.hidden = f !== 'All' && r.dataset.stock !== f; });
    now.textContent = f === 'All' ? '' : f; icon.classList.toggle('on', f !== 'All');
    show(false);
  });
  addEventListener('click', (e) => { if (!e.target.closest('.fwrap')) show(false); });
}

// film is a filter; the first view is every week, newest first
document.querySelectorAll('.filter button').forEach((b) => b.addEventListener('click', () => {
  document.querySelectorAll('.filter button').forEach((x) => x.setAttribute('aria-selected', x === b));
  const f = b.dataset.f;
  document.querySelectorAll('.roll').forEach((r) => { r.hidden = f !== 'All' && r.dataset.stock !== f; });
}));

// back to the camera: the small icon, a swipe to the right, or a pull down from the top (as in the Camera app)
(() => {
  const page = document.getElementById('page');
  let sx = 0, sy = 0, on = false;
  addEventListener('pointerdown', (e) => { if (e.target.closest('.sscrim, .buy')) return; sx = e.clientX; sy = e.clientY; on = true; });
  // v6: an elastic pull with a short threshold; the way back fills as you pull
  const STRETCH = BACK === 'stretch', FADEBACK = BACK === 'fade' || STRETCH, TH = STRETCH ? 80 : FADEBACK ? 44 : 90, C = 131.95, cam6 = document.getElementById('cam6'), behind = document.getElementById('behind');
  const rubber = (d) => 72 * (1 - Math.exp(-d / 110));
  // v8 (Noah, Dec 3, on Library v7: "lets have a little more elastic, and make it more coherent and understandable to
  // scroll"): the library follows the pull much further, with give, so the camera shows above it as it comes down.
  // Past 80 px it says so: the library dims at once and the camera icon brightens; let go there and the camera opens,
  // anywhere short of it and the library goes back. ?spring=1 lets it spring back past its place, as elastic does
  const stretch = (d) => 170 * (1 - Math.exp(-d / 210));
  const SPRING = q.get('spring') === '1';
  // v9 (Noah, Dec 3, on Library v8: "the thing is i see the screen too much as i overscroll, it doesn't lose enough
  // transparency in time"): the library thins out much sooner, so you're never long between the two screens. ?gone=line:
  // evenly, nearly gone at the 80 px point; ?gone=soon: most of it goes in the first half of the pull. Past the point it's
  // gone, and the camera is all you see
  // v10 (Noah, Dec 3, on Library v9: "by the line, but also take inspiration from other apps - how do they do their swipe
  // to close features? and overscroll"): three ways other apps close a screen, each gone by the line, each with a flick.
  // ?pull=sheet: as a sheet, or Apple Music's player, is pulled down: the library follows the finger one to one, and the
  // camera under it grows from a little smaller to full size, as the screen under a sheet does.
  // ?pull=photo: as a photo is closed in Photos: the library follows the finger and shrinks a little as it goes.
  // ?pull=band: the rubber band of any iOS list pulled past its top, on iOS's own curve (as measured by others; Apple
  // doesn't publish it), so the library moves about half as far as the finger.
  // In all three a quick flick down closes it from anywhere, as in Photos and Mail, and the library carries on at the
  // speed you let go, on the Fade ease (linear keeps your speed), so there's no third ease
  const PULL = pick('pull', ['sheet', 'photo', 'band'], 'band');   // Library v10 · C
  const GONE = PULL ? 'line' : ['line', 'soon'].includes(q.get('gone')) ? q.get('gone') : '';
  const band = (d) => (1 - 1 / (d * 0.55 / 874 + 1)) * 874;
  const FLICK = 0.8;   // pixels per millisecond, down
  let samples = [], lastD = 0;
  const track = (d) => { const t = performance.now(); samples.push([t, d]); while (samples.length > 2 && t - samples[0][0] > 100) samples.shift(); };
  const speed = () => {
    const now = performance.now(), s = samples.filter(([t]) => now - t < 120);
    return s.length < 2 ? 0 : (s[s.length - 1][1] - s[0][1]) / Math.max(1, s[s.length - 1][0] - s[0][0]);
  };
  const place = (d, min) => {
    const y = PULL === 'band' ? band(d) : PULL ? d : stretch(d), s = PULL === 'photo' ? Math.max(min, 1 - d / 800) : 1;
    return `translateY(${y.toFixed(1)}px)` + (s < 1 ? ` scale(${s.toFixed(4)})` : '');
  };
  let armed = false;
  const fillTo = (p) => {
    if (!cam6) return;
    if (FADEBACK) { /* nothing fills: the library itself fades */ }
    else if (BACK === 'icon') document.getElementById('ringp').setAttribute('stroke-dashoffset', (C * (1 - p)).toFixed(2));
    else document.getElementById('cl').style.transform = `scaleX(${p.toFixed(3)})`;
    cam6.classList.toggle('armed', p >= 1);
  };
  const pullTo = (d) => {
    page.style.transition = 'none';
    if (STRETCH) {
      if (behind) behind.style.visibility = 'visible';
      // the stretch follows the finger; only the dimming eases, so crossing 80 px reads as one clear change
      // v9: the thinning follows the finger exactly, with no lag behind it
      page.style.transition = GONE ? 'none' : 'opacity var(--quick) var(--ease-fade)';
      armed = d >= TH; lastD = d;
      if (PULL) track(d);
      if (PULL === 'photo') page.style.transformOrigin = `50% ${(scrollY + innerHeight / 2).toFixed(0)}px`;
      page.style.transform = place(d, 0.8);
      // the camera's own status bar would shift as it grows; the library's stays still, as the phone's one status bar does
      if (PULL === 'sheet' && behind) behind.contentDocument?.querySelector('.sb')?.style.setProperty('visibility', 'hidden');
      if (PULL === 'sheet' && behind) { behind.style.transition = 'none'; behind.style.transform = `scale(${(0.94 + 0.06 * Math.min(1, d / TH)).toFixed(4)})`; }
      const p = Math.min(1, d / TH);
      page.style.opacity = GONE === 'soon' ? (armed ? '0' : ((1 - p) ** 2).toFixed(3))
        : GONE === 'line' ? (armed ? '0' : (1 - 0.9 * p).toFixed(3))
        : armed ? '0.4' : (1 - 0.25 * p).toFixed(3);
      cam6?.classList.toggle('armed', armed);
      return;
    }
    if (FADEBACK) {
      // v7: a little stretch, and the library starts to thin out over the camera
      if (behind) behind.style.visibility = 'visible';
      page.style.transform = `translateY(${(rubber(d) * 0.5).toFixed(1)}px)`;
      page.style.opacity = (1 - 0.45 * Math.min(1, d / TH)).toFixed(3);
    } else page.style.transform = `translateY(${rubber(d).toFixed(1)}px)`;
    fillTo(Math.min(1, d / TH));
  };
  const goBack = (how) => {
    if (STRETCH) {
      // it fades into the camera from where you let go, without jumping back up first
      // what's left of the library fades out in the part of Fade it needs, so an already-gone library opens at once
      const fade = (parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--fade')) || 500) * (GONE ? parseFloat(getComputedStyle(page).opacity) : 1);
      page.style.transition = `opacity ${fade}ms var(--ease-fade)`; page.style.opacity = '0';
      if (PULL && fade > 0) {
        // v10: it keeps going the way you threw it, at the speed you let go, while what's left of it fades
        page.style.transition = `opacity ${fade}ms var(--ease-fade), transform ${fade}ms var(--ease-fade)`;
        page.style.transform = place(lastD + Math.min(3, Math.max(speed(), 0.4)) * fade, 0.7);
        if (PULL === 'sheet' && behind) { behind.style.transition = `transform ${fade}ms var(--ease-fade)`; behind.style.transform = 'scale(1)'; }
      }
      setTimeout(() => { location.href = CAMERA; }, fade + 20);
      return;
    }
    if (FADEBACK) {
      const fade = parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--fade')) || 500;
      page.style.transition = 'opacity var(--fade) var(--ease-fade), transform var(--move) var(--ease-move)';
      page.style.opacity = '0'; page.style.transform = '';
      setTimeout(() => { location.href = CAMERA; }, fade + 20);
      return;
    }
    page.style.transition = 'transform var(--quick) var(--ease-move), opacity var(--quick) var(--ease-fade)';
    page.style.transform = how; page.style.opacity = '0';
    setTimeout(() => { location.href = CAMERA; }, 220);
  };
  const settle = () => {
    if (STRETCH) {
      armed = false;
      page.style.transition = SPRING ? 'transform 700ms cubic-bezier(0.3, 1.45, 0.5, 1), opacity var(--move) var(--ease-fade)' : 'transform var(--move) var(--ease-move), opacity var(--move) var(--ease-fade)';
      page.style.transform = ''; page.style.opacity = '1';
      cam6?.classList.remove('armed'); samples = [];
      if (PULL === 'sheet' && behind) { behind.style.transition = 'transform var(--move) var(--ease-move)'; behind.style.transform = 'scale(0.94)'; }
      setTimeout(() => { page.style.transition = ''; if (behind) { behind.style.visibility = 'hidden'; behind.style.transition = ''; behind.style.transform = ''; } }, SPRING ? 720 : 420);
      return;
    }
    if (FADEBACK) {
      page.style.transition = 'transform var(--move) var(--ease-move), opacity var(--move) var(--ease-fade)'; page.style.transform = ''; page.style.opacity = '1';
      cam6?.classList.remove('armed');
      setTimeout(() => { page.style.transition = ''; if (behind) behind.style.visibility = 'hidden'; }, 400);
      return;
    }
    page.style.transition = 'transform var(--move) var(--ease-move)'; page.style.transform = '';
    cam6?.classList.add('easing'); fillTo(0);
    setTimeout(() => { page.style.transition = ''; cam6?.classList.remove('easing'); }, 400);
  };
  // coming back with the back button restores the page as it was left, faded into the camera: start it fresh
  addEventListener('pageshow', (e) => {
    if (!e.persisted) return;
    armed = false; page.style.transition = 'none'; page.style.opacity = '1'; page.style.transform = '';
    cam6?.classList.remove('armed'); samples = [];
    if (behind) { behind.style.visibility = 'hidden'; behind.style.transition = ''; behind.style.transform = ''; }
  });
  if (BACK && !REVEAL) {
    let acc = 0, t = null;
    addEventListener('wheel', (e) => {
      if (document.body.classList.contains('buying')) return;   // a purchase is open over the library
      if (scrollY > 0 || !(e.deltaY < 0 || acc > 0)) return;
      e.preventDefault();
      acc = Math.max(0, acc - e.deltaY * (PULL ? 1 : 0.6)); pullTo(acc);   // v10: one to one on the trackpad too
      clearTimeout(t);
      t = setTimeout(() => { if (acc >= TH) goBack('translateY(874px)'); else settle(); acc = 0; }, 160);
    }, { passive: false });
  }

  addEventListener('pointermove', (e) => {
    if (!on || REVEAL || document.body.classList.contains('buying')) return;
    const dx = e.clientX - sx, dy = e.clientY - sy;
    if (dx > 12 && Math.abs(dy) < dx) page.style.transform = `translateX(${dx * 0.6}px)`;
    else if (dy > 12 && scrollY <= 0 && Math.abs(dx) < dy) { if (BACK) pullTo(PULL ? dy - 12 : dy); else page.style.transform = `translateY(${dy * 0.5}px)`; }   // v10: no jump as the pull starts
  });
  addEventListener('pointerup', (e) => {
    if (!on) return; on = false;
    const dx = e.clientX - sx, dy = e.clientY - sy;
    if (BACK && !REVEAL && dy > 12 && scrollY <= 0 && Math.abs(dx) < dy) {
      const flick = PULL && speed() > FLICK;   // v10: a quick flick down closes it from anywhere
      if ((PULL ? dy - 12 : dy) >= TH || flick) goBack('translateY(874px)'); else settle();
      return;
    }
    if (!REVEAL && ((dx > 90 && Math.abs(dy) < dx) || (dy > 110 && scrollY <= 0 && Math.abs(dx) < dy))) {
      page.style.transition = 'transform var(--quick) var(--ease-move), opacity var(--quick) var(--ease-fade)';
      page.style.transform = dx > dy ? 'translateX(402px)' : 'translateY(874px)';
      page.style.opacity = '0';
      setTimeout(() => { location.href = CAMERA; }, 220);
      return;
    }
    page.style.transition = 'transform var(--quick) var(--ease-move)';
    page.style.transform = '';
    setTimeout(() => { page.style.transition = ''; }, 200);
  });
  document.querySelectorAll('a').forEach((a) => a.addEventListener('click', (e) => {
    if (Math.abs(e.clientX - sx) > 8 || Math.abs(e.clientY - sy) > 8) e.preventDefault();
  }));
})();

// ---------- the reveal: the library expands with no pictures, then the photos fade in, one at a time ----------
// (Noah, Dec 2: "Reveal could just be one photo fading in at a time? In a library view." Dec 3: "the library
// expanding smoothly, no pictures, then the pictures gently fade in linearly.")
// v3 (Noah, Dec 3, on v2: "quicker fade in could be better, and I don't like how the library replaces the countdown -
// the countdown itself should reset for the new roll"): at 8 am the countdown resets for the new week, the new roll
// opens under it with no pictures, and the photos fade in quicker, one after another
// v5 (Noah, Dec 3, on Reveal v4: "the taken roll should expand, rename itself to the date, and fade the photos in. Only
// after that, should the new roll chunk slide in and appear. Try that" and "make the fade in quicker"): this week's
// section becomes the roll it was, named by the day it developed; its photos fade in quickly, one after another; only
// then does the new week slide in above it
// v6 (Noah, Dec 3, on Reveal v5: "not sure why, but Monday 7 December moves upwards slightly as it fades in the photos -
// don't want this to be the case."; "Is monday necessary? Its always going to be monday. Just December 7th?"; "Should
// new roll come in only after the user has started shooting another roll? Then, when they enter the library, it can
// slide in"): the section's lines and padding go with Developing, so the roll's name appears where it stays; rolls are
// named December 7th; ?next=later holds the new week back until you've taken a frame and come back to the library
// v7 (Noah, Dec 3, on Reveal v6 · B: "no placeholder gray boxes before photos appear please" and "I don't like the
// glitching - lets make it clean when we fade in and transform from countdown to bundle"): the countdown's line
// becomes the roll's name in the same place, the section keeps its top and opens below it, there are no gray boxes,
// and the photos wait until they're loaded, then fade in as one smooth wave
// v8 (Noah, Dec 3, on Reveal v7: "the fade out/transform can take a little longer, making it a moment"): the same
// steps, slower. ?pace=a is longer; ?pace=b is longer still, with a beat of stillness between the countdown going and
// the roll opening. v9 (Noah, Dec 3, choosing v8 · A: "honeslty A longer, but shorter than that would be fine"): a
// little shorter than A: out over Fade, the roll opening over Open, now 1600 (Noah, Dec 3: "Yes, v9")
// In play, a roll back from the lab opens the same way, the whole of it (Reveal v11 with ?full), and then, if you've
// already taken a frame of the new week, the new week opens above it
if ((window.REVEAL >= 5 && window.REVEAL <= 10) || PLAY?.pending) {
  const RV = PLAY ? 10 : window.REVEAL;
  const week = document.getElementById('week'), wk = document.getElementById('wk'), page = document.getElementById('page');
  const roll = PLAY ? PLAY.pending : { dev: THIS_WEEK.dev, stock: THIS_WEEK.stock, frames: THIS_WEEK.frames };
  const CLEAN = RV >= 6;
  const LATER = CLEAN || q.get('next') === 'later';
  const fresh = PLAY ? PLAY.m : LATER
    ? { now: 1.2, shot: 1, left: '11 of 12 left', wait: '6 days and 23 hours' }   // the new roll, after its first frame
    : { now: 0, shot: 0, left: '12 of 12 left', wait: '7 days' };
  const ms = (v) => parseFloat(getComputedStyle(document.documentElement).getPropertyValue(v));
  const QUICK = ms('--quick') || 200, MOVE = ms('--move') || 400, FADE = ms('--fade') || 500, OPEN = ms('--open') || 1600;
  // v10 (Noah, Dec 3: "for reveal v10, make it so that it only shows when the new roll comes in"): the page opens on
  // the library after Monday's reveal, at 9:14, and goes straight to the new week coming in. ?full plays it all
  const ONLY = !PLAY && RV >= 9 && !q.has('full');
  const HOLD = ONLY ? 0 : 1200, STEP = CLEAN ? 90 : 110, PHOTO = CLEAN ? FADE : QUICK, REST = ONLY ? 0 : 500, AWAY = ONLY ? 0 : 1600;
  // how long each step takes: the countdown going (out), a still beat, the roll opening, its name coming, the photos
  const P = RV >= 8 ? { out: FADE, beat: 100, open: OPEN, name: OPEN / 2, step: 100, photo: FADE }
    : RV !== 7 ? { out: QUICK, beat: 0, open: OPEN, name: FADE, step: STEP, photo: PHOTO }
    : q.get('pace') === 'b' ? { out: 1200, beat: 500, open: 2600, name: 1400, step: 130, photo: 900 }
    : { out: 700, beat: 150, open: 1900, name: 1000, step: 110, photo: 700 };
  if (ONLY) { Object.assign(P, { out: 0, beat: 0, open: 0, name: 0, step: 0, photo: 0 }); page.style.opacity = '0'; document.querySelector('.sb .t').textContent = '9:14'; }
  // v7: the photos load while the countdown still shows, so none of them arrives late
  const ready = CLEAN ? Promise.race([
    Promise.all(roll.frames.map((fr) => { const im = new Image(); im.src = frameSrc(fr[0], roll.stock); return im.decode().catch(() => {}); })),
    new Promise((r) => setTimeout(r, 4000)),
  ]) : Promise.resolve();

  // v10 (Noah, Dec 3, on Reveal v9: "I'm unsure of why the lines move at different rates - or atleast seem to. Can we
  // make the slide a little more symmetric?"): the new week opens as one piece. A clip grows over Open, and the whole
  // section rides on its bottom edge, so its lines, its words and the rolls below all move at the same rate (?slide=a),
  // or sits in its middle and unfolds evenly both ways (?slide=b). It's all layout, so nothing runs on a second clock
  const slideIn10 = (stock) => {
    const MID = q.get('slide') === 'b';
    week.insertAdjacentHTML('beforebegin', `<div id="nextclip" style="position:relative;overflow:hidden;height:0"><div id="nextin" style="position:absolute;left:0;right:0;${MID ? 'top:50%;transform:translateY(-50%)' : 'bottom:0'};opacity:0"><section class="week" id="next"><a class="wk" href="${CAMERA}">${weekHTML(fresh, { stock })}</a></section></div></div>`);
    const clip = document.getElementById('nextclip'), inner = document.getElementById('nextin'), H = inner.offsetHeight;
    void clip.offsetHeight;
    clip.style.transition = `height ${OPEN}ms var(--ease-move)`; clip.style.height = H + 'px';
    inner.style.transition = `opacity ${FADE}ms var(--ease-fade)`; inner.style.opacity = '1';
    setTimeout(() => { clip.replaceWith(document.getElementById('next')); }, OPEN + 50);
  };
  // v11 (Noah, Dec 3, on Reveal v10: "can we do what the other sections do? Keep it consistent?"): the new week opens
  // the way a roll does. The space opens over Open and the rolls move down; once there's room, its words fade in where
  // they'll stay, over Fade; once it's open, its two lines fade in over Fade. Nothing slides
  const openWeek = (stock) => {
    week.insertAdjacentHTML('beforebegin', `<div id="nextclip" style="position:relative;overflow:hidden;height:0"><div id="nextin" style="position:absolute;left:0;right:0;top:0"><section class="week" id="next" style="border-color:transparent"><a class="wk" href="${CAMERA}" style="opacity:0">${weekHTML(fresh, { stock })}</a></section></div></div>`);
    const clip = document.getElementById('nextclip'), inner = document.getElementById('nextin'), nx = document.getElementById('next'), link = nx.querySelector('.wk'), H = inner.offsetHeight;
    void clip.offsetHeight;
    clip.style.transition = `height ${OPEN}ms var(--ease-move)`; clip.style.height = H + 'px';
    link.style.transition = `opacity ${FADE}ms var(--ease-fade) ${OPEN * 0.6}ms`; link.style.opacity = '1';
    setTimeout(() => { nx.style.transition = `border-color ${FADE}ms var(--ease-fade)`; nx.style.borderColor = ''; }, OPEN);
    setTimeout(() => { clip.replaceWith(nx); nx.style.transition = ''; }, OPEN + FADE + 200);
  };
  // the new week slides in at the top of the library
  const slideIn = (stock) => {
    if (RV === 10) return openWeek(stock);
    if (RV === 9) return slideIn10(stock);
    week.insertAdjacentHTML('beforebegin', `<section class="week" id="next" style="overflow:hidden"><a class="wk" href="${CAMERA}" style="opacity:0;transform:translateY(-12px)">${weekHTML(fresh, { stock })}</a></section>`);
    const nx = document.getElementById('next'), link = nx.querySelector('.wk'), h2 = nx.offsetHeight;
    Object.assign(nx.style, { height: '0px', paddingTop: '0px', paddingBottom: '0px', marginTop: '0px', borderColor: 'transparent' });
    void nx.offsetHeight;
    nx.style.transition = `height ${OPEN}ms var(--ease-move), padding ${OPEN}ms var(--ease-move), margin ${OPEN}ms var(--ease-move), border-color ${OPEN}ms linear`;
    Object.assign(nx.style, { height: h2 + 'px', paddingTop: '', paddingBottom: '', marginTop: '', borderColor: '' });
    link.style.transition = `opacity ${FADE}ms linear ${OPEN * 0.4}ms, transform ${MOVE}ms var(--ease-move) ${OPEN * 0.4}ms`;
    link.style.opacity = '1'; link.style.transform = 'none';
    setTimeout(() => { nx.style.height = ''; nx.style.overflow = ''; }, OPEN + 50);
  };

  // 1. Developing goes, and the section's lines with it
  setTimeout(() => {
    wk.style.transition = `opacity ${P.out}ms linear`; wk.style.opacity = '0';
    week.style.transition = `border-color ${P.out}ms linear`; week.style.borderColor = 'transparent';
  }, HOLD);
  setTimeout(() => {
    // 2. the section becomes the roll at once, unseen: its padding and margin settle now, so nothing moves later. The
    // height takes up the difference, so the rolls below don't jump
    const from = week.offsetHeight, m0 = parseFloat(getComputedStyle(week).marginTop);
    week.style.transition = 'none';
    if (CLEAN) {
      // v7: the section keeps its top and its padding there, so the name sits exactly where the countdown's line was
      week.classList.add('opening', 'clean'); week.style.paddingBottom = '0px'; week.style.height = from + 'px';
    } else {
      week.classList.add('opening', 'open');
      const m1 = parseFloat(getComputedStyle(week).marginTop);
      week.style.height = (from - (m1 - m0)) + 'px';
    }
    week.innerHTML = `<div class="fresh"><div class="roll-head pad" id="rhead" style="opacity:0"><span class="hi">${devDay(roll.dev)}</span><span class="mid s">${roll.stock}</span></div>${gridHTML(roll.frames, roll.stock, PLAY ? roll.key : 'w', 'blank')}</div>`;
    if (PLAY) week.dataset.stock = roll.stock;
    const pad = CLEAN ? parseFloat(getComputedStyle(week).paddingTop) + parseFloat(getComputedStyle(week).borderTopWidth) * 2 : 0;
    const to = week.querySelector('.fresh').offsetHeight + pad;
    const cells = [...week.querySelectorAll('.cell.blank')];
    // hidden at once, with no transition, so no photo shows and fades out before its turn
    cells.forEach((c) => { const img = c.querySelector('img'); img.style.transition = 'none'; img.style.opacity = '0'; });
    void week.offsetHeight;
    cells.forEach((c) => { c.querySelector('img').style.transition = `opacity ${P.photo}ms linear`; });
    requestAnimationFrame(() => requestAnimationFrame(() => {
      week.style.transition = `height ${P.open}ms var(--ease-move)`;
      week.style.height = to + 'px';
      const h = document.getElementById('rhead'); h.style.transition = `opacity ${P.name}ms linear`; h.style.opacity = '1';
    }));
    setTimeout(() => { week.style.height = 'auto'; }, P.open + 50);

    // 3. the photos, in the order they were taken: quickly (v6), or once loaded, as one smooth wave (v7)
    const t0 = performance.now();
    ready.then(() => {
      const wait = Math.max(0, P.open - (performance.now() - t0));
      cells.forEach((c) => setTimeout(() => { c.querySelector('img').style.opacity = '1'; }, wait + (+c.dataset.i) * P.step));
    });
    const done = P.open + (cells.length - 1) * P.step + P.photo + REST;

    // 4. the new week: right away (A), or later (B): you leave, take a first frame, and come back to the library
    // In play it's real: the roll is marked seen, and the new week opens only if you've already shot some of it
    if (PLAY) { setTimeout(() => { PLAY.revealed(); if (PLAY.taken) { slideIn(THIS_WEEK.stock); PLAY.markSeen(); } }, done); return; }
    if (!LATER) { setTimeout(() => slideIn('New roll'), done); return; }
    setTimeout(() => { page.style.transition = `opacity ${FADE}ms linear`; page.style.opacity = '0'; }, done + AWAY);
    setTimeout(() => {
      document.querySelector('.sb .t').textContent = '9:14';
      scrollTo(0, 0); page.style.opacity = '1';
      setTimeout(() => slideIn('Mono'), FADE + 200);
    }, done + AWAY + FADE + 400);
  }, HOLD + P.out + P.beat);
  addEventListener('keydown', (e) => { if (e.key === 'r') location.reload(); });
} else if (window.REVEAL === 4) {
  const week = document.getElementById('week'), wk = document.getElementById('wk');
  const roll = { dev: THIS_WEEK.dev, stock: THIS_WEEK.stock, frames: THIS_WEEK.frames };
  const fresh = { now: 0, shot: 0, left: '12 of 12 left', wait: '7 days', secs: 7 * 86400 };
  const ms = (v) => parseFloat(getComputedStyle(document.documentElement).getPropertyValue(v));
  const QUICK = ms('--quick') || 200, MOVE = ms('--move') || 400, FADE = ms('--fade') || 500, OPEN = ms('--open') || 1600;
  const HOLD = 1200, STEP = 110, REST = 500;

  // 1. Developing goes, and the section opens into the roll, its name now the date
  setTimeout(() => { wk.style.transition = `opacity ${QUICK}ms linear`; wk.style.opacity = '0'; }, HOLD);
  setTimeout(() => {
    const from = week.offsetHeight;
    week.classList.add('opening'); week.style.height = from + 'px';
    week.innerHTML = `<div class="fresh"><div class="roll-head pad" id="rhead" style="opacity:0"><span class="hi">${devDay(roll.dev)}</span><span class="mid s">${roll.stock}</span></div>${gridHTML(roll.frames, roll.stock, 'w', 'blank')}</div>`;
    const to = week.querySelector('.fresh').offsetHeight;
    const cells = [...week.querySelectorAll('.cell.blank')];
    cells.forEach((c) => { const img = c.querySelector('img'); img.style.transition = 'none'; img.style.opacity = '0'; });
    void week.offsetHeight;
    cells.forEach((c) => { c.querySelector('img').style.transition = `opacity ${QUICK}ms linear`; });
    requestAnimationFrame(() => requestAnimationFrame(() => {
      week.style.transition = `height ${OPEN}ms var(--ease-move), border-color ${OPEN}ms linear, padding ${OPEN}ms var(--ease-move), margin ${OPEN}ms var(--ease-move)`;
      week.classList.add('open'); week.style.height = to + 'px';
      const h = document.getElementById('rhead'); h.style.transition = `opacity ${FADE}ms linear`; h.style.opacity = '1';
    }));
    setTimeout(() => { week.style.height = 'auto'; }, OPEN + 50);

    // 2. the photos, in the order they were taken, quickly
    cells.forEach((c) => setTimeout(() => { c.querySelector('img').style.opacity = '1'; }, OPEN + (+c.dataset.i) * STEP));

    // 3. only after that, the new week slides in above it
    setTimeout(() => {
      week.insertAdjacentHTML('beforebegin', `<section class="week" id="next" style="overflow:hidden"><a class="wk" href="${CAMERA}" style="opacity:0;transform:translateY(-12px)">${weekHTML(fresh, { stock: 'New roll' })}</a></section>`);
      const nx = document.getElementById('next'), link = nx.querySelector('.wk'), h2 = nx.offsetHeight;
      Object.assign(nx.style, { height: '0px', paddingTop: '0px', paddingBottom: '0px', marginTop: '0px', borderColor: 'transparent' });
      void nx.offsetHeight;
      nx.style.transition = `height ${OPEN}ms var(--ease-move), padding ${OPEN}ms var(--ease-move), margin ${OPEN}ms var(--ease-move), border-color ${OPEN}ms linear`;
      Object.assign(nx.style, { height: h2 + 'px', paddingTop: '', paddingBottom: '', marginTop: '', borderColor: '' });
      link.style.transition = `opacity ${FADE}ms linear ${OPEN * 0.4}ms, transform ${MOVE}ms var(--ease-move) ${OPEN * 0.4}ms`;
      link.style.opacity = '1'; link.style.transform = 'none';
      setTimeout(() => { nx.style.height = ''; nx.style.overflow = ''; }, OPEN + 50);
    }, OPEN + (cells.length - 1) * STEP + QUICK + REST);
  }, HOLD + QUICK);
  addEventListener('keydown', (e) => { if (e.key === 'r') location.reload(); });
} else if (window.REVEAL === 3) {
  const wk = document.getElementById('wk'), rolls = document.getElementById('rolls');
  const roll = { dev: THIS_WEEK.dev, stock: THIS_WEEK.stock, frames: THIS_WEEK.frames };
  const fresh = { clock: '8:00', now: 0, shot: 0, where: 'Choose your film', left: '12 of 12 left', wait: '7 days', secs: 7 * 86400 };
  const HOLD = 1200, SWAP = 450, EXPAND = 1300, PHOTO = 500, STEP = 280;

  // the countdown runs out, then starts again for the new roll
  setTimeout(() => { wk.style.transition = `opacity ${SWAP}ms linear`; wk.style.opacity = '0'; }, HOLD);
  setTimeout(() => {
    wk.innerHTML = weekHTML(fresh, { stock: 'New roll', from: 'Monday 7 December', to: 'Monday 14 December, 8 am' });
    wk.querySelectorAll('.wk-clock').forEach((el) => { el.dataset.secs = fresh.secs; });
    wk.style.opacity = '1';
  }, HOLD + SWAP);

  // the new roll opens at the top of the library, no pictures yet
  const T = HOLD + SWAP * 2 + 150;
  setTimeout(() => {
    rolls.insertAdjacentHTML('afterbegin', `<section class="roll" id="fresh" data-stock="${roll.stock}" style="margin-top:0;height:0;overflow:hidden">
      <div class="fresh-in"><div class="roll-head pad"><span class="hi">${devDay(roll.dev)}</span><span class="mid s">${roll.stock}</span></div>${gridHTML(roll.frames, roll.stock, 'w', 'blank')}</div></section>`);
    const sec = document.getElementById('fresh'), to = sec.querySelector('.fresh-in').offsetHeight;
    sec.querySelectorAll('.cell.blank img').forEach((img) => { img.style.opacity = '0'; img.style.transition = `opacity ${PHOTO}ms linear`; });
    requestAnimationFrame(() => requestAnimationFrame(() => {
      sec.style.transition = `height ${EXPAND}ms var(--ease-move), margin-top ${EXPAND}ms var(--ease-move)`;
      sec.style.height = to + 'px'; sec.style.marginTop = '32px';
    }));
    setTimeout(() => { sec.style.height = 'auto'; sec.style.overflow = ''; }, EXPAND + 50);
    // then the photos, in the order they were taken
    sec.querySelectorAll('.cell.blank').forEach((c) => {
      setTimeout(() => { c.querySelector('img').style.opacity = '1'; }, EXPAND + 200 + (+c.dataset.i) * STEP);
    });
  }, T);
  addEventListener('keydown', (e) => { if (e.key === 'r') location.reload(); });
} else if (REVEAL) {
  const week = document.getElementById('week'), wk = document.getElementById('wk');
  const roll = { dev: THIS_WEEK.dev, stock: THIS_WEEK.stock, frames: THIS_WEEK.frames };
  const HOLD = 1400, FADE_OUT = 500, EXPAND = 1600, PHOTO = 900, STEP = 600;

  setTimeout(() => { wk.style.transition = `opacity ${FADE_OUT}ms linear`; wk.style.opacity = '0'; }, HOLD);

  setTimeout(() => {
    const from = week.offsetHeight;
    week.classList.add('opening');
    week.style.height = from + 'px';
    week.innerHTML = `<div class="fresh"><div class="roll-head pad"><span class="hi">${devDay(roll.dev)}</span><span class="mid s">${roll.stock}</span></div>${gridHTML(roll.frames, roll.stock, 'w', 'blank')}</div>`;
    const to = week.querySelector('.fresh').offsetHeight + 2;
    requestAnimationFrame(() => requestAnimationFrame(() => {
      week.style.transition = `height ${EXPAND}ms var(--ease-move), border-color ${EXPAND}ms linear, padding ${EXPAND}ms var(--ease-move), margin ${EXPAND}ms var(--ease-move)`;
      week.classList.add('open');
      week.style.height = to + 'px';
    }));
    setTimeout(() => { week.style.height = 'auto'; }, EXPAND + 50);

    // then each photo, in the order it was taken, linear
    week.querySelectorAll('.cell.blank').forEach((c) => {
      const img = c.querySelector('img');
      img.style.opacity = '0';
      img.style.transition = `opacity ${PHOTO}ms linear`;
      setTimeout(() => { img.style.opacity = '1'; }, EXPAND + 300 + (+c.dataset.i) * STEP);
    });
  }, HOLD + FADE_OUT);

  addEventListener('keydown', (e) => { if (e.key === 'r') location.reload(); });
}

// ---------- play: the countdown opens in, and one more roll ----------
// The first time you come into the library after your first frame of the week, this week's section opens the way a new
// week does in Reveal v11: the space opens over Open, its words fade in over Fade, then its lines
if (PLAY && !PLAY.pending && PLAY.taken && !PLAY.seen) {
  const nx = document.getElementById('week'), kids = [...nx.children];
  const ms = (v) => parseFloat(getComputedStyle(document.documentElement).getPropertyValue(v));
  const OPEN = ms('--open') || 1600, FADE = ms('--fade') || 500;
  const clip = document.createElement('div'), inner = document.createElement('div');
  clip.style.cssText = 'position:relative;overflow:hidden;height:0'; inner.style.cssText = 'position:absolute;left:0;right:0;top:0';
  nx.replaceWith(clip); inner.appendChild(nx); clip.appendChild(inner);
  nx.style.borderColor = 'transparent'; kids.forEach((k) => { k.style.opacity = '0'; });
  PLAY.markSeen();
  document.fonts.ready.then(() => setTimeout(() => {
    const H = inner.offsetHeight; void clip.offsetHeight;
    clip.style.transition = `height ${OPEN}ms var(--ease-move)`; clip.style.height = H + 'px';
    kids.forEach((k) => { k.style.transition = `opacity ${FADE}ms var(--ease-fade) ${OPEN * 0.6}ms`; k.style.opacity = '1'; });
    setTimeout(() => { nx.style.transition = `border-color ${FADE}ms var(--ease-fade)`; nx.style.borderColor = ''; }, OPEN);
    setTimeout(() => { clip.replaceWith(nx); nx.style.transition = ''; kids.forEach((k) => { k.style.transition = ''; }); }, OPEN + FADE + 200);
  }, 300));
}
// ---------- the two purchases, in play and on the Purchases board (buy.js) ----------
// Each opens over the library and closes back onto it. Out of film? One more roll: bought, this week reads 12 of 12 left
// and the line goes, where you are. Tapping the countdown: Develop early, $1.99 (Noah, Dec 4: "If you click the
// developing countdown timer as it's going, maybe there's an option where you can pay to what, again, $1.99 to develop
// your film early"); bought, the countdown says Developing and the roll opens, as it does on Monday
if (window.BUY) {
  const FADE = parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--fade')) || 500;
  const swap = (el, text) => { el.style.transition = `opacity ${FADE / 2}ms var(--ease-fade)`; el.style.opacity = '0'; setTimeout(() => { el.textContent = text; el.style.opacity = '1'; }, FADE / 2); };
  const more = document.getElementById('more');
  more?.addEventListener('click', (e) => {
    e.preventDefault();
    BUY.roll({ film: THIS_WEEK.stock, voucher: !!PLAY?.voucher, until: PLAY?.voucherDay, anchor: more, done: () => {
      if (PLAY?.voucher) PLAY.useVoucher(); else PLAY?.oneMore();
      const head = document.querySelector('#week .wk-head .mid'); if (head) swap(head, '12 of 12 left');
      more.style.transition = `opacity ${FADE / 2}ms var(--ease-fade)`; more.style.opacity = '0';
      setTimeout(() => { more.style.transition = 'height var(--move) var(--ease-move), margin var(--move) var(--ease-move)'; more.style.height = more.offsetHeight + 'px'; more.style.overflow = 'hidden'; void more.offsetHeight; more.style.height = '0px'; more.style.marginTop = '0px'; }, FADE / 2);
      setTimeout(() => more.remove(), FADE / 2 + 450);
    } });
  });
  // the countdown, while the roll is still in the camera (not once it's developing, and not before the first frame)
  const wk = document.getElementById('wk');
  const shot = PLAY ? PLAY.taken : MOMENTS[MOMENT].shot;
  if (wk && !REVEAL && !PLAY?.pending && shot > 0) wk.addEventListener('click', (e) => {
    e.preventDefault();
    if (document.querySelector('.offer')) return;   // in place, a second tap on the countdown folds the offer
    BUY.early({ taken: shot, left: PLAY ? PLAY.leftWeek : 12 - shot, anchor: wk, done: () => {
      PLAY?.developEarly();
      const when = wk.querySelector('.wk-when');
      if (when) { when.removeAttribute('data-play'); swap(when, 'Developing'); }
      // the roll is at the lab: in play the library comes back with it developing, and it opens as on Monday (Reveal v11)
      setTimeout(() => { if (PLAY) location.reload(); else location.href = 'reveal-v11.html?full'; }, FADE + 700);
    } });
  });
  if (BUY.step) document.fonts.ready.then(() => (more || wk)?.click());
}
