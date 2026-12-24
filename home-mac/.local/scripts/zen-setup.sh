#!/usr/bin/env bash
# Zen setup, safe to re-run (e.g. after creating a new Zen profile):
#  1. Build "Zen Work.app" and "Zen Personal.app" in ~/Applications, so each
#     profile opens from Raycast, Spotlight or the Dock.
#  2. Link the shared config from ~/.config/zen-shared into every profile in
#     profiles.ini: user.js (settings) and chrome/userChrome.css (Nightfox).
#     A real file already there is moved to <file>.bak-<timestamp> first.
# Restart Zen afterwards to pick up changes.
set -euo pipefail

zen="/Applications/Zen.app"
zen_root="$HOME/Library/Application Support/zen"
shared="$HOME/.config/zen-shared"
apps="$HOME/Applications"

[[ -d "$zen" ]] || { echo "Zen not found at $zen" >&2; exit 1; }

# --- 1. Launchers (profile names must match profiles.ini) ---
make_launcher() {
  local name="$1" profile="$2" app="$apps/$1.app"
  rm -rf "$app"
  osacompile -o "$app" -e "do shell script \"open -n -a Zen --args -P $profile\"" 2>/dev/null
  cp "$zen/Contents/Resources/firefox.icns" "$app/Contents/Resources/applet.icns"
  # Launcher only: no Dock icon of its own while it runs.
  /usr/libexec/PlistBuddy -c "Add :LSUIElement bool true" "$app/Contents/Info.plist"
  # Re-sign: editing the bundle invalidates osacompile's ad-hoc signature.
  codesign --force --sign - "$app" 2>/dev/null
  touch "$app"
  echo "built $app -> profile '$profile'"
}

mkdir -p "$apps"
make_launcher "Zen Work" work
make_launcher "Zen Personal" personal

# --- 2. Shared config into every profile ---
link_into() {
  local src="$1" dest="$2"
  [[ -e "$src" ]] || { echo "missing $src (run pow stow?)" >&2; return 1; }
  mkdir -p "$(dirname "$dest")"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    return 0
  fi
  if [[ -e "$dest" || -L "$dest" ]]; then
    local backup
    backup="$dest.bak-$(date +%Y%m%d%H%M%S)"
    mv "$dest" "$backup"
    echo "  backed up $(basename "$dest") -> $(basename "$backup")"
  fi
  ln -s "$src" "$dest"
  echo "  linked $(basename "$dest")"
}

ini="$zen_root/profiles.ini"
[[ -f "$ini" ]] || { echo "No $ini: open Zen once first" >&2; exit 1; }

while IFS= read -r path; do
  [[ "$path" == /* ]] || path="$zen_root/$path"
  [[ -d "$path" ]] || continue
  echo "profile $(basename "$path")"
  link_into "$shared/user.js" "$path/user.js"
  link_into "$shared/chrome/userChrome.css" "$path/chrome/userChrome.css"
done < <(sed -n 's/^Path=//p' "$ini")
