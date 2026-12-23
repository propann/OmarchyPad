# Suivi public — OmarchyPad

Mis à jour le 22 décembre 2026. Ce journal distingue les faits observés des fonctions qui
restent à qualifier.

## État

| Sujet | État | Preuve / limite |
| --- | --- | --- |
| Image Omarchy A J81 | Candidate `0.6.4-j81.3` flashée et premier démarrage confirmé | Orchard a écrit et vérifié la release en 248,1 s, puis indiqué « Omarchy A is ready ». J81 détecté en mode `linux`, système `installed`. Détails dans [la fiche `.3`](IMAGE-CANDIDATE-J81-0.6.4-j81.3.md). |
| Flash du stockage interne | `0.6.4-j81.3` réussi le 22 décembre | Orchard a effacé les partitions Linux `NO NAME` et `omarchy-a`, affiché que les données iPadOS restent inchangées, puis terminé par `Written and checked`. |
| Capacité interne maximale | **Toute la partition Linux utilisée par ext4** | Relevé SSH après flash : `asp0n1` = 64 000 000 000 octets; boot 536 870 912 octets; racine 63 461 916 672 octets. `df` affiche `/` 59 Gio, 7,5 Gio utilisés et 51 Gio disponibles. Le système de fichiers occupe toute la partition root; 51 Gio sont libres pour les fichiers. |
| Capacité de la prochaine image | **À conserver au build/flash** | Le profil validé utilise tout le disque utilisateur pour Linux (boot 512 Mio + racine 59,1 Gio, sans APFS). La prochaine image doit garder cette cible de 64 Go et vérifier le dimensionnement/usage de la racine avant flash; aucun repartitionnement n’est nécessaire pour récupérer de l’espace. |
| Image complète `0.6.4-j81.3` | **Flashée; contrôles système de base réussis** | SHA racine `182fbf0c050cfe71328126f54bc25fa57147446c2acd31693bc280abdbd90ef9`. Audit socle local passé. Contrôle strict du script local signale C4 edge (non inclus dans la candidate) et un chemin de manifeste local invalide; ces contrôles ne sont pas l’audit Orchard du rootfs. Les services de base sont actifs, aucune unité système en échec; apps, matériel et interface restent à vérifier à l’écran. |
| Outils checkm8 adaptés au J81 | **Lecture source faite; exécution non faite** | Gaster traite CPID `0x7001`; palera1n cite iPad Air 2 et `--pongo-shell`; ipwndfu classe T7001 en support futur. Sources non compilées ni exécutées. L’analyse et la piste ANS1 du projet iPad NixOS sont dans [ANALYSE-OUTILS-ET-DEMARRAGE-J81.md](ANALYSE-OUTILS-ET-DEMARRAGE-J81.md). |
| Exploration DFU / redémarrage | Payload diagnostic RAM réussi; stockage inchangé | DFU `dfuIDLE`, statut 0; `hardware-check storage` a lu 1 Gio en 3 s avec toutes les namespaces en lecture seule. Le redémarrage logiciel vers la récupération a demandé sudo non interactif; l’entrée DFU physique a réussi. Le volume boot a une entrée Linux mais pas de m1n1 persistant. Voir [EXPLORATION-DFU-J81.md](EXPLORATION-DFU-J81.md). |
| Premier démarrage | Prêt confirmé, contrôles ciblés passés | `ready.json` présent, `seatd` et `greetd` actifs; utilisateur `azoth` dans `wheel`, locale `fr_FR.UTF-8`, politique sudo présente et authentification `sudo -v` réussie avec le mot de passe fourni. Vérification visuelle et tactile encore à faire. |
| Chaîne de démarrage | Documentée; autonomie non démontrée | Trois résultats séparés (à froid, relance, veille) et citations amont dans [DEMARRAGE-J81.md](DEMARRAGE-J81.md). Aucune entrée Linux n’est lancée depuis le stockage interne. |
| Lancement depuis l’ordinateur | Réussi et mesuré | Détection DFU puis `Starting Omarchy A`, `rc=0` en 11 s, le 21 décembre à 12:20 (heure locale), sans terminal interactif. Journal local non publié. |
| Veille / reprise | **Acquise** sur cette installation | 3 cycles observés le 21 décembre (585 s, 448 s et 2 831 s), réveil par IRQ 66 en 2,7 s, gérés par `omarchy-powerd` ; `s2idle` seul disponible, hibernation désactivée. Reste à confirmer tactile et Wi-Fi après réveil. Voir [MATERIEL-J81.md](MATERIEL-J81.md) et `tools/boot-j81/diagnostic-veille.sh`. |
| Mise à jour du système | `omarchy update` terminé le 22 décembre | `omarchy-a 0.6.3-1` installé; les dépôts se synchronisent maintenant par Wi‑Fi. Après avoir inspecté l’ancien échec edge (unité absente, pas de lien d’activation), son état a été remis à zéro; `systemctl --failed` est vide. Omarchy demande une déconnexion/reconnexion pour charger les changements de bureau. |
| Menu d’applications | Lanceurs présents; validation après update à refaire | 62 fichiers `.desktop` ont été relevés avant l’ajout de Zenmap et Ettercap GTK. Les lanceurs Zenmap et Ettercap sont maintenant présents; Zenmap a été ouvert dans Labwc sans scan, Ettercap reste à ouvrir. Les interfaces créatives, audio, jeux, Wireshark et ZAP sont dans les paquets; l’ouverture tactile reste à vérifier. OWE est une unité utilisateur sans lanceur autonome attendu. |
| Clavier tactile AZERTY | Observé dans la session | Overlay utilisateur (binaire recompilé), aucun fichier de `/usr/share/omarchy` modifié. Persistance après relance de Labwc et frappe au doigt à vérifier. Voir [CLAVIER-AZERTY-J81.md](CLAVIER-AZERTY-J81.md). |
| Rendu graphique | Rendu logiciel | Ligne de commande noyau observée : `fbcon=map:9 vt.global_cursor_default=0`, donc aucune option GPU ; le pilote `powervr` est chargé sans usage et n’expose que `card1`. Les firmwares sont présents (`gfx-t7001.bin`). Correction par l’image (M11) : un accès root en SSH n’est pas ouvert. |
| Fonds vidéo/animés | **Intros raccordées sur les 23 thèmes du J81** | 39 clips H.264 installés (27 intros, 12 boucles) aux chemins officiels utilisateur; 27 associations d’intro résolues, avec deux alias pour les noms Nord différents sur cette image. Les fichiers de thème existants sont exposés par liens symboliques, sans copie des fonds ni modification de `/usr/share`. Le hook utilisateur suit les changements de fond en raison de la préparation Labwc désactivée. Le lancement s’est terminé, OWE a repris l’image fixe et aucun `owe-render` ne reste actif. Rotation paysage et boucles continues restent à qualifier. Voir [ANIMATIONS-J81.md](ANIMATIONS-J81.md). |
| Plugins / interface shell | **Inventaire réel effectué** | `omarchy-shell shell listPlugins` expose 45 plugins intégrés (24 activés, 21 désactivés), 0 plugin tiers. `omarchy plugin` est non pris en charge par ce port Labwc. Barre actuelle : Menu, horloge, indicateurs, audio, Bluetooth, réseau, écran et alimentation; dock d’accueil : Folio, Foot, Omarchy Settings. Voir [PLUGINS-ET-PIMP-J81.md](PLUGINS-ET-PIMP-J81.md). |
| Inventaire applicatif live | Relevé après flash et mise à jour le 22 décembre | Firefox, outils créatifs, bureautiques, audio/vidéo, `prismlauncher`, Luanti et outils de sécurité présents. Le groupe/capability dumpcap sont confirmés; capture réelle et ouverture tactile de plusieurs interfaces restent à vérifier. Versions exactes et limites dans [l’analyse des outils](ANALYSE-OUTILS-ET-DEMARRAGE-J81.md). |
| Candidate Omarchy A `0.6.2-j81.2` | Flashée et contrôlée par SSH | Cible J81/`apple-4k`; 52 Go libres, locale française, AZERTY de session, verrouillage 30 min, `seatd` actif et applications principales présentes. Tests tactiles, audio et périphériques restent à faire. Détails et empreinte dans [la fiche candidate](IMAGE-CANDIDATE-J81-0.6.2-j81.2.md). |
| Candidate Omarchy A `0.6.2-j81.5` | Flashée; premiers contrôles système passés | Root de 2 232 105 345 octets, SHA-256 `a4b97524fbc8fa4c6632cc5f5f0bcae6510fdf11dae828e316c323e08f76ac04`. Orchard a confirmé « ready »; `seatd`, `greetd`, `ready.json`, locale et sudo vérifiés. Tactile/visuel encore à tester. Voir [fiche candidate](IMAGE-CANDIDATE-J81-0.6.2-j81.5.md). |
| Services en échec | **Aucune unité en échec au dernier contrôle** | L’ancien `omarchy-channel-edge.service` avait échoué le 20 décembre sur DNS; le fichier et le lien d’activation n’existent plus. Son état obsolète a été effacé après vérification; `systemctl --failed` retourne zéro unité. |
| Kali/Omarchy (« Kalimarchy ») | **Pistes documentées; pas d’image Kali installée** | Le dépôt `Kali-Omarchy-Theme` vise Kali Xfce; `omarchy-kali-vm` ajoute une VM QEMU et une intégration Hyprland/Walker. Ni l’un ni l’autre ne documente J81. Zenmap et Ettercap GTK ARM64 sont installés séparément depuis Arch; Zenmap a été ouvert sans scan. Voir [PISTES-KALIARCHY.md](PISTES-KALIARCHY.md). |
| Démarrage autonome depuis l’iPad | Non démontré | Après redémarrage, la relance observée a requis l’ordinateur, Orchard et DFU. |
| État live et outils installés | Relevé SSH en lecture seule le 22 décembre | Noyau `7.3.0-rc1-orchard-apple-4k`; 51 Gio libres; environ 1,4 Gio disponibles; aucune unité en échec; dumpcap a ses capabilities et `azoth` est dans `wireshark`. Détails dans [l’analyse](ANALYSE-OUTILS-ET-DEMARRAGE-J81.md). |
| Piste ANS1 J81 (ipad-nixos) | **Lecture réelle validée, en lecture seule** | Mise à jour amont : leur payload expérimental a sondé dix namespaces `ro=1` et effectué une lecture bornée de 4 096 octets sur USERAREA. Cela valide un accès Linux/ANS1 ciblé, pas l’écriture, un système de fichiers, la persistance de m1n1 ou un démarrage autonome. La capacité rapportée est 128 Go chez eux contre 64 milliards d’octets sur notre appareil. Analyse détaillée dans [ANALYSE-OUTILS-ET-DEMARRAGE-J81.md](ANALYSE-OUTILS-ET-DEMARRAGE-J81.md). |
| Outils iPad NixOS | **Copie locale sparse récupérée** | Révision amont `e34f8b6` (2026-12-07), 2,2 Mio, sous licence MIT : `tools/` et scripts de diagnostic sélectionnés. Aucun outil exécuté; les scripts spécifiques à leur console/payload ne sont pas branchés sur OmarchyPad. Inventaire et pistes dans [OUTILS-ANALYSE-ET-PISTE-HOTE-J81.md](OUTILS-ANALYSE-ET-PISTE-HOTE-J81.md). |
| Démarrage assisté sur l’hôte | Orchard CLI local prêt; règle udev USB confirmée; tablette absente du bus au dernier relevé | La version compilée d’Orchard expose `launch --boot ibss`; `orchard doctor` indique l’accès USB prêt. Le lanceur manuel existe et n’appelle rien en recovery/absence. Cette préparation n’active aucun service de surveillance. Le Pico DFU Watch ne relaie pas l’USB et reste un outil de diagnostic, pas le moteur de boot. Voir M16 et le [lanceur J81](../tools/boot-j81/lanceur/README.md). |
| Moniteur Pico DFU | CDC+PIO flashé; CDC répond et OLED annoncée trouvée; variante USB-C native compilée, non flashée | Firmware actif : `cafe:4011`, host prêt, aucun périphérique attaché; CDC répond à `s`, OLED trouvée. La source actuelle désactive par défaut la mesure GP26; le firmware flashé précédemment lit une valeur flottante non fiable sans diviseur. Build natif hôte prêt pour essai avec adaptateur OTG; il désactive CDC et n’a pas encore été testé sur l’iPad. Ni ce mode ni la version active ne lance le boot. Voir le [README et le câblage](../tools/pico-usb-analyzer/README.md). |
| Compatibilité amont actuelle | J81 listé comme pris en charge; boot autonome non établi | La [matrice Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/compatibility.md) liste l’iPad Air 2 Wi‑Fi (`j81`, `iPad5,3`). Le [contrat de boot](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md) décrit le chargement de m1n1 par l’hôte; son autoboot sélectionne l’entrée une fois ce chargeur lancé. Cela ne démontre pas un démarrage à froid sans hôte. |
| Matériel et stabilité longue | Incomplets | Tactile physique, boutons, capteurs, réseau et session prolongée à qualifier séparément; plan de test dans [MATERIEL-J81.md](MATERIEL-J81.md). |

