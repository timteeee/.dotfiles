import type { HunkExtensionAPI, ExtensionReviewNote } from "hunkdiff/extension"
import { spawn } from "node:child_process"

// Each saved Hunk note is forwarded as one compact message. Usage details
// live in the hunk-review-bridge skill.

function formatNote(note: ExtensionReviewNote): string {
  const range = note.side === "old" ? note.oldRange : note.newRange
  const anchor = range && range[0] !== range[1]
    ? `${note.side} lines ${range[0]}-${range[1]}`
    : `${note.side} line ${note.line}`
  return `Hunk comment on ${note.filePath} (${anchor}) [${note.id}]:\n${note.body}`
}

// ---------------------------------------------------------------------------
// Queue and delivery
// ---------------------------------------------------------------------------

const messages: string[] = []
let sending = false

type Notify = (message: string, type?: "info" | "warning" | "error") => void

export default function (hunk: HunkExtensionAPI) {
  // Auto-loaded by Hunk; no-op unless launched for an OpenCode review.
  if (!process.env.OPENCODE_SESSION_ID) return

  hunk.on("note_created", ({ note }, ctx) => {
    if (note.draft) return
    messages.push(formatNote(note))
    void flush(ctx.notify)
  })
}

async function flush(notify: Notify): Promise<void> {
  if (sending) return
  if (messages.length === 0) return

  sending = true
  try {
    while (messages.length > 0) {
      // Snapshot only how many messages this send covers, so notes saved while
      // the request is in flight survive for the next round.
      const count = messages.length
      const result = await deliver(messages.join("\n\n"))

      if (!result.ok) {
        notify(`Could not reach OpenCode: ${result.error}`, "error")
        return
      }

      messages.splice(0, count)
    }
  } finally {
    sending = false
  }
}

function deliver(text: string): Promise<{ ok: true } | { ok: false; error: string }> {
  const sessionID = process.env.OPENCODE_SESSION_ID
  if (!sessionID) {
    return Promise.resolve({ ok: false, error: "OPENCODE_SESSION_ID is not set" })
  }

  return new Promise((resolve) => {
    const child = spawn(
      "opencode",
      ["api", "post", `/api/session/${sessionID}/prompt`, "--data", JSON.stringify({ text })],
      { stdio: ["ignore", "ignore", "pipe"] },
    )

    let stderr = ""
    child.stderr?.setEncoding("utf8")
    child.stderr?.on("data", (chunk: string) => {
      stderr += chunk
    })
    child.on("error", (error) => resolve({ ok: false, error: error.message }))
    child.on("close", (code) => {
      if (code === 0) resolve({ ok: true })
      else resolve({ ok: false, error: stderr.trim() || `opencode api exited with ${code}` })
    })
  })
}
