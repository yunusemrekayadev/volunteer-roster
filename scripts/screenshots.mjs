import { mkdir } from 'node:fs/promises';
import { chromium } from 'playwright';

const baseURL = process.env.ROSTER_TEST_URL ?? 'http://127.0.0.1:4195';
const root = 'docs/screenshots/';
const browser = await chromium.launch();
await mkdir(root, { recursive: true });

async function screenshot(page, name) {
  await page.evaluate(async () => {
    await document.fonts.ready;
    await Promise.all([...document.images].map((image) => image.decode()));
  });
  await page.screenshot({ path: root + name + '.png', fullPage: true, animations: 'disabled' });
}

try {
  const desktop = await browser.newPage({ baseURL, viewport: { width: 1440, height: 1060 } });
  await desktop.goto('/en/sign-in');
  await desktop.getByRole('button', { name: 'Explore as coordinator' }).click();
  await desktop.getByRole('searchbox').waitFor();
  await screenshot(desktop, 'board-en');
  await desktop.getByRole('link', { name: 'Food pantry packing' }).click();
  await desktop.getByRole('heading', { name: 'Volunteer roster' }).waitFor();
  await screenshot(desktop, 'shift-en');

  const mobile = await browser.newPage({ baseURL, viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });
  await mobile.goto('/tr/sign-in');
  await mobile.getByRole('button', { name: 'Deniz olarak keşfet' }).click();
  await mobile.getByRole('searchbox').waitFor();
  await screenshot(mobile, 'board-tr-mobile');
} finally {
  await browser.close();
}
