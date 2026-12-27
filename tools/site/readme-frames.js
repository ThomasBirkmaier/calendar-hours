// What README.md shows, taken from the homepage: its glass while it runs over the week, and the app with a number open.
// node tools/site/readme-frames.js <empty folder> (needs Playwright). readme-pictures.py makes the pictures from them.
const { chromium } = require('playwright');
const { mkdirSync } = require('fs');
const site = 'file://' + require('path').resolve(__dirname, '../../site/index.html'), out = process.argv[2], RATE = 30;
const WEEK = {
  wide: { width: 1200, height: 620, dots: 1.5, css: ':root{--u:.765px!important;--top:26px!important;--side:44px!important}.title{padding-top:34px!important}h1{font-size:50px!important;margin:0!important}.key{font-size:16px!important}' },
  narrow: { width: 440, height: 764, dots: 2, css: '.title{padding-top:20px!important}' },
};
const BARE = 'body{overflow:hidden}.top,.hint,.lead{display:none!important}';
const NUMBERS = { wide: { width: 1200, height: 600, dots: 1.5, columns: 4, side: 44, gap: 28, text: 54 }, narrow: { width: 440, height: 970, dots: 2, columns: 2, side: 16, gap: 18, text: 74 } };
const OPEN = {
  week: ['Week', 'Each day with its events and\u00a0hours'],
  'on-site': ['On site', 'Days on site, days\u00a0off\u00a0included'],
  month: ['Month', 'Its weeks. Red is the\u00a0target\u00a0today'],
  year: ['Year', 'Every week, and hours by\u00a0month'],
};

// The way of the glass: from the week that is read back to Monday, and once more over all five days.
const back = v => 5 - 4 * v * v * (3 - 2 * v), run = v => 1 + 4 * (v < 0.8 ? v / 0.9 : 1 - (1 - v) ** 2 / 0.36);
const way = (seconds, at) => Array.from({ length: Math.round(seconds * RATE) }, (_, i) => at((i + 1) / Math.round(seconds * RATE)));
const PLACES = [5, ...way(0.8, back), ...way(2.6, run)];

// With "reduce motion" the page puts the glass at once where the slider says. What else moves on it goes on by one frame.
const show = (page, at) => page.evaluate(([at, ms]) => new Promise(done => {
  const hand = document.querySelector('#hand');
  [hand.step, hand.value] = ['any', at];
  hand.dispatchEvent(new Event('input'));
  requestAnimationFrame(() => requestAnimationFrame(() => {
    for (const one of document.getAnimations()) {
      one.pause();
      one.gone = (one.gone ?? 0) + ms;
      if (one.gone < one.effect.getComputedTiming().endTime) one.currentTime = one.gone;
      else one.finish();
    }
    done();
  }));
}), [at, 1000 / RATE]);

async function week(page, folder, { css }) {
  await page.addStyleTag({ content: BARE + css });
  await page.waitForTimeout(500);
  for (const [i, at] of PLACES.entries()) {
    await show(page, at);
    await page.screenshot({ path: `${folder}/${String(i).padStart(3, '0')}.png` });
  }
}

async function numbers(page, folder, { columns, side, gap, text }) {
  const look = folder.split('-').at(-1), file = name => `pictures/${name === 'on-site' ? name : name + '-open'}-${look}.webp`;
  const apps = Object.entries(OPEN).map(([name, [title, says]]) => `<figure><figcaption><b>${title}</b>${says}</figcaption><img src="${file(name)}" alt=""></figure>`);
  await page.evaluate(html => (document.body.innerHTML = html), `<div>${apps.join('')}</div>`);
  await page.addStyleTag({ content: `body>div{display:grid;grid-template-columns:repeat(${columns},1fr);gap:22px ${gap}px;padding:22px ${side}px}figcaption{height:${text}px;font-size:15px;line-height:20px;color:var(--soft)}
    figcaption b{display:block;font-size:18px;line-height:24px;font-weight:600;color:var(--ink)}figure img{border-radius:6.8%/3.5%;box-shadow:0 0 0 var(--hair) var(--edge)}` });
  await page.waitForLoadState('networkidle');
  await page.screenshot({ path: `${folder}/000.png` });
}

(async () => {
  const browser = await chromium.launch(), jobs = [];
  for (const [name, draw, forms] of [['week', week, WEEK], ['numbers', numbers, NUMBERS]])
    for (const [form, { width, height, dots, ...how }] of Object.entries(forms))
      for (const look of ['light', 'dark']) jobs.push(async () => {
        const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: dots, colorScheme: look, reducedMotion: 'reduce' });
        const folder = `${out}/${name}-${form}-${look}`;
        mkdirSync(folder);
        await page.goto(site);
        await draw(page, folder, how);
      });
  await Promise.all(jobs.map(job => job()));
  await browser.close();
})();
