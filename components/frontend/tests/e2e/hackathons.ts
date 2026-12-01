import { test as base } from "@playwright/test"
import { storageState } from "./paths"

export { expect } from "@playwright/test"

/**
 * The seeded hackathons the tests visit, under the labels the seed's README
 * gives them — see "Hackathons at a glance" in
 * components/backend/cmd/seed/README.md.
 */
export const seeded = {
  H1: "AI Innovation Challenge 2026",
  H3: "Internal Product Sprint",
  H6: "Open Science Hackathon 2026",
} as const
export type Seeded = keyof typeof seeded

/**
 * `test`, plus `hackathonId`, which turns a seeded hackathon into its id.
 *
 * The ids are new on every seed, so they are looked up by name, once per
 * worker. The lookup reads the admin's list of every hackathon, the one page
 * that shows private ones to someone who takes part in none.
 */
export const test = base.extend<
  object,
  { hackathonId: (hackathon: Seeded) => string }
>({
  hackathonId: [
    async ({ browser }, use) => {
      const context = await browser.newContext({
        storageState: storageState("hackagon-admin"),
      })
      const page = await context.newPage()
      await page.goto("/manage/hackathons")

      const ids = {} as Record<Seeded, string>
      for (const [key, name] of Object.entries(seeded) as [Seeded, string][]) {
        const href = await page
          .getByRole("link", { name, exact: true })
          .first()
          .getAttribute("href")
        // Relative (`./my/hackathon/…`) as served, absolute once hydrated.
        const id = href?.match(/\/my\/hackathon\/([^/]+)\//)?.[1]
        if (!id) {
          throw new Error(
            `No hackathon named "${name}" on /manage/hackathons. Seed the stack: just db::seed`,
          )
        }
        ids[key] = id
      }
      await context.close()

      await use((hackathon) => ids[hackathon])
    },
    { scope: "worker" },
  ],
})