## Procédure qui a réussi

Le flash de `0.6.2-j81.2` est résumé dans [la fiche candidate](IMAGE-CANDIDATE-J81-0.6.2-j81.2.md), et la procédure antérieure dans [PROCEDURE-FLASH-J81.md](PROCEDURE-FLASH-J81.md). Orchard a écrit et vérifié le root, puis le système a signalé qu’il était prêt. SSH, locale, clavier de session, veille configurée, paquets principaux et `seatd` ont été contrôlés. Les essais visuels/tactiles, audio et périphériques restent à faire; le démarrage autonome après coupure n’est toujours pas démontré.

Les captures de l’interface, l’[inventaire applicatif](INVENTAIRE-APPLICATIONS.md) et le relevé des incidents sont disponibles dans [CAPTURES.md](CAPTURES.md), [INVENTAIRE-APPLICATIONS.md](INVENTAIRE-APPLICATIONS.md) et [PROBLEMES-ET-CORRECTIONS.md](PROBLEMES-ET-CORRECTIONS.md). Le détail de la chaîne de démarrage et de ses limites est dans [DEMARRAGE-J81.md](DEMARRAGE-J81.md).

## Prochaines étapes

Les missions et critères de sortie sont tenus dans [FEUILLE-DE-ROUTE.md](FEUILLE-DE-ROUTE.md). La `.3` est flashée et Orchard l’a déclarée prête; son système a reçu `omarchy update`. Le relevé actuel et les outils sont documentés. Les vidéos de thèmes sont gardées dans le travail de préparation pour la prochaine image; aucune construction ni procédure de flash n’est lancée dans cette étape. Conserver le partitionnement Linux déjà validé sur les 64 Go.

