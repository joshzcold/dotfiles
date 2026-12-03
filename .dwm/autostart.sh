# xfsettingsd &

export PATH="$HOME/.nix-profile/bin:$PATH"
export XDG_DATA_DIRS="$HOME/.nix-profile/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"

# dwm re-runs this script on every in-place restart, so skip daemons already running.
once() { pgrep -u "$(id -u)" -f "$1" >/dev/null || "$@" & }

once xsettingsd
autorandr -c default
nitrogen --restore
# emacs --daemon &
once unclutter -idle 1 -jitter 2 -root
once nm-applet
once dunst
once pamac-tray
once picom
# keynav &
once blueman-applet
once volctl
pkill -f check-on-dotfiles; "$HOME"/.config/usr-scripts/check-on-dotfiles &
# pkill -f check_gh_reviews.sh; "$HOME"/.config/usr-scripts/check_gh_reviews.sh &
pkill -f check-on-todos.sh; "$HOME"/.config/usr-scripts/check-on-todos.sh &
pkill -f eod-lock.sh; "$HOME"/.config/usr-scripts/eod-lock.sh &
once kdeconnectd
sleep 1
once kdeconnect-indicator
