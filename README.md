# dotfiles

Stow-managed dotfiles, layered with [jj](https://jj-vcs.github.io/jj/). The repo root mirrors `$HOME`: a single stow package links config into place, and jj bookmarks stack machine-specific layers on top of a machine-agnostic base.

## Bootstrap a new Mac

```shell
git clone <url> ~/.dotfiles
cd ~/.dotfiles
brew bundle install
just link
```

`brew bundle install` installs the packages in the Brewfile, including `just`. `just link` stows the repo into `$HOME`. Both steps are idempotent — re-run any time.

jj keeps its own identity; set it once per machine if it isn't already configured:

```shell
jj config set --user user.name "$(git config user.name)"
jj config set --user user.email "$(git config user.email)"
```

Run `just --list` for recipes and descriptions; usage examples live alongside each recipe in the `Justfile`.

## Symlinks

`just link` stows the package into `$HOME`. App directories under `~/.config` become **folded** symlinks: `~/.config/nvim` *is* the repo directory, not a real directory holding individual file symlinks. `~/.config` itself stays a real directory.

The reason: tools and agents that create files in `~/.config/<app>/` write straight into the repo, where git tracks them. Runtime state (plugin clones, caches, machine state) is kept out with `.gitignore`.

`just unlink` removes the symlinks.

## Layers

| Layer | Contents |
| --- | --- |
| `main` (base) | Universal, machine-agnostic dotfiles |
| layers stacked on `main` | Machine- or environment-specific config |

jj runs colocated — `.jj/` and `.git/` share one working copy — so GitHub, editors, and agents keep working through git as usual.

### Create a layer

A layer is a jj bookmark stacked on `main`. Create one with `just layer-new <name>` and keep the working copy (`@`) on the layer, never on `main`, so layer-specific config stays active on disk.

### Update a layer

Edit files as usual, then route each change to the layer that owns it. `just absorb` tries to move each change to the closest ancestor layer where those lines were last modified; changes with no unambiguous owner — new lines, new files, split hunks — stay in `@` for `just squash-into <layer>`, which routes selected hunks interactively.

jj restacks layers on top automatically.

### Sync

`just pull` fetches all remotes, advances `main`, and restacks layers on top of it.

`just push <layer> [remote]` pushes a layer bookmark; layers may live on their own remotes.
