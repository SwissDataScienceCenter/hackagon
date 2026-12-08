<script lang="ts">
    import { enhance } from '$app/forms';
    import { resolve } from '$app/paths';
    import MarkdownEditor from '$lib/components/forms/MarkdownEditor.svelte';
    import SaveBar from '$lib/components/forms/SaveBar.svelte';

    let {
        page,
        editing = false,
        cancelHref,
        submitLabel,
        message,
    }: {
        /** What the fields start from: the stored page, or blanks for a new one. */
        page: {
            title: string;
            content: string;
            visible: boolean;
        };
        /**
         * Editing a stored page: saved through the save bar, which names what
         * changed and offers Discard, and the page stays where it is. A new
         * page has nothing to compare against, so it gets a plain button.
         */
        editing?: boolean;
        /** New page only: where Cancel goes. Unresolved — `resolve()` is called here, at the anchor. */
        cancelHref?: string;
        /** New page only: the submit button's label. */
        submitLabel?: string;
        /** Failure text from the action, if the last submit failed. */
        message?: string;
    } = $props();

    // The fields as the organizer has them. Writable deriveds, one per field (a
    // derived object would not see its fields being typed into): typing
    // overrides them, and a successful save re-runs the load, hands in a new
    // `page` and so resets them. A failed save hands in nothing new, and what
    // was typed stays for another try.
    let title = $derived(page.title);
    let visible = $derived(page.visible);
    let content = $derived(page.content);

    // Title is trimmed, as the action trims it, so a stray space is not a change.
    const titleChanged = $derived(title.trim() !== page.title.trim());
    const visibleChanged = $derived(visible !== page.visible);
    const contentChanged = $derived(content !== page.content);

    // "Title, Content": what Save would write.
    const summary = $derived(
        [
            titleChanged && 'Title',
            visibleChanged && 'Visibility',
            contentChanged && 'Content',
        ]
            .filter((label) => label !== false)
            .join(', '),
    );

    let pending = $state(false);

    function discard() {
        title = page.title;
        visible = page.visible;
        content = page.content;
    }

    /**
     * Tints a field while it differs from what is saved, in the save bar's
     * warning color; the padding is there either way, so the tint does not move
     * it. Never on a new page, where nothing is saved to differ from.
     */
    const tint = (unsaved: boolean) =>
        editing ? `-mx-2 rounded-field px-2 py-1.5 ${unsaved ? 'bg-warning/10' : ''}` : '';
    const unsavedTitle = (unsaved: boolean) =>
        editing && unsaved ? 'Changed — not saved yet' : undefined;
</script>

<!-- Server-side validation only: every rule here is one the action repeats, and
     the action is what the backend actually sees.

     The `?/save` action name is part of this component's contract — any page
     using it must expose an action by that name. Editing, the action must also
     not redirect: the form is enhanced, the load re-runs and the bar goes
     quiet. -->
<form
    method="POST"
    action="?/save"
    class="flex w-full flex-col gap-6"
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
    {#if editing}
        <!-- Solid Save, the page's one solid accent: saving is what it is for. -->
        <SaveBar {summary} {pending} error={message} onDiscard={discard} />
    {:else if message}
        <p class="m-0 text-xs text-danger-ink" role="alert">{message}</p>
    {/if}

    <div class="flex flex-col gap-6" class:opacity-60={pending}>
        <label
            class="field-label {tint(titleChanged)}"
            title={unsavedTitle(titleChanged)}
        >
            Title
            <input
                type="text"
                name="title"
                required
                minlength="3"
                maxlength="255"
                bind:value={title}
                placeholder="Getting started"
                class="field"
            />
        </label>

        <div class={tint(visibleChanged)} title={unsavedTitle(visibleChanged)}>
            <label class="flex items-center gap-2 text-xs text-ink">
                <input type="checkbox" name="visible" bind:checked={visible} class="checkbox" />
                Visible to participants
            </label>
        </div>

        <div
            class="field-label w-full {tint(contentChanged)}"
            title={unsavedTitle(contentChanged)}
        >
            <label for="page-content">Content</label>
            <MarkdownEditor
                id="page-content"
                name="content"
                bind:value={content}
                rows={16}
                maxlength={10000}
                placeholder="What should participants know?"
            />
        </div>
    </div>

    {#if !editing}
        <div class="flex gap-2">
            <button type="submit" class="btn btn-sm btn-solid" disabled={pending}>
                {submitLabel}
            </button>
            <!-- eslint-disable-next-line @typescript-eslint/no-explicit-any -- dynamic path from page data; resolve() is route-literal typed -->
            <a href={resolve(cancelHref as any)} class="btn btn-sm btn-ghost no-underline">
                Cancel
            </a>
        </div>
    {/if}
</form>
