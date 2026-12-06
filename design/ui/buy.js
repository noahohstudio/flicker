// Flecker · the two purchases, One more roll and Develop early (Dec 5), inside the camera and the library.
// Noah, Dec 5: "these screens for purchases are not very well constructed. So I want to just touch back up on those and
// how they, you know, loop back into our flow after you're done with them". So nothing here leaves the page: a purchase
// opens over the screen you're on and, bought or cancelled, closes back onto that same screen, changed in place.
// Three ways to ask, for Noah to choose (Purchases v1 on the desk):
//   A  straight to Apple: the tap brings Apple's purchase sheet, with nothing of ours in between (Noah, Dec 4: "Maybe
//      it's like very simple to just press reload and then you get charged")
//   B  a shelf first: a small sheet of ours, as the film sheet is, saying what you get, with one button
//   C  in place: the words you tapped open into the offer, with one button
// With a voucher there's nothing to pay: A and C load the roll at once, B asks on its shelf.
// Apple's sheet is a stand-in drawn here: the real one is Apple's own, in the system's type, and can't be styled.
// Load after play-state.js. It acts inside Play (the rendition chosen beside the phone) and on the Purchases board
// (?buy=a|b|c, with ?step=offer|apple to open at rest on a step). Anywhere else it does nothing, so older versions on
// the desk stay exactly as they were.
(() => {
  const q = new URLSearchParams(location.search);
  const V = window.PLAY ? window.PLAY.buy : ['a', 'b', 'c'].includes(q.get('buy')) ? q.get('buy') : '';
  if (!V) return;
  const STEP = ['offer', 'apple'].includes(q.get('step')) ? q.get('step') : '';
  const PRICE = '$1.99';   // the store app shows the price StoreKit gives for each country; $1.99 in the US (Noah, Dec 4)

  document.head.insertAdjacentHTML('beforeend', `<style>
  .buy { position: fixed; top: 0; left: 0; width: 402px; height: 874px; z-index: 80; pointer-events: none; }
  .buy.on { pointer-events: auto; }
  .buy.instant, .buy.instant *, .buy-still .offer, .buy-still .offer * { transition: none !important; }
  .buy-scrim { position: absolute; inset: 0; background: rgba(0, 0, 0, 0.6); opacity: 0; transition: opacity var(--move) linear; }
  .buy.on .buy-scrim { opacity: 1; }
  /* B: our shelf, built as the film sheet is */
  .shelf { position: absolute; left: 0; right: 0; bottom: 0; padding: var(--s-5) var(--edge) 48px; background: #0c0c0b; border-top: 1px solid var(--rule); font-family: var(--serif); transform: translateY(100%); transition: transform var(--move) var(--ease-move); }
  .buy.shelf-on .shelf { transform: none; }
  .shelf .t { font-size: var(--t-body); color: var(--ink-1); }
  .shelf .d { margin-top: var(--s-1); font-size: var(--t-small); color: var(--ink-2); text-wrap: pretty; }
  .shelf .go { display: flex; align-items: center; justify-content: center; width: 100%; height: 52px; margin-top: var(--s-5); border-radius: 26px; background: rgba(214, 210, 203, 0.14); font-size: var(--t-body); color: var(--ink-1); }
  /* C: the offer opens where you tapped */
  .offer { display: grid; grid-template-rows: 0fr; transition: grid-template-rows var(--move) var(--ease-move); }
  .offer.open { grid-template-rows: 1fr; }
  .offer > div { overflow: hidden; min-height: 0; }
  .offer .in { opacity: 0; transition: opacity var(--fade) var(--ease-fade); }
  .offer.open .in { opacity: 1; transition-delay: calc(var(--move) * 0.5); }
  .offer .d { font-size: var(--t-small); color: var(--ink-2); text-wrap: pretty; }
  .offer .go { display: inline-flex; align-items: center; height: 48px; padding: 0 var(--s-4); margin-top: var(--s-3); border-radius: 24px; background: rgba(214, 210, 203, 0.14); font-size: var(--t-body); color: var(--ink-1); }
  .msg .offer { margin-top: var(--s-2); }
  .week .offer .in { padding: var(--s-3) var(--edge) 0; }
  /* Apple's purchase sheet, a stand-in: system type, the phone's dark appearance */
  .apple { position: absolute; left: 8px; right: 8px; bottom: 8px; padding: 18px 20px 22px; border-radius: 34px; background: #1c1c1e; color: #fff; font-family: var(--sys); -webkit-font-smoothing: antialiased; transform: translateY(calc(100% + 16px)); transition: transform var(--move) var(--ease-move); }
  .buy.apple-on .apple { transform: none; }
  .as-head { display: flex; justify-content: space-between; align-items: center; height: 30px; }
  .as-store { font-size: 17px; font-weight: 600; letter-spacing: -0.02em; }
  .as-x { display: grid; place-items: center; width: 30px; height: 30px; border-radius: 50%; background: #2c2c2e; color: #8e8e93; }
  .as-item { display: flex; align-items: center; gap: 14px; margin-top: 18px; padding-bottom: 16px; border-bottom: 0.5px solid #38383a; }
  .as-icon { flex: none; width: 60px; height: 60px; border-radius: 14px; background: #0d0d0c url(../icon/flecker-icon-180.png) center / cover; box-shadow: inset 0 0 0 0.5px rgba(255, 255, 255, 0.16); }
  .as-txt { flex: 1; display: flex; flex-direction: column; gap: 2px; min-width: 0; }
  .as-name { font-size: 17px; font-weight: 600; letter-spacing: -0.02em; }
  .as-sub { font-size: 13px; color: #8e8e93; }
  .as-price { font-size: 17px; font-weight: 600; letter-spacing: -0.02em; }
  .as-acct { display: flex; justify-content: space-between; padding: 14px 0; font-size: 13px; color: #8e8e93; border-bottom: 0.5px solid #38383a; }
  .as-acct b { font-weight: 400; color: #fff; }
  .as-pay { display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 8px; width: 100%; height: 92px; margin-top: 8px; font-size: 15px; font-weight: 500; color: #fff; letter-spacing: -0.01em; }
  .as-pay .glyph { display: none; }
  .as-pay.paying .label { display: none; }
  .as-pay.paying .glyph.face { display: block; animation: buy-pulse 600ms ease-in-out infinite alternate; }
  .as-pay.done .glyph.face, .as-pay.done .label { display: none; }
  .as-pay.done .glyph.ok { display: block; }
  .as-pay.done::after { content: "Done"; color: #fff; }
  .side-hint { position: absolute; right: 0; top: 196px; width: 4px; height: 84px; border-radius: 3px 0 0 3px; background: #fff; opacity: 0; transition: opacity var(--quick) linear; }
  .buy.apple-on .side-hint { animation: buy-pulse 900ms ease-in-out infinite alternate; }
  @keyframes buy-pulse { from { opacity: 0.25; } to { opacity: 0.95; } }
  </style>`);

  const ms = (v) => parseFloat(getComputedStyle(document.documentElement).getPropertyValue(v)) || 400;
  const layer = document.createElement('div');
  layer.className = 'buy';
  layer.innerHTML = `<div class="buy-scrim"></div><div class="shelf" role="dialog"></div><div class="apple" role="dialog" aria-label="App Store"></div><span class="side-hint" aria-hidden="true"></span>`;
  document.body.appendChild(layer);
  const shelfEl = layer.querySelector('.shelf'), appleEl = layer.querySelector('.apple'), scrim = layer.querySelector('.buy-scrim');
  // the layer takes taps while a sheet is up; the page knows a purchase is open (so a drag doesn't pull it to the camera)
  const sync = () => { const any = layer.classList.contains('shelf-on') || layer.classList.contains('apple-on'); layer.classList.toggle('on', any); document.body.classList.toggle('buying', any || !!document.querySelector('.offer.open')); };
  const set = (cls, on) => { layer.classList.toggle(cls, on); sync(); };
  // the board opens a step at rest, without the slide
  const still = (fn) => { layer.classList.add('instant'); document.documentElement.classList.add('buy-still'); fn(); void layer.offsetHeight; setTimeout(() => { layer.classList.remove('instant'); document.documentElement.classList.remove('buy-still'); }, 60); };
  // a sheet slides in from where it rests: one layout first, then the class, so the transition runs
  const slide = (cls) => { void layer.offsetHeight; set(cls, true); };

  let onScrim = null;
  scrim.addEventListener('click', () => onScrim?.());

  // ---------- Apple's sheet ----------
  function apple(o, under) {
    appleEl.innerHTML = `<div class="as-head"><span class="as-store">App Store</span><button type="button" class="as-x" aria-label="Cancel"><svg width="11" height="11" viewBox="0 0 11 11" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><path d="m1.5 1.5 8 8M9.5 1.5l-8 8"/></svg></button></div>
      <div class="as-item"><span class="as-icon"></span><span class="as-txt"><span class="as-name">${o.product}</span><span class="as-sub">Flecker</span><span class="as-sub">In-App Purchase</span></span><span class="as-price">${PRICE}</span></div>
      <div class="as-acct"><span>Account</span><b>Your Apple Account</b></div>
      <button type="button" class="as-pay"><span class="label">Double Click to Pay</span>
        <svg class="glyph face" width="34" height="34" viewBox="0 0 34 34" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><path d="M2 10V6a4 4 0 0 1 4-4h4M24 2h4a4 4 0 0 1 4 4v4M32 24v4a4 4 0 0 1-4 4h-4M10 32H6a4 4 0 0 1-4-4v-4"/><path d="M11 12v3M23 12v3M17 12v7h-1.5M12 23.5c3 2.4 7 2.4 10 0"/></svg>
        <svg class="glyph ok" width="34" height="34" viewBox="0 0 34 34" fill="none" stroke="#0a84ff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="17" cy="17" r="15"/><path d="m10.5 17.5 4.5 4.5 8.5-9"/></svg></button>`;
    const close = (then) => {
      set('apple-on', false);
      onScrim = under ? under.back : null;
      setTimeout(() => then?.(), ms('--move'));
    };
    const cancel = () => close(() => (under ? under.cancelled() : o.cancel?.()));
    appleEl.querySelector('.as-x').addEventListener('click', cancel);
    onScrim = cancel;
    // in the mockup a click stands in for the side button: Face ID, then Done, then the sheet goes
    const pay = appleEl.querySelector('.as-pay');
    pay.addEventListener('click', () => {
      if (pay.classList.contains('paying') || pay.classList.contains('done')) return;
      pay.classList.add('paying');
      setTimeout(() => { pay.classList.remove('paying'); pay.classList.add('done'); }, 700);
      setTimeout(() => { set('shelf-on', false); close(() => (under ? under.bought() : o.done())); }, 1500);
    });
    if (STEP === 'apple') still(() => set('apple-on', true)); else slide('apple-on');
  }

  // ---------- B: our shelf ----------
  function shelf(o) {
    shelfEl.innerHTML = `<p class="t">${o.title}</p><p class="d">${o.words}</p><button type="button" class="go">${o.go}</button>`;
    const close = (then) => { set('shelf-on', false); onScrim = null; setTimeout(() => then?.(), ms('--move')); };
    const cancel = () => close(() => o.cancel?.());
    onScrim = cancel;
    shelfEl.querySelector('.go').addEventListener('click', () => {
      if (o.free) return close(() => o.done());
      // Apple's sheet comes over ours; cancel it and you're back on the shelf, buy and both go
      apple(o, { back: cancel, cancelled: () => { onScrim = cancel; }, bought: () => { onScrim = null; o.done(); } });
    });
    if (STEP) still(() => set('shelf-on', true)); else slide('shelf-on');
    if (STEP === 'apple' && !o.free) shelfEl.querySelector('.go').click();
  }

  // ---------- C: in place ----------
  function inPlace(o) {
    const a = o.anchor, box = document.createElement('div');
    box.className = 'offer';
    box.innerHTML = `<div><div class="in"><p class="d">${o.words}</p><button type="button" class="go">${o.go}</button></div></div>`;
    a.insertAdjacentElement('afterend', box);
    if (o.hide) { a.style.display = 'none'; }
    const fold = () => {
      document.removeEventListener('click', outside, true);
      box.classList.remove('open');
      setTimeout(() => { box.remove(); if (o.hide) a.style.display = ''; sync(); }, ms('--move'));
    };
    // a tap anywhere else folds it back, and does nothing more
    const outside = (e) => {
      if (layer.classList.contains('on') || box.contains(e.target)) return;
      e.preventDefault(); e.stopPropagation(); fold(); o.cancel?.();
    };
    box.querySelector('.go').addEventListener('click', () => {
      apple(o, { back: null, cancelled: () => {}, bought: () => { document.removeEventListener('click', outside, true); box.remove(); if (o.hide) a.style.display = ''; sync(); o.done(); } });
    });
    const open = () => { box.classList.add('open'); sync(); setTimeout(() => document.addEventListener('click', outside, true), 0); };
    if (STEP) still(open); else { void box.offsetHeight; open(); }
    if (STEP === 'apple') box.querySelector('.go').click();
  }

  function ask(o) {
    if (o.free && V !== 'b') return o.done();   // a voucher: A and C load the roll at once
    if (V === 'a') return apple(o);
    if (V === 'b') return shelf(o);
    return inPlace(o);
  }

  const frames = (n) => `${n} ${n === 1 ? 'frame' : 'frames'}`;
  window.BUY = {
    v: V, step: STEP,
    // One more roll, from Out of film in the camera or the library's "Out of film? One more roll"
    roll({ film, voucher, until, anchor, done, cancel }) {
      ask({
        product: 'One more roll', title: 'One more roll', free: !!voucher, anchor, hide: true, done, cancel,
        words: voucher ? `12 more frames on ${film}, with your voucher. It runs out ${until}.` : `12 more frames on ${film}. They develop Monday at 8 am.`,
        go: voucher ? 'Use your voucher' : `Load for ${PRICE}`,
      });
    },
    // Develop early, from tapping the countdown in the library
    early({ taken, left, anchor, done, cancel }) {
      ask({
        product: 'Develop early', title: 'Develop early', anchor, hide: false, done, cancel,
        words: `${taken === 1 ? 'Your 1 frame develops' : `Your ${frames(taken)} develop`} now, not Monday at 8 am.${left ? ` The ${left} you haven’t taken go with ${taken === 1 ? 'it' : 'them'}.` : ''}`,
        go: `Develop for ${PRICE}`,
      });
    },
  };
})();
