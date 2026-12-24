#!/usr/bin/env bash
# Build "Zen Work.app" and "Zen Personal.app" in ~/Applications, so each Zen
# profile can be opened from Raycast, Spotlight or the Dock. Safe to re-run:
# it rebuilds both apps. Profile names must match Zen's profiles.ini.
set -euo pipefail

dest="$HOME/Applications"
zen="/Applications/Zen.app"
icon="$zen/Contents/Resources/firefox.icns"

[[ -d "$zen" ]] || { echo "Zen not found at $zen" >&2; exit 1; }
mkdir -p "$dest"

make_launcher() {
  local name="$1" profile="$2" app="$dest/$1.app"
  rm -rf "$app"
  osacompile -o "$app" -e "do shell script \"open -n -a Zen --args -P $profile\""
  cp "$icon" "$app/Contents/Resources/applet.icns"
  # Launcher only: no Dock icon of its own while it runs.
  /usr/libexec/PlistBuddy -c "Add :LSUIElement bool true" "$app/Contents/Info.plist"
  # Re-sign: editing the bundle invalidates osacompile's ad-hoc signature.
  codesign --force --sign - "$app" 2>/dev/null
  touch "$app"
  echo "built $app -> profile '$profile'"
}

make_launcher "Zen Work" work
make_launcher "Zen Personal" personal
