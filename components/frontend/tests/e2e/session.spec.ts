import { expect, test, type Page } from "@playwright/test"
import { storageState } from "./paths"

// The top bar has to follow the session as it is now, not as it was when the
// page was first loaded. Deleting the session cookie stands in for a session
// that expired while the page was open: from the server's side the two look
// the same. Read-only, so it holds on any stack.

test.describe("a session that ends while a page is open", () => {
  test.use({ storageState: storageState("alice") })

  async function endSessionOnDashboard(page: Page) {
    await page.goto("/dashboard")
    // The links only navigate in the app once Svelte has hydrated them.
    await page.waitForLoadState("networkidle")
    await expect(page.getByRole("button", { name: "Log out" })).toBeVisible()
    await page.context().clearCookies()
  }

  test("is noticed by the top bar on the next public page", async ({
    page,
  }) => {
    await endSessionOnDashboard(page)

    await page.getByRole("link", { name: "About this platform" }).click()

    await expect(page).toHaveURL(/\/about$/)
    await expect(page.getByRole("button", { name: "Log in" })).toBeVisible()
    await expect(page.getByRole("button", { name: "Log out" })).toHaveCount(0)
  })

  // AI Innovation Challenge 2026 is the hackathon alice organizes in the seed.
  test("is noticed by the top bar after a protected page bounces you", async ({
    page,
  }) => {
    await endSessionOnDashboard(page)

    await page
      .getByRole("link", { name: "AI Innovation Challenge 2026" })
      .first()
      .click()

    await expect(page).toHaveURL(/\/\?returnTo=/)
    await expect(page.getByRole("button", { name: "Log in" })).toBeVisible()
    await expect(page.getByRole("button", { name: "Log out" })).toHaveCount(0)
  })
})
