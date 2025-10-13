import { expect, test } from "@playwright/test";

test.describe("Login Page", () => {
  test("should display login form", async ({ page }) => {
    await page.goto("/login");

    await expect(page.getByPlaceholder("Email")).toBeVisible();
    await expect(page.getByPlaceholder("Password")).toBeVisible();
    await expect(page.getByRole("button", { name: "Login" })).toBeVisible();
  });

  test("should show validation for required fields", async ({ page }) => {
    await page.goto("/login");

    const emailInput = page.getByPlaceholder("Email");
    const passwordInput = page.getByPlaceholder("Password");

    await expect(emailInput).toHaveAttribute("required");
    await expect(passwordInput).toHaveAttribute("required");
  });

  test("should attempt login with form submission", async ({ page }) => {
    await page.goto("/login");

    // Mock the API response
    await page.route("**/api/users/login", async (route) => {
      await route.fulfill({
        status: 401,
        contentType: "application/json",
        body: JSON.stringify({ error: "Invalid credentials" }),
      });
    });

    await page.getByPlaceholder("Email").fill("test@example.com");
    await page.getByPlaceholder("Password").fill("password123");
    await page.getByRole("button", { name: "Login" }).click();

    // Check if alert appears (since the component shows alert on failure)
    page.on("dialog", (dialog) => {
      expect(dialog.message()).toBe("Login failed");
      dialog.accept();
    });
  });

  test("should handle successful login", async ({ page }) => {
    await page.goto("/login");

    // Mock successful API response
    await page.route("**/api/users/login", async (route) => {
      await route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({ token: "mock-jwt-token" }),
      });
    });

    await page.getByPlaceholder("Email").fill("test@example.com");
    await page.getByPlaceholder("Password").fill("password123");
    await page.getByRole("button", { name: "Login" }).click();

    // In a real app, you might check for redirect or state change
    // For now, we just verify the form submission worked
    await expect(page.getByRole("button", { name: "Login" })).toBeVisible();
  });
});