## Mise à jour Omarchy et Vibe — 22 décembre 2026

- `omarchy update` s’est terminé avec le code 0. Il a installé `omarchy-a 0.6.3-1`,
  `libnghttp2 1.72.0-1` et `python-filelock 4.3.0-1`. Les dépôts Orchard et Arch Linux
ARM ont été rendus vérifiables en initialisant et alimentant le trousseau pacman avec
leurs trousseaux officiels; aucune vérification de signature n’a été désactivée.
- Après mise à niveau, le hook tmpfiles a signalé que l’utilisateur `tablet` configuré
  par `omarchy-a 0.6.3` n’existe pas sur cette image, où le compte est `azoth`. Le relevé
  en RAM du 22 décembre montre `90-azoth` (règle sudo valide) et `90-tablet` présents
  ensemble. Le refus `sudo -n true` signifie qu’un mot de passe est exigé; il ne prouve
  pas que `azoth` a perdu son autorisation sudo. Orchard ne peut pas saisir ce mot de
  passe dans le redémarrage distant non interactif. La session graphique fonctionne
  selon la confirmation de l’utilisateur; le hook tmpfiles `tablet` reste à corriger
  dans l’image.
- Vibe CLI 3.2.7 a été installé par l’installateur officiel dans le compte utilisateur,
  avec un raccourci `.desktop` local prévu sous `~/.local/share/applications`. La
  commande est installée; ouverture effective du raccourci et configuration API
  restent à confirmer. Aucune clé API n’est incluse dans le dépôt.
