<script lang="ts">
    import MarkdownEditor from '$lib/components/forms/MarkdownEditor.svelte';
    import { resolve } from '$app/paths';

    let {
        page,
        cancelHref,
        submitLabel,
        message,
    }: {
        page: {
            title: string;
            content: string;
            visible: boolean;
        };
        /** Unresolved path — `resolve()` is called here, at the anchor. */
        cancelHref: string;
        submitLabel: string;
        /** Failure text from the action, if the last submit failed. */
        message?: string;
    } = $props();
</script>

<!-- Server-side validation only: every rule here is one the action repeats, and
     the action is what the backend actually sees.

     The `?/save` action name is part of this component's contract — any page
     using it must expose an action by that name. -->
<form method="POST" action="?/save" class="flex w-full flex-col gap-6">
    {#if message}
        <p class="m-0 text-xs text-danger-ink" role="alert">{message}</p>
    {/if}

    <label class="field-label">
        Title
        <input
            type="text"
            name="title"
            required
            minlength="3"
            maxlength="255"
            value={page.title}
            placeholder="Getting started"
            class="field"
        />
    </label>

    <label class="flex items-center gap-2 text-xs text-ink">
        <input type="checkbox" name="visible" checked={page.visible} class="checkbox" />
        Visible to participants
    </label>

    <div class="field-label w-full">
        <label for="page-content">Content</label>
        <MarkdownEditor
            id="page-content"
            name="content"
            value={page.content}
            rows={16}
            maxlength={10000}
            placeholder="What should participants know?"
        />
    </div>

    <div class="flex gap-2">
        <button type="submit" class="btn btn-sm btn-solid">{submitLabel}</button>
        <!-- eslint-disable-next-line @typescript-eslint/no-explicit-any -- dynamic path from page data; resolve() is route-literal typed -->
        <a href={resolve(cancelHref as any)} class="btn btn-sm btn-ghost no-underline">
            Cancel
        </a>
    </div>
</form>
