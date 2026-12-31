eval "$(/opt/homebrew/bin/brew shellenv)"

export PATH="$HOME/.local/bin:$PATH"

# Cargo
export PATH="$HOME/.cargo/bin:$PATH"

# OrbStack zsh completions
fpath+=(~/.orbstack/shell/completions/zsh)
