#!/usr/bin/env bash
set -euo pipefail

# Build user theme overlays that resolve exactly like Omarchy themes. Packaged
# theme files are symlinked, while the actual videos stay in the user overlay.
for stale in anduril-bluechip lexoki-light sr usr verforest; do
  if [[ ! -d /usr/share/omarchy/themes/$stale ]]; then
    rm -rf -- "$HOME/.config/omarchy/themes/$stale"
  fi
done

# Nord's J81 package uses the two still names in the opposite order from the
# source video set. Add overlay aliases without duplicating video data.
nord="$HOME/.config/omarchy/themes/nord/backgrounds/intros"
if [[ -f $nord/0-city-view.mp4 && -f $nord/1-black-moon.mp4 ]]; then
  ln -sfn 0-city-view.mp4 "$nord/1-city-view.mp4"
  ln -sfn 1-black-moon.mp4 "$nord/0-black-moon.mp4"
fi

for source_theme in /usr/share/omarchy/themes/*; do
  [[ -d $source_theme ]] || continue
  theme=${source_theme##*/}
  overlay="$HOME/.config/omarchy/themes/$theme"
  [[ -d $overlay ]] || continue

  for source in "$source_theme"/* "$source_theme"/.[!.]*; do
    [[ -e $source ]] || continue
    name=${source##*/}
    target="$overlay/$name"
    if [[ $name != backgrounds ]]; then
      [[ -e $target || -L $target ]] || ln -s "$source" "$target"
      continue
    fi

    mkdir -p "$target"
    for background in "$source"/* "$source"/.[!.]*; do
      [[ -e $background ]] || continue
      name=${background##*/}
      destination="$target/$name"
      # Keep the real user-owned video directories created by the video copy.
      [[ -e $destination || -L $destination ]] || ln -s "$background" "$destination"
    done
  done
done

# The active still is a user-made Tokyo Night poster; pair it with the theme's
# official intro so the standard adjacent backgrounds/intros resolver finds it.
poster="$HOME/.config/omarchy/backgrounds/tokyo-night/0-liftoff-poster.webp"
video="$HOME/.config/omarchy/themes/tokyo-night/backgrounds/intros/0-liftoff.mp4"
if [[ -f $poster && -f $video ]]; then
  mkdir -p "${poster%/*}/intros"
  ln -sfn "$video" "${poster%/*}/intros/0-liftoff-poster.mp4"
fi

# Make the official Omarchy helper discoverable on the next Labwc login. The
# current shell keeps its existing environment; the path unit below covers it.
autostart="$HOME/.config/labwc/autostart"
backup="$HOME/.local/share/omarchypad/backups/labwc-autostart.before-theme-intros"
if [[ -f $autostart ]]; then
  mkdir -p "${backup%/*}"
  [[ -e $backup ]] || cp "$autostart" "$backup"
  python3 - "$autostart" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
text = path.read_text()
source = ". /usr/share/omarchy/default/labwc/autostart"
exports = (
    'export PATH="$HOME/.local/bin:$PATH"\n'
    'export OMARCHY_SESSION_ID="${XDG_SESSION_ID:-labwc}"\n'
    'export OMARCHYPAD_NATIVE_INTROS=1\n'
)
if 'export OMARCHYPAD_NATIVE_INTROS=1' not in text and source in text:
    text = text.replace(source, exports + source, 1)
old = 'systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE OMARCHY_PATH'
new = old + ' PATH OMARCHY_SESSION_ID OMARCHYPAD_NATIVE_INTROS'
if old in text and new not in text:
    text = text.replace(old, new, 1)
path.write_text(text)
PY
  bash -n "$autostart"
fi

export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
systemctl --user daemon-reload
systemctl --user enable --now omarchypad-theme-intro.path
systemctl --user start omarchypad-theme-intro.service
systemctl --user disable omarchypad-theme-intro.service >/dev/null 2>&1 || true

printf 'videos='
find "$HOME/.config/omarchy/themes" -type f -path '*/backgrounds/*/*.mp4' | wc -l
printf 'linked_theme_assets='
find "$HOME/.config/omarchy/themes" -mindepth 2 -maxdepth 3 -type l | wc -l
printf 'intro_service='
systemctl --user is-active omarchypad-theme-intro.service || true
printf 'intro_path='
systemctl --user is-active omarchypad-theme-intro.path || true
