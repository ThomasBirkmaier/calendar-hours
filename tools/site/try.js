// Tries the page with finger, mouse and keys, and in the settings that change it: node tools/site/try.js [folder for pictures]
const { chromium } = require('playwright');
const page0 = 'file://' + require('path').resolve(__dirname, '../../site/index.html'), out = process.argv[2];
let bad = 0;
const is = (what, got, want) => (got === want ? console.log('ok   ' + what) : (bad++, console.log(`BAD  ${what}: ${got}, not ${want}`)));
const read = page => page.evaluate(() => ['span', 'hours', 'share'].map(id => document.getElementById(id).textContent).join(' ') + ' ' + document.querySelector('#hand').value);
const open = page => page.evaluate(() => document.querySelector('[name=open]:checked').id);
const WEEK = 'This week 37.5 60% 5', MONDAY = 'Monday 8.5 0% 1';
(async () => {
  const browser = await chromium.launch(), start = async (options, wait = 3000) => {
    const page = await (await browser.newContext(options)).newPage();
    page.on('pageerror', e => (bad++, console.log('BAD  error: ' + e.message)));
    page.on('console', m => m.type() === 'error' && (bad++, console.log('BAD  console: ' + m.text())));
    page.on('request', r => r.url().startsWith('file:') || (bad++, console.log('BAD  request to ' + r.url())));
    await page.goto(page0);
    await page.waitForTimeout(wait);
    return page;
  };
  // the opening: every name with its own figures, from the first frame on, and the end after about two seconds
  let page = await start({ viewport: { width: 1280, height: 800 } }, 0);
  const seen = await page.evaluate(() => new Promise(done => {
    const all = [], from = performance.now(), look = () => {
      const now = ['span', 'dates', 'hours', 'share'].map(id => document.getElementById(id).textContent).join(' ');
      if (all.at(-1)?.[1] !== now) all.push([Math.round(performance.now() - from), now]);
      performance.now() - from < 3000 ? requestAnimationFrame(look) : done(all);
    };
    look();
  }));
  console.log(seen.map(s => s.join(' ms  ')).join('\n'));
  is('opening', seen.map(s => s[1]).join(' | '), 'Monday 12 Oct 8.5 0% | Mon – Tue 12 – 13 Oct 16 50% | Mon – Wed 12 – 14 Oct 24.5 67% | Mon – Thu 12 – 15 Oct 31.3 75% | This week 12 – 18 Oct 37.5 60%');
  // mouse
  const box = await page.locator('.calendar').boundingBox(), day = await page.locator('.calendar > .days > .day').first().boundingBox();
  const x = n => day.x + (n - 0.5) * day.width, y = box.y + box.height * 0.6;
  await page.mouse.move(x(5), y); await page.mouse.down(); await page.mouse.move(x(2), y, { steps: 9 }); await page.mouse.up(); await page.waitForTimeout(900);
  is('drag the glass to Tuesday', await read(page), 'Mon – Tue 16 50% 2');
  await page.locator('.t-site').click(); await page.waitForTimeout(400);
  is('open on site while on Tuesday', (await open(page)) + ' ' + (await read(page)), 'o-site ' + WEEK);
  await page.locator('.t-start').click();
  is('touch it once more', await open(page), 'o-start');
  for (const [from, to] of [['t-week', 'o-week'], ['t-month', 'o-month'], ['t-year', 'o-year'], ['t-week', 'o-week'], ['t-year', 'o-year'], ['t-site', 'o-site'], ['t-month', 'o-month'], ['t-start', 'o-start']]) {
    await page.locator('.' + from).click();
    is('touch ' + from, await open(page), to);
  }
  await page.locator('.t-year').click(); await page.mouse.click(x(1), y); await page.waitForTimeout(1200);
  is('click Monday, what is open closes', (await open(page)) + ' ' + (await read(page)), 'o-start ' + MONDAY);
  // keys
  page = await start({ viewport: { width: 1280, height: 800 } });
  for (let i = 0; i < 3; i++) await page.keyboard.press('Tab'); // past the two links at the top
  if (out) await page.screenshot({ path: out + '/focus-glass.png' });
  is('focus on the glass', await page.evaluate(() => document.activeElement.id), 'hand');
  await page.keyboard.press('ArrowLeft'); await page.waitForTimeout(900);
  is('arrow left', await read(page), 'Mon – Thu 31.3 75% 4');
  is('spoken', await page.evaluate(() => document.activeElement.getAttribute('aria-valuetext')), 'Monday to Thursday: 31.3 of 36 hours, 75% on site');
  await page.keyboard.press('Tab'); await page.keyboard.press('ArrowDown'); await page.waitForTimeout(700);
  is('arrow down in the list', await open(page), 'o-week');
  if (out) await page.screenshot({ path: out + '/focus-list.png' });
  // finger
  page = await start({ viewport: { width: 390, height: 664 }, isMobile: true, hasTouch: true, deviceScaleFactor: 2 });
  const cdp = await page.context().newCDPSession(page), touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' ? [] : [{ x, y }] });
  const swipe = async (x0, y0, x1, y1) => { await touch('touchStart', x0, y0); for (let i = 1; i <= 12; i++) { await touch('touchMove', x0 + ((x1 - x0) * i) / 12, y0 + ((y1 - y0) * i) / 12); await page.waitForTimeout(16); } await touch('touchEnd'); await page.waitForTimeout(1000); };
  await swipe(325, 340, 130, 345);
  is('pull the glass to Tuesday', await read(page), 'Mon – Tue 16 50% 2');
  await page.touchscreen.tap(330, 340); await page.waitForTimeout(1200);
  is('tap Friday', await read(page), WEEK);
  await swipe(200, 400, 200, 200);
  is('swipe up on the calendar scrolls', await page.evaluate(() => scrollY > 100), true);
  is('and leaves the glass alone', await read(page), WEEK);
  await page.evaluate(() => scrollTo({ top: 480, behavior: 'instant' })); await page.locator('.t-month').tap(); await page.waitForTimeout(400);
  is('tap October', await open(page), 'o-month');
  // settings of the system
  for (const [name, options] of [['no-script', { javaScriptEnabled: false }], ['calm', { reducedMotion: 'reduce' }], ['contrast', { contrast: 'more' }], ['contrast-dark', { contrast: 'more', colorScheme: 'dark' }], ['opaque', {}]])
    for (const [w, h] of [[390, 844], [1280, 800]]) {
      page = await start({ viewport: { width: w, height: h }, deviceScaleFactor: 1.5, ...options }, 100);
      if (name === 'opaque') await (await page.context().newCDPSession(page)).send('Emulation.setEmulatedMedia', { features: [{ name: 'prefers-reduced-transparency', value: 'reduce' }] });
      if (name === 'calm') is('without motion the week stands at once', await read(page), WEEK);
      await page.waitForTimeout(name === 'calm' || name === 'no-script' ? 200 : 2800);
      if (out) await page.screenshot({ path: `${out}/${name}-${w}.png` });
    }
  // the cost of the movement on a slow machine
  page = await start({ viewport: { width: 1280, height: 800 }, deviceScaleFactor: 2 }, 50);
  await (await page.context().newCDPSession(page)).send('Emulation.setCPUThrottlingRate', { rate: 4 });
  const frames = await page.evaluate(() => new Promise(done => { const gaps = []; let last = performance.now(); const from = last; const f = now => { gaps.push(now - last); last = now; now - from < 2000 ? requestAnimationFrame(f) : done([gaps.length, Math.round(Math.max(...gaps.slice(5)))]); }; requestAnimationFrame(f); }));
  console.log(`processor four times slower: ${frames[0]} frames in 2 s, longest ${frames[1]} ms`);
  await browser.close();
  console.log(bad ? bad + ' findings' : 'no finding');
  process.exitCode = bad ? 1 : 0;
})();
