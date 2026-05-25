#!/usr/bin/env bash
#
# install.sh — set up tmux + config on a fresh Linux box.
# Tested target: RHEL / Amazon Linux (dnf/yum), with apt fallback.
# Idempotent: safe to re-run.
#
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- pick a package manager ------------------------------------------------
if command -v dnf >/dev/null 2>&1; then
  PM_INSTALL="sudo dnf install -y"
elif command -v yum >/dev/null 2>&1; then
  PM_INSTALL="sudo yum install -y"
elif command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update
  PM_INSTALL="sudo apt-get install -y"
else
  echo "ERROR: no dnf/yum/apt found. Install 'tmux' and 'git' manually, then re-run." >&2
  exit 1
fi

# --- required packages -----------------------------------------------------
echo "==> Installing tmux + git"
$PM_INSTALL tmux git

# --- optional: clipboard tool (for yank -> system clipboard) ---------------
# On RHEL, xclip/xsel may live in EPEL. Non-fatal if unavailable: copying
# still works inside tmux, you just won't get system-clipboard integration.
echo "==> Installing a clipboard helper (optional)"
$PM_INSTALL xclip 2>/dev/null \
  || $PM_INSTALL xsel 2>/dev/null \
  || echo "   (no xclip/xsel available — enable EPEL if you want system-clipboard yank)"

# --- link the config -------------------------------------------------------
echo "==> Linking ~/.tmux.conf -> $REPO_DIR/tmux/.tmux.conf"
if [ -e "$HOME/.tmux.conf" ] && [ ! -L "$HOME/.tmux.conf" ]; then
  echo "   backing up existing ~/.tmux.conf -> ~/.tmux.conf.bak"
  mv "$HOME/.tmux.conf" "$HOME/.tmux.conf.bak"
fi
ln -sfn "$REPO_DIR/tmux/.tmux.conf" "$HOME/.tmux.conf"

# --- TPM (tmux plugin manager) ---------------------------------------------
TPM_DIR="$HOME/.tmux/plugins/tpm"
echo "==> Installing TPM"
if [ ! -d "$TPM_DIR" ]; then
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
else
  git -C "$TPM_DIR" pull --ff-only || true
fi

# --- install plugins headlessly (no need to press prefix I) ----------------
echo "==> Installing plugins"
"$TPM_DIR/bin/install_plugins" || true

# --- GNOME Terminal appearance (colors + font), if on a GNOME desktop ------
if command -v gsettings >/dev/null 2>&1 \
   && gsettings get org.gnome.Terminal.ProfilesList default >/dev/null 2>&1; then
  echo "==> GNOME Terminal detected — applying theme (catppuccin-mocha + JetBrains Mono)"
  "$REPO_DIR/theme.sh" || echo "   (theme step hit an issue; tmux itself is fine)"
else
  echo "==> No GNOME Terminal session detected — skipping theme."
  echo "    Run ./theme.sh later from inside a GNOME Terminal window if you want it."
fi

cat <<'EOF'

Done. ✅

Start tmux:        tmux
Prefix is:         Ctrl-a   (press it, release, then the command key)
Reload config:     prefix r
If plugins look unstyled, inside tmux press:  prefix I

Cheatsheet:        see README.md
EOF
