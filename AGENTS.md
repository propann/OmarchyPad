# Brief agents — OmarchyPad

## But du dépôt

OmarchyPad documente un prototype Linux sur iPad Air 2 Wi‑Fi (`iPad5,3`, J81). Le but est de rendre l’installation et l’usage reproductibles, de corriger l’image Omarchy A et de déterminer une chaîne de démarrage normale depuis l’appareil. Le dépôt doit distinguer les observations faites sur l’appareil des capacités annoncées par les projets amont.

Le projet a commencé sur un iPad dont l’accès à iPadOS était verrouillé. L’installation documentée a effacé le stockage et remplacé iPadOS. Ne jamais présenter le projet comme une méthode de contournement d’un verrouillage d’activation Apple ou d’un compte : ce dépôt ne documente aucun contournement de ce type.

## Règles de travail

- Répondre et documenter en français; garder les noms de commandes et messages observés dans leur forme originale.
- Ne jamais publier de secrets, jetons, clés, données de compte, journaux bruts, identifiants matériels ou captures non expurgées.
- Ne pas publier d’image système, firmware ou artefact d’installation sans vérifier licence, provenance, intégrité et autorisation.
- Ne jamais modifier `/usr/share/omarchy/` sur la machine Omarchy. Les réglages utilisateur vont dans `~/.config/`.
- Pour mettre à jour Omarchy, utiliser `omarchy update`, jamais `pacman -Syu` ou `yay -Syu`.
- Respecter les branches : `main` stable, `develop` intégration; branches `docs/*`, `fix/*`, `feat/*`, `chore/*` depuis `develop`, puis PR vers `develop`.
- Ne pas inventer de validation. Marquer chaque résultat comme **observé**, **reproduit**, **à vérifier** ou **non résolu**, avec date et preuve si disponible.
- Toute action destructive sur l’iPad exige une annonce explicite de la perte de données et la vérification de la cible. Ne pas relancer DFU en boucle.
- Traiter démarrage lancé par ordinateur, démarrage autonome, démarrage graphique et reprise après coupure comme des résultats distincts.

## État de référence

Voir [`docs/SUIVI.md`](docs/SUIVI.md), source de vérité du statut. La version installée de référence est `0.6.4-j81.3`, flashée le 22 décembre 2026; `.1`, `.2` et `.5` sont des étapes historiques. Le démarrage autonome après coupure n’est pas démontré. Les tests matériels et fonctionnels restent incomplets.

La feuille de route et ses critères de sortie sont dans [`docs/FEUILLE-DE-ROUTE.md`](docs/FEUILLE-DE-ROUTE.md). Toute mission achevée doit mettre à jour le suivi et citer la preuve, sans transformer une hypothèse en fait.

## État de travail local — 22 décembre 2026

- L’image observée sur l’iPad est `0.6.4-j81.3`, profil `apple-4k`. Orchard a
  écrit et vérifié la release en 248,1 s le 22 décembre, puis confirmé
  `Omarchy A is ready`. La tablette est visible en mode `linux`, système
  `installed`. L’utilisateur a confirmé le démarrage et le bureau à l’écran.
- Stockage après flash, relevé SSH en lecture seule : `asp0n1` = 64 000 000 000
  octets; boot = 536 870 912 octets; racine = 63 461 916 672 octets.
  `/` ext4 affiche 59 Gio, 7,6 Gio utilisés, 51 Gio disponibles. Ne pas
  repartitionner ni réduire cette capacité.
- `0.6.4-j81.1`, `.2` et `.3` ont été construites localement et auditées par
  Orchard : AArch64, 266 116/266 120/266 125 membres, 2 800 fichiers de bureau
  et 19 entrées privilégiées contrôlés. La `.3` est flashée; l’audit runtime
  initial confirme les services et paquets, pas encore tous les essais UI.
- L’audit de `.1` a révélé que `azoth` n’était pas dans le groupe `wireshark`
  et que la capability de `dumpcap` n’était pas garantie dans l’ext4 final.
  `0.6.4-j81.2` corrige ce point et passe l’audit; le contrôle de capture de
  `.3` reste à valider au premier démarrage matériel. Les logs de `.2` ont aussi montré
  l’échec non fatal d’un scriptlet Firefox qui lit `/dev/stdin` dans le rootfs
  hors ligne. La tentative `.3` qui remplaçait ce fichier a été rejetée par
  l’auditeur; la substitution a été retirée. Le build `.3` final passe avec
  le contenu exact du paquet. Le scriptlet Firefox garde son erreur non fatale
  `/dev/stdin` documentée; le fichier paquet est conservé.
  La `.3` contient `libcap`, le groupe
  `wireshark`, un service de démarrage limité à `dumpcap` et un hook pacman
  pour rétablir les droits après mise à jour. Le service est actif après flash;
  la capture réelle reste à essayer.
