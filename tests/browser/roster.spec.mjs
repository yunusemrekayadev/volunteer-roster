import AxeBuilder from '@axe-core/playwright';
import { expect, test } from '@playwright/test';

async function useDemo(page, name) {
  await page.goto('/en/sign-in');
  await page.getByRole('button', { name, exact: true }).click();
  await expect(page.getByRole('heading', { name: 'Volunteer schedule' })).toBeVisible();
}

test('desktop board supports live search, category filters, and keyboard navigation', async ({ page }) => {
  await useDemo(page, 'Explore as coordinator');
  await page.reload();
  await page.keyboard.press('Tab');
  await expect(page.getByRole('link', { name: 'Skip to main content' })).toBeFocused();
  await page.keyboard.press('Enter');
  await expect(page.getByRole('main')).toBeFocused();
  const audit = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa']).analyze();
  expect(audit.violations).toEqual([]);

  const search = page.getByRole('searchbox', { name: 'Search this page' });
  await search.fill('garden');
  await expect(page.getByRole('link', { name: 'Community garden morning' })).toBeVisible();
  await expect(page.getByRole('link', { name: 'Food pantry packing' })).toBeHidden();
  await search.fill('missing shift');
  await expect(page.getByRole('status')).toHaveText('No shifts match your search.');
  await page.evaluate(() => { window.rosterNavigationProbe = true; });
  await page.getByRole('link', { name: 'Food support', exact: true }).click();
  await expect(page.getByRole('link', { name: 'Food pantry packing' })).toBeVisible();
  await expect(page.getByRole('link', { name: 'Community garden morning' })).toBeHidden();
  expect(await page.evaluate(() => window.rosterNavigationProbe)).toBe(true);
});

test('mobile language switching preserves the current category', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await useDemo(page, 'Explore as Deniz');
  await page.getByRole('link', { name: 'Food support', exact: true }).click();
  const language = page.getByRole('link', { name: 'TR (Türkçe)', exact: true });
  await expect(language).toHaveAttribute('href', '/tr?category=food');
  await language.click();
  await expect(page.locator('html')).toHaveAttribute('lang', 'tr');
  await expect(page).toHaveURL(/\/tr\?category=food/);
  await expect(page.getByRole('heading', { name: 'Gönüllü vardiyaları' })).toBeVisible();
  await expect(page.getByRole('link', { name: 'Gıda kolisi hazırlama' })).toBeVisible();
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBe(390);
});

test('a cancelled confirmed spot promotes the next volunteer', async ({ browser, baseURL }) => {
  const coordinator = await browser.newPage({ baseURL });
  const deniz = await browser.newPage({ baseURL });
  const alex = await browser.newPage({ baseURL });
  try {
    await useDemo(coordinator, 'Explore as coordinator');
    await coordinator.getByRole('navigation', { name: 'Workspace' }).getByRole('link', { name: 'Create shift' }).click();
    const title = 'Browser test pantry ' + Date.now();
    const form = coordinator.getByRole('form', { name: 'Create shift' });
    const tomorrow = new Date(Date.now() + 86400000 * 2);
    const end = new Date(tomorrow.getTime() + 7200000);
    await form.getByLabel('Shift title', { exact: true }).fill(title);
    await form.getByLabel('Description', { exact: true }).fill('Pack groceries for neighbors.');
    await form.getByLabel('Location', { exact: true }).fill('Demo community hall');
    await form.getByLabel('Category').selectOption('food');
    await form.getByLabel('Volunteer capacity').fill('1');
    await form.getByLabel('Starts at').fill(tomorrow.toISOString().slice(0, 16));
    await form.getByLabel('Ends at').fill(end.toISOString().slice(0, 16));
    await form.getByRole('button', { name: 'Publish shift' }).click();
    await expect(coordinator.getByRole('heading', { name: title })).toBeVisible();
    const url = coordinator.url();

    await useDemo(deniz, 'Explore as Deniz');
    await deniz.goto(url);
    await deniz.getByRole('button', { name: 'Sign up for shift' }).click();
    await expect(deniz.getByRole('status')).toHaveText('Your place is confirmed.');

    await useDemo(alex, 'Explore as Alex');
    await alex.goto(url);
    await alex.getByRole('button', { name: 'Join waitlist' }).click();
    await expect(alex.getByRole('status')).toHaveText('You joined the waitlist.');
    await expect(alex.getByText('Waitlist position: 1')).toBeVisible();

    await deniz.getByRole('button', { name: 'Cancel my sign-up' }).click();
    await expect(deniz.getByRole('status')).toHaveText('Your sign-up was cancelled.');
    await alex.reload();
    await expect(alex.getByRole('region', { name: 'Sign-up' }).getByText('Confirmed', { exact: true })).toBeVisible();
    await alex.getByRole('link', { name: 'My shifts' }).click();
    await expect(alex.getByRole('link', { name: title })).toBeVisible();
  } finally {
    await Promise.all([coordinator.close(), deniz.close(), alex.close()]);
  }
});
