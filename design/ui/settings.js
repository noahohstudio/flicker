// Flecker · Library v12 (Dec 6): the two pages settings opens, the privacy policy and the weekly page's rules
// (?privacy=a|b|c, rows in library.js). Each slides in from the right over settings, on the Move ease, and goes back the
// same way. Both are read live from Technicals' drafts, docs/privacy-policy.md and docs/weekly-page-rules.md, from the
// first "## " heading on (the notes to us sit above it), so Play and the store app show the same text, as current as the
// drafts. ?sheet=open opens settings on load.
// Loaded by library.html after library.js. A was chosen (Noah, Dec 6: "A, one line each"); it does nothing with ?privacy=none.
(() => {
  if (!PRIV) return;
  const sc = document.getElementById('sscrim');
  if (q.get('sheet') === 'open' && sc) {
    sc.classList.add('instant', 'open');
    requestAnimationFrame(() => requestAnimationFrame(() => sc.classList.remove('instant')));
  }

  const page = document.createElement('div');
  page.className = 'spage';
  page.setAttribute('role', 'dialog');
  page.innerHTML = `${SB}<div class="sp-in"><button type="button" class="sp-back">${CHEVRON}<span>Settings</span></button><h2 class="sp-title"></h2><div class="sp-body"></div></div>`;
  document.body.appendChild(page);
  const title = page.querySelector('.sp-title'), body = page.querySelector('.sp-body');

  // the draft's markdown as plain type: headings, paragraphs and lists, no emphasis (never italics), links as their words
  const esc = (t) => t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  const clean = (t) => esc(t).replace(/\[([^\]]+)\]\([^)]*\)/g, '$1').replace(/\*\*|\*|`/g, '');
  const md = (text) => {
    const out = [];
    let para = [], list = null;
    const endPara = () => { if (para.length) { out.push(`<p>${clean(para.join(' '))}</p>`); para = []; } };
    const endList = () => { if (list) { out.push(`<ul>${list.map((x) => `<li>${clean(x)}</li>`).join('')}</ul>`); list = null; } };
    for (const raw of text.split('\n')) {
      const line = raw.trim();
      if (!line || /^-{3,}$/.test(line)) { endPara(); endList(); continue; }
      if (line.startsWith('#')) { endPara(); endList(); out.push(`<h3>${clean(line.replace(/^#+\s*/, ''))}</h3>`); continue; }
      if (/^([-*]|\d+\.)\s/.test(line)) { endPara(); (list ||= []).push(line.replace(/^([-*]|\d+\.)\s+/, '')); continue; }
      if (list && /^\s{2,}/.test(raw)) { list[list.length - 1] += ` ${line}`; continue; }
      endList();
      para.push(line);
    }
    endPara(); endList();
    return out.join('');
  };

  // a draft from its first "## " heading on, the way the store app shows it
  const doc = (file, what) => () => fetch('../../docs/' + file).then((r) => { if (!r.ok) throw r; return r.text(); }).then((t) => {
    const from = t.search(/^## /m);
    return md(from >= 0 ? t.slice(from) : t);
  }).catch(() => `<p>The ${what} couldn’t be read here.</p>`);
  const PAGES = {
    privacy: { title: 'Privacy policy', body: doc('privacy-policy.md', 'privacy policy') },
    rules: { title: 'Weekly page rules', body: doc('weekly-page-rules.md', 'weekly page rules') },
  };

  const open = (k) => {
    const p = PAGES[k];
    if (!p) return;
    title.textContent = p.title;
    body.innerHTML = '';
    page.setAttribute('aria-label', p.title);
    page.scrollTop = 0;
    page.classList.add('open');
    p.body().then((html) => { body.innerHTML = html; });
  };
  document.addEventListener('click', (e) => {
    const a = e.target.closest('[data-page]');
    if (!a) return;
    e.preventDefault();
    open(a.dataset.page);
  });
  page.querySelector('.sp-back').addEventListener('click', () => page.classList.remove('open'));
  if (PAGES[q.get('page')]) open(q.get('page'));
})();
