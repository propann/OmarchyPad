# Candidate image J81 — `0.6.2-j81.2`

État : construite et auditée le 21 décembre, installée sur le J81 et contrôlée en
SSH le 22 décembre 2026. Les artefacts et journaux bruts restent dans le dossier de
travail privé, hors Git.

## Source et construction

- Source Omarchy A : copie de travail isolée dans
  `/home/azoth/Work/omarchypad-image-j81-build`, à partir du checkout de préparation
  de l’autre agent. Son checkout actif n’a pas été modifié.
- Cible Orchard : `apple-4k`, architecture `aarch64`.
- Version candidate : `0.6.2-j81.2`.
- Orchard : CLI `0.4.21`, données à la révision
  `78f9b2fef3d9298d43e81a6f9319660eb08a817f`.
- Le cache des outils locaux a fourni les composants PongoOS et m1n1 v0.4.3 ; leurs
  SHA-256 ont été comparés aux sommes fournies avec ces fichiers.
- La conversion initiale échouait car le stage et le fichier ext4 dépassaient le
  tmpfs Orchard de 12 Gio. Dans une copie isolée des données Orchard, `/work` a été
  redirigé vers le dossier de sortie sur disque. La construction complète a ensuite
  abouti, sans modifier l’installation système ni le dépôt de l’autre agent.

## Résultat de l’audit

- `orchard build` terminé avec code de sortie 0.
- Audit intégré : `passed: true`, `hardware_validated: false`.
- Architecture : `aarch64`; paquet bureau : `omarchy-a-0.6.2-1`.
- 2 800 fichiers `.desktop` vérifiés; 18 entrées privilégiées vérifiées.
- Rootfs étendu : 7 661 391 872 octets. L’installateur exige au moins 10,5 Go et
  recommande 16 Go.
- Archive flashable : `root.blocks.zst`, 2 073 920 558 octets.
- SHA-256 de `root.blocks.zst` :
  `893c4244ef10961674e3ce1f839bea74b21b007f0f4c08a68db9680449e913aa`.
- Manifestes : `release.toml`, `index.toml`; détails de construction dans
  `build-receipt.json` à côté des artefacts locaux.

## Installation et contrôles sur le J81 — 22 décembre 2026

- Orchard a identifié un iPad Air 2 Wi‑Fi, carte `j81`, puce `7001`, cible
  `apple-4k`. L’ECID est conservé dans le journal privé, pas dans Git.
- Installation `0.6.2-j81.2` terminée : Orchard affiche **Written and checked**,
  puis **Omarchy A is ready**. Le flux root de 2,07 Go a été vérifié sur l’appareil.
- L’installateur a remplacé les partitions existantes `NO NAME` (vfat, 1 Go) et
  `omarchy-a` (ext4, 63 Go), avec l’accord de l’utilisateur sans sauvegarde.
- SSH fonctionne par le proxy USB Orchard avec la clé importée à l’installation.
  La nouvelle clé d’hôte du système réinstallé est enregistrée dans le
  `known_hosts` local, sous le répertoire privé Orchard.
- Session prête : `/run/omarchy-session/ready.json` présent; `greetd` et
  `seatd.service` actifs. Le noyau observé est
  `7.3.0-rc1-orchard-apple-4k`, architecture `aarch64`.
- Racine ext4 : 59 Go, 7 Go utilisés, 52 Go disponibles.
- Vérifiés par `pacman -Q` : LibreOffice, GIMP, Krita, Inkscape, LMMS, Audacity,
  Prism Launcher, OpenJDK 21 et 25, Luanti, Nmap, ClamAV et Fail2ban.
- Locale active : `fr_FR.UTF-8`; l’environnement de la session exporte
  `XKB_DEFAULT_LAYOUT=fr`. Le fichier actif `/home/azoth/.config/omarchy-ipad/shell.json`
  règle le verrouillage à 1 800 secondes.
- Pas encore vérifiés physiquement : tactile, lancement de chaque application,
  audio, Bluetooth, veille/réveil et performances Minecraft. Cette installation
  démarre actuellement via Orchard; l’autonomie après un arrêt complet n’est pas
  démontrée.

Le profil comprend le bureau Omarchy A, la locale française, le clavier AZERTY,
une veille réglée à 30 minutes, les outils de dessin/audio/sécurité et Prism
Launcher avec les runtimes Java prévus. La présence de Prism ne prouve pas que
Minecraft soit jouable avec les ressources graphiques et mémoire du J81. Les
services des outils de sécurité ne sont pas activés automatiquement.

## SSH et état de la tablette

- `~/.ssh/orchard.conf` est en mode `0600`; la clé privée Orchard est en `0600`,
  son dossier en `0700` et `known_hosts` en `0600`.
- L’alias hôte `orchard-e491f618bc8d` est présent dans le `known_hosts` privé.
- La résolution de configuration SSH utilise l’utilisateur `azoth`, le port 22,
  l’identité privée Orchard et le proxy USB `orchard net-proxy`.
- Aucun secret, mot de passe, PIN ou contenu de clé n’est inclus dans le dépôt.
- Vérification USB : Orchard ne voit actuellement aucun appareil en DFU, recovery,
  Pongo, m1n1 ou Linux. Lors du dernier contrôle après flash, SSH fonctionnait; au
  contrôle du 22 décembre après mise à jour, le proxy hôte a échoué avant SSH avec
  `Operation not permitted` sur l’interface USB. L’accès live doit être rétabli.

## Mise à jour après le flash

Le 22 décembre, `omarchy update` s’est terminé avec succès et a porté Omarchy A à
`0.6.3-1`. Le post-transaction a signalé que `tablet`, référencé dans la configuration
tmpfiles, n’existe pas; le compte de l’image est `azoth`. La mise à niveau a aussi
remplacé la règle sudo `90-azoth` par `90-tablet`. Une réparation via Polkit depuis SSH
a été refusée et n’a rien modifié. La session active avait encore son marqueur prêt,
mais le comportement au prochain démarrage n’est pas vérifié. Réparer la règle sudo et
le propriétaire tmpfiles depuis une session administrateur autorisée avant de compter
sur un redémarrage normal. Aucun paquet supplémentaire n’a été ajouté après cette
mise à jour.

Vibe CLI 3.2.7 a été installé dans l’espace utilisateur avec son raccourci local;
l’ouverture du raccourci et l’authentification API restent à vérifier. L’autonomie de
démarrage après coupure demeure non démontrée.
