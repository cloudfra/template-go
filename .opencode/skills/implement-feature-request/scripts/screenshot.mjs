// Capture a page screenshot for a pull request description.
// Usage: node screenshot.mjs <url> <out.png> [--full-page]
//
// Uses the Playwright the repo's toolchain already downloads (see
// javascript.mk in projects from cloudfra/template-go). If the import
// does not resolve, point NODE_PATH at the toolchain copy, e.g.
//   NODE_PATH=build/toolchain/linux-x86_64/playwright-*/node/node_modules \
//     node screenshot.mjs http://localhost:8080/ after.png
import { chromium } from 'playwright';

const [url, out, ...flags] = process.argv.slice(2);
if (!url || !out) {
  console.error('usage: node screenshot.mjs <url> <out.png> [--full-page]');
  process.exit(1);
}

const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1280, height: 800 } });
await page.goto(url, { waitUntil: 'networkidle' });
await page.screenshot({ path: out, fullPage: flags.includes('--full-page') });
await browser.close();
console.log(out);
