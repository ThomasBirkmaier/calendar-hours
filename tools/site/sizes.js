// Looks at both pages in many sizes: node tools/site/sizes.js
// Nothing wider than the window, no title wider than its day (below 340 px a long one ends in three points), the hairlines of calendar and app in one line, places for the finger large enough, weight of the first view.
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path'), here = path.resolve(__dirname, '../../site');
const SIZES = [[320, 640], [360, 640], [375, 667], [390, 664], [390, 844], [430, 932], [600, 900], [820, 1180], [844, 390], [999, 700], [1000, 700], [1024, 768], [1180, 820], [1280, 640], [1280, 800], [1366, 768], [1440, 900], [1512, 860], [1728, 1080], [2000, 1100], [2560, 1300]];
const look = () => {
  const out = [], root = document.documentElement, box = s => document.querySelector(s)?.getBoundingClientRect();
  const inside = (a, b) => a.left >= b.left - 1 && a.right <= b.right + 1;
  if (root.scrollWidth > innerWidth) out.push('page is ' + root.scrollWidth + ' wide');
  for (const e of document.querySelectorAll('h1,h2,p,li,dd,dt,label b,label span,footer>*')) {
    if (e.closest('.live,.over,.fly,.clock,.hidden') || !e.checkVisibility({ visibilityProperty: true })) continue;
    const range = document.createRange(); range.selectNodeContents(e);
    if ([...range.getClientRects()].some(r => r.width && (r.left < 0 || r.right > innerWidth + 1))) out.push('outside the window: ' + e.textContent.slice(0, 30));
  }
  const names = [...document.querySelectorAll('.calendar > .days .ev')].map(e => { const r = document.createRange(); r.selectNodeContents(e); return [e, r.getBoundingClientRect()]; });
  for (const [e, r] of names) if (innerWidth > 340 && !inside(r, e.parentElement.getBoundingClientRect())) out.push('title wider than its day: ' + e.textContent);
  const small = [...document.querySelectorAll('.numbers label b')].map(e => e.parentElement.getBoundingClientRect().height || e.getBoundingClientRect().height);
  if (small.some(h => h < 43)) out.push('names lower than 43: ' + Math.min(...small).toFixed(0));
  const lead = box('.sheet .lead'), week = box('.week'), app = box('.app');
  if (week && innerWidth >= 1000 && week.top - lead.bottom < 11) out.push(`only ${(week.top - lead.bottom).toFixed(0)} between lead and hairline`);
  const meet = week && innerWidth >= 1000 ? week.top - app.top - (app.width / 440) * 242.67 : 0;
  if (Math.abs(meet) > 0.6) out.push(`the hairline misses that of the app by ${meet.toFixed(1)}`);
  if (week && innerWidth >= 1000 && app.bottom > innerHeight + 1) out.push(`note: ${(app.bottom - innerHeight).toFixed(0)} of the app below the window`);
  return [out, root.scrollHeight, week && `strip ends at ${((app.top + (app.width / 440) * 780) / innerHeight).toFixed(2)}, week line at ${((app.top + (app.width / 440) * 187) / innerHeight).toFixed(2)} of the window`];
};
(async () => {
  const browser = await chromium.launch();
  let bad = 0;
  for (const file of ['index.html', 'privacy.html'])
    for (const [width, height] of SIZES) {
      const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 2, reducedMotion: 'reduce' }), loaded = new Set();
      page.on('request', r => loaded.add(r.url()));
      await page.goto('file://' + here + '/' + file);
      await page.waitForTimeout(400);
      const first = [...loaded].reduce((sum, url) => sum + fs.statSync(new URL(url).pathname).size, 0), [out, long, view] = await page.evaluate(look);
      bad += out.filter(one => !one.startsWith('note:')).length;
      console.log(`${file} ${width} x ${height}: ${(long / height).toFixed(1)} windows, ${(first / 1000).toFixed(0)} kB at the start, ${view ?? ''} ${out.length ? '  >> ' + out.join(' | ') : ''}`);
      await page.close();
    }
  await browser.close();
  console.log(bad ? bad + ' findings' : 'no finding');
  process.exitCode = bad ? 1 : 0;
})();
