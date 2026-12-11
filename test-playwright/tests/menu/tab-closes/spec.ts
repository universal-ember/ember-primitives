import { expect, test } from '@playwright/test';

import { visitScenario } from '#tests/helpers.ts';

test('Tab closes the menu and moves focus out of it', async ({ page }) => {
  await visitScenario(page, 'menu/tab-closes');

  await page.locator('#menu-trigger').click();
  await expect(page.getByRole('menuitem', { name: 'One' })).toBeFocused();

  await page.keyboard.press('Tab');

  await expect(page.locator('#menu-content')).toHaveCount(0);
  await expect(page.locator('#after')).toBeFocused();
});

test('Shift+Tab closes the menu and moves focus out of it', async ({ page }) => {
  await visitScenario(page, 'menu/tab-closes');

  await page.locator('#menu-trigger').click();
  await expect(page.getByRole('menuitem', { name: 'One' })).toBeFocused();

  await page.keyboard.press('Shift+Tab');

  await expect(page.locator('#menu-content')).toHaveCount(0);
  await expect(page.locator('#menu-trigger')).toBeFocused();
});

test('A click on the trigger still closes the open menu', async ({ page }) => {
  await visitScenario(page, 'menu/tab-closes');

  await page.locator('#menu-trigger').click();
  await expect(page.getByRole('menuitem', { name: 'One' })).toBeFocused();

  await page.locator('#menu-trigger').click();

  await expect(page.locator('#menu-content')).toHaveCount(0);
});
