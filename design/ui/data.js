// the type is 15, 18 and 28 (Noah, Dec 3); ?type=16 shows the step not taken (16, 19, 28)
(() => { if (new URLSearchParams(location.search).get('type') === '16') document.documentElement.classList.add('type-16'); })();
// Flicker · UI round 3: the rolls behind the library, photo and reveal pages. Placeholder photos, made-up days.
// A roll is shot Monday to Sunday and develops the next Monday at 8 am.

const PH = {
  ref01: [640, 424, 'Two teenagers, cheek to cheek'],
  ref02: [640, 468, 'Headstones in autumn grass'],
  ref03: [640, 509, 'Three girls with long hair, from behind'],
  ref04: [640, 426, 'A couple asleep on a train'],
  ref05: [640, 507, 'Friends on a front stoop'],
  ref06: [640, 412, 'A bare back and an outstretched hand'],
  ref07: [640, 473, 'Two people kissing on a red sofa at a party'],
  ref08: [640, 450, 'A man leaning out of an open window'],
  ref09: [486, 640, 'A woman in a dark room'],
  ref10: [640, 421, 'Kids spinning on a roundabout'],
  // Noah's own frames from Flicker Lab (Dec 2 and 3), developed by the engine in every film: design/photos/lab/
  lab01: [1200, 900, 'Two friends at a library table'],   // 0001-93FED26B
  lab02: [1200, 900, 'Two friends at a library table, one leaning back'],   // 0002-43030DD8
  lab03: [1200, 900, 'A friend waving across a library table'],   // 0003-18E3E127
  lab04: [900, 1200, 'A friend slouched at a library table'],   // 0004-D91E61A1
  lab05: [1200, 900, 'Bookshelves behind two chairs'],   // 0006-BB024521
  lab06: [1200, 900, 'Library shelves under ceiling lights'],   // 0007-5C377D3C
  lab07: [1200, 900, 'Bookshelves behind two chairs'],   // 0010-C4B6EF84
  lab08: [1200, 900, 'Bookshelves behind two chairs, up close'],   // 0011-C78D5657
  lab09: [1200, 900, 'Library shelves under ceiling lights'],   // 0012-16FBD5B4
  lab10: [1200, 900, 'Row houses with fire escapes'],   // 0013-0FE36B82
  lab11: [1200, 900, 'Row houses with fire escapes and a red storefront'],   // 0014-8106484B
  lab12: [1200, 900, 'Row houses with fire escapes and a red storefront'],   // 0015-F2B743C8
  lab13: [1200, 900, 'Row houses with fire escapes and a red storefront'],   // 0016-9D9E8075
  lab14: [900, 1200, 'A plane tree leaning over a street'],   // 0017-36568D4D
  lab15: [900, 1200, 'A plane tree leaning over a street'],   // 0019-59091881
  lab16: [1200, 900, 'A laptop on a desk beside a lettering print'],   // 0023-AD80C455
  lab17: [1200, 900, 'Ping-pong by tall arched windows'],   // 0025-D1C73F55
  lab18: [1200, 900, 'Ping-pong by tall arched windows'],   // 0026-C2F5984B
  lab19: [1200, 900, 'Ping-pong by tall arched windows'],   // 0027-3CB5E0F7
  lab20: [900, 1200, 'A man in a leather coat crossing a plaza under autumn trees'],   // 0028-2E679C0A
  lab21: [900, 1200, 'Autumn trees below glass towers'],   // 0029-871A43F1
  lab22: [1200, 900, 'A crit: students facing a wall of photos'],   // 0030-22BAFF77
  lab23: [1200, 900, 'A crit: students facing a wall of photos'],   // 0031-5C9D2121
  lab24: [1200, 900, 'A student by the window, a notebook on their lap'],   // 0032-7860A6A1
  lab25: [1200, 900, 'A student by the window, a notebook on their lap'],   // 0033-1EDFD7F9
  lab26: [1200, 900, 'A classroom with a screen and a chalkboard'],   // 0034-7244A0A0
  lab27: [1200, 900, 'An empty room, light from one window'],   // 0035-F506A281
  lab28: [1200, 900, 'An empty room, light from one window'],   // 0037-BE571BB1
  lab29: [900, 1200, 'Prints taped up a wall, boots on a chair'],   // 0038-6CDCDC7F
  lab30: [900, 1200, 'Prints taped up a wall, boots on a chair'],   // 0039-7A4B25C0
  lab31: [900, 1200, 'Prints taped up a wall, boots on a chair'],   // 0040-F41A413C
  lab32: [900, 1200, 'A bag with headphones and a yellow toy'],   // 0041-DD42A898
  lab33: [900, 1200, 'A bag with headphones and a yellow toy'],   // 0043-B60E4702
  lab34: [900, 1200, 'Handwritten notes on orange paper'],   // 0044-34D18BC2
  lab35: [900, 1200, 'Handwritten notes on orange paper'],   // 0045-B34D8B70
  lab36: [900, 1200, 'Handwritten notes on orange paper'],   // 0046-E4CF95C7
  lab37: [1200, 900, 'Exit doors at the end of a hall'],   // 0047-50A309AE
  lab38: [1200, 900, 'A gallery of white columns'],   // 0048-1A89E89A
  lab39: [1200, 900, 'A gallery of white columns'],   // 0050-DE8D0C57
  lab40: [1200, 900, 'A gallery of white columns'],   // 0052-AE52E099
  lab41: [1200, 900, 'Sun through the gallery windows'],   // 0053-A6900568
  lab42: [1200, 900, 'Sun through the gallery windows'],   // 0054-4A7DA4B7
  lab43: [900, 1200, 'A stairwell from above, a red pipe'],   // 0055-BA2117D8
  lab44: [900, 1200, 'A stairwell from above, a red pipe'],   // 0056-D4F05FD8
  lab45: [900, 1200, 'A stairwell from above, a red pipe'],   // 0057-28E6ADD2
  lab46: [1200, 900, 'A seminar room, slides on the screen'],   // 0058-D63E90CB
  lab47: [1200, 900, 'A seminar room, slides on the screen'],   // 0059-81674C34
  lab48: [1200, 900, 'A seminar room, slides on the screen'],   // 0060-3118DAD8
};

