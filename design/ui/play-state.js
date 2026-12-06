// Flicker · the play page (Noah, Dec 4: "Can I just have a page where I can play around with the most updated version
// of the app? Just click around, treat it like a real case scenario where if I run out, the run out button is there.
// You know, the timer starts when I go into the library, all of that, all of that. Make sure I can reset as well.")
// When the camera, library and photo pages run inside play.html, they share one real roll, kept in this browser: the
// film you choose, every frame you take and when, and the rolls that have developed. The clock is the real one (play.html
// can move it on to Monday). Anywhere else, on the desk or opened on their own, the pages are exactly as before.
// Load after data.js and before the page's own script.
(() => {
  // Play is any page whose frame sits inside play.html, however deep: play.html on its own tab, or play.html inside the
  // desk's panel. (It used to ask only the top window, so on the desk, where the top is the desk, Play quietly stopped
  // being Play: the roll was lost and Need one more roll? opened the old Direction B pages. Fixed Dec 5.)
  let inPlay = false;
  try {
    for (let w = window; w !== w.parent;) { w = w.parent; if (/\/play\.html$/.test(w.location.pathname)) { inPlay = true; break; } }
  } catch (e) {}
  if (!inPlay) return;

  // while playing, only the current app can be reached: the camera, the library and Photo v8. A link to anything else
  // (an older version, a parked page) does nothing, so no earlier version ever shows inside Play
  const CURRENT = /\/design\/ui\/(camera|library|photo-v8)\.html$/;
  document.addEventListener('click', (e) => {
    const a = e.target.closest && e.target.closest('a[href]'); if (!a) return;
    const h = a.getAttribute('href') || '';
    if (h === '' || h[0] === '#') return;
    if (!CURRENT.test(new URL(a.href, location.href).pathname)) e.preventDefault();
  }, true);

  // two rolls of 12 a week, each with its own film (Noah, Dec 5: "let's give them a pair of 12")
  const KEY = 'flicker-play', PER_ROLL = 12, FREE = 2;
  const load = () => { try { return JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) { return {}; } };
  const save = (s) => { try { localStorage.setItem(KEY, JSON.stringify(s)); } catch (e) {} };
  const now = () => Date.now() + (load().offset || 0);

  const DAYS = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  const dayName = (t) => { const d = new Date(t); return `${DAYS[d.getDay()]} ${d.getDate()} ${MONTHS[d.getMonth()]}`; };   // 'Monday 7 December', as data.js writes days
  const timeName = (t) => { const d = new Date(t), h = d.getHours() % 12 || 12; return `${h}:${String(d.getMinutes()).padStart(2, '0')} ${d.getHours() < 12 ? 'am' : 'pm'}`; };
  const clock = (t) => { const d = new Date(t); return `${d.getHours() % 12 || 12}:${String(d.getMinutes()).padStart(2, '0')}`; };   // the status bar, as the phone shows it
  const addDays = (t, n) => { const d = new Date(t); d.setDate(d.getDate() + n); return d.getTime(); };
  // the Monday at 8 am that opens the week t falls in: a roll is shot Monday to Monday and develops at 8 am
  const weekOf = (t) => {
    const d = new Date(t), back = (d.getDay() + 6) % 7;
    let m = new Date(d.getFullYear(), d.getMonth(), d.getDate() - back, 8).getTime();
    if (m > t) m = addDays(m, -7);
    return m;
  };

  // the week's frames as rolls: each frame keeps the roll it was taken on (frames from before Dec 5 count off by twelves),
  // and each roll its own film
  const rollOf = (x, i) => (x.r != null ? x.r : Math.floor(i / PER_ROLL));
  const filmOf = (st, r) => (st.films && st.films[r]) || st.film || null;
  const developed = (st, dev, early) => {
    const by = new Map();
    (st.shots || []).forEach((x, i) => { const r = rollOf(x, i); if (!by.has(r)) by.set(r, []); by.get(r).push(x); });
    st.rolls = st.rolls || [];
    [...by.keys()].sort((a, b) => a - b).forEach((r) => st.rolls.push({ key: 'p' + st.rolls.length, dev, stock: filmOf(st, r), shots: by.get(r), revealed: false, ...(early ? { early: true } : {}) }));
  };
  // where the week stands: the roll you're on (from 0), the frames left on it, and whether every roll is used
  const where = (st) => {
    const all = FREE + (st.extra || 0), total = PER_ROLL * all, used = Math.min(total, (st.shots || []).length + (st.gone || 0)), out = used >= total;
    return { all, total, used, out, r: out ? all - 1 : Math.floor(used / PER_ROLL), left: out ? 0 : PER_ROLL - used % PER_ROLL, started: !out && used % PER_ROLL > 0 };
  };
  const EMPTY = () => ({ film: null, films: [], shots: [], extra: 0, gone: 0, seen: null });

  // a new week: the rolls you shot go to the lab and develop at 8 am; the camera starts again with no film chosen
  function settle() {
    const s = load(), w = weekOf(now());
    if (s.week == null || w < s.week) { Object.assign(s, { week: w }, EMPTY()); save(s); return s; }
    if (w !== s.week) {
      developed(s, addDays(s.week, 7));
      Object.assign(s, { week: w }, EMPTY());
      save(s);
    }
    // a voucher runs out a week after it's given (Noah, Dec 3: "vouchers are also time-sensitive, with maybe a week
    // expiry date?")
    if (s.voucher && s.voucher <= now()) { s.voucher = null; save(s); }
    return s;
  }
  const s = settle();

  // how long until Monday at 8 am, in words: two units at most, written out
  const plural = (n, w) => `${n} ${w}${n === 1 ? '' : 's'}`;
  function waitText() {
    const left = Math.max(0, addDays(load().week, 7) - now()), mins = Math.floor(left / 60000), d = Math.floor(mins / 1440), h = Math.floor(mins % 1440 / 60), m = mins % 60;
    if (d) return h ? `${plural(d, 'day')} and ${plural(h, 'hour')}` : plural(d, 'day');
    if (h) return m ? `${plural(h, 'hour')} and ${plural(m, 'minute')}` : plural(h, 'hour');
    return m ? plural(m, 'minute') : 'less than a minute';
  }
  const asRoll = (r) => ({ key: r.key, dev: dayName(r.dev), stock: r.stock, frames: r.shots.map((x) => [x.ph, dayName(x.t), timeName(x.t), null]) });

  // frames this week: two rolls of 12, and 12 more for each roll loaded; a roll developed early takes its frames with it
  // (gone). left is the frames left on the roll you're on, 0 only once every roll is used
  const taken = (s.shots || []).length, at = where(s), left = at.left;
  const film = at.started || at.out ? filmOf(s, at.r) : (s.films || [])[at.r] || (at.r === 0 ? s.film : null) || null;
  const unrevealed = (s.rolls || []).filter((r) => !r.revealed);
  window.PLAY = {
    film, taken, left,
    roll: at.r + 1, rolls: at.all, leftWeek: at.total - at.used,
    // each roll's film can change until that roll's first frame, then it stays (Noah, Dec 5)
    filmLocked: at.started || at.out,
    // the purchase screens being tried, chosen on the play page: A straight to Apple, B a shelf first, C in place
    buy: (() => { try { return ['a', 'b', 'c'].includes(localStorage.getItem('flicker-buy')) ? localStorage.getItem('flicker-buy') : 'a'; } catch (e) { return 'a'; } })(),
    // a voucher for one more roll, and the day it runs out ('Thursday 10 December')
    voucher: s.voucher || null, voucherDay: s.voucher ? dayName(s.voucher) : '',
    // this week as the library's sections read it
    m: { now: (now() - s.week) / 3600e3, shot: taken, left: left === 0 ? `All ${at.total} taken` : `${left} of ${PER_ROLL} left`, wait: waitText(), secs: Math.round((addDays(s.week, 7) - now()) / 1000) },
    dev: dayName(addDays(s.week, 7)),
    seen: s.seen === s.week,   // the countdown has opened in the library this week
    pending: unrevealed.length ? asRoll(unrevealed[unrevealed.length - 1]) : null,   // developed, not yet seen
    waitText,
    // the film for the roll you're on, until its first frame
    setFilm(f) { const x = load(), w = where(x); if (!w.started && !w.out) { (x.films = x.films || [])[w.r] = f; x.film = f; save(x); } },
    // each frame gets one of Noah's Flicker Lab frames, developed in its roll's film, starting where this week's do
    shoot() {
      const x = load(), w = where(x); if (w.out) return;
      x.films = x.films || []; if (!x.films[w.r]) x.films[w.r] = x.film;
      x.n = (x.n || 0) + 1; (x.shots = x.shots || []).push({ t: now(), ph: 'lab' + String(((35 + x.n) % 48) + 1).padStart(2, '0'), r: w.r }); save(x);
    },
    // One more roll, bought or on a voucher: twelve more frames, developing Monday at 8 am, on the same film, which can
    // change until its first frame as every roll's can. Whether it adds a dot of its own is a stand-in [?]
    oneMore() { const x = load(); x.extra = (x.extra || 0) + 1; (x.films = x.films || [])[FREE + x.extra - 1] = filmOf(x, FREE + x.extra - 2); save(x); },
    useVoucher() { const x = load(); x.voucher = null; x.extra = (x.extra || 0) + 1; (x.films = x.films || [])[FREE + x.extra - 1] = filmOf(x, FREE + x.extra - 2); save(x); },
    // Develop early: the roll goes to the lab now and develops at once; it's named by the day it developed. The frames
    // not yet taken go with it, as they would with film: a stand-in until that's decided [?] (docs/04-launch.md, question 1)
    // With two rolls, whether it takes the roll you're on or every roll is open too [?]; for now it takes every roll, each
    // developing as a roll of its own
    developEarly() {
      const x = load(), shot = (x.shots || []).length; if (!shot) return;
      developed(x, now(), true);
      x.gone = where(x).total;   // every frame of the week so far is spent: the ones taken, and the ones left
      Object.assign(x, { shots: [], seen: null });
      save(x);
    },
    markSeen() { const x = load(); x.seen = x.week; save(x); },
    revealed() { const x = load(); (x.rolls || []).forEach((r) => { r.revealed = true; }); save(x); },
  };

  // the developed rolls join the library's, newest first. Every roll keeps a key of its own, so a frame's turn and name
  // stay with it however many rolls come in after
  ROLLS.forEach((r, i) => { if (r.key == null) r.key = String(i); });
  (s.rolls || []).filter((r) => r.revealed).forEach((r) => ROLLS.unshift(asRoll(r)));
  if (film) THIS_WEEK.stock = film;   // the film of the roll you're on
  THIS_WEEK.dev = window.PLAY.dev;

  // turns and names made here stay here, apart from the desk's, and go with a reset
  window.getTurn = (k) => { try { return +(localStorage.getItem('flicker-play-turn:' + k) || 0); } catch (e) { return 0; } };
  window.setTurn = (k, d) => { try { localStorage.setItem('flicker-play-turn:' + k, String(d)); } catch (e) {} };
  window.getName = (k) => { try { return localStorage.getItem('flicker-play-name:' + k) || ''; } catch (e) { return ''; } };
  window.setName = (k, v) => { try { localStorage.setItem('flicker-play-name:' + k, v); } catch (e) {} };

  // the status bar tells the time, the countdown keeps up, and when Monday at 8 am comes the page starts again with it
  const tick = () => {
    document.querySelectorAll('.sb .t').forEach((el) => { el.textContent = clock(now()); });
    document.querySelectorAll('[data-play="wait"]').forEach((el) => { el.textContent = 'Develops in ' + waitText(); });
    if (weekOf(now()) !== load().week || load().week == null) location.reload();
  };
  document.addEventListener('DOMContentLoaded', tick);
  setInterval(tick, 5000);
})();
