#!/bin/sh
# Installs Surf on macOS (or Linux) in one command:
#
#   curl -fsSL https://raw.githubusercontent.com/RobertScholey98/surf/main/install.sh | sh
#
# What it does:
#   1. Installs PowerShell 7 with Homebrew when pwsh is not on PATH.
#   2. Installs the Surf module for the current user via install.ps1 (the latest GitHub
#      release, or the local checkout when run from inside a clone).
#   3. Writes ~/.config/surf/surf.sh - a shell function that runs Surf inside pwsh and
#      then moves your zsh/bash session to the folder you picked - and sources it from
#      your shell rc file.
#
# Run it again at any time to update.

set -eu

# Everything runs from main, called on the last line: a download cut off part-way
# defines nothing and runs nothing.
main() {
REPO="RobertScholey98/surf"
RAW="https://raw.githubusercontent.com/$REPO/main"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/surf"

say() { printf '%s\n' "$*"; }
die() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }

# ---- 1. PowerShell -----------------------------------------------------------
if ! command -v pwsh >/dev/null 2>&1; then
    if command -v brew >/dev/null 2>&1; then
        say "PowerShell (pwsh) not found - installing it with Homebrew..."
        brew install powershell
        PATH="$(brew --prefix)/bin:$PATH"
        export PATH
    else
        die "pwsh not found. Install Homebrew (https://brew.sh) and rerun, or install PowerShell from https://aka.ms/powershell"
    fi
fi
command -v pwsh >/dev/null 2>&1 || die "pwsh is still not on PATH after installation"

# ---- 2. Surf module ----------------------------------------------------------
# Only a real install.sh on disk counts as a checkout. Piped from curl, $0 is the shell
# itself ("sh"), and resolving that would run whatever install.ps1 sits in the current
# directory.
script_dir=""
case "$0" in
    install.sh|*/install.sh)
        if [ -f "$0" ]; then script_dir=$(cd "$(dirname -- "$0")" 2>/dev/null && pwd || true); fi ;;
esac
if [ -n "$script_dir" ] && [ -f "$script_dir/install.ps1" ] && [ -f "$script_dir/Surf/Surf.psd1" ]; then
    say "Installing Surf from the local checkout at $script_dir"
    pwsh -NoProfile -File "$script_dir/install.ps1" -NoAlias
else
    tmp=$(mktemp -d "${TMPDIR:-/tmp}/surf-install.XXXXXX")
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL "$RAW/install.ps1" -o "$tmp/install.ps1"
    pwsh -NoProfile -File "$tmp/install.ps1" -NoAlias
fi

# ---- 3. shell integration ----------------------------------------------------
mkdir -p "$CONFIG_DIR"
cat > "$CONFIG_DIR/surf.sh" <<'EOF'
# Surf shell integration - written by install.sh; rerunning the installer overwrites it.
# Runs the Surf navigator in PowerShell, then moves this shell to the folder you chose.
# Surf writes that folder to $SURF_CD_FILE on exit; a pwsh profile is skipped for speed.
surf() {
    local cdfile rc a args
    cdfile=$(mktemp "${TMPDIR:-/tmp}/surf-cd.XXXXXX") || return 1
    # forward arguments as single-quoted PowerShell literals (surf add gs 'git status');
    # switches such as -v or -Exit pass through bare so PowerShell still sees them as
    # switches. Only a dash followed by letters and digits counts: anything else that
    # starts with a dash is quoted, so it can never be read as PowerShell code.
    args=""
    for a in "$@"; do
        case "$a" in
            -*[!A-Za-z0-9]*|-|-[0-9]*) a=$(printf '%s' "$a" | sed "s/'/''/g"); args="$args '$a'" ;;
            -*) args="$args $a" ;;
            *) a=$(printf '%s' "$a" | sed "s/'/''/g"); args="$args '$a'" ;;
        esac
    done
    SURF_CD_FILE="$cdfile" pwsh -NoProfile -Command "surf$args"
    rc=$?
    if [ -s "$cdfile" ]; then
        cd -- "$(cat "$cdfile")" || rc=$?
    fi
    rm -f -- "$cdfile"
    return $rc
}
EOF

case "$(basename -- "${SHELL:-/bin/zsh}")" in
    bash) rc_file="$HOME/.bashrc" ;;
    *)    rc_file="$HOME/.zshrc" ;;
esac
# shellcheck disable=SC2016  # the rc line must stay unexpanded so it follows $HOME later
source_line='[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/surf/surf.sh" ] && . "${XDG_CONFIG_HOME:-$HOME/.config}/surf/surf.sh"  # Surf'
if [ -f "$rc_file" ] && grep -qF 'surf/surf.sh' "$rc_file"; then
    say "Shell integration already sourced from $rc_file"
else
    printf '\n%s\n' "$source_line" >> "$rc_file"
    say "Added Surf shell integration to $rc_file"
fi

say ""
say "Surf is installed."
say "  Open a new terminal (or run: source $rc_file) and type: surf"
say "  Inside pwsh, surf works directly as well."
}

main "$@"
