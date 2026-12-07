import type { LayoutServerLoad } from "./$types"
import { env } from "$env/dynamic/private"

export const load: LayoutServerLoad = async (event) => {
  // Re-run on every page change. SvelteKit re-runs a load only when something
  // it tracks changes, and `locals` is not tracked: without this line the
  // session rendered on the first full page load stayed in the top bar for
  // every later click, so a session that expired kept showing a name and
  // "Log out" — even on the landing page the server had just bounced it to.
  // Cheap: this load makes no RPC, and the hooks read the session on every
  // request anyway.
  void event.url.pathname

  // Both halves, for every route: the shells in (public) and (app) render the
  // same NavBar, and it needs to tell an anonymous visitor from one whose
  // session died. See `$lib/server/session`. Nothing below re-returns
  // `session`: a nested copy would override this fresh one with a stale one.
  return {
    session: event.locals.session,
    sessionExpired: event.locals.sessionExpired ?? false,
    // The commit the running image was built from, baked into the image by
    // `components/frontend/tools/nix/pkgs/service-image`. Read at runtime, not
    // compiled in: the Nix build has no git history to stamp, and reading it
    // here keeps the pnpm/vite derivation cache-stable across commits. Absent
    // in dev, where the build-time stamp already carries the commit.
    buildCommit: env.HACKAGON_BUILD_COMMIT ?? null,
  }
}
