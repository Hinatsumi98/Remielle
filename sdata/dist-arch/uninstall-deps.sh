# This script is meant to be sourced.
# It's not for directly running.

try systemctl --user disable --now skwd-daemon.service
for i in illogical-impulse-{quickshell-git,audio,backlight,basic,bibata-modern-classic-bin,fonts-themes,hyprland,kde,microtex-git,portal,python,screencapture,toolkit,widgets} plasma-browser-integration; do
  v yay -Rns $i
done
for i in skwd-wall skwd-daemon-bin; do
  if yay -Q "$i" >/dev/null 2>&1; then
    v yay -Rns "$i"
  fi
done
