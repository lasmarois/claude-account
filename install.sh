#!/usr/bin/env bash
# Installer for claude-account. Symlinks the script onto your PATH so `git pull`
# updates take effect with no reinstall. Safe to re-run (idempotent).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_SRC="$REPO/bin/claude-account"
BIN_DIR="$HOME/.local/bin"
BIN_DST="$BIN_DIR/claude-account"
COMP_SRC="$REPO/completions/claude-account.bash"
COMP_DIR="$HOME/.local/share/bash-completion/completions"

[ -f "$BIN_SRC" ] || { echo "error: $BIN_SRC missing" >&2; exit 1; }
chmod +x "$BIN_SRC"
mkdir -p "$BIN_DIR"

# Back up any pre-existing real file (not our symlink) before linking.
if [ -e "$BIN_DST" ] && [ ! -L "$BIN_DST" ]; then
  backup="$BIN_DST.bak.$(date +%Y%m%d%H%M%S)"
  mv "$BIN_DST" "$backup"
  echo "backed up existing $BIN_DST -> $backup"
fi
ln -sfn "$BIN_SRC" "$BIN_DST"
echo "linked  $BIN_DST -> $BIN_SRC"

# Bash completion (optional; harmless if bash-completion isn't installed).
mkdir -p "$COMP_DIR"
ln -sfn "$COMP_SRC" "$COMP_DIR/claude-account"
echo "linked  $COMP_DIR/claude-account -> $COMP_SRC"

# PATH sanity check.
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo
     echo "WARNING: $BIN_DIR is not on your PATH. Add this to your ~/.bashrc:"
     echo '  export PATH="$HOME/.local/bin:$PATH"' ;;
esac

cat <<'EOF'

Installed. Next steps (the browser is only needed during this one-time setup):
  1. While logged into your current account:   claude-account save work
  2. /login -> browser -> your other account,
     then:                                      claude-account save personal
  3. From now on, switch instantly with:        claude-account personal
                                                 claude-account work

Open a new shell (or `source ~/.bashrc`) to activate tab-completion.
EOF
