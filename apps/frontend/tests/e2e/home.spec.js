import { expect, test } from "@playwright/test";

test.describe("Home Page", () => {
  test("should display welcome message", async ({ page }) => {
    await page.goto("/");

    await expect(
      page.getByText("Welcome to the MERN Application Template")
    ).toBeVisible();
  });

  test("should have navigation links", async ({ page }) => {
    await page.goto("/");

    await expect(page.getByRole("link", { name: "Home" })).toBeVisible();
    await expect(page.getByRole("link", { name: "Login" })).toBeVisible();
  });

  test("should navigate to login page", async ({ page }) => {
    await page.goto("/");

    await page.getByRole("link", { name: "Login" }).click();

    await expect(page).toHaveURL("/login");
  });
});