// [photo, day taken, time, place (null: location was off)]. The times are when Noah took each frame on Flicker Lab
// (Noah, Dec 3: "Yes, real times"). All were taken on 2 and 3 December, so the older rolls keep the real weekday,
// set in their own week. The places are still placeholders.
const ROLLS = [
  { dev: 'Monday 30 November', stock: 'Mono', frames: [
    ['lab25', 'Thursday 26 November', '3:08 pm', 'Fort Greene, Brooklyn'],
    ['lab26', 'Thursday 26 November', '3:09 pm', 'The G train'],
    ['lab27', 'Thursday 26 November', '3:09 pm', 'McCarren Park, Brooklyn'],
    ['lab28', 'Thursday 26 November', '3:10 pm', null],
    ['lab29', 'Thursday 26 November', '3:10 pm', 'Prospect Park, Brooklyn'],
    ['lab30', 'Thursday 26 November', '3:10 pm', 'Mott Street, Manhattan'],
    ['lab31', 'Thursday 26 November', '3:10 pm', 'Prospect Park, Brooklyn'],
    ['lab32', 'Thursday 26 November', '3:10 pm', 'Bushwick, Brooklyn'],
    ['lab33', 'Thursday 26 November', '3:10 pm', null],
    ['lab34', 'Thursday 26 November', '3:11 pm', 'Tompkins Square Park, Manhattan'],
    ['lab35', 'Thursday 26 November', '3:11 pm', 'Green-Wood Cemetery, Brooklyn'],
    ['lab36', 'Thursday 26 November', '3:11 pm', 'Bushwick, Brooklyn'],
  ] },
  { dev: 'Monday 23 November', stock: 'Color', frames: [
    ['lab13', 'Thursday 19 November', '9:55 am', 'Ridgewood, Queens'],
    ['lab14', 'Thursday 19 November', '9:57 am', 'Washington Square, Manhattan'],
    ['lab15', 'Thursday 19 November', '9:58 am', 'Tompkins Square Park, Manhattan'],
    ['lab16', 'Thursday 19 November', '12:18 pm', 'Prospect Park, Brooklyn'],
    ['lab17', 'Thursday 19 November', '12:48 pm', 'Bushwick, Brooklyn'],
    ['lab18', 'Thursday 19 November', '12:48 pm', 'Fort Greene, Brooklyn'],
    ['lab19', 'Thursday 19 November', '12:48 pm', 'McCarren Park, Brooklyn'],
    ['lab20', 'Thursday 19 November', '12:57 pm', 'Mott Street, Manhattan'],
    ['lab21', 'Thursday 19 November', '12:57 pm', 'Green-Wood Cemetery, Brooklyn'],
    ['lab22', 'Thursday 19 November', '3:08 pm', null],
    ['lab23', 'Thursday 19 November', '3:08 pm', null],
    ['lab24', 'Thursday 19 November', '3:08 pm', 'The L train'],
  ] },
  { dev: 'Monday 16 November', stock: 'Blush', frames: [
    ['lab01', 'Wednesday 11 November', '4:01 pm', 'Prospect Park, Brooklyn'],
    ['lab02', 'Wednesday 11 November', '4:01 pm', 'Green-Wood Cemetery, Brooklyn'],
    ['lab03', 'Wednesday 11 November', '4:01 pm', 'Tompkins Square Park, Manhattan'],
    ['lab04', 'Wednesday 11 November', '4:03 pm', 'Fort Greene, Brooklyn'],
    ['lab05', 'Wednesday 11 November', '4:21 pm', 'Washington Square, Manhattan'],
    ['lab06', 'Wednesday 11 November', '4:21 pm', 'McCarren Park, Brooklyn'],
    ['lab07', 'Wednesday 11 November', '4:21 pm', 'Bushwick, Brooklyn'],
    ['lab08', 'Wednesday 11 November', '4:21 pm', 'Mott Street, Manhattan'],
    ['lab09', 'Wednesday 11 November', '4:21 pm', 'The G train'],
    ['lab10', 'Thursday 12 November', '9:55 am', 'Ridgewood, Queens'],
    ['lab11', 'Thursday 12 November', '9:55 am', null],
    ['lab12', 'Thursday 12 November', '9:55 am', null],
  ] },
];