- `omarchy update` a réussi le 22 décembre et installé `omarchy-a 0.6.3-1`.
  L’essai précédent avait échoué à la synchronisation DNS avant modification
  de paquets; le Wi-Fi a été connecté, puis l’update a terminé. L’unité
  `omarchy-channel-edge.service` (absente, ancienne tentative du 20 décembre)
  a été remise à zéro; `systemctl --failed` est vide. Le système dit de se
  déconnecter/reconnecter pour prendre les changements desktop.
- Paquets présents après installation : Firefox, GIMP, Krita, Inkscape,
  LibreOffice Still et français, Audacious, Audacity, LMMS, QMMP, mpv, FFmpeg,
  Prism Launcher, Luanti, Wireshark Qt/CLI, Nmap, ZAP et OWE. 62 lanceurs
  `.desktop` avaient été relevés dans le rootfs avant l’ajout post-flash de
  Zenmap et Ettercap GTK ARM64.
  Zenmap est ouvert dans Labwc sans scan; le lanceur Ettercap existe, mais son
  interface et le clic tactile du menu restent à vérifier.
- Kalimarchy : le dépôt `Kali-Omarchy-Theme` vise Kali/Xfce; `omarchy-kali-vm`
  intègre une VM QEMU à Omarchy/Hyprland. Ni l’un ni l’autre ne documente J81.
  Aucun rootfs Kali ni dépôt APT Kali n’a été ajouté à Omarchy A. Voir
  [`docs/PISTES-KALIARCHY.md`](docs/PISTES-KALIARCHY.md).
- OWE `0.2.20-2` et son unité utilisateur `owed.service` sont présents. Le 22
  décembre, le service est actif, mais le fond courant est un `.webp` fixe et
  aucun fichier vidéo/GIF n’est installé. `owe status` n’a aucun média chargé;
  `render-status` rapporte zéro sortie. Ajouter un clip autorisé en configuration
  utilisateur et tester le rendu sous Labwc; voir le suivi et la procédure.
  Wi-Fi et Bluetooth sont actifs; capture réseau, audio et tests écran ciblés
  restent à faire après l’update.
- Vibe CLI 3.2.7 est installé dans le compte Omarchy hôte, pas dans l’image
  J81. Aucun identifiant/API ne doit être copié dans le dépôt ou l’image.
- Branches locales propres au dernier contrôle : image
  `codex/j81-azoth-fr-image` (`6a66149`), recettes
  `feat/j81-owe-backgrounds` (`99cf4aa`), outils Orchard
  `codex/j81-root-image-workspace` (`074f582`), runner
  `preparation-j81/compilation/orchard-tools-current`
  (`0c6a260`), documentation `docs/brief-roadmap` (voir `git log -1`). Elles restent
  séparées; aucun push public n’a été fait. Le flash `.3` a été autorisé explicitement
  par l’utilisateur et est terminé.
- Vérifications passées : audit Orchard de `.3`; syntaxe shell; tests ciblés
  `test_wireshark_capture`, `test_package`, `test_owe_background`,
  `test_local_packages` et test Orchard `test_root_image_workspace`. La suite
  complète OmarchyPad n’a pas été lancée. `cargo test` du runner local a été
  bloqué car Rustup tentait d’écrire dans `/home/azoth/.rustup`, hors racine
  autorisée. Les commandes et critères détaillés sont dans
  [`docs/PLAN-PROCHAINE-IMAGE.md`](docs/PLAN-PROCHAINE-IMAGE.md).

## Reprise après interruption

1. Lire `docs/SUIVI.md`, `docs/FEUILLE-DE-ROUTE.md`,
   `docs/IMAGE-CANDIDATE-J81-0.6.4-j81.3.md` et
   `docs/PISTES-EXPLOIT-J81.md`.
2. Garder les sources checkm8 sous `/home/azoth/Work/recherche-boot-j81/sources/`;
   leurs analyses en lecture seule sont consignées dans `docs/PISTES-EXPLOIT-J81.md`.
   Aucun exploit n’a été lancé.
3. La piste « Kalimarchy » est documentée dans `docs/PISTES-KALIARCHY.md` :
   thème Kali/Xfce et VM QEMU dans Omarchy. Le J81 n’est pas déclaré compatible;
   aucun rootfs Kali n’est installé. Vérifier ARM64/J81 et Labwc avant un port.
4. Reporter dans `SUIVI.md` les essais concrets d’interface, capture, OWE,
   veille et réseau. Ne pas qualifier une appli sur sa seule présence dans
   pacman ou dans un fichier `.desktop`.
5. Garder les artefacts et dépôts upstream hors Git OmarchyPad. Aucun push
   public n’a été fait.

## Références principales

- [Orchard — compatibilité](https://github.com/OrchardLinux/orchard/blob/main/docs/compatibility.md)
- [Orchard — contrat de démarrage](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md)
- [Orchard — expériences du chargeur](https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/bootloader/experiments.md)
- [Orchard — outils hôte](https://github.com/OrchardLinux/tools)

Vérifier ces pages amont avant toute conclusion sur la prise en charge actuelle : elles évoluent.
