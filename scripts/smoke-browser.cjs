const assert = require('node:assert/strict');
const { chromium } = require('/usr/local/lib/node_modules/@playwright/test');

(async () => {
  const browser = await chromium.launch({ headless: true });
  try {
    const page = await browser.newPage();
    await page.setContent('<title>Smoke test</title><button>Ready</button>');
    assert.equal(await page.title(), 'Smoke test');
    await page.getByRole('button', { name: 'Ready' }).click();
    console.log('PASS: headless Chromium launched and interacted with a page as non-root.');
  } finally {
    await browser.close();
  }
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