// This week's roll: Blush, loaded Monday 30 November, develops Monday 7 December at 8 am.
// h is hours since Monday 30 November, 8 am (the week is 168 hours).
const THIS_WEEK = {
  stock: 'Blush', dev: 'Monday 7 December', from: 'Monday 30 November', to: 'Monday 7 December, 8 am',
  frames: [
    ['lab37', 'Thursday 3 December', '3:18 pm', 'Washington Square, Manhattan', 10.2],
    ['lab38', 'Thursday 3 December', '3:24 pm', 'Bushwick, Brooklyn', 29.1],
    ['lab39', 'Thursday 3 December', '3:24 pm', 'McCarren Park, Brooklyn', 35.7],
    ['lab40', 'Thursday 3 December', '3:24 pm', 'Fort Greene, Brooklyn', 57.3],
    ['lab41', 'Thursday 3 December', '3:24 pm', 'Mott Street, Manhattan', 71.9],
    ['lab42', 'Thursday 3 December', '3:24 pm', 'Prospect Park, Brooklyn', 80.5],
    ['lab43', 'Thursday 3 December', '3:26 pm', 'Tompkins Square Park, Manhattan', 106.3],
    ['lab44', 'Thursday 3 December', '3:26 pm', 'Ridgewood, Queens', 123.7],
    ['lab45', 'Thursday 3 December', '3:26 pm', 'Green-Wood Cemetery, Brooklyn', 126.1],
    ['lab46', 'Thursday 3 December', '3:36 pm', 'The L train', 128.8],
    ['lab47', 'Thursday 3 December', '3:36 pm', null, 132.5],
    ['lab48', 'Thursday 3 December', '3:36 pm', null, 133.2],
  ],
};

