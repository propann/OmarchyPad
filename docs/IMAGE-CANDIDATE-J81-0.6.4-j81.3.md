# Candidate J81 — Omarchy A 0.6.4-j81.3

État au 22 décembre 2026 : **flash et premier démarrage réussis sur J81; validation applicative complète encore en cours**.

## Résultat de build

- Cible : iPad Air 2 Wi‑Fi J81, profil `apple-4k`, architecture `aarch64`.
- Paquet Omarchy A : `0.6.2.r1.g85c6a0c-2`.
- Release Orchard : `0.6.4-j81.3`, issue du commit Orchard `78f9b2fef3d9298d43e81a6f9319660eb08a817f` avec les entrées locales documentées dans le manifeste.
- SHA-256 de `root.blocks.zst` : `182fbf0c050cfe71328126f54bc25fa57147446c2acd31693bc280abdbd90ef9`.
- Root ext4 : 8 228 577 280 octets développés; 2 145 743 455 octets compressés en blocs.
- SHA-256 de `release.toml` : `411a0a979f24ea3b286025ef792eb3ada87fa5820516dcbc72158c3972c1db38`.
- `release.audit` au build : `passed=true`, 266 125 membres, 2 800 fichiers desktop et 19 entrées privilégiées vérifiés. Le champ `hardware_validated=false` du reçu décrit le build avant flash; l’installation et le premier démarrage ont depuis été observés sur J81.
- La partition Linux existante de 64 Go est conservée et ext4 est redimensionné par l’installateur. La taille du root compacté ne réduit pas la partition cible.

## Contenu vérifié dans le rootfs

- Dessin : GIMP, Krita, Inkscape. Documents : LibreOffice. Audio : Audacious, Audacity, LMMS, QMMP. Vidéo : mpv et FFmpeg.
- Jeux : Prism Launcher et Luanti. Prism est présent, mais aucune instance Minecraft ni aucun lancement n’a été vérifié; performance et jouabilité restent inconnues sur le J81.
- Réseau et sécurité : OWASP ZAP, Wireshark Qt et les outils CLI du profil.
- Les paquets OWE `0.2.20-2`, `libcap`, `wireshark-cli` et `wireshark-qt` sont dans le manifeste. Le rootfs contient `owed.service`; démarrage, sélection et rendu des fonds animés restent à vérifier à l’écran.
- L’utilisateur `azoth` est dans le groupe `wireshark`. Le service `omarchy-wireshark-capture` est activé; son script définit `root:wireshark`, le mode `0750` et `CAP_NET_RAW`/`CAP_NET_ADMIN`. Un hook pacman restaure ces réglages. La capture réelle n’a pas été testée sur matériel.
- Les fichiers `.desktop` des applications ci-dessus existent dans l’image et sont couverts par l’audit. Cela ne prouve ni leur ouverture, ni leur affichage tactile dans Apps.
- La politique Firefox présente est exactement celle du paquet Omarchy A. Son scriptlet signale encore l’erreur non fatale `install: cannot stat '/dev/stdin'` pendant l’installation offline; l’audit passe sans remplacement local de ce fichier.
- Les journaux de construction montrent aussi `useradd: /etc/skel/.bash_logout: Bad file descriptor` et des hooks systemd qui signalent `/proc`/le bus absent dans le rootfs hors ligne. L’assembleur copie ensuite tout `/etc/skel`, configure les liens d’unités hors ligne et termine; l’audit de release passe. Le premier démarrage matériel reste la validation nécessaire.

## Flash et contrôles observés le 22 décembre 2026

- Orchard a identifié l’iPad Air 2 Wi-Fi en DFU (J81, CPID `7001`, USB `8-1`),
  installé cette release en 248,1 s et terminé par `Written and checked`, puis
  confirmé `Omarchy A is ready`. La commande a utilisé `--no-split`; l’installateur
  a effacé les partitions Linux `NO NAME` (vfat, 1 Go) et `omarchy-a` (ext4,
  63 Go). Il a affiché que les données iPadOS restaient inchangées.
- Orchard voit ensuite le J81 en mode `linux`, système `installed`.
- Relevé SSH en lecture seule : disque `asp0n1` = 64 000 000 000 octets;
  `/dev/asp0n1p1` = 536 870 912 octets (`/boot`),
  `/dev/asp0n1p2` = 63 461 916 672 octets (`/`). La racine ext4 affiche 59 Go
  au format humain, 7,5 Go utilisés et 51 Go disponibles. Toute la partition
  Linux cible de 63 Go est donc utilisée par ext4; cela ne signifie pas que
  tous les octets du disque brut sont libres pour les fichiers.
- `greetd`, `seatd`, `omarchy-powerd`, NetworkManager, Bluetooth et le service
  de capture Wireshark sont actifs; aucune unité système n’est en échec.
- Firefox, GIMP, Krita, Inkscape, LibreOffice Still et sa traduction française,
  Audacious, Audacity, LMMS, QMMP, mpv, FFmpeg, Prism Launcher, Luanti, Wireshark,
  Nmap, OWASP ZAP et OWE sont installés selon la base pacman. Les 62 lanceurs
  `.desktop` visibles confirment leur présence, pas leur bon fonctionnement
  tactile ou visuel.
- La locale est `fr_FR.UTF-8`; le clavier virtuel est présent dans l’image, mais
  le clavier physique Bluetooth et la saisie AZERTY n’ont pas été retestés.
- Après le flash et la mise à jour Omarchy, Zenmap et Ettercap GTK ont été
  ajoutés depuis les paquets Arch ARM64. Ils ne font pas partie de l’empreinte
  rootfs candidate ci-dessus. Zenmap s’ouvre visuellement sous Labwc; aucun scan
  n’a été lancé. Ettercap n’a pas encore été ouvert. Capture dans
  [CAPTURES.md](CAPTURES.md).
- Le redémarrage autonome reste absent : l’installateur indique que le démarrage
  normal revient à iPadOS et qu’Omarchy doit être relancé avec Orchard en DFU.

## Limites restantes

Une première construction `.3` a été produite mais rejetée par l’audit, car une politique Firefox substituée différait du fichier du paquet. Elle a été conservée hors Git sous `out/releases/.failed-0.6.4-j81.3-policy-mismatch`. Le build final a retiré cette substitution, puis a réussi l’audit ci-dessus.

Le démarrage du système et l’état du stockage sont validés sur le J81; l’usage
interactif des applications reste à tester à l’écran. Le service `owed.service`
est une unité utilisateur dans `/usr/lib/systemd/user/`; son état dans la session
graphique n’a pas été confirmé par SSH. Wi‑Fi réel, clavier Bluetooth, audio,
capture Wireshark, lancement Minecraft, animations OWE, tactile et veille/reprise
restent à essayer. Aucun dépôt public n’a été modifié.
