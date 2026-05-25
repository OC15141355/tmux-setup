#!/usr/bin/env bash
#
# theme.sh — match the home look on GNOME Terminal:
#   1. install JetBrains Mono
#   2. apply the catppuccin-mocha palette + font to the default profile
#
# Idempotent. No-ops gracefully when not on a GNOME desktop (e.g. headless/SSH).
# Run from inside a GNOME Terminal window so dconf/dbus is available.
#
set -euo pipefail

# --------------------------------------------------------------------------
# 1. JetBrains Mono
# --------------------------------------------------------------------------
install_font() {
  if fc-list 2>/dev/null | grep -qi "JetBrains Mono"; then
    echo "==> JetBrains Mono already installed"
    return 0
  fi
  echo "==> Installing JetBrains Mono"

  # distro package first (fast path; may need EPEL on RHEL)
  if command -v dnf >/dev/null 2>&1 && sudo dnf install -y jetbrains-mono-fonts 2>/dev/null; then return 0; fi
  if command -v yum >/dev/null 2>&1 && sudo yum install -y jetbrains-mono-fonts 2>/dev/null; then return 0; fi
  if command -v apt-get >/dev/null 2>&1 && sudo apt-get install -y fonts-jetbrains-mono 2>/dev/null; then return 0; fi

  # fallback: download the official release and drop the TTFs in ~/.local
  local ver="2.304"
  local url="https://github.com/JetBrains/JetBrainsMono/releases/download/v${ver}/JetBrainsMono-${ver}.zip"
  local tmp dst
  tmp="$(mktemp -d)"
  dst="$HOME/.local/share/fonts/JetBrainsMono"

  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" -o "$tmp/jbm.zip" || { echo "   download failed — skipping font"; rm -rf "$tmp"; return 0; }
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$tmp/jbm.zip" "$url" || { echo "   download failed — skipping font"; rm -rf "$tmp"; return 0; }
  else
    echo "   no curl/wget — skipping font"; rm -rf "$tmp"; return 0
  fi

  mkdir -p "$dst"
  if command -v unzip >/dev/null 2>&1; then
    unzip -o -j "$tmp/jbm.zip" 'fonts/ttf/*.ttf' -d "$dst" >/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    python3 - "$tmp/jbm.zip" "$dst" <<'PY'
import sys, zipfile, os
zf, dst = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(zf) as z:
    for n in z.namelist():
        if n.startswith("fonts/ttf/") and n.endswith(".ttf"):
            with open(os.path.join(dst, os.path.basename(n)), "wb") as f:
                f.write(z.read(n))
PY
  else
    echo "   no unzip/python3 to extract — skipping font"; rm -rf "$tmp"; return 0
  fi

  fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
  rm -rf "$tmp"
  echo "   JetBrains Mono installed"
}

# --------------------------------------------------------------------------
# 2. GNOME Terminal: catppuccin-mocha + font
# --------------------------------------------------------------------------
apply_gnome_terminal() {
  if ! command -v gsettings >/dev/null 2>&1; then
    echo "==> gsettings not found — skipping GNOME Terminal theme"; return 0
  fi
  if ! gsettings get org.gnome.Terminal.ProfilesList default >/dev/null 2>&1; then
    echo "==> GNOME Terminal profile not found (not a GNOME session?) — skipping theme"; return 0
  fi

  local id p
  id="$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")"
  p="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${id}/"

  echo "==> Applying catppuccin-mocha to GNOME Terminal profile ${id}"
  gsettings set "$p" use-theme-colors false
  gsettings set "$p" background-color '#1E1E2E'
  gsettings set "$p" foreground-color '#CDD6F4'
  gsettings set "$p" bold-color-same-as-fg true
  gsettings set "$p" cursor-colors-set true
  gsettings set "$p" cursor-background-color '#F5E0DC'
  gsettings set "$p" cursor-foreground-color '#1E1E2E'
  gsettings set "$p" palette "['#45475A', '#F38BA8', '#A6E3A1', '#F9E2AF', '#89B4FA', '#F5C2E7', '#94E2D5', '#BAC2DE', '#585B70', '#F38BA8', '#A6E3A1', '#F9E2AF', '#89B4FA', '#F5C2E7', '#94E2D5', '#A6ADC8']"

  if fc-list 2>/dev/null | grep -qi "JetBrains Mono"; then
    gsettings set "$p" use-system-font false
    gsettings set "$p" font 'JetBrains Mono 12'
  else
    echo "   (JetBrains Mono not found — left the font as-is)"
  fi

  echo "   done — open a new GNOME Terminal tab/window to see it."
}

install_font
apply_gnome_terminal
