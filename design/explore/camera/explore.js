// Camera, round 2: the same three moments for every exploration. Each page sets window.EXPLORATION =
// {n, title, idea, screen(d)}; this draws the board (?board) or one screen (?s=day|low|last) for the desk.
(function () {
  const STATES = [
    { s: 'day', label: 'Daylight. Frame 6 next, 7 of 12 left', frame: 6, left: 7, ev: 0, low: 0, img: 'img/vf-day.jpg' },
    { s: 'low', label: 'Low light. Frame 9 next, 4 left, the scene 1⅓ stops under', frame: 9, left: 4, ev: 0, low: -4 / 3, img: 'img/vf-dim.jpg' },
    { s: 'last', label: 'Last frame. Exposure set to −⅓', frame: 12, left: 1, ev: -1 / 3, low: 0, img: 'img/vf-last.jpg' },
  ];
  const WORDS = ['No', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve'];

  // ±0, −⅓, +1 ⅔: exposure in thirds, the way the dial reads
  window.ev = (v) => {
    const t = Math.round(v * 3);
    if (t === 0) return '±0';
    const whole = Math.trunc(t / 3), rest = Math.abs(t % 3);
    const frac = rest === 0 ? '' : rest === 1 ? '⅓' : '⅔';
    return (t < 0 ? '−' : '+') + (whole ? Math.abs(whole) : '') + (whole && frac ? ' ' : '') + frac;
  };
  window.fs = (px) => `font-size:calc(${px}px * var(--type-scale))`;
  window.word = (n) => WORDS[n] || String(n);
  // where an exposure sits on a −2…+2 scale, 0…1
  window.at = (v) => Math.min(1, Math.max(0, (v + 2) / 4));

  const X = window.EXPLORATION;
  const q = new URLSearchParams(location.search);
  const board = q.has('board');
  const pick = q.get('s') || 'day';
  document.title = `Camera · ${X.title}`;
  document.body.classList.add(board ? 'board' : 'single');

  let h = `<header><div class="n">Camera, round 2 · ${X.n} of 6</div><h1>${X.title}</h1><p>${X.idea}</p></header><div class="states">`;
  for (const d of STATES) {
    h += `<figure class="state${d.s === pick ? ' on' : ''}" data-s="${d.s}"><figcaption>${d.label}</figcaption>${X.screen(d)}</figure>`;
  }
  document.body.insertAdjacentHTML('afterbegin', h + '</div>');

  // the shutter: a short black frame, like the real one
  document.querySelectorAll('.shutter').forEach((b) =>
    b.addEventListener('click', () => {
      const p = b.closest('.phone');
      p.classList.add('flash');
      setTimeout(() => p.classList.remove('flash'), 110);
    }));
})();