// three moments in the week (Noah, Dec 3: "Before you shoot anything, during your shooting week, and after you're
// all done, waiting for it to develop")
const MOMENTS = {
  before:  { clock: '9:02', now: 1.0,   shot: 0,  where: 'In the camera', left: '12 of 12 left', wait: '6 days and 23 hours', secs: ((6 * 24 + 22) * 60 + 58) * 60 },
  during:  { clock: '8:14', now: 72.2,  shot: 5,  where: 'In the camera', left: '7 of 12 left',  wait: '3 days and 23 hours', secs: ((3 * 24 + 23) * 60 + 46) * 60 },
  waiting: { clock: '9:30', now: 133.5, shot: 12, where: 'At the lab',    left: 'All 12 taken',  wait: '1 day and 10 hours',  secs: ((1 * 24 + 10) * 60 + 30) * 60 },
};

// the films are Blush, Mono and Color (Noah, Dec 3: "Why don't we make digi color, and make color blush or something",
// then "Blush"). Blush is the warm film once called Day, then Color; Color is the look once called Digi. The engine's
// files keep their old ends: Blush is __day, Color is __digi
const STOCK_CLASS = { Blush: 'daylook', Mono: 'bw', Color: 'digi' };
const STOCK_FILE = { Blush: 'day', Mono: 'mono', Color: 'digi' };
function frameSrc(f, stock) {
  if (f.startsWith('arena')) return arenaSrc(ARENA[+f.slice(5)][0]);
  // Noah's Flicker Lab frames, developed in the roll's own film (Noah, Dec 3: "take all the new photos on my flicker lab
  // and start using them as the placeholders for the app - phase out my portrait and artwork nest thing")
  return f.startsWith('lab') ? `../photos/lab/${f}__${STOCK_FILE[stock]}.jpg` : `../photos/${f}.jpg`;
}
// a roll is named by the day it developed, without the weekday: it's always a Monday (Noah, Dec 3: "Is monday
// necessary? Its always going to be monday. Just December 7th?"). 'Monday 7 December' becomes 'December 7th'
function devDay(dev) {
  const [, d, m] = dev.split(' '), n = +d, t = n % 100 >= 11 && n % 100 <= 13 ? 'th' : ({ 1: 'st', 2: 'nd', 3: 'rd' }[n % 10] || 'th');
  return `${m} ${n}${t}`;
}
function frameClass(f, stock) { return f.startsWith('lab') ? '' : STOCK_CLASS[stock]; }   // the engine already developed them

// a turn of 90 degrees, set on the photo screen, changes how the frame sits in the library (Noah, Dec 3)
function getTurn(key) { try { return +(localStorage.getItem('flicker-turn:' + key) || 0); } catch (e) { return 0; } }
function setTurn(key, deg) { try { localStorage.setItem('flicker-turn:' + key, String(deg)); } catch (e) {} }
function getName(key) { try { return localStorage.getItem('flicker-name:' + key) || ''; } catch (e) { return ''; } }
function setName(key, v) { try { localStorage.setItem('flicker-name:' + key, v); } catch (e) {} }

// true sizes, no space to spare: rows of photos at one height that fill the width exactly, the row breaks chosen
// so every row sits as close as it can to the target height
function justify(aspects, width, target, gap) {
  const n = aspects.length, best = [0], cut = [0];
  for (let i = 1; i <= n; i++) {
    best[i] = Infinity;
    for (let j = Math.max(0, i - 5); j < i; j++) {
      const sum = aspects.slice(j, i).reduce((a, b) => a + b, 0);
      const h = (width - gap * (i - j - 1)) / sum;
      const cost = best[j] + Math.pow(h - target, 2) + (h > target * 1.9 ? 1e6 : 0);
      if (cost < best[i]) { best[i] = cost; cut[i] = j; }
    }
  }
  const rows = [];
  for (let i = n; i > 0; i = cut[i]) rows.unshift([cut[i], i]);
  return rows.map(([a, b]) => {
    const sum = aspects.slice(a, b).reduce((x, y) => x + y, 0);
    const h = (width - gap * (b - a - 1)) / sum;
    return { from: a, to: b, h, widths: aspects.slice(a, b).map((r) => r * h) };
  });
}

// one photo in the grid: a box of w x h, the image turned inside it when it's been rotated
function photoBox(f, stock, w, h, turn, square) {
  const [pw, ph, alt] = PH[f];
  const side = turn % 180 !== 0;
  let iw = w, ih = h;
  if (side) { iw = h; ih = w; }
  const style = turn ? `position:absolute;left:50%;top:50%;width:${iw}px;height:${ih}px;transform:translate(-50%,-50%) rotate(${turn}deg)` : '';
  return `<span class="ph ${frameClass(f, stock)}" style="width:${w}px;height:${h}px"><img src="${frameSrc(f, stock)}" alt="${alt}" style="${style}"></span>`;
}

