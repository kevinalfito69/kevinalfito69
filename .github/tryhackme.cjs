const { chromium } = require('playwright');
const src = 'https://tryhackme.com/badge/t/ddacf98db5a40882ba22761e8534fcc60d1f315ce8a54410246223dc6ff98dddbfec493507d415730031fb03429ce710?theme=dark';

(async () => {
  const browser = await chromium.launch({channel:'chrome'});
  try {
    const page = await browser.newPage({deviceScaleFactor:2});
    await page.route('http://localhost:8080/', route => route.fulfill({
      contentType:'text/html',
      body:`<style>body{margin:0}#badge{display:inline-block;line-height:0}</style><div id="badge"><script src="${src}"></script></div>`
    }));
    await page.goto('http://localhost:8080/', {timeout:20000});
    const badge = page.locator('#badge');
    await badge.locator('iframe, img, svg').first().waitFor({timeout:8000});
    await page.waitForLoadState('networkidle');
    const size = await badge.boundingBox();
    if (!size || size.width < 150 || size.height < 40 || size.height > 450 || size.width > 800)
      throw Error('Unexpected badge dimensions');
    await badge.screenshot({path:'assets/tryhackme.png', omitBackground:true});
  } finally {
    await browser.close();
  }
})();
