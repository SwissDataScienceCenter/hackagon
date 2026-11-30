import { fireEvent, render, screen } from "@testing-library/svelte"
import { describe, expect, it, vi } from "vitest"

// The leave guard needs the router, which a component test has none of; what
// it does is the browser's business, not this file's.
vi.mock("$app/navigation", () => ({ beforeNavigate: () => {}, goto: () => {} }))

import SaveBar from "./SaveBar.svelte"

const status = () => screen.getByRole("status")
const button = (name: string) => screen.getByRole("button", { name })

function renderBar(props = {}) {
  const onDiscard = vi.fn()
  render(SaveBar, { summary: "", pending: false, onDiscard, ...props })
  return { onDiscard }
}

describe("SaveBar", () => {
  it("is quiet and offers nothing while nothing is unsaved", () => {
    renderBar()

    expect(status()).toHaveTextContent("No unsaved changes")
    expect(button("Save")).toBeDisabled()
    expect(button("Discard")).toBeDisabled()
  })

  it("names what Save would write", () => {
    renderBar({ summary: "Name, Description" })

    expect(status()).toHaveTextContent("Unsaved changes: Name, Description")
    expect(button("Save")).toBeEnabled()
    expect(button("Discard")).toBeEnabled()
  })

  it("hands Discard to the page", async () => {
    const { onDiscard } = renderBar({ summary: "Name" })

    await fireEvent.click(button("Discard"))

    expect(onDiscard).toHaveBeenCalledOnce()
  })

  it("holds both buttons while a save is under way", () => {
    renderBar({ summary: "Name", pending: true })

    expect(status()).toHaveTextContent("Saving…")
    expect(button("Save")).toBeDisabled()
    expect(button("Discard")).toBeDisabled()
  })

  it("submits its form, unless the page saves by hand", async () => {
    renderBar({ summary: "Name" })
    expect(button("Save")).toHaveAttribute("type", "submit")
  })

  it("calls the page's own save when given one", async () => {
    const onSave = vi.fn()
    renderBar({ summary: "Name", onSave })

    expect(button("Save")).toHaveAttribute("type", "button")
    await fireEvent.click(button("Save"))
    expect(onSave).toHaveBeenCalledOnce()
  })

  it("says why the last save failed", () => {
    renderBar({ summary: "Name", error: "Name is required" })

    expect(screen.getByRole("alert")).toHaveTextContent("Name is required")
  })
})
