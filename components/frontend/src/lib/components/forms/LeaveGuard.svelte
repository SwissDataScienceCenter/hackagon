<!-- Asks before unsaved edits are lost. On its own for a form that has no save
     bar; `SaveBar` brings one along.

     A link inside the app leaves without unloading the page, so `beforeunload`
     never hears of it, and the edits go with the component, silently. The
     router's guard cannot wait for an answer, so it always cancels, asks in the
     app's own dialog, and on a "yes" goes where the person was heading, with
     `leaving` set so it does not ask twice. Closing or reloading the tab gets
     the browser's own prompt instead, which no page can replace. -->
<script lang="ts">
    import { beforeNavigate, goto } from '$app/navigation';
    import ConfirmDialog from '$lib/components/layout/ConfirmDialog.svelte';

    let {
        summary,
    }: {
        /** What would be lost, e.g. "Name, Description"; empty when nothing is. */
        summary: string;
    } = $props();

    let confirmDialog: ReturnType<typeof ConfirmDialog>;
    let leaving = false;

    /**
     * Lets the next navigation through without asking. For a save that
     * redirects: the fields still differ from what the page was loaded with,
     * and the guard would take that for leaving with unsaved changes.
     */
    export function release() {
        leaving = true;
    }

    beforeNavigate((navigation) => {
        if (leaving || summary === '' || navigation.type === 'leave') return;
        const target = navigation.to?.url;
        navigation.cancel();
        if (!target) return;

        void confirmDialog
            .ask({
                title: 'Leave without saving?',
                message: `You have unsaved changes: ${summary}. They are lost if you leave.`,
                confirmLabel: 'Leave without saving',
                danger: true,
            })
            .then((leave) => {
                if (!leave) return;
                leaving = true;
                // Another site cannot be reached through the router.
                if (navigation.willUnload) window.location.href = target.href;
                // eslint-disable-next-line svelte/no-navigation-without-resolve -- the URL SvelteKit was already navigating to, resolved by whatever link started it
                else void goto(target);
            });
    });
</script>

<svelte:window
    onbeforeunload={(e) => {
        if (summary !== '' && !leaving) e.preventDefault();
    }}
/>

<ConfirmDialog bind:this={confirmDialog} />