- Le profil de l’image contient déjà 23 paquets de sécurité et réseau vérifiés en SSH
  après la mise à jour :
  `arch-audit`, `apparmor`, `audit`, `bind`, `clamav`, `fail2ban`,
  `gdb`, `htop`, `iperf3`, `lynis`, `lsof`, `mtr`, `nmap`, `nftables`, `rkhunter`,
  `strace`, `tcpdump`, `traceroute`, `usbguard`, `wireshark-cli`, `whois`, `yara` et
  `zaproxy`. Parmi les outils complémentaires vérifiés pour ARM64, `socat` est également
  présent. Les 19 autres paquets complémentaires essayés sont absents de l’image `.5`;
  leur ajout est inclus dans la candidate locale en préparation.
- L’accès USB/SSH a été rétabli avec autorisation d’accès réseau de l’hôte. En SSH,
  `sudo -v` répond explicitement que `azoth` ne peut pas utiliser sudo sur `xenomorph`.
  Les vérifications utilisateur fonctionnent; la réparation des règles système reste
  impossible sans session administrateur autorisée.

## Politique de preuve

- Un build réussi ne prouve pas le démarrage matériel.
- Une capture d’écran ne prouve pas le tactile physique.
- Un lancement par ordinateur ne prouve pas l’autonomie au démarrage.
- Une option amont documentée ne prouve pas son effet sur notre appareil.
- « Pris en charge » dans une matrice de compatibilité amont ne prouve pas chaque fonction matérielle ni le démarrage autonome.
- Les journaux, captures brutes, identifiants matériels, clés et artefacts d’installation restent hors du dépôt public.