function aspectOf(f, turn) { const [w, h] = PH[f]; return turn % 180 ? h / w : w / h; }

// ?photos=arena: film photos from public Are.na channels in place of most frames, to see the library with more variety
// (Noah, Dec 3, on Reveal v3: "can we vary the library with film photos pulled from are.na? Just to see"; the source,
// "Public Are.na channels"). Other people's photos, shown straight from Are.na and not saved here: on the desk only,
// never in Figma or the app. [key, width, height, channel]
//   1  35mm Film, by William Baker     https://www.are.na/william-baker/35mm-film-q6zimn3pfl4
//   2  35mm Film - CAR, by aaannn li   https://www.are.na/aaannn-li/35mm-film-car
const ARENA = [
  ['38671047/original_a96e1ba2775463c2081ea1d3315fd855.jpg', 300, 199, 1],
  ['38671042/original_d8518df99a9c2d30f88ebc02d5e4fdfb.jpg', 300, 199, 1],
  ['38671040/original_184ee001e522f4ff0d243f6bba67be6e.jpg', 199, 300, 1],
  ['38671035/original_21419d38d0730c2d68541d41b5224098.jpg', 300, 199, 1],
  ['38671030/original_d7374f6a571651cf020828d451c45978.jpg', 300, 199, 1],
  ['38671024/original_518077a6474f3ad1ff24781ee6b97d3c.jpg', 300, 199, 1],
  ['38671023/original_3912a7c0f25a974768f7ac7552b7897e.jpg', 300, 199, 1],
  ['38671019/original_e2e1e7fad28e3c297227dba10356a39c.jpg', 300, 199, 1],
  ['38671010/original_8a4c2bc016d7017c1ef69688a48d0ef0.jpg', 300, 199, 1],
  ['38670983/original_4c1442cb55fcc2fd8fa3664afed411a5.jpg', 300, 199, 1],
  ['38670972/original_9d96e64f4176fa0e2ab28acfcf230173.jpg', 300, 199, 1],
  ['38670968/original_60ff34800c4e0caf98ee14a29d3cf94a.jpg', 300, 199, 1],
  ['38670967/original_6da4cd0a06466eda638bbcd20deb6813.jpg', 300, 199, 1],
  ['38670962/original_b2054e8568031ac5216c0cc8f394e10d.jpg', 198, 300, 1],
  ['38670948/original_87023a79ad4bf785f052b30a2cd262ec.jpg', 198, 300, 1],
  ['38670932/original_c380df107094d8c2bc0eeb54a162a015.jpg', 300, 198, 1],
  ['38670923/original_0e5fa276ad576419c8b378b0ed782657.jpg', 300, 198, 1],
  ['38670919/original_95a77abcb9884f339d66fc921122e91b.jpg', 300, 198, 1],
  ['38670915/original_330d2d8091c3fe469fec7253ca57d002.jpg', 300, 198, 1],
  ['38670905/original_e8787887f23ff6479108a656dd3818ca.jpg', 300, 198, 1],
  ['38670904/original_226b79e670db3f75c7c6df8405cece4e.jpg', 300, 198, 1],
  ['38661686/original_a29f8bb6eda48b75a3f385c520556d6d.jpg', 199, 300, 1],
  ['38661683/original_f7992b4857ec3038fe44c4ffb072832a.jpg', 300, 199, 1],
  ['38661681/original_f3e52e4eb2b4f836e5a761ff4567533a.jpg', 199, 300, 1],
  ['38661678/original_e24211f9f2b7d4ebab43d4a056c64ae9.jpg', 300, 199, 1],
  ['38661674/original_2e22e6bdadb20f424c215b73ce60659b.jpg', 300, 199, 1],
  ['38661672/original_e8bc544932b8da04a97ba647790055e7.jpg', 300, 199, 1],
  ['38661668/original_267f58aa41fabb6b113903d18725b4ba.jpg', 300, 199, 1],
  ['38661666/original_fd8c047ee55e98700b2c7c5f71e1eb51.jpg', 300, 199, 1],
  ['52662157/original_ca9ebab949148e0296860a8020386cf0.jpg', 240, 300, 2],
  ['52661906/original_c221d4cded2d5459740d80e29103e1e4.jpg', 240, 300, 2],
  ['52661728/original_dff4828c30cbf5745da9734314b16003.jpg', 240, 300, 2],
  ['52661678/original_5cd35032905843a3366171d452383cf1.jpg', 300, 240, 2],
  ['46238015/original_22a5a317c222475d0acdd0190387fda3.jpeg', 300, 200, 2],
  ['46238011/original_446906051a18c48e633aa7019f202304.jpeg', 300, 200, 2],
  ['46238007/original_b741f517daa52acceb753fbdfcc2f51e.jpeg', 300, 200, 2],
  ['46238005/original_cd1d7809cd8f70826ad3fbfbe9454ced.jpeg', 300, 200, 2],
  ['46237999/original_e4191119599ca998fdf3253b356817ca.jpeg', 300, 200, 2],
  ['46237988/original_398c1eaeeab0f725da476f099ded95e5.jpeg', 300, 200, 2],
  ['46237982/original_50d955015a9a2c1bf41450a9386df295.jpeg', 300, 200, 2],
  ['46237976/original_14e11e6cfc5b4456eef8c48ad87cbc80.jpeg', 300, 200, 2],
  ['46237970/original_6a15b4b696236ed39ff2fb984ce9e135.jpeg', 300, 200, 2],
  ['46237965/original_2a66868a22c6bf37d17a06522baacdca.jpeg', 300, 199, 2],
  ['46237953/original_003e72dfadb4c50ea316a4caba4212e9.jpeg', 300, 199, 2],
  ['46237913/original_6cb27486d5ab30e95434e18904e765fb.jpeg', 300, 200, 2],
  ['46237820/original_d3a39b14d8ea91234f6fdaa02b46dc95.jpeg', 300, 200, 2],
  ['46237788/original_db6a8ea786e3757d2a822e7e657b29ca.jpeg', 300, 200, 2],
  ['46237771/original_c1c24b8b91550728d18d9213ca6b78ea.jpeg', 300, 200, 2],
  ['46237755/original_acb9a1f28c2b023964cba405beea5478.jpeg', 300, 200, 2],
  ['44609828/original_c97b431db238bb091cdfdb3fe72a2bec.jpg', 300, 208, 2],
  ['44609822/original_dc9883f9a023048e5853e86b8bb0c555.jpg', 300, 208, 2],
  ['44609817/original_0293ff10da2cecacbda6bbac31edb9de.jpg', 300, 208, 2],
  ['44609816/original_ea49105d81da38f335a9a3f4f03075c3.jpg', 300, 208, 2]
];
const PHOTOS = new URLSearchParams(location.search).get('photos') === 'arena' ? 'arena' : '';
function arenaSrc(key) {
  return 'https://images.are.na/' + btoa(JSON.stringify({ bucket: 'arena_images', key, edits: { resize: { width: 1000, height: 1000, fit: 'inside', withoutEnlargement: true }, webp: { quality: 75 }, jpeg: { quality: 75 }, rotate: null } }));
}
if (PHOTOS) {
  // which Are.na photo goes in each frame (null keeps ours): this week all Are.na, the older rolls a mix
  const PLAN = [
    [THIS_WEEK, [2, 4, 6, 7, 9, 13, 16, 17, 19, 23, 28, 0]],
    [ROLLS[0], [5, 10, 11, null, 12, 14, 26, null, 27, 31, 33, 34]],
    [ROLLS[1], [1, 3, null, 8, 15, 18, null, 21, 22, 24, 29, 30]],
    [ROLLS[2], [20, null, null, 25, null, null, null, null, null, null, null, null]],
  ];
  PLAN.forEach(([roll, picks]) => picks.forEach((a, n) => {
    if (a == null || !roll.frames[n]) return;
    PH['arena' + a] = [ARENA[a][1], ARENA[a][2], 'A film photo from Are.na'];
    roll.frames[n][0] = 'arena' + a;
  }));
}
