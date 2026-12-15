const { chromium } = require('playwright');
const src = 'https://tryhackme.com/badge/t/ddacf98db5a40882ba22761e8534fcc60d1f315ce8a54410246223dc6ff98dddbfec493507d415730031fb03429ce710?theme=dark';

(async () => {
  const browser = await chromium.launch({channel: 'chrome'});
  try {
    const page = await browser.newPage({deviceScaleFactor: 2});
    page.on('response', r => console.log(r.status(), r.request().resourceType(), new URL(r.url()).hostname));
    page.on('requestfailed', r => console.log(r.failure()));
    page.on('pageerror', e => console.log(e.message));
    await page.route('http://localhost:8080/', route => route.fulfill({contentType:'text/html', body:`<style>body{margin:0}#badge{display:inline-block;line-height:0}</style><div id="badge"><script src="${src}"></script></div>`}));
    await page.goto('http://localhost:8080/');
    await page.waitForTimeout(4000);
    console.log(await page.evaluate(() => document.body.innerHTML.slice(0, 550)));
    await page.evaluate(() => document.fonts.ready);
    const badge = page.locator('#badge');
    const size = await badge.boundingBox();
    console.log(size, await badge.evaluate(el => Array.from(el.children, c => c.tagName)));
    if (!size || size.width < 150 || size.height < 40 || size.height > 450 || size.width > 800)
      throw Error('Unexpected badge dimensions');
    await badge.screenshot({path:'assets/tryhackme.png', omitBackground:true});
  } finally {
    await browser.close();
  }
})();
