// Looks at the page where pages break: node tools/site/edges.js
// 320 px and high zoom, wider spacing and larger type, forced colours, the way back, two fingers, a changed window, no motion, no script, an old browser.
const { chromium } = require('playwright');
const path = require('path'), fs = require('fs'), here = path.resolve(__dirname, '../../site'), url = 'file://' + here + '/index.html';
let bad = 0;
const is = (what, good, more = '') => (good || bad++, console.log(`${good ? 'ok   ' : 'BAD  '}${what}${good || more === '' ? '' : ': ' + more}`));
// texts that lie over one another, that leave the window or a part of the page that is not to be left
const faults = () => {
  const out = [], seen = [...document.querySelectorAll('h1,h2,.lead,.top a,.name,.caption b,.hint,.calendar>.days .day>p,.key li,.key p,.app,.numbers label b,.numbers label span,.tip,.source p,.widgets p,.facts p,.facts li,.get li,.get>p,footer>*')]
    .filter(e => e.checkVisibility({ visibilityProperty: true, opacityProperty: true })).map(e => {
      const r = document.createRange(); r.selectNodeContents(e);
      const rects = e.matches('.app') ? [e.getBoundingClientRect()] : [...r.getClientRects()].filter(b => b.width > 1);
      return [e, { left: Math.min(...rects.map(b => b.left)), right: Math.max(...rects.map(b => b.right)), top: Math.min(...rects.map(b => b.top)), bottom: Math.max(...rects.map(b => b.bottom)) }];
    });
  const name = e => e.matches('.app') ? 'the app' : '"' + e.textContent.trim().slice(0, 22) + '"';
  for (const [e, r] of seen) if (r.left < -0.5 || r.right > innerWidth + 0.5) out.push(name(e) + ' leaves the window');
  seen.forEach(([a, r], i) => seen.slice(i + 1).forEach(([b, s]) => {
    const w = Math.min(r.right, s.right) - Math.max(r.left, s.left), h = Math.min(r.bottom, s.bottom) - Math.max(r.top, s.top);
    if (!a.contains(b) && !b.contains(a) && w > 1 && h > 4) out.push(`${name(a)} over ${name(b)} by ${w.toFixed(0)} x ${h.toFixed(0)}`);
  }));
  return out.join(' | ');
};
(async () => {
  const browser = await chromium.launch(), context = o => browser.newContext({ reducedMotion: 'reduce', ...o });
  const open = async (o, { css, wait = 400, before } = {}) => {
    const page = await (await context(o)).newPage();
    page.on('pageerror', e => (bad++, console.log('BAD  error: ' + e.message)));
    await before?.(page);
    await page.goto(url);
    if (css) await page.addStyleTag({ content: css });
    await page.waitForTimeout(wait);
    return page;
  };
  const size = (width, height, more) => ({ viewport: { width, height }, ...more });
  for (const [w, h] of [[320, 200], [320, 640], [340, 640], [360, 640], [390, 844], [640, 400], [1000, 700], [1280, 800], [1920, 1080]]) {
    const page = await open(size(w, h));
    is(`${w} x ${h}`, !(await page.evaluate(faults)), await page.evaluate(faults));
    for (const [what, css] of [['spacing of WCAG 1.4.12', '*{line-height:1.5!important;letter-spacing:.12em!important;word-spacing:.16em!important}'], ['browser type 20 px', 'html{font-size:20px}'], ['browser type 32 px', 'html{font-size:32px}']]) {
      if (w < 390 && what.includes('32')) continue;
      const style = await page.addStyleTag({ content: css });
      await page.waitForTimeout(200);
      const found = await page.evaluate(faults);
      is(`${w} x ${h}, ${what}`, !found, found);
      await style.evaluate(e => e.remove());
    }
    await page.context().close();
  }
  // size of the lead on the screen when the browser zooms a window of 1920 x 1080 or 1280 x 800
  for (const [W, H] of [[1920, 1080], [1280, 800]]) {
    const at = [];
    for (const zoom of [1, 1.25, 1.5, 1.75, 2]) {
      const page = await open(size(Math.round(W / zoom), Math.round(H / zoom)), { wait: 100 });
      at.push(await page.evaluate(z => parseFloat(getComputedStyle(document.querySelector('.lead')).fontSize) * z, zoom));
      await page.context().close();
    }
    is(`zoom enlarges the lead at ${W}: ${at.map(v => v.toFixed(1)).join(', ')}`, at.every((v, i) => !i || v > at[i - 1] + 0.5));
  }
  // forced colours: what carries a meaning is seen
  for (const colorScheme of ['light', 'dark']) {
    const page = await open(size(390, 844, { forcedColors: 'active', colorScheme }));
    const found = await page.evaluate(() => {
      const css = (s, pseudo) => getComputedStyle(document.querySelector(s), pseudo), ground = css('html').backgroundColor, out = [];
      const edge = c => parseFloat(c.borderTopWidth) > 0 && c.borderTopStyle !== 'none' && c.borderTopColor !== ground;
      for (const s of ['.calendar .ev.work', '.glass', '.key .home']) if (!edge(css(s))) out.push(s + ' has no edge');
      for (const s of ['.key .site', '.key .way', '.calendar>.days .now', '.view .site .work', '#part', '.slab.site b', '.ride']) if (css(s).backgroundColor === ground || css(s).backgroundColor === 'rgba(0, 0, 0, 0)') out.push(s + ' is empty');
      if (css('.get .now', '::before').backgroundColor === ground) out.push('now is empty');
      const [a, b] = ['#o-start', '#o-week'].map(s => { const l = document.querySelector(s).parentElement; return [l, l.querySelector('b')].map(e => { const c = getComputedStyle(e); return c.outlineStyle + c.borderTopWidth + c.boxShadow + c.backgroundColor; }).join(); });
      if (a === b) out.push('the chosen name looks like the others');
      return out.join(' | ');
    });
    is('forced colours, ' + colorScheme, !found, found);
    await page.context().close();
  }
  // away and back: names, slider and glass belong together
  for (const [what, act] of [['Year opened', page => page.locator('.numbers label').last().click()], ['glass on Tuesday', async page => { await page.focus('#hand'); for (let i = 0; i < 3; i++) await page.keyboard.press('ArrowLeft'); }]]) {
    const page = await open(size(1280, 800, { reducedMotion: 'no-preference' }), { wait: 3200 });
    await act(page); await page.waitForTimeout(700);
    await page.goto('file://' + here + '/privacy.html'); await page.goBack(); await page.waitForTimeout(1100);
    is('soon after the way back the running head covers no opened picture', await page.evaluate(() => document.querySelector('#o-start').checked || !document.querySelector('.reading')));
    await page.waitForTimeout(2500);
    const got = await page.evaluate(() => { const f = document.querySelectorAll('.calendar>.days>.day')[4].getBoundingClientRect(), g = document.querySelector('.glass').getBoundingClientRect(); return [document.querySelector('[name=open]:checked').id, document.querySelector('#hand').value, Math.abs(g.left - f.left) < 9 ? 'Friday' : 'elsewhere'].join(' '); });
    is('back after ' + what, ['o-start 5 Friday', 'o-year 5 Friday'].includes(got), got);
    await page.context().close();
  }
  // two fingers enlarge the page and leave the glass alone
  for (const place of ['.calendar', '.app']) {
    const page = await open(size(390, 664, { isMobile: true, hasTouch: true, reducedMotion: 'no-preference' }), { wait: 3000 }), box = await page.locator(place).boundingBox();
    const cdp = await page.context().newCDPSession(page), x = box.x + box.width / 2, y = Math.min(box.y + box.height / 2, 560);
    const touch = (type, d) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' ? [] : [{ x: x - d, y, id: 0 }, { x: x + d, y, id: 1 }] });
    await touch('touchStart', 25);
    for (let d = 28; d <= 140; d += 6) { await touch('touchMove', d); await page.waitForTimeout(16); }
    await touch('touchEnd'); await page.waitForTimeout(900);
    const [scale, name] = await page.evaluate(() => [visualViewport.scale, document.querySelector('#span').textContent]);
    is('two fingers on ' + place, scale > 1.5 && name === 'This week', scale.toFixed(2) + ' ' + name);
    await page.context().close();
  }
  // the glass keeps its day when the window changes
  let page = await open(size(1005, 700));
  for (const [width, height] of [[1500, 640], [1005, 600], [700, 900], [390, 844], [1920, 1080]]) {
    await page.setViewportSize({ width, height }); await page.waitForTimeout(250);
    const off = await page.evaluate(() => { const c = s => { const r = document.querySelector(s).getBoundingClientRect(); return r.left + r.width / 2; }; return c('.glass') - c('.calendar>.days>.day:last-child .ev'); });
    is(`glass over Friday after a change to ${width} x ${height}`, Math.abs(off) < 2, off.toFixed(1));
  }
  await page.context().close();
  // no motion
  page = await open(size(1280, 800));
  const box = await page.locator('.glass').boundingBox();
  await page.mouse.move(box.x + 40, box.y + 100); await page.mouse.down(); await page.mouse.move(box.x - 260, box.y + 100, { steps: 5 }); await page.waitForTimeout(500);
  await page.evaluate(() => { window.places = new Set(); const look = () => (places.add(document.querySelector('.glass').getBoundingClientRect().left.toFixed(0)), requestAnimationFrame(look)); look(); });
  await page.waitForTimeout(100); await page.mouse.up(); await page.waitForTimeout(700);
  const places = await page.evaluate(() => places.size), moving = await page.evaluate(() => ['.glass', '#part'].filter(s => getComputedStyle(document.querySelector(s)).transitionDuration.split(',').some(t => parseFloat(t) > 0)).join());
  is('no motion: the glass let go stands at once', places <= 3, places + ' places');
  is('no motion: nothing springs', !moving, moving);
  await page.context().close();
  // a row that is chosen on a phone brings the app into view, with the keys the focus stays in view
  page = await open(size(390, 664, { isMobile: true, hasTouch: true }));
  await page.locator('.numbers label').nth(3).tap(); await page.waitForTimeout(500);
  const top = await page.evaluate(() => document.querySelector('.app').getBoundingClientRect().top);
  is('phone: a chosen row shows the head of the app', top > -2 && top < 60, top.toFixed(0));
  await page.context().close();
  // no script: a touch on the picture does not throw the page about
  for (const [w, h] of [[390, 664], [1280, 800]]) {
    page = await open(size(w, h, { javaScriptEnabled: false }));
    const app = await page.locator('.app').boundingBox();
    await page.mouse.wheel(0, w < 1000 ? 300 : 0); await page.waitForTimeout(200);
    const from = (await page.locator('.app').boundingBox()).y;
    await page.mouse.click(app.x + 100, from + app.width * 0.2); await page.waitForTimeout(800);
    const to = (await page.locator('.app').boundingBox()).y;
    is(`no script, ${w}: a touch on the week leaves the page where it is`, Math.abs(to - from) < 2, `${from.toFixed(0)} to ${to.toFixed(0)}`);
    await page.context().close();
  }
  // an old browser, imitated by replacing the words it does not know
  for (const [word, known] of [[':has(', ':hasnot('], ['light-dark(', 'lightdark(']]) {
    page = await open(size(390, 844), { before: p => p.route('**/*.css', r => r.fulfill({ contentType: 'text/css', body: fs.readFileSync(new URL(r.request().url()).pathname, 'utf8').replaceAll('selector(' + word, 'selector(' + known).replaceAll(word, known) })) });
    const [pictures, block] = await page.evaluate(() => [[...document.querySelectorAll('.app picture')].filter(e => getComputedStyle(e).visibility === 'visible').length, getComputedStyle(document.querySelector('.calendar .ev.work')).backgroundColor]);
    is(`a browser without ${word})`, pictures === 1 && block !== 'rgba(0, 0, 0, 0)', `${pictures} pictures, event ${block}`);
    await page.context().close();
  }
  await browser.close();
  console.log(bad ? bad + ' findings' : 'no finding');
  process.exitCode = bad ? 1 : 0;
})();
