<script lang="ts">
    import { enhance } from '$app/forms';
    import { resolve } from '$app/paths';
    import ImageUrlField from '$lib/components/forms/ImageUrlField.svelte';
    import MarkdownEditor from '$lib/components/forms/MarkdownEditor.svelte';
    import SaveBar from '$lib/components/forms/SaveBar.svelte';
    import PublicHackathonView from '$lib/components/hackathon/PublicHackathonView.svelte';
    import InfoButton from '$lib/components/layout/InfoButton.svelte';
    import { fromEventDateTime, toEventDateTime } from '$lib/utils/eventTime';
    import type { ActionData, PageData } from './$types';

    let { data, form }: { data: PageData; form: ActionData } = $props();
    const hackathon = $derived(data.hackathon);

    // Visibility numeric values: PUBLIC=1, PRIVATE=2.
    const PRIVATE = 2;

    // Start and end are entered on Zurich's clock whatever the browser's zone,
    // and read back on it too, so saving the form unchanged keeps the same
    // instants. The preview gets the instant the server will store.
    const fromDateInputValue = (v: string): Date | undefined => fromEventDateTime(v) ?? undefined;

    // TODO(backend: hackathon-edit-clear-dates): once a hackathon has dates,
    // emptying both fields is silently ignored rather than clearing them — see
    // the matching TODO in +page.server.ts. Naming the limitation here beats
    // letting someone clear the fields and believe it worked.
    const hasDates = $derived(Boolean(hackathon.startsAt || hackathon.endsAt));

    // What the fields start from, and what "unsaved" is measured against.
    const baseline = $derived({
        name: hackathon.name,
        visibility: hackathon.visibility === PRIVATE ? 'private' : 'public',
        startsAt: toEventDateTime(hackathon.startsAt),
        endsAt: toEventDateTime(hackathon.endsAt),
        logo: hackathon.logo ?? '',
        description: hackathon.description ?? '',
    });

    // Every field the public page reads, held here so the preview beside the
    // form can be driven by what is typed rather than by what was last saved.
    // The inputs keep their `name` attributes and the form still posts them —
    // this is a second reader of the same controls, not a replacement for them.
    // Writable deriveds, one per field as on the submission form (a derived
    // object would not see its fields being typed into): typing overrides
    // them, and a successful save re-runs the layout's load, hands in a new
    // hackathon and so resets them. A failed save hands in nothing new, and
    // what was typed stays for another try.
    let name = $derived(baseline.name);
    let visibility = $derived(baseline.visibility);
    let startsAt = $derived(baseline.startsAt);
    let endsAt = $derived(baseline.endsAt);
    let logo = $derived(baseline.logo);
    let description = $derived(baseline.description);

    function discard() {
        name = baseline.name;
        visibility = baseline.visibility;
        startsAt = baseline.startsAt;
        endsAt = baseline.endsAt;
        logo = baseline.logo;
        description = baseline.description;
    }

    // Name is trimmed, as the action trims it, so a stray space is not a change.
    const changed = $derived({
        name: name.trim() !== baseline.name.trim(),
        visibility: visibility !== baseline.visibility,
        startsAt: startsAt !== baseline.startsAt,
        endsAt: endsAt !== baseline.endsAt,
        logo: logo !== baseline.logo,
        description: description !== baseline.description,
    });

    // "Name, Description": what Save would write.
    const summary = $derived(
        [
            changed.name && 'Name',
            changed.visibility && 'Visibility',
            changed.startsAt && 'Start',
            changed.endsAt && 'End',
            changed.logo && 'Logo',
            changed.description && 'Description',
        ]
            .filter((label) => label !== false)
            .join(', '),
    );

    let pending = $state(false);

    /** The sticky save bar's height, so the preview can stick below it. */
    let saveBarHeight = $state(0);
    /**
     * Where the preview sticks, from xl up: below the hackathon's own bars
     * (`--sticky-top`, from the layout) and the save bar, with a little air,
     * as Unassigned does on Manage Teams. At a fixed 1.5rem it slid under all
     * three while the form was scrolled.
     */
    const previewTop = $derived(`calc(var(--sticky-top) + ${saveBarHeight}px + 0.5rem)`);

    /** Each field is tinted while it differs from what is saved, in the bar's
     *  warning color; the padding is there either way, so the tint does not
     *  move it. */
    const tint = (unsaved: boolean) =>
        `-mx-2 rounded-field px-2 py-1.5 ${unsaved ? 'bg-warning/10' : ''}`;
    const unsavedTitle = (unsaved: boolean) => (unsaved ? 'Changed — not saved yet' : undefined);

    const isPublic = $derived(visibility === 'public');
</script>

<!--
  The organiser's view of their own public page: the fields on the left, and on
  the right the page itself, rendered from what is currently typed.

  The preview is `PublicHackathonView` — the same component the public route
  renders, not a mock-up of it. That is the point of the screen: a hand-built
  preview drifts from the page it imitates, and it drifts quietly.

  Side by side from xl up, where there is room for both; stacked below it. The
  preview is `inert`, so nothing in it can be clicked from here — a working Join
  button would enrol the organiser in their own hackathon.
