#!/usr/bin/env bash
set -euo pipefail

project_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
video_root=${1:-$project_root/.build-cache/omarchypad-theme-videos}
target=${J81_SSH_TARGET:-azoth@192.168.2.86}
key=${J81_SSH_KEY:-$HOME/.cache/orchard/private/ssh/id_ed25519}
remote_stage=/tmp/omarchypad-theme-intro-install

[[ -d $video_root ]] || { echo "Dossier absent : $video_root" >&2; exit 1; }
[[ -f $key ]] || { echo "Clé SSH absente : $key" >&2; exit 1; }
count=$(find "$video_root" -type f -name '*.mp4' | wc -l)
[[ $count -eq 40 ]] || { echo "40 MP4 attendus, trouvé(s) : $count" >&2; exit 1; }

printf 'Installation de %s clips et du hook Omarchy utilisateur sur %s…\n' "$count" "$target"
tar -C "$video_root" --exclude=manifest.tsv -cf - . |
  ssh -F /dev/null -i "$key" -o BatchMode=yes "$target" \
    'mkdir -p ~/.config/omarchy/themes && tar -xf - -C ~/.config/omarchy/themes'

tar -C "$project_root" -cf - \
  scripts/omarchy-theme-bg-boot-intro \
  scripts/omarchypad-play-theme-intro \
  systemd/user/omarchypad-theme-intro.service \
  systemd/user/omarchypad-theme-intro.path |
  ssh -F /dev/null -i "$key" -o BatchMode=yes "$target" \
    "mkdir -p $remote_stage && tar -xf - -C $remote_stage"

ssh -F /dev/null -i "$key" -o BatchMode=yes "$target" \
  'install -Dm755 /tmp/omarchypad-theme-intro-install/scripts/omarchy-theme-bg-boot-intro ~/.local/bin/omarchy-theme-bg-boot-intro &&
   install -Dm755 /tmp/omarchypad-theme-intro-install/scripts/omarchypad-play-theme-intro ~/.local/bin/omarchypad-play-theme-intro &&
   install -Dm644 /tmp/omarchypad-theme-intro-install/systemd/user/omarchypad-theme-intro.service ~/.config/systemd/user/omarchypad-theme-intro.service &&
   install -Dm644 /tmp/omarchypad-theme-intro-install/systemd/user/omarchypad-theme-intro.path ~/.config/systemd/user/omarchypad-theme-intro.path'

ssh -F /dev/null -i "$key" -o BatchMode=yes "$target" 'bash -s' \
  < "$project_root/scripts/configure-theme-intros-j81.sh"
