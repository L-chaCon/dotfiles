# vim: ft=zsh
#
# Zen browser profiles: one per account (see claude.zsh for the same split).
#   zenw [url...]   open the "work" profile
#   zenp [url...]   open the "personal" profile
# -n starts a new Zen process; if that profile is already running, Zen hands
# the request to it and you get a new window (or the URLs as tabs) there.
# Raycast/Spotlight/Dock launchers: ~/.local/scripts/zen-launchers.sh

zen_profile() { local profile="$1"; shift; open -n -a Zen --args -P "$profile" "$@"; }
zenw() { zen_profile work "$@"; }
zenp() { zen_profile personal "$@"; }
