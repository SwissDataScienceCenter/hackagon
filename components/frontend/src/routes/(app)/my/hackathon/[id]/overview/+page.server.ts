import type { PageServerLoad } from "./$types"
import { requireGrpc } from "$lib/server/grpc/client"
import { Capability } from "$lib/server/grpc/generated/hackathon/entities/capability"
import { ProjectStatus } from "$lib/server/grpc/generated/hackathon/entities/project_status"
import { listPublishedTeams } from "$lib/server/hackathon/teams"
import { mayPreferProjects } from "$lib/server/hackathon/capabilities"
import { projectStatusLabel } from "$lib/utils/projectStatus"
import { GlobalRole } from "$lib/server/grpc/generated/user/entities/global_role"
import type { MyProgress } from "$lib/navigation/nextSteps"

export const load: PageServerLoad = async (event) => {
  const { hackathon, myMembership, hackathonState, myProjectCount } =
    await event.parent()
  const { team, project: projectClient } = requireGrpc(event.locals.grpc)
  const platformUserId = event.locals.platformUser?.id

  // Approved only, so this page's counts agree with what the projects page
  // actually lists. Counting pending proposals here would make the two disagree,
  // and a proposal waiting is an organiser's business — Manage Hackathon badges
  // that count onto the tile that clears it.
  const approved = hackathon.projects.filter(
    (p) => p.status === ProjectStatus.PROJECT_STATUS_APPROVED,
  )

  const trackCounts = hackathon.tracks.map((t) => ({
    id: t.id,
    name: t.name,
    count: approved.filter((p) => p.trackId === t.id).length,
  }))

  // `listPublishedTeams` rather than `team.list` directly. `TeamService.List`
  // requires `team:read`, and a member holds that only while
  // `CAPABILITY_VIEW_TEAMS` is switched on — off in every hackathon until an
  // organiser publishes assignments, which is the steady state of a newly
  // created one. A bare call turned that refusal into a 500 on the first page a
  // member lands on. An owner holds the grant unconditionally, so going by the
  // switch is also what keeps this page what a participant sees: "not
  // published", not "you are not on a team yet".
  //
  // `undefined` (not published) is kept distinct from `[]` (published, nobody
  // assigned): the card must not tell someone they are on no team when it has
  // simply not been told.
  const visibleTeams = await listPublishedTeams(team, hackathon)
  const teams = visibleTeams ?? []

  // The first team the viewer is on. Nothing stops a participant from being on
  // more than one, but ParticipationCard has room for a single team — the
  // submissions page is where every team of theirs shows up.
  const myTeam = teams.find((t) =>
    t.members.some((m) => m.id === platformUserId),
  )

  const project = myTeam
    ? hackathon.projects.find((p) => p.id === myTeam.projectId)
    : undefined
  const track = project
    ? hackathon.tracks.find((t) => t.id === project.trackId)
    : undefined

  // Whether the submission nudge on the participation card is an action or a
  // statement of fact. The card must not offer a button into a capability that is
  // switched off: `CreateSubmission` would refuse it.
  const canSubmit = hackathonState.enabled.includes(
    Capability.CAPABILITY_CREATE_PROJECT_SUBMISSIONS,
  )

  // How many projects the viewer marked as preferred, for the "Your next
  // steps" row. Asked only when that row is shown: the capability is on and the
  // card speaks to a participant — an organiser's card keeps the hackathon-wide
  // sentence and never reads it. Decorative, so a failure shows "none picked"
  // rather than failing the page, as the projects page does with the same call.
  let preferredCount = 0
  const isAdmin = (event.locals.platformUser?.roles ?? []).includes(
    GlobalRole.GLOBAL_ROLE_ADMIN,
  )
  if (
    !hackathonState.canManage &&
    hackathonState.enabled.includes(
      Capability.CAPABILITY_SET_TEAM_PREFERENCES,
    ) &&
    mayPreferProjects(myMembership ?? undefined, isAdmin)
  ) {
    try {
      const { projectIds } = await projectClient.getPreference({
        hackathonId: hackathon.id,
      })
      preferredCount = projectIds.length
    } catch {
      // Nothing picked, as far as this card can tell.
    }
  }

  const progress: MyProgress = {
    proposedCount: myProjectCount,
    preferredCount,
    team: myTeam
      ? {
          id: myTeam.id,
          name: myTeam.name,
          submissionCount: myTeam.submissions.length,
        }
      : null,
  }

  return {
    progress,
    // Waitlisted members reach this page too — the badge should say so rather
    // than claim they are registered. The flag travels alongside the label so
    // the badge colour keys off it rather than string-matching the label.
    membershipLabel: myMembership?.isWaiting ? "Waitlisted" : "Registered",
    membershipIsWaiting: myMembership?.isWaiting ?? false,
    myTeam: myTeam
      ? {
          id: myTeam.id,
          name: myTeam.name,
          // Names rather than a count: the card draws initials from them, and
          // `Team.members` are full `User`s so there is nothing to look up. Falls
          // back to the username, the precedence used everywhere else.
          memberNames: myTeam.members.map(
            (m) => m.displayName || m.username || "Unknown",
          ),
          // Team membership carries no role; creator is the one distinction the
          // schema makes, so that is what the card can honestly show.
          role: myTeam.creatorId === platformUserId ? "Creator" : "Member",
          projectName: project?.title ?? "Unknown project",
          projectTrack: track?.name ?? "No track",
          // Null for an approved project, and the card then omits the line:
          // `projectStatusLabel` only names a status worth showing, and a team
          // whose project is approved has nothing to be told. Null rather than
          // "Unknown" — the old fallback now that approved has no label —
          // because that would have read as a data problem.
          projectStatus: project
            ? (projectStatusLabel(project.status) ?? null)
            : null,
          submissionCount: myTeam.submissions.length,
        }
      : null,
    // Whether `myTeam: null` means "not on a team" or "assignments are not
    // published". The card says something different for each; only the first is
    // a statement about this person.
    teamsVisible: visibleTeams !== undefined,
    canSubmit,
    approvedCount: approved.length,
    trackCounts,
  }
}
