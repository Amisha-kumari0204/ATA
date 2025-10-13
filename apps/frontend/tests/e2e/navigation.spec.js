import { expect, test } from "@playwright/test";

test.describe("Navigation", () => {
  test("should navigate between pages", async ({ page }) => {
    // Start at home page
    await page.goto("/");
    await expect(page).toHaveURL("/");

    // Navigate to login
    await page.getByRole("link", { name: "Login" }).click();
    await expect(page).toHaveURL("/login");

    // Navigate back to home
    await page.getByRole("link", { name: "Home" }).click();
    await expect(page).toHaveURL("/");
  });

  test("should maintain navigation state", async ({ page }) => {
    await page.goto("/login");

    // Check that navigation links are still present
    await expect(page.getByRole("link", { name: "Home" })).toBeVisible();
    await expect(page.getByRole("link", { name: "Login" })).toBeVisible();
  });
});
