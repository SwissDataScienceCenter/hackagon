import { expect, test } from "./hackathons"
import { storageState } from "./paths"

// Who may open what: a private hackathon, a hackathon's organizer pages, the
// platform's admin pages. The backend decides every one of these; the tests
// check that the browser ends up where that decision says.
//
// Read-only, like smoke.spec.ts, and on facts a clicked-through local stack
// keeps: nobody can join H3 (private, past, no invitation), and bob, alice and
// hackagon-admin keep their roles in H1 and H6.

test.describe("signed out", () => {
  test("a private hackathon has no public page", async ({
    page,
    hackathonId,
  }) => {
    const response = await page.goto(`/hackathon/${hackathonId("H3")}`)

    expect(response?.status()).toBe(404)
    await expect(page.getByText("Hackathon not found")).toBeVisible()
  })

  test("a public hackathon's page counts its participants but does not name them", async ({
    page,
    hackathonId,
  }) => {
    await page.goto(`/hackathon/${hackathonId("H1")}`)

    await expect(page.getByText(/\d+ participants?\b/)).toBeVisible()
    // bob and alice both take part in H1.
    await expect(page.getByText("Bob Henderson")).toHaveCount(0)
    await expect(page.getByText("Alice Wonderland")).toHaveCount(0)
  })
})

test.describe("bob, a participant", () => {
  test.use({ storageState: storageState("bob") })

  test("is refused a private hackathon he is not in, by its address", async ({
    page,
    hackathonId,
  }) => {
    const response = await page.goto(
      `/my/hackathon/${hackathonId("H3")}/overview`,
    )

    expect(response?.status()).toBe(403)
    await expect(
      page.getByText("You are not a confirmed member of this hackathon"),
    ).toBeVisible()
  })

  test("is offered the participant pages but no organizer pages", async ({
    page,
    hackathonId,
  }) => {
    await page.goto(`/my/hackathon/${hackathonId("H1")}/overview`)

    const sidebar = page.locator("aside")
    await expect(
      sidebar.getByRole("link", { name: "Projects", exact: true }),
    ).toBeVisible()
    await expect(sidebar.getByRole("link", { name: /^Manage / })).toHaveCount(0)
    await expect(sidebar.getByRole("link", { name: "Settings" })).toHaveCount(0)
  })

  test("is refused an organizer page, by its address", async ({
    page,
    hackathonId,
  }) => {
    const response = await page.goto(
      `/my/hackathon/${hackathonId("H1")}/participants/manage`,
    )

    expect(response?.status()).toBe(403)
    await expect(
      page.getByText("Only the hackathon organizer can manage participants"),
    ).toBeVisible()
  })

  test("is refused the platform's user list", async ({ page }) => {
    const response = await page.goto("/manage/users")

    expect(response?.status()).toBe(403)
  })
})

test.describe("alice, an organizer", () => {
  test.use({ storageState: storageState("alice") })

  test("is offered the organizer pages of a hackathon she runs", async ({
    page,
    hackathonId,
  }) => {
    await page.goto(`/my/hackathon/${hackathonId("H1")}/overview`)

    const sidebar = page.locator("aside")
    for (const name of [
      "Settings",
      "Manage Participants",
      "Manage Projects",
      "Manage Teams",
      "Manage Voting",
    ]) {
      await expect(sidebar.getByRole("link", { name })).toBeVisible()
    }
  })

  // Organizer is a role in a hackathon, not on the platform.
  test("is refused the platform's user list", async ({ page }) => {
    const response = await page.goto("/manage/users")

    expect(response?.status()).toBe(403)
  })
})

test.describe("hackagon-admin, the global admin", () => {
  test.use({ storageState: storageState("hackagon-admin") })

  test("sees every hackathon, the private ones included", async ({ page }) => {
    await page.goto("/manage/hackathons")

    await expect(
      page.getByRole("link", { name: "Internal Product Sprint", exact: true }),
    ).toBeVisible()
    await expect(
      page.getByRole("link", { name: "Partner Data Sprint 2026", exact: true }),
    ).toBeVisible()
  })

  // He takes part in no seeded hackathon he did not create, so this is the
  // admin role at work, not membership.
  test("opens a hackathon he does not take part in, with its organizer pages", async ({
    page,
    hackathonId,
  }) => {
    const response = await page.goto(
      `/my/hackathon/${hackathonId("H6")}/overview`,
    )

    expect(response?.status()).toBe(200)
    await expect(
      page.locator("aside").getByRole("link", { name: "Manage Participants" }),
    ).toBeVisible()
  })

  test("opens the platform's user list", async ({ page }) => {
    const response = await page.goto("/manage/users")

    expect(response?.status()).toBe(200)
  })
})
