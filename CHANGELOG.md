# Changelog

All notable changes to Hackagon are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[semantic versioning](https://semver.org/spec/v2.0.0.html).

Entries are written by hand, one line per user-visible change, added in the same
pull request that makes the change. Write for someone who has never opened the
codebase: say what a person can now do, not which function changed. Anything
invisible to a user of the platform — a refactor, a test, a CI tweak — does not
need an entry. Neither does an API change on its own: the frontend is the API's
only client, so the entry goes in the pull request that makes the change
visible.

`just version::bump` stamps the accumulated `[Unreleased]` section with the new
version and today's date, so the release notes for a version are whatever was
written while it was being built. See [RELEASING.md](RELEASING.md).

## [Unreleased]

### Added

- Admins can delete a hackathon from the `Hackathons` page, after typing its
  name to confirm. It disappears for everyone. Its data is kept, but it can't be
  restored from the app yet.

### Changed

- A hackathon's logo now appears only as its icon in the hackathon lists. The
  hackathon's public page, the preview on `Manage Public Page` and the `About`
  page no longer show it as a large picture.
- `Manage Public Page` saves like `Manage Teams`. A bar at the top lists what
  you changed and offers `Save` and `Discard`, and you are asked before leaving
  with unsaved changes. Saving keeps you on the page.
- Editing a page under `Manage Pages` works the same way. A bar at the top lists
  what you changed and offers `Save` and `Discard`, and saving keeps you on the
  page.
- Editing a track under `Manage Tracks` works the same way too.

### Fixed

- On `Manage Teams`, the `Unassigned` column now stays fully in view below the
  save bar and `Find a person…` while you work on the lower teams. Scrolling it
  to its first or last person no longer scrolls the page.
- Inside a hackathon, the save bar on `Manage Teams`, `Settings` and the
  submission form no longer hides behind the hackathon's name bar when you
  scroll.
- On `Manage Public Page`, the preview beside the form now stays fully in view
  below the save bar while you scroll. A long preview scrolls on its own.
- The forms for adding, editing and deleting a hackathon's pages under
  `Manage Pages` are styled like the rest of the app again. Their fields and
  buttons had lost their styling.

- Owners no longer see `Teams` or `Our submission` in a hackathon's participant
  section while `See team assignments` is off. That section now shows them
  exactly what a participant sees.
- The rest of `Participant View` now follows `See team assignments` for owners
  too. While it is off, an owner sees what a participant sees on the `Teams`,
  `Overview`, `Submissions`, `Our submission`, `Voting` and `Results` pages and
  on participant profiles. The `Manage` pages still show owners every team.

- A hackathon's start and end are now a date and a time in Zurich time, and the
  hackathon closes exactly then. Before, only a date could be picked, and the
  hackathon closed at 01:00 on its last day: nobody could join, invite links
  stopped working, and a one-day hackathon showed as finished all day.
- The top bar now shows that you are signed out as soon as your session has
  ended, on the next page you open. Before, it kept showing your name and
  `Log out` until you reloaded the page, even on the landing page you had just
  been sent back to.

## [0.13.0](https://github.com/SwissDataScienceCenter/hackagon/compare/v0.12.1...v0.13.0) - 2026-11-16

### Added

- Participants can leave a hackathon from their own profile in it. They leave
  their team and give up the projects they proposed, and their team keeps its
  projects and submission. Somebody still on the waitlist can cancel their
  registration from the hackathon's public page instead.
- Every page inside a hackathon starts with a breadcrumb: the hackathon's full
  name and the section you are in. It stays visible when the menu is folded
  away, and replaces the cut-off name at the top of the menu.
- On Manage Teams, the Unassigned column lists people alphabetically by name,
  also when filtered and after moving someone back from a team. An ⓘ beside its
  heading explains the order.
- Each hackathon has an About page again, first in its menu. It carries the
  hackathon's banner, its phases and the organizers' description, which all used
  to sit on the overview.
- A hackathon's overview shows participants their next steps. Each open activity
  says what is still to do, or what they have already done, such as the projects
  they proposed or the team they are on.
- A hackathon's About page shows who organizes it.
- Platform admins can filter the user list by platform role — Admin, Hackathon
  Organizer or none — with a count beside each, and combine it with the search.
- The user list shows how many hackathons each user owns, and can be narrowed to
  users who own one.
- Platform admins can open any user from the user list to see the hackathons
  they own, take part in or are waitlisted for, who owns each, and a link to
  manage their role inside it.
- Teams can now give a submission a description, with formatting, and a link to
  a folder of attachments, alongside the link to their repository.
- The Manage Submissions CSV now has an "Attachments" column with each entry's
  attachments link.
- A new Submissions page lists what every team has handed in, with your own
  team's first.
- Each submission has its own page with the full description, its links, its
  team and its project. The Submissions list shows each entry as a short row,
  like the projects list. "View entry" on the ballot, on Results and on a team's
  page opens it, and its back link returns to where you came from.
- Our submission shows your team's submission as everyone else sees it. Click
  "Edit" to change it, or "Make your first submission" if your team has not
  submitted yet. "Edit" on Submissions and on a submission's page opens the form
  directly.
- Participants who proposed a project find it under "My projects" in the
  hackathon's menu, at any status, also after proposals have closed.
- Backend: An owner or an admin can now delete a hackathon. It disappears for
  everyone, with its tracks, teams, projects and pages, but nothing is erased.
- The participant list's "Download CSV" includes each person's answers to the
  registration questions. Both "Download CSV" files, on Manage Participants and
  on Manage Teams, include each person's GitHub, LinkedIn and Renku links.

### Changed

- On All Participants, My projects and a team's submission, the search box and
  the main button sit on the left, under the heading. The button to propose your
  first project lines up on the left too.
- Our submission and Voting start with the page itself. Their explanations,
  including that submissions close and that a vote is final, are behind an ⓘ
  button beside the heading.
- A hackathon's own pages show their text straight on the page, without a box
  around it.
- Propose a Project, your registration answers and the answers on a
  participant's profile keep their explanations behind an ⓘ button beside the
  heading. On your profile, the button to edit your answers sits under the
  heading, on the left. Voting no longer repeats under every ballot that a vote
  is final.
- For organizers, Settings, Public page, Registration Form, Registration
  Answers, Invitations, Waitlist and Manage Tracks keep their explanations
  behind an ⓘ button beside the heading. Counts and messages about the current
  state stay on the page.
- The organizer forms to add or edit a question, track, phase, voting category
  or project do the same. "How assignment works" on Manage Teams and "How voting
  works" on Manage Voting move behind an ⓘ too. Manage Voting keeps a row that
  shows whether voting is open and whether results are final and visible.
- A hackathon's Projects page lists only approved projects. Participants find
  their own proposals, and the button to propose one, on My projects, which is
  in the menu whenever proposing is open.
- The overview shows the running phase in a box of its own, above the next
  steps, and no longer adds notes about phase dates below them.
- The back link on a project, a team, a submission, a participant's profile, and
  Manage's project and person pages returns to the page you came from, and says
  which. Opened on its own, it goes to the page's list as before.
- A user's platform role is now changed on their own page instead of from a
  dropdown in the user list. Switching a Hackathon Organizer to Admin, or back,
  is one step rather than revoke then grant. Changes are saved with a Save bar,
  as in a hackathon's settings, and making someone Admin asks for confirmation.
- The user list explains the platform roles behind an info button instead of in
  text always on screen.
- A team now has one submission, which any member changes and saves in place on
  the new "Our submission" page. There are no more drafts, versions or a
  separate finalize step: what the team saved last is its entry. The page shows
  what is not saved yet, and asks before you leave with unsaved changes.
- Manage Submissions follows the same model. A team has submitted or it has not,
  with no drafts or versions. The tabs are All, No submission and Submitted.
  Each row shows the start of the team's entry, with View to read all of it. The
  CSV has "Last Updated" columns in place of Version, Submitted, Finalized and
  Newer Draft.
- A team's page now shows only the team and its project. Its submission is on
  the Submissions page.
- A proposer can now edit their project after it has been approved or rejected.
- Every project in a list, and every project page, now names who proposed it,
  also when an organizer proposed it without joining the hackathon.
- The button that opens a project from a list now reads "View" instead of "More
  Info".
- Project lists no longer show a number beside each project. It was only the
  row's position in the list, and changed as projects were approved.
- On the Teams page, each team shows its project's image or, without one, the
  same letters as the project. A lightbulb link under the team name opens the
  project, and each member opens their profile. The project name above a group
  of teams is now a label, not a link.
- A team's page is now headed by the team's name. It shows the members, the
  project as a card like on the projects list, and when the team last handed in
  its work, with a link to its entry on Submissions.
- The repository link and the attachments link on a submission must now start
  with `https://`. The box that used to take a link or free-text notes now takes
  a link only, and notes go in the description.

### Fixed

- After saving your registration answers, signing up for a hackathon or
  accepting an invite, the back link no longer leads into that form again.
- The explanations behind an ⓘ button no longer break a line in the middle of a
  sentence.
- A team's page always leads back to Teams. Opened from a participant's profile
  while voting was open, it led to the ballot, which no longer links to it.
- On Submissions, "Last updated" has a space again between the time and who
  saved it, instead of reading "11:22 AMby Alice".
- Participants can see published results after voting has closed; the results
  page used to fail with an error once an organizer turned voting off.
- A participant removed from a hackathon by an organizer is now also taken off
  their team, loses edit rights on the projects they proposed, and has their
  project preferences cleared. They used to stay on their team's roster and
  could still act for it.

## [0.12.1](https://github.com/SwissDataScienceCenter/hackagon/compare/v0.12.0...v0.12.1) - 2026-10-27

## [0.12.0](https://github.com/SwissDataScienceCenter/hackagon/compare/v0.11.0...v0.12.0) - 2026-10-23

### Added

- There is now user documentation, at
  <https://swissdatasciencecenter.github.io/hackagon/>: a guide for hackathon
  owners and one for participants, with a page and a screenshot for every entry
  in a hackathon's menu. The Settings page there explains each checkbox, step by
  step. The documentation describes the latest development version, and every
  page says which one.
- Manage Teams can find a person by name: type part of a name to highlight
  everyone who matches, on teams and in Unassigned, and press Enter to jump from
  one to the next. Accents and case do not matter.
- Manage Teams can filter the Unassigned column, by registration answers or by
  project preference. Click an answer (or type into a free-text question's box),
  or a project in the "Project preferences" box, to bring the people who match
  to the top; everyone else stays below, greyed out. Each answer shows how many
  unassigned people gave it. Filters are remembered in your browser and cleared
  with "Reset filters".
- Manage Teams lets you choose what the cards say. Give each registration
  question a short name — "size: S" instead of "B: S" — and give a yes/no
  question its own words for Yes and No, so a card says "remote" or "on site".
  These names are kept in your browser. The "Show on cards" checkbox in "Project
  preferences" hides or shows the "Prefers …" line under each name.
- Manage Teams makes unsaved changes hard to lose: a bar at the top stays in
  view while you scroll and shows what is unsaved with Save and Discard, the
  people and teams that changed are marked until saved, and following a link
  away from the page asks first.
- Manage Teams fixes the teams once a team has a submission or teams are
  published: a notice says why, and uploading and deleting teams are disabled.
  People can still be moved between teams or to Unassigned by hand, teams
  renamed, and new teams added.
- Organizers have a Manage Submissions page: every team and where it stands with
  its submission — nothing yet, drafts only, or final — with the teams still
  owing an entry first. Tabs filter by standing, a search finds a team by its
  name, its project or a member — while searching, the tabs count the matches,
  so a team on another tab is never missed — and each team shows its link or
  notes and any earlier versions. A banner says whether submissions are open,
  and "Download CSV" saves every team as a spreadsheet. The page only shows
  submissions: an organizer cannot submit or finalize one for a team.
- The Settings page shows when you have changed a switch without saving, as
  Manage Teams does: a bar at the top lists what is unsaved, with Save and
  Discard, and leaving the page asks first. Saving keeps you on the page.
- You can add links to your GitHub, LinkedIn and Renku profiles on your Account
  page; leave a box empty to remove that link. Other participants see them on
  the Participants page and on your profile there. Only links to those three
  sites are accepted, and each is saved in a tidied form, so a link may look
  slightly different from what you typed.
- Your profile in a hackathon now points you to your Account page to add your
  GitHub, LinkedIn or Renku link. If you once typed one of those addresses into
  a registration answer, a "Save as your GitHub link" button (or LinkedIn, or
  Renku) next to that answer saves it as your profile link in one click.
- You can change your email from your Account page: "Change email" takes you to
  the sign-in service, where the same form also lets you correct your name, and
  the new address is what hackathon organizers see as soon as you are back.
  Nothing is sent to the new address to confirm it, so a typo is saved as typed.
- Changing your registration answers is easier to find. On a hackathon's
  Participants page your own entry is now at the top, marked "You", and its
  button reads "View & edit". Your profile there has an "Edit answers" button
  that opens your answers for editing inside the hackathon, with its menu still
  beside them, and saving takes you back to your profile.
- Administrators' Hackathons page is now one searchable table, like the Users
  page, and shows who owns each hackathon. Search finds a hackathon by its name
  or by an owner's name, and each name still opens the hackathon.

### Changed

- A hackathon's Settings page now walks organizers through the event step by
  step: registration, projects, preferences, teams, hacking, voting and results.
  Each switch sits at the step where it is turned on, with links to the pages in
  between, such as approving participants, forming teams and setting up voting.
  A private hackathon links to its invitation links.
- For organizers, the "Participant View" section of a hackathon's sidebar is now
  folded every time you open the hackathon. Open it with its arrow when you need
  it.
- "Set team preferences" is now called "Choose preferred projects", since
  participants pick projects, not teammates.
- Manage Teams no longer has a "Suggest teams" button. Build teams by dragging
  people onto them, or by downloading the spreadsheet, filling in the team
  column and uploading it again.
- Manage Teams explains itself in one place: "How assignment works" covers
  dragging, saving, when the assignment locks, and the spreadsheet steps and
  rules.
- Manage Teams lists every registration question, not only the multiple-choice
  ones, and "Show on cards" puts the question's letter and the answer itself
  under each name — "A: XL" — instead of a code like "A5". A yes/no question has
  no letter and shows as "Yes" or "No"; a free-text answer shows as a line of
  its own.
- Saving on Manage Teams now deletes every team with nobody in it.
- The team assignment spreadsheet uses the project numbers shown on the page, in
  both the project and the prefers columns, and now includes free-text
  registration answers, one column per question, alongside the multiple-choice
  and yes/no ones. Team names can be anything, even a single character.
- Uploading the team assignment spreadsheet now replaces all teams with the ones
  in the file. A row needs both a project and a team to put someone on a team,
  and a project that is not one of the numbers on the page does not count;
  anyone else ends up unassigned, with a warning for a row that has a mistake in
  it or is missing from the file.
- The Teams page no longer shows each project's full description. The project
  title above its teams now opens the project's page instead, and "Back to
  teams" there returns you to the list.
- Manage Voting is now the one page for running a vote. It shows the steps, how
  many people have voted, and the count so far in every category.
- Voting has one rule for every method: you vote once in each category, and your
  vote is final. Once you have voted, the category shows what you voted for
  instead of the ballot. Before, a single-choice vote could be changed but a
  points vote could not.
- Results are made final once, with one button, after voting is closed, and can
  be published only after that.
- A voting category can no longer be edited or deleted once anyone has voted in
  it.

### Fixed

- When someone is removed from a hackathon, their registration answers are now
  deleted too. Organizers no longer see people who left in the answers list.
  Answers from people removed before this fix are deleted as well.
- A team's page shows its project description formatted — headings, lists, links
  — instead of as raw markdown.
- The Unassigned list on Manage Teams shows its scrollbar from the start when
  there are more people than fit, instead of only on hover (Chrome, Edge and
  Safari).
- The Save bar on Manage Teams no longer lets the teams scrolling underneath it
  show through, and keeps a small gap below the navigation bar.
- On the Voting page, a points ballot that hands out more than its budget can no
  longer be submitted, and says how many points to take back. Why a vote was
  refused now shows next to that ballot's button instead of at the top of the
  page. Point fields drop leading zeros, so "007" reads "7".
- Points typed into a ballot you had already cast are no longer silently
  dropped: once you have voted, the category shows your vote instead of a ballot
  to fill in.

### Removed

- The separate results page for each voting category, with its CSV and JSON
  downloads and hand-editing of results. The count in every category is on
  Manage Voting.
- Jury voting. Everyone taking part votes, by single choice or points. A jury
  category that already exists is not offered on the Voting page, and Manage
  Voting lists it as "Not votable here".

## [0.11.0](https://github.com/SwissDataScienceCenter/hackagon/compare/v0.10.0...v0.11.0) - 2026-09-28

### Added

- Manage Projects now has a "Download CSV" button, next to the status tabs. The
  file lists every project in the hackathon — its name, who proposed it, whether
  it is awaiting review, approved or rejected, and the description in full — so
  an organizer can read through the proposals in a spreadsheet or share them
  with people who are not on the platform. A spreadsheet renders no markdown, so
  the description arrives as prose: the headings, bold and link syntax are taken
  off, while the paragraphs, list markers and link addresses stay. Manage
  Participants and Manage Teams already had an export; the project list had to
  be copied off the screen a card at a time.

## [0.10.0](https://github.com/SwissDataScienceCenter/hackagon/compare/v0.9.1...v0.10.0) - 2026-09-22

### Added

- A hackathon now has one address, whether you are signed in or not. Opening it
  shows the same page to everybody, with a way in at the top if you are already
  taking part — signing in used to move you to a different-looking page, and
  members could not see the public one at all. The member area links back out to
  it from the sidebar.

- A hackathon's public page now shows its schedule and how many people are
  taking part, so you can see what happens and when before deciding to register.
  It never names a participant.

- Platform administrators get a Hackathons page beside Users, listing every
  hackathon including the private ones. A private hackathon an administrator had
  neither created nor joined could not be reached from anywhere in the app.

### Changed

- A deployment can now be reached under any hostnames, not only `app.<domain>`
  and `auth.<domain>`. The app's hostname is the first entry of
  `frontend.ingress.hosts`, Keycloak's is `keycloak.hostname.hostname`, and the
  chart derives the ingresses, the TLS certificates, the OIDC issuer urls and
  the realm's login redirect urls from those two. Previously the subdomains were
  fixed in the chart's templates, so changing either value pointed the traffic
  at one name while the login flow still expected the other. Both values are now
  required: the chart refuses to render rather than guessing a hostname nothing
  is served under, and the two OIDC issuer settings are gone from `values.yaml`
  because they only ever had one working value.
- Your hackathon lists are now grouped by when they happen — Happening now,
  Coming up, Finished — and each one says how far away it is: "starts in 4
  days", "day 1 of 4", "ended 3 days ago". The dates are still there behind the
  phrase, and the status label is gone, since the heading above the row says the
  same thing.

- A private hackathon is marked with a small padlock after its name, in the
  lists, on its own page and in its sidebar. Public hackathons are not marked:
  that is what a hackathon is taken to be.

- The About tab inside a hackathon is gone. What the organisers wrote is on the
  Overview now, which is the page you land on.

- Pages an organiser has not published no longer appear in the hackathon's
  navigation. They are reached through Manage Pages, which has moved above
  Manage Voting.
- Hackagon can now run against a Postgres it does not install — a managed cloud
  database, or one an operator provisions. Set `postgresql.enabled` to `false`,
  point `backend.config.database.host` and `keycloak.database.external.host` at
  your server, and create the two databases yourself. Previously the chart
  always addressed a server named after its own release, so there was no way to
  reach anything else.
- The database password can now be read from a Kubernetes Secret you already
  hold, via `backend.config.database.existingSecret` and
  `existingSecretPasswordKey` (and the equivalent keys under
  `keycloak.database.external`). This is what a secret store or a Postgres
  operator needs: it writes the credentials, the chart reads them, and nobody
  has to copy a password into a values file.

- The backend's database password is no longer written into a ConfigMap. The
  chart puts it in a Secret — its own, or the one you named — and hands it to
  the backend as an environment variable. Before, anyone able to list ConfigMaps
  in the namespace could read the database password.
- Fixed `keycloak.database.external.database` and `.user` being silently
  ignored: the Keycloak chart calls them `name` and `username`, so a non-default
  database name or user never reached Keycloak and it quietly used `keycloak`
  for both. The values are now named to match and the setting takes effect.

- A hackathon overview with no phase running no longer opens with "No phase is
  running" and a footnote saying the timeline follows the dates alone. The card
  now starts with what people can actually do; if a phase is coming up, the
  countdown to it sits on the "Next" line at the foot.

- While you are on a hackathon's waiting list you no longer see the inside of
  it. Waiting for approval used to show you the same view as a confirmed
  participant, the list of everyone taking part included. You now stay on the
  hackathon's public page until an organiser approves you, and can still go back
  and correct your registration answers from there.

### Fixed

- A public hackathon no longer hands its participant list to the internet.
  Anyone could read the name, e-mail address and account id of everybody signed
  up, without an account of their own. Signing up for a public hackathon, and
  reading its registration questions before you do, work exactly as before.

- Organisers can open Manage Teams again. On a deployment upgraded from an older
  build, the rule granting an organiser access to their own hackathon's teams
  was never written to the permissions table, so the page failed with an
  unexplained error for everyone except platform administrators. Permission
  rules added in a new version now reach a database that already holds the older
  ones.

## [0.9.1](https://github.com/SwissDataScienceCenter/hackagon/compare/v0.9.0...v0.9.1) - 2026-09-11

## [0.9.0](https://github.com/SwissDataScienceCenter/hackagon/compare/v0.8.0...v0.9.0) - 2026-09-11

### Added

- You can now change your own password. Your name in the top right opens a new
  Account page, whose Change password button takes you to the sign-in service
  and brings you back. It asks you to sign in once more on the way, which is
  what proves it is you. Forgetting a password is still not self-service, so the
  page says to ask a platform administrator instead.

### Changed

- Following an invitation link into a private hackathon now admits you straight
  away, rather than putting you on a list for an organiser to approve. The
  invitation is the decision. Public hackathons are unchanged.
- Manage Participants no longer shows a Waitlist tab on a private hackathon,
  where nobody should ever be waiting. It reappears if somebody is.

### Fixed

- A server problem while joining a hackathon no longer claims that your sign-in
  has expired. A rejected login and a real fault are told apart again.
- Invitation links no longer fail with "This invitation is no longer valid" for
  people who have never used Hackagon before. The link was always fine — their
  account had simply never been created.
- After accepting an invitation to a private hackathon, the page told people
  they were on a list and that organisers would confirm their place, when they
  were already full members. It now says "You're in" and links into the event.
- An invitation that only half went through used to leave somebody holding a
  place they could not see, with nothing they could do about it. The invitation
  page now offers "Finish joining", which completes it.

## [0.8.0](https://github.com/SwissDataScienceCenter/hackagon/releases/tag/v0.8.0) - 2026-09-08

The first tagged release, and the one currently in production. It predates this
changelog, so this entry summarises what the release contains rather than
reconstructing its 735 commits.

### Added

- **Authentication and authorisation**: Keycloak for login; casbin for
  per-hackathon roles, with global admin as an override.
- **Hackathons**: Organisers can create a hackathon and are then owners of that
  hackathon, but can also give that role to other registered users.
- **Hackathon Owners**: edit it, and drive a hackathon. Capability switches
  decide what participants may do. A hackathon has phases, but capabilities are
  independent of phases. Tracks are optional. A hackathon can have more than one
  owner.
- **A public page per hackathon**: Owners can publish a markdown page on the
  hackathon which is visible on the public part of the website.
- **Registration**: Owners create a registration form and decide which answers
  will be visible to other participants. For public hackathons registered users
  can ask to join the hackathon by clicking a button on the public website. They
  will then be redirected to fill in the registration form. The owner sees the
  answers and can approve or reject their participation.
- **Private hackathons by invitation link**: For private hackathons a link to an
  unlisted page is distributed where participants can ask join. Registration to
  a private hackathon follows otherwise the same process as registration to a
  public hackathon.
- **Participants**: A roster that can be handed to a mailing tool, so the owner
  can communicate with the participants of his hackathon.
- **Projects**: Projects can be either proposed by the hackathon owner or by the
  Participants depending on the settings for the hackathon. In case Participants
  can propose projects the owners can approve or reject them.
- **Teams**: Participants can set preferences for projects they want to work on
  during the hackathon. Then owners can use the preferences and the the answers
  on the registration form to build balanced teams by either downloading the
  data and uploading team assignments or by using a platform tool to make a
  suggestion that they can refine. Team assignments can be updated on bulk or as
  individual records. **Submissions** Any member of a team can make a versioned
  submission on behalf of the team. A submission is a weblink (to a github repo
  or other artifacts). A submission can be declared as final. That will make
  visible to other teams during the voting.
- **Voting**: The owners can setup voting categories and methods and allow
  participants to vote for other teams.
- **Pages**: The owners can add markdown pages and decide whether they should be
  visible to participants.

- **Deployment**: A Helm chart published as an OCI artifact, container images
  built and pushed by CI, a gRPC health check, and the deployed version shown in
  the footer.
