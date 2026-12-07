<!-- The one way the app saves an edit: nothing is written until Save, the bar
     names what Save would write, Discard puts everything back, and leaving with
     unsaved changes asks first (`LeaveGuard`).

     Sticks below the bars stuck to the top of the window for as long as its
     container is on screen, so Save stays in reach on a long form. Inside a
     hackathon that is the nav bar and the breadcrumb, which the layout sums
     up as `--sticky-top`; elsewhere just the nav bar (its `h-14` row plus its
     1px border).
     Quiet while everything is saved; warning-colored as soon as anything is
     not. Unsaved is a state, so warning rather than accent, and the page tints
     the fields that changed in the same color. The tint is translucent, so the
     bar sits in a wrapper filled with the page's background: what scrolls
     underneath stays hidden, and the 2px above keeps it off the nav bar
     without a see-through slit.

     Save is `type="submit"`, so the bar goes inside the form it saves, unless
     `onSave` is given. -->
<script lang="ts">
    import type { Snippet } from 'svelte';
    import LeaveGuard from './LeaveGuard.svelte';

    let {
        summary,
        pending,
        onDiscard,
        onSave,
        error,
        idle,
        solid = true,
        background = 'canvas',
        height = $bindable(0),
    }: {
        /** What Save would write, e.g. "Name, Description"; empty when nothing. */
        summary: string;
        /** A save is under way: everything waits. */
        pending: boolean;
        /** Puts every field back to what is saved. */
        onDiscard: () => void;
        /** Saves by hand, for a page whose form is not around the bar. */
        onSave?: () => void;
        /** Why the last save failed, shown where it is in view. */
        error?: string;
        /** What the bar says while nothing is unsaved, "No unsaved changes" unless given. */
        idle?: Snippet;
        /**
         * Solid accent Save, unless the page already has its one solid
         * button for something else — then outlined.
         */
        solid?: boolean;
        /** What the bar sits on: the page, or a card's surface. */
        background?: 'canvas' | 'surface';
        /** The bar's height, for anything else that sticks below it. */
        height?: number;
    } = $props();

    const dirty = $derived(summary !== '');
    const saveClass = $derived(solid ? 'btn-solid' : 'btn-outline-accent');

    let guard: ReturnType<typeof LeaveGuard>;

    /** See `LeaveGuard.release`: for a save that redirects. */
    export function release() {
        guard.release();
    }
</script>

<LeaveGuard bind:this={guard} {summary} />

<div
    bind:offsetHeight={height}
    class="sticky top-[var(--sticky-top,calc(3.5rem+1px))] z-10 pt-0.5
           {background === 'surface' ? 'bg-surface' : 'bg-canvas'}"
>
    <div
        class="flex flex-wrap items-center gap-3 rounded-card border px-3 py-2 text-xs
               {dirty ? 'border-warning bg-warning/10' : 'border-line bg-raised'}"
        role="status"
    >
        <span class="flex-1 {dirty ? 'text-warning-ink' : 'text-ink-3'}">
            {#if pending}
                Saving…
            {:else if dirty}
                Unsaved changes: {summary}
            {:else if idle}
                {@render idle()}
            {:else}
                No unsaved changes
            {/if}
        </span>
        {#if error && !pending}
            <span class="text-danger-ink" role="alert">{error}</span>
        {/if}
        <button
            type="button"
            class="btn btn-sm btn-ghost"
            disabled={pending || !dirty}
            onclick={onDiscard}
        >
            Discard
        </button>
        {#if onSave}
            <button
                type="button"
                class="btn btn-sm {saveClass}"
                disabled={pending || !dirty}
                onclick={onSave}
            >
                Save
            </button>
        {:else}
            <button type="submit" class="btn btn-sm {saveClass}" disabled={pending || !dirty}>
                Save
            </button>
        {/if}
    </div>
</div>
