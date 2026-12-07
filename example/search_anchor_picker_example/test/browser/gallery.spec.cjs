const { test, expect } = require('playwright/test');

test.beforeEach(async ({ page }) => {
  await page.goto('/');
  // Flutter exposes the accessibility tree after this user opt-in.
  await page.locator('flt-semantics-placeholder').evaluate(button => button.click());
});

test('activate a checked chip, close, and delete only the named person', async ({ page }) => {
  const card = page.getByRole('group', { name: 'Close save, multi onClose', exact: true });
  const ada = card.getByRole('checkbox', { name: 'Ada Lovelace' });
  const grace = card.getByRole('checkbox', { name: 'Grace Hopper' });
  await expect(ada).toBeChecked();
  await expect(grace).toBeChecked();
  await ada.dispatchEvent('click');
  const back = page.getByRole('button', { name: 'Back', exact: true });
  await expect(back).toBeVisible();
  await back.dispatchEvent('click');
  await expect(back).toHaveCount(0);
  await expect(ada).toBeChecked();
  await card.getByRole('button', { name: 'Delete Ada Lovelace' }).dispatchEvent('click');
  await expect(ada).toHaveCount(0);
  await expect(grace).toBeChecked();
  await expect(back).toHaveCount(0);
});

test('search a server page, select a result and save it alongside an off-page chip', async ({ page }) => {
  const card = page.getByRole('group', { name: /^Server search, default search field onClose/ });
  const chip = name => card.getByRole('checkbox', { name, exact: true });
  const linus = 'Linus Torvalds';
  await expect(chip('Ada Lovelace')).toBeChecked();
  await expect(chip(linus)).toHaveCount(0);
  await card.getByRole('button', { name: 'Add', exact: true }).dispatchEvent('click');
  const search = page.getByRole('searchbox', { name: 'Search people' });
  await expect(search).toBeVisible();
  await search.fill('kernel');
  await expect(card).toHaveAccessibleName(/GET \/people\?q=kernel/);
  const result = page.getByRole('checkbox', { name: linus, exact: true }).last();
  await expect(result).not.toBeChecked();
  await result.dispatchEvent('click');
  await expect(result).toBeChecked();
  await expect(chip(linus)).toHaveCount(0);
  await page.getByRole('button', { name: 'Back', exact: true }).dispatchEvent('click');
  await expect(search).toHaveCount(0);
  await expect(chip('Ada Lovelace')).toBeChecked();
  await expect(chip(linus)).toBeChecked();
});
