---
name: dotfiles
description: Work with the stow-managed dotfiles repo and its jj layers when editing ~/.config or ~/.dotfiles — how files map to the repo, how to route and commit changes, and how to sync layers.
---

# Dotfiles

`~/.dotfiles` is a single stow package whose repo root mirrors `$HOME`. App directories under `~/.config` are folded symlinks, so creating or editing files in `~/.config/<app>/...` edits the repo directly and is tracked by jj/git.

## Layout

- Repo root mirrors `$HOME`; path in repo = path in home.
- Single stow package; no nested packages.
- `~/.config/<app>` is a symlink to the repo directory; `~/.config` itself is a real directory.
- Runtime state (plugin clones, caches, machine-specific files) is gitignored — never commit it.
- jj is colocated with git; use jj for commits/history, while git tools keep working normally.
- Routine operations live in `Justfile`; run `just --list` for recipes and suggest adding one if it's missing.
- `Brewfile` lists the base packages installed with `brew bundle install`.

## Layers

- `main` is the base layer (machine-agnostic).
- Other layers are jj bookmarks stacked on `main` for machine- or environment-specific config.
- Keep the working copy (`@`) on the active layer, never on `main`, so layer-specific config stays active on disk.
- Use `just status` to see the working copy and stack from `main` to `@`. `just layer-new <name>` creates a layer stacked on `main` and moves `@` onto it.

## Editing and committing

- Edit files normally; jj snapshots them into `@` automatically.
- Route changes to the layer that owns them with `just absorb` — best-effort: it moves each change to the closest ancestor layer that last modified those lines; ambiguous changes and new lines stay in `@`.
- Route anything `absorb` leaves behind non-interactively with:
  `jj squash --from @ --into <layer> <paths...>`
  (`just squash-into <layer>` is the interactive human equivalent.)
- Before handing off, inspect `just status` / `jj diff`; make sure changes are in the intended layer and `@` sits on top of it.
- Commit one thing at a time. If it affects one tool, use `<tool>: <message>`, e.g. `nvim: add LSP configs and project path helper`. If one cohesive change necessarily spans tools, keep it as one commit (rare) and prefix with the thing the commit does, e.g. `rex: migrate terminal config and add vim-aware pane navigation` (nvim + rex). Use `jj describe -m "..."` to update the current change's description.
- Never commit secrets or runtime state.
- Don't push or rewrite shared history unless the user asks.

## Syncing

- `just pull` fetches all remotes, advances `main`, and restacks layers on top.
- `just push <layer> [remote]` pushes a layer bookmark (defaults: `main` to `origin`).
- Layers can live on their own remotes: `jj git remote add <name> <url>`.

## Conflicts

- jj records conflicts in commits; resolve a conflict in the layer commit that owns it and jj restacks descendants automatically.
- jj does not read git's rerere config; if `main` later changes the same lines again, resolve the new conflict in the owning layer.
