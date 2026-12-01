import { describe, it, expect } from "vitest"
import { listPublishedTeams, listVisibleTeams, teamsPublished } from "./teams"
import type { TeamServiceClient } from "$lib/server/grpc/generated/hackathon/team_service"
import { Capability } from "$lib/server/grpc/generated/hackathon/entities/capability"
import type { HackathonState } from "$lib/server/grpc/generated/hackathon/entities/hackathon_state"
import { ClientError, Status } from "nice-grpc-common"

/** A state with `View teams` switched as given and nothing else on. */
function viewTeams(enabled: boolean): HackathonState {
  return {
    capabilities: [{ capability: Capability.CAPABILITY_VIEW_TEAMS, enabled }],
  } as unknown as HackathonState
}

describe("teamsPublished", () => {
  it("is true while View teams is on", () => {
    expect(teamsPublished(viewTeams(true))).toBe(true)
  })

  it("is false while it is off", () => {
    expect(teamsPublished(viewTeams(false))).toBe(false)
  })

  // No state row: nothing can be switched on, so nothing is published.
  it("is false without a state", () => {
    expect(teamsPublished(undefined)).toBe(false)
  })
})

// The owner case is the one this exists for: an owner's `List` succeeds whatever
// the switch says, so the helper must not ask while the switch is off.
describe("listPublishedTeams", () => {
  it("returns undefined without asking while View teams is off", async () => {
    let asked = false
    const result = await listPublishedTeams(
      client(async () => {
        asked = true
        return { teams: [{ id: "t1" }] }
      }),
      { id: "h1", state: viewTeams(false) },
    )

    expect(result).toBeUndefined()
    expect(asked).toBe(false)
  })

  it("returns the teams while View teams is on", async () => {
    const teams = [{ id: "t1" }]
    expect(
      await listPublishedTeams(
        client(async () => ({ teams })),
        { id: "h1", state: viewTeams(true) },
      ),
    ).toEqual(teams)
  })

  // On, but this viewer's grant has not caught up: still "not published".
  it("returns undefined when the read is refused while on", async () => {
    expect(
      await listPublishedTeams(
        client(async () => {
          throw refusal(Status.PERMISSION_DENIED)
        }),
        { id: "h1", state: viewTeams(true) },
      ),
    ).toBeUndefined()
  })
})

/** A client whose `list` does whatever the test says. Nothing else is called. */
function client(list: () => unknown): TeamServiceClient {
  return { list } as unknown as TeamServiceClient
}

function refusal(code: Status) {
  return new ClientError("/hackathon.TeamService/List", code, "nope")
}

describe("listVisibleTeams", () => {
  it("returns the teams when the read is allowed", async () => {
    const teams = [{ id: "t1" }, { id: "t2" }]
    const result = await listVisibleTeams(
      client(async () => ({ teams })),
      "h1",
    )
    expect(result).toEqual(teams)
  })

  // The distinction the callers exist for: a page may say "nobody is on a team
  // yet" here, and may not say it below.
  it("returns an empty list when there are no teams", async () => {
    expect(
      await listVisibleTeams(
        client(async () => ({ teams: [] })),
        "h1",
      ),
    ).toEqual([])
  })

  it("returns undefined when assignments are not published", async () => {
    expect(
      await listVisibleTeams(
        client(async () => {
          throw refusal(Status.PERMISSION_DENIED)
        }),
        "h1",
      ),
    ).toBeUndefined()
  })

  // Everything else is a real problem and stays one. Swallowing it here would
  // hide it from all four callers at once, and each of them reports it.
  it.each([
    ["NotFound", Status.NOT_FOUND],
    ["Internal", Status.INTERNAL],
    ["Unavailable", Status.UNAVAILABLE],
  ])("rethrows %s", async (_name, code) => {
    await expect(
      listVisibleTeams(
        client(async () => {
          throw refusal(code)
        }),
        "h1",
      ),
    ).rejects.toThrow()
  })

  it("rethrows a non-gRPC failure", async () => {
    await expect(
      listVisibleTeams(
        client(async () => {
          throw new Error("socket closed")
        }),
        "h1",
      ),
    ).rejects.toThrow("socket closed")
  })
})
