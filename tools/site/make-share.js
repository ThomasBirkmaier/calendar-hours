// The picture for links to the page, 1200 x 630, taken from the page itself: node tools/site/make-share.js (needs Playwright)
const { chromium } = require('playwright');
const here = require('path').resolve(__dirname, '../../site');
const CSS = ':root{--u:.765px!important;--top:26px!important;--side:56px!important}body{overflow:hidden}.top a,.hint{visibility:hidden}.lead{display:none}.top{height:44px!important}.title{padding-top:14px!important}.name{font-size:26px!important;gap:14px!important}.name img{width:44px!important;height:44px!important}h1{font-size:48px!important}.key{font-size:16px!important}';
(async () => {
  const browser = await chromium.launch(), page = await browser.newPage({ viewport: { width: 1200, height: 630 }, colorScheme: 'light', reducedMotion: 'reduce' });
  await page.goto('file://' + here + '/index.html');
  await page.addStyleTag({ content: CSS });
  await page.waitForTimeout(700);
  await page.screenshot({ path: here + '/pictures/share.png' });
  await browser.close();
})();
