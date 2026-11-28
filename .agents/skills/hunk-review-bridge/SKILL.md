---
name: Hunk Review Bridge
description: How to use the Hunk bridge extension. Use when opening Hunk or reviewing a diff in Hunk for the user.
---

# Hunk Review Bridge

Hunk auto-loads the local review bridge (`~/.config/hunk/extensions/bridge.ts`). It forwards notes the user saves in Hunk to this OpenCode session as messages when Hunk is launched with `OPENCODE_SESSION_ID` set; when unset, it is a no-op. When launching Hunk for the user, pass `OPENCODE_SESSION_ID="$OPENCODE_SESSION_ID"` in its environment.

Agent comments added with `hunk session comment add` do not loop back. See `hunk skill show hunk-review` for session inspection and replies.
