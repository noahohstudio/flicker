// Flecker · Sending v1 (Dec 5): choosing 1 to 3 photos for this week's page, and sending them, from the library.
// Noah, Dec 5: "lets do 1-3 per week, and design what that actually looks like". It starts from Library v11's icon at
// the end of the newest roll's line (v11 A, the envelope, stands in until one of v11's three is chosen; ?submit= swaps
// it). Loaded by library.html after library.js; it does nothing without ?send.
// ?send=a  in the roll: the library stays, everything but the new roll dims, and each photo you tap takes a number
// ?send=b  three places: a sheet with three empty places that fill as you choose from the week's photos under them
// ?send=c  the contact sheet: the new roll's frames laid out small and numbered, the ones you want circled, as a
//          photographer marks a contact sheet with a grease pencil
// For the board (send.html): ?pick=2,6 opens with those frames chosen; ?done=2,6 just after sending them; ?sent=2,6 back
// in the library after. Frames count from 0 in the newest roll.
// The photos can come from any roll that developed this Monday, both with two a week, a bought roll included (Noah,
// Dec 5: "Yes, any roll"); a roll developed early counts toward the same three. Still to confirm: sent photos can be
// changed until Thursday at 11:59 pm by tapping the icon again, which then says how many went [?]. The static library
// is a Thursday morning, so the newest roll is November 30th's and picks go up Monday, December 7th.
(() => {
  if (!SEND || !SUBMIT) return;
  const sub = document.querySelector('#rolls .sub');
  if (!sub) return;
  document.body.classList.add('send-on');

  const MAX = 3;
  const UNTIL = 'Open until Thursday at 11:59 pm.';
  const PICKS = 'Picks go up Monday at 8 am.';
  const ms = (v, d) => parseFloat(getComputedStyle(document.documentElement).getPropertyValue(v)) || d;
  const MOVE = ms('--move', 400), FADE = ms('--fade', 500), QUICK = ms('--quick', 200);

  // the pool: every roll that developed on the newest roll's Monday
  const DEV = ROLLS[0].dev;
  const rollEls = [...document.querySelectorAll('#rolls > .roll')];
  const POOL = [], GROUPS = [];
  ROLLS.forEach((r, ri) => {
    if (r.dev !== DEV) return;
    const key = r.key ?? ri, g = { key, stock: r.stock, dev: r.dev, el: rollEls[ri], items: [] };
    g.el?.classList.add('pool');
    r.frames.forEach((fr, i) => { const p = { id: `${key}:${i}`, key, i, f: fr[0], stock: r.stock }; POOL.push(p); g.items.push(p); });
    GROUPS.push(g);
  });
  const byId = (id) => POOL.find((p) => p.id === id);
  const listOf = (k) => (q.get(k) || '').split(',').filter((x) => x !== '')
    .map((x) => (x.includes(':') ? x : `${GROUPS[0].key}:${x}`)).filter(byId).slice(0, MAX);

  let sent = [], chosen = [], isOpen = false, hold = false;
  const HOLD = q.has('done');   // the board's "Sent" step stays on its confirmation

  // after sending, the icon says how many went; tapping it opens them again to change
  const MARK = sub.innerHTML, LABEL = sub.getAttribute('aria-label');
  const markSent = () => {
    sub.classList.toggle('was-sent', sent.length > 0);
    sub.innerHTML = sent.length ? `<span>${sent.length} sent</span>` : MARK;
    sub.setAttribute('aria-label', sent.length ? `${sent.length === 1 ? 'One photo' : `${sent.length} photos`} sent to this week's page. Change them` : LABEL);
  };

  // while choosing, the library's own gestures (the pull down to the camera) rest
  const guard = (e) => { if (isOpen) e.stopPropagation(); };
  document.addEventListener('pointerdown', guard, true);
  document.addEventListener('wheel', guard, { capture: true, passive: true });

  // ---------- A · in the roll ----------
  const inRoll = () => {
    const g0 = GROUPS[0], head = g0.el.querySelector('.roll-head');
    head.insertAdjacentHTML('beforeend', '<button type="button" class="ch-cancel s mid">Cancel</button>');
    const bar = document.createElement('div');
    bar.className = 'sendbar';
    bar.innerHTML = '<div class="sbr-top"><span class="sbr-count"></span><button type="button" class="sbr-go">Send</button></div><p class="sbr-note s mid"></p>';
    document.body.appendChild(bar);
    const count = bar.querySelector('.sbr-count'), go = bar.querySelector('.sbr-go'), note = bar.querySelector('.sbr-note');
    const cells = GROUPS.flatMap((g) => [...g.el.querySelectorAll('.cell')].map((c) => ({ c, id: `${g.key}:${c.dataset.i}` })));
    cells.forEach(({ c }) => c.insertAdjacentHTML('beforeend', '<span class="pick-n" aria-hidden="true"></span>'));
    const render = () => {
      cells.forEach(({ c, id }) => {
        const k = isOpen ? chosen.indexOf(id) : -1;
        c.classList.toggle('picked', k >= 0);
        if (k >= 0) c.querySelector('.pick-n').textContent = k + 1;
      });
      GROUPS.forEach((g) => g.el.classList.toggle('full', isOpen && chosen.length >= MAX));
      count.textContent = chosen.length ? `${chosen.length} of 3` : 'Choose up to 3';
      go.disabled = !chosen.length;
      note.textContent = `For this week’s page. ${UNTIL}`;
    };
    document.addEventListener('click', (e) => {
      if (!isOpen || e.target.closest('.sendbar, .ch-cancel')) return;
      const cell = e.target.closest('.roll.pool .cell');
      if (cell || e.target.closest('a, button')) { e.preventDefault(); e.stopPropagation(); }
      if (!cell || hold) return;
      const g = GROUPS.find((x) => x.el.contains(cell)), id = `${g.key}:${cell.dataset.i}`, k = chosen.indexOf(id);
      if (k >= 0) chosen.splice(k, 1); else if (chosen.length < MAX) chosen.push(id); else return;
      render();
    }, true);
    head.querySelector('.ch-cancel').addEventListener('click', () => close());
    go.addEventListener('click', () => confirm());
    return {
      open(instant) {
        go.classList.remove('gone');
        render();
        document.body.classList.add('send-a');
        bar.classList.add('open');
        const y = g0.el.getBoundingClientRect().top + scrollY - 54 - 12;
        scrollTo({ top: Math.max(0, y), behavior: instant ? 'auto' : 'smooth' });
      },
      close() { document.body.classList.remove('send-a'); bar.classList.remove('open'); render(); },
      confirm() { count.textContent = 'Sent to this week’s page'; go.classList.add('gone'); note.textContent = PICKS; },
    };
  };

  // ---------- B · three places ----------
  const threePlaces = () => {
    const scrim = document.createElement('div');
    scrim.className = 'pscrim';
    scrim.innerHTML = `<div class="psheet" role="dialog" aria-label="This week’s page">
      <div class="ps-head"><span>This week’s page</span><button type="button" class="ps-close s mid">Close</button></div>
      <p class="ps-note s mid"></p>
      <div class="slots">${[0, 1, 2].map((k) => `<button type="button" class="slot" aria-label="Place ${k + 1}"><span class="slot-n s">${k + 1}</span></button>`).join('')}</div>
      <div class="ps-grid">${POOL.map((p) => `<button type="button" class="ps-t" data-id="${p.id}" aria-label="${PH[p.f][2]}"><span class="ph ${frameClass(p.f, p.stock)}"><img src="${frameSrc(p.f, p.stock)}" alt=""></span></button>`).join('')}</div>
      <div class="ps-foot"><span class="ps-count s mid"></span><button type="button" class="ps-go">Send</button></div>
    </div>`;
    document.body.appendChild(scrim);
    const $ = (s) => scrim.querySelector(s);
    const slots = [...scrim.querySelectorAll('.slot')], thumbs = [...scrim.querySelectorAll('.ps-t')];
    const grid = $('.ps-grid'), count = $('.ps-count'), go = $('.ps-go'), note = $('.ps-note');
    const render = () => {
      slots.forEach((s, k) => {
        const p = byId(chosen[k]);
        s.classList.toggle('full', !!p);
        s.querySelector('.slot-ph')?.remove();
        if (p) s.insertAdjacentHTML('beforeend', `<span class="ph slot-ph ${frameClass(p.f, p.stock)}"><img src="${frameSrc(p.f, p.stock)}" alt="${PH[p.f][2]}"></span>`);
      });
      thumbs.forEach((t) => t.classList.toggle('taken', chosen.includes(t.dataset.id)));
      grid.classList.toggle('full', chosen.length >= MAX);
      count.textContent = `${chosen.length} of 3`;
      go.disabled = !chosen.length; go.textContent = 'Send';
      note.textContent = `Choose up to 3. ${UNTIL}`;
    };
    // the photo moves up from the grid into its place, on the Move ease
    const fly = (from, k, p) => {
      const a = from.getBoundingClientRect(), s = slots[k].getBoundingClientRect();
      const [pw, ph] = PH[p.f], r = Math.min(s.width / pw, s.height / ph), w = pw * r, h = ph * r;
      const img = document.createElement('img');
      img.src = frameSrc(p.f, p.stock); img.className = 'flyer'; img.alt = '';
      Object.assign(img.style, { left: `${a.left}px`, top: `${a.top}px`, width: `${a.width}px`, height: `${a.height}px` });
      document.body.appendChild(img);
      requestAnimationFrame(() => requestAnimationFrame(() => {
        img.style.transition = ['left', 'top', 'width', 'height'].map((x) => `${x} ${MOVE}ms var(--ease-move)`).join(', ');
        Object.assign(img.style, { left: `${s.left + (s.width - w) / 2}px`, top: `${s.top + (s.height - h) / 2}px`, width: `${w}px`, height: `${h}px` });
      }));
      setTimeout(() => { slots[k].classList.remove('arriving'); img.remove(); }, MOVE + 30);
    };
    thumbs.forEach((t) => t.addEventListener('click', () => {
      if (hold) return;
      const id = t.dataset.id, k = chosen.indexOf(id);
      if (k >= 0) { chosen.splice(k, 1); render(); return; }
      if (chosen.length >= MAX) return;
      chosen.push(id);
      slots[chosen.length - 1].classList.add('arriving');
      render();
      fly(t, chosen.length - 1, byId(id));
    }));
    slots.forEach((s, k) => s.addEventListener('click', () => { if (hold || !chosen[k]) return; chosen.splice(k, 1); render(); }));
    $('.ps-close').addEventListener('click', () => close());
    scrim.addEventListener('click', (e) => { if (e.target === scrim && !hold) close(); });
    go.addEventListener('click', () => confirm());
    return {
      open(instant) {
        render();
        if (instant) scrim.classList.add('instant');
        scrim.classList.add('open');
        if (instant) requestAnimationFrame(() => requestAnimationFrame(() => scrim.classList.remove('instant')));
      },
      close() { scrim.classList.remove('open'); },
      confirm() { go.textContent = 'Sent'; go.disabled = true; count.textContent = ''; note.textContent = `Sent. ${PICKS}`; },
    };
  };

  // ---------- C · the contact sheet ----------
  const contactSheet = () => {
    const BOX = 110, PAD = 12;
    const fit = (p) => { const [pw, ph] = PH[p.f], r = Math.min(BOX / pw, BOX / ph); return [pw * r, ph * r]; };
    // a loop as a hand draws it: round, a little uneven, its end running past its start
    const loopPath = (w, h, seed) => {
      let s = seed;
      const rnd = () => ((s = (s * 16807) % 2147483647) / 2147483647);
      rnd(); rnd();
      const cx = w / 2 + PAD, cy = h / 2 + PAD, a = w / 2 + 5, b = h / 2 + 5, n = 2.7;
      const t0 = -Math.PI * 0.7 + rnd() * 0.35, span = Math.PI * 2 + 0.4 + rnd() * 0.25, p1 = rnd() * 6.28, p2 = rnd() * 6.28;
      const pts = [];
      for (let k = 0; k <= 110; k++) {
        const u = k / 110, t = t0 + span * u, c = Math.cos(t), si = Math.sin(t);
        const wob = 1 + (1.5 * Math.sin(2 * t + p1) + 0.9 * Math.sin(3 * t + p2)) / Math.max(a, b);
        const drift = u * 2.5;
        const x = cx + (a + drift) * wob * Math.sign(c) * Math.abs(c) ** (2 / n);
        const y = cy + (b + drift) * wob * Math.sign(si) * Math.abs(si) ** (2 / n);
        pts.push(`${x.toFixed(1)} ${y.toFixed(1)}`);
      }
      return `M${pts.join(' L')}`;
    };
    const frame = (p, n) => {
      const [w, h] = fit(p), x0 = (BOX - w) / 2, y0 = (BOX - h) / 2;
      return `<button type="button" class="cs-f" data-id="${p.id}" aria-pressed="false" aria-label="Frame ${p.i + 1}, ${PH[p.f][2]}">
        <span class="cs-box"><span class="ph ${frameClass(p.f, p.stock)}" style="width:${w.toFixed(1)}px;height:${h.toFixed(1)}px"><img src="${frameSrc(p.f, p.stock)}" alt=""></span></span>
        <span class="cs-n s">${p.i + 1}</span>
        <svg class="loop" width="${(w + PAD * 2).toFixed(1)}" height="${(h + PAD * 2).toFixed(1)}" style="left:${(x0 - PAD).toFixed(1)}px;top:${(y0 - PAD).toFixed(1)}px" aria-hidden="true"><path d="${loopPath(w, h, 7919 * (n + 3))}"/></svg>
      </button>`;
    };
    const ov = document.createElement('div');
    ov.className = 'csheet';
    ov.setAttribute('role', 'dialog'); ov.setAttribute('aria-label', 'Contact sheet');
    let n = 0;
    ov.innerHTML = `${SB}<div class="cs-in">
      <div class="cs-top"><button type="button" class="cs-cancel s mid">Cancel</button></div>
      <h2 class="cs-title">Circle up to 3</h2>
      <p class="cs-note s mid">For this week’s page. ${UNTIL}</p>
      ${GROUPS.map((g) => `<div class="cs-roll"><div class="cs-label"><span>${devDay(g.dev)}</span><span class="s mid">${g.stock}</span></div>
        <div class="cs-frames">${g.items.map((p) => frame(p, n++)).join('')}</div></div>`).join('')}
    </div>
    <div class="cs-foot"><div class="sbr-top"><span class="cs-count"></span><button type="button" class="cs-go">Send</button></div><p class="cs-after s mid"></p></div>`;
    document.body.appendChild(ov);
    const $ = (s) => ov.querySelector(s);
    const frames = [...ov.querySelectorAll('.cs-f')], count = $('.cs-count'), go = $('.cs-go'), after = $('.cs-after');
    const draw = (f, instant) => {
      const svg = f.querySelector('.loop'), path = svg.querySelector('path'), len = path.getTotalLength();
      svg.style.transition = 'none'; svg.style.opacity = '1';
      path.style.transition = 'none'; path.style.strokeDasharray = `${len}`; path.style.strokeDashoffset = instant ? '0' : `${len}`;
      if (instant) return;
      void path.getBoundingClientRect();
      path.style.transition = `stroke-dashoffset ${FADE}ms linear`; path.style.strokeDashoffset = '0';
    };
    const erase = (f) => { const svg = f.querySelector('.loop'); svg.style.transition = `opacity ${QUICK}ms linear`; svg.style.opacity = '0'; };
    const render = () => {
      frames.forEach((f) => { const on = chosen.includes(f.dataset.id); f.classList.toggle('on', on); f.setAttribute('aria-pressed', on); });
      ov.querySelectorAll('.cs-frames').forEach((el) => el.classList.toggle('full', chosen.length >= MAX));
      count.textContent = `${chosen.length} of 3`;
      go.disabled = !chosen.length;
      after.textContent = '';
    };
    frames.forEach((f) => f.addEventListener('click', () => {
      if (hold) return;
      const id = f.dataset.id, k = chosen.indexOf(id);
      if (k >= 0) { chosen.splice(k, 1); erase(f); } else if (chosen.length < MAX) { chosen.push(id); draw(f, false); } else return;
      render();
    }));
    $('.cs-cancel').addEventListener('click', () => close());
    go.addEventListener('click', () => confirm());
    return {
      open(instant) {
        go.classList.remove('gone');
        render();
        frames.forEach((f) => { if (chosen.includes(f.dataset.id)) draw(f, true); else { f.querySelector('.loop').style.opacity = '0'; } });
        ov.scrollTop = 0;
        if (instant) ov.classList.add('instant');
        ov.classList.add('open');
        if (instant) requestAnimationFrame(() => requestAnimationFrame(() => ov.classList.remove('instant')));
      },
      close() { ov.classList.remove('open'); },
      confirm() { count.textContent = 'Sent to this week’s page'; go.classList.add('gone'); after.textContent = PICKS; },
    };
  };

  // ---------- the same steps for all three ----------
  const M = { a: inRoll, b: threePlaces, c: contactSheet }[SEND]();
  function open(instant) { chosen = sent.slice(); isOpen = true; hold = false; M.open(instant); }
  function close() { isOpen = false; hold = false; M.close(); markSent(); }
  function confirm() {
    if (!chosen.length || hold) return;
    sent = chosen.slice(); hold = true; M.confirm();
    if (!HOLD) setTimeout(close, 2200);
  }
  sub.addEventListener('click', (e) => { e.preventDefault(); if (!isOpen) open(false); });
  addEventListener('keydown', (e) => { if (e.key === 'Escape' && isOpen && !hold) close(); });

  // the board's steps
  const start = () => {
    if (q.has('done')) { chosen = listOf('done'); sent = chosen.slice(); isOpen = true; M.open(true); hold = true; M.confirm(); return; }
    if (q.has('sent')) { sent = listOf('sent'); markSent(); return; }
    if (q.has('pick')) { sent = []; isOpen = true; chosen = listOf('pick'); M.open(true); }
  };
  document.fonts.ready.then(() => requestAnimationFrame(start));
})();