-->
<div class="flex w-full flex-col gap-6 px-4 py-8 sm:px-10 md:px-20">
    <div class="flex flex-col gap-1">
        <!-- Back where the form is reached from, which is Settings —
             /overview is the member's page and offers no way in here. -->
        <a
            href={resolve(`/my/hackathon/${hackathon.id}/manage`)}
            class="w-fit text-xs font-semibold text-accent-ink no-underline hover:underline"
        >
            &larr; Back to Settings
        </a>
        <div class="flex items-center gap-2">
            <h1 class="m-0 text-title text-ink">Public page</h1>
            <InfoButton topic="hackathon-edit" title="The public page" />
        </div>
    </div>

    <!-- Server-side validation only: every rule here is one the action repeats,
         and the action is what the backend actually sees. Enhanced, so saving
         stays on the page: the load re-runs and the bar goes quiet. Around both
         columns, so the bar spans the page as it does on Manage Teams; the
         preview inside it is inert and posts nothing. -->
    <form
        method="POST"
        action="?/edit"
        class="flex flex-col gap-6"
        use:enhance={() => {
            pending = true;
            return async ({ update }) => {
                // Not reset: a reset would put back the values the page was
                // loaded with, not what was typed.
                await update({ reset: false });
                pending = false;
            };
        }}
    >
        <!-- Solid Save, the page's one solid accent: saving is what it is for. -->
        <SaveBar
            bind:height={saveBarHeight}
            {summary}
            {pending}
            error={form?.message}
            onDiscard={discard}
        />

        <div class="grid gap-8 xl:grid-cols-[minmax(0,24rem)_minmax(0,1fr)] xl:items-start">
            <div class="flex w-full flex-col gap-6" class:opacity-60={pending}>
                <div class="grid gap-4 sm:grid-cols-2">
                    <label
                        class="field-label sm:col-span-2 {tint(changed.name)}"
                        title={unsavedTitle(changed.name)}
                    >
                        Name
                        <input
                            type="text"
                            name="name"
                            required
                            minlength="3"
                            maxlength="255"
                            bind:value={name}
                            class="field"
                        />
                    </label>

                    <div
                        class="sm:col-span-2 {tint(changed.visibility)}"
                        title={unsavedTitle(changed.visibility)}
                    >
                        <fieldset class="m-0 flex flex-col gap-1 border-0 p-0">
                            <legend class="mb-1 p-0 text-xs font-semibold text-ink-3">
                                Visibility
                            </legend>
                            <label class="flex items-center gap-2 text-xs text-ink">
                                <input
                                    type="radio"
                                    name="visibility"
                                    value="public"
                                    bind:group={visibility}
                                />
                                Public — anyone can see it and ask to join
                            </label>
                            <label class="flex items-center gap-2 text-xs text-ink">
                                <input
                                    type="radio"
                                    name="visibility"
                                    value="private"
                                    bind:group={visibility}
                                />
                                Private — only people you give access to
                            </label>
                        </fieldset>
                    </div>

                    <label
                        class="field-label {tint(changed.startsAt)}"
                        title={unsavedTitle(changed.startsAt)}
                    >
                        Starts at, Zurich time (optional)
                        <input
                            type="datetime-local"
                            name="startsAt"
                            bind:value={startsAt}
                            class="field"
                        />
                    </label>

                    <label
                        class="field-label {tint(changed.endsAt)}"
                        title={unsavedTitle(changed.endsAt)}
                    >
                        Ends at, Zurich time (optional)
                        <input
                            type="datetime-local"
                            name="endsAt"
                            bind:value={endsAt}
                            class="field"
                        />
                    </label>

                    {#if hasDates}
                        <p class="m-0 text-xs text-ink-3 sm:col-span-2">
                            Dates can be changed but not removed.
                        </p>
                    {/if}

                    <div
                        class="sm:col-span-2 {tint(changed.logo)}"
                        title={unsavedTitle(changed.logo)}
                    >
                        <ImageUrlField
                            name="logo"
                            label="Logo URL (optional)"
                            bind:value={logo}
                        />
                    </div>
                </div>

                <!-- Last and full width: the only field with no natural size, and the
                     one where the room is worth having for the source and its preview
                     both. -->
                <div
                    class="field-label w-full {tint(changed.description)}"
                    title={unsavedTitle(changed.description)}
                >
                    <label for="hackathon-description">Description (optional)</label>
                    <MarkdownEditor
                        id="hackathon-description"
                        name="description"
                        bind:value={description}
                        rows={12}
                        maxlength={10000}
                        placeholder="What is this hackathon about?"
                    />
                </div>
            </div>

            <!-- Capped at what is left of the window below `previewTop`, with the
                 page itself scrolling inside: a sticky box taller than the window
                 keeps its bottom out of reach until the form runs out. -->
            <div
                class="flex min-w-0 flex-col gap-2 xl:sticky xl:top-[var(--preview-top)]
                       xl:max-h-[calc(100vh_-_var(--preview-top)_-_1rem)]"
                style:--preview-top={previewTop}
            >
                <!-- No link out to the live page: this *is* the live page, drawn by
                     the component the public route renders. A link beside it would
                     offer a second look at what is already on the screen. -->
                <h2 class="m-0 text-section text-ink">What visitors see</h2>

                <!-- Said here rather than left to be discovered: everything below is
                     drawn exactly as a visitor would see it, and for a private
                     hackathon no visitor can reach it at all. -->
                <p class="m-0 text-xs text-ink-3">
                    {#if isPublic}
                        Updates as you type. Nothing here is saved until you press Save.
                    {:else}
                        This hackathon is private, so nobody can reach this page yet — it
                        is how it would look once you make it public.
                    {/if}
                </p>

                <div class="card min-h-0 overflow-hidden xl:overflow-y-auto">
                    <PublicHackathonView
                        id={hackathon.id}
                        name={name}
                        description={description}
                        startsAt={fromDateInputValue(startsAt)}
                        endsAt={fromDateInputValue(endsAt)}
                        status={hackathon.status}
                        preview
                    />
                </div>
            </div>
        </div>
    </form>
</div>
