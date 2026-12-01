import type { LayoutServerLoad } from "./$types"
import { requireGrpc } from "$lib/server/grpc/client"
import { Capability } from "$lib/server/grpc/generated/hackathon/entities/capability"
import { GlobalRole } from "$lib/server/grpc/generated/user/entities/global_role"
import {
  mayManagePhases,
  mayProposeProjects,
} from "$lib/server/hackathon/capabilities"
import { viewerMembership } from "$lib/server/hackathon/membership"
import { myProjects } from "$lib/server/hackathon/myProjects"
import { enabledCapabilities } from "$lib/server/hackathon/phaseForm"
import { listVisibleTeams } from "$lib/server/hackathon/teams"
import { currentAndNextPhase } from "$lib/utils/phase"
import { error } from "@sveltejs/kit"
import { ClientError, Status } from "nice-grpc-common"

export const load: LayoutServerLoad = async (event) => {
  const { hackathon, page, team } = requireGrpc(event.locals.grpc)
  const platformUserId = event.locals.platformUser?.id

  let result
  try {
    result = await hackathon.get({ hackathonId: event.params.id })
  } catch (e) {
    if (e instanceof ClientError && e.code === Status.PERMISSION_DENIED) {
      error(403, "You are not a confirmed member of this hackathon")
    }
    if (e instanceof ClientError && e.code === Status.NOT_FOUND) {
      error(404, "Hackathon not found")
    }
    throw e
  }

  if (!result.hackathon) {
    error(404, "Hackathon not found")
  }

  // Falls back to the owners edge rather than reading `members` directly: the
  // organiser who just created this hackathon has no participant row for `Get` to
  // report, and without the fallback every gate below — Manage Timeline, Pages,
  // Participants, project review, publishing results — hides itself from the
  // owner. See `viewerMembership` for what is and isn't synthesised.
  const myMembership = viewerMembership(
    result.hackathon.members,
    result.hackathon.owners,
    platformUserId,
    result.hackathon.createdAt,
  )

  // The sidebar lists this hackathon's content pages. A separate PageService.List
  // rather than reading result.hackathon.pages: List is the authoritative source
  // for what a viewer may see, while hackathon.get hands hidden pages to plain
  // members too.
  //
  // `visible` is carried through rather than assumed: List only filters
  // `visible: false` out for callers *without* `page:write`
  // (`page_service.go:31`), so an organiser's list mixes hidden pages in with
  // published ones and the sidebar has to be able to tell them apart. For a
  // participant every entry here is visible by construction.
  //
  // A failure here degrades the nav to its fixed entries rather than failing this
  // load and blanking the hackathon — the content area is the part that has to
  // report a real error, and hackathon.get above already did if there was one.
  let hackathonPages: { id: string; title: string; visible: boolean }[] = []
  try {
    const { pages } = await page.list({ hackathonId: event.params.id })
    hackathonPages = pages.map((p) => ({
      id: p.id,
      title: p.title,
      visible: p.visible,
    }))
  } catch (err) {
    event.locals.logger.warn(
      { err },
      "LAYOUT: page list failed, rendering the hackathon nav without content pages",
    )
  }

  // Whether the participant Teams entry is in the nav at all — see `memberNav`,
  // which offers it only once teams exist. Only the count leaves this load: the
  // teams page fetches its own rows, so no other page in the subtree pays for a
  // payload it does not render.
  //
  // TODO(backend: hackathon-team-count): this is a whole `TeamService.List`
  // — every team with its full member roster — asked on *every* page in the
  // hackathon subtree, to answer one boolean. `Hackathon.Get` already returns
  // tracks, projects, pages and phases but carries neither teams nor a team
  // count, and there is no cheaper existence check. Drop this call and read the
  // count off `hackathon.get` once it is there.
  //
  // Gated on `CAPABILITY_VIEW_TEAMS` before asking at all, because the member
  // nav shows everyone — owner included — what a participant sees. The
  // permission alone cannot say that: a participant holds `team:read` only while
  // the capability is on, but an owner holds it unconditionally, so an owner's
  // list came back full and offered Teams before assignments were published.
  // Off, both counts stay zero for every viewer, and no call is made.
  //
  // With the capability on, `listVisibleTeams` can still answer `undefined` —
  // a participant whose grant has not caught up — and that is the entry being
  // withheld, not a failure to log about on every request in the subtree. A
  // genuine failure still degrades to no entry rather than no hackathon, and
  // still says so: the alternative offers a link whose page would fail the same
  // way.
  //
  // The viewer's own teams come off the same list, for the Our submission
  // entry, so that entry costs no call of its own — and follows the same gate.
  //
  // Resolved here rather than in the sidebar because `enabledCapabilities` reads
  // generated types and is server-only. Besides Teams, it decides whether the
  // participant Voting entry is in the nav at all — see `memberNav`.
  const caps = enabledCapabilities(result.hackathon.state)
  let teamCount = 0
  let myTeamCount = 0
  if (caps.includes(Capability.CAPABILITY_VIEW_TEAMS)) {
    try {
      const teams = (await listVisibleTeams(team, event.params.id)) ?? []
      teamCount = teams.length
      myTeamCount = teams.filter((t) =>
        t.members.some((m) => m.id === platformUserId),
      ).length
    } catch (err) {
      event.locals.logger.warn(
        { err },
        "LAYOUT: team list failed, rendering the hackathon nav without the Teams entry",
      )
    }
  }

  const votingEnabled = caps.includes(Capability.CAPABILITY_VOTE)
  // Its own switch, not implied by voting — an organiser closes voting, checks
  // the tally, then publishes.
  const resultsVisible = caps.includes(Capability.CAPABILITY_VIEW_RESULTS)
  // Whether this viewer may propose a project right now. Opens the sidebar's My
  // projects entry before a first proposal, because that page is where the
  // Propose button lives — and read by the projects pages, so the button, the
  // entry and the Projects header link agree. See `mayProposeProjects`.
  const proposalsOpen = mayProposeProjects(
    myMembership ?? undefined,
    caps.includes(Capability.CAPABILITY_PROPOSE_PROJECTS),
  )

  const isAdmin = (event.locals.platformUser?.roles ?? []).includes(
    GlobalRole.GLOBAL_ROLE_ADMIN,
  )

  // Computed once for the whole subtree rather than per page: the overview's
  // state card, the layout's organiser banner and the sidebar's Manage Timeline
  // badge all read it, and three surfaces deriving "is anything misconfigured"
  // separately is three chances for them to disagree.
  //
  // `currentPhaseId` is the empty string when nothing is declared, which
  // `currentAndNextPhase` reads as "fall back to the dates" — the same
  // precedence `resolvePhaseStatus` applies on the timeline.
  const currentPhaseId = result.hackathon.state?.currentPhaseId ?? ""
  const { current, next, declared } = currentAndNextPhase(
    result.hackathon.phases,
    currentPhaseId || undefined,
  )

  const hackathonState = {
    enabled: caps,
    // No state row means `SetCapabilities` answers NotFound and nothing can be
    // switched on at all — a data gap rather than a configuration, and the one
    // thing worth telling an organiser before anything else.
    hasState: result.hackathon.state !== undefined,
    // Whether "now" is an organiser's declaration or just the calendar. The card
    // labels the two differently; nothing else depends on it.
    declared,
    currentPhase: current
      ? {
          id: current.id,
          name: current.name,
          description: current.description ?? "",
          startsAt: current.startsAt,
          endsAt: current.endsAt,
        }
      : null,
    nextPhase: next
      ? {
          id: next.id,
          name: next.name,
          startsAt: next.startsAt,
          endsAt: next.endsAt,
        }
      : null,
    // Owner-or-admin, the same gate `manageNav` and the manage routes apply.
    // Decides who sees the banner and the organiser voice on the card; it offers
    // no action of its own, so nothing here needs the backend to agree.
    canManage: mayManagePhases(myMembership ?? undefined, isAdmin),
  }

  return {
    hackathon: result.hackathon,
    myMembership,
    hackathonPages,
    votingEnabled,
    resultsVisible,
    teamCount,
    // Gates the sidebar's My projects entry. Counted off the projects `Get`
    // already returned, so it costs no call.
    myProjectCount: myProjects(result.hackathon, platformUserId).length,
    proposalsOpen,
    myTeamCount,
    hackathonState,
  }
}
