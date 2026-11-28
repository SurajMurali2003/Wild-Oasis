import { test, expect } from '@playwright/test';

test('login form keeps the email the user enters', async ({ page }) => {
  await page.goto('/login');

  const email = page.locator('#email');
  await email.fill('learner@example.com');

  await expect(email).toHaveValue('learner@example.com');
});