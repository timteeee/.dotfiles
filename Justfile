home := env("HOME")

[default]
help:
    @just --list --unsorted

# Install packages from the Brewfile.
brew:
    brew bundle install --no-upgrade --file Brewfile

# Link dotfiles into $HOME, folding app directories into whole-directory symlinks.
link:
    mkdir -p {{ home }}/.config
    stow -t {{ home }} .

# Remove the symlinks stow created.
unlink:
    stow -t {{ home }} -D .

# Show the working copy and the current stack from main to @.
status:
    jj status
    jj log -r 'main::@'

# Best-effort: ambiguous changes and new lines stay in @; route those with `just squash-into <layer>`.
# Move each change to the closest ancestor layer that last modified those lines.
absorb:
    jj absorb

# Interactively route hunks from @ into a layer.
squash-into layer:
    jj squash -i --into {{ layer }}

# Create a layer stacked on main and move @ on top of it.
layer-new name:
    jj new main -m "{{ name }} config"
    jj bookmark create {{ name }}
    jj new {{ name }}

# Fetch all remotes, advance main, and restack layers on top of it.
pull:
    #!/usr/bin/env bash
    set -euo pipefail

    jj git fetch --all-remotes
    jj bookmark set main -r 'main@origin'

    if [[ -n "$(jj log --no-graph -r 'roots(main..bookmarks())' -T 'commit_id')" ]]; then
        jj rebase -s 'roots(main..bookmarks())' -d main
    fi

# Examples:
#   just push
#   just push work
#   just push work work
# Add a layer's remote first: jj git remote add work git@github.com:you/dotfiles-work.git
# Push a layer bookmark to a remote (defaults: layer=main, remote=origin).
push layer="main" remote="origin":
    jj git push --bookmark {{ layer }} --remote {{ remote }}
