# Inventaire applicatif — image Omarchy A J81

État documentaire consolidé au 22 décembre 2026. Le relevé par SSH décrit l’installation `.5`; la section candidate décrit la `.3`, auditée localement mais non flashée.

## Relevé réel par SSH

Le 21 décembre 2026, une connexion SSH sur le lien USB a confirmé `Apple iPad Air 2 (Wi‑Fi)`, architecture `aarch64`, noyau `7.3.0-rc1-orchard-apple-4k`. Le système répondait et annonçait **643 paquets installés**. `df -h /` indiquait 59 Go au total, 7,1 Go utilisés et 52 Go disponibles.

Après l’installation ciblée de `uv`, QMMP, Audacity et mpv, un second relevé a compté **674 paquets gérés par pacman**. La racine avait 59 Go au total et 51 Go disponibles. Mistral Vibe 3.2.7 a été installé séparément dans l’espace utilisateur par `uv`; ses 97 dépendances Python ne font pas partie du compte pacman.

Les lanceurs présents sous `/usr/share/applications` au moment du relevé étaient :

| Application | Lanceur / commande | Paquet et version relevés |
| --- | --- | --- |
| Files | `folio.desktop` → `folio` | `folio-touch 0.4.0.402.gf791569d306-1` |
| Firefox | `firefox.desktop` → `/usr/lib/firefox/firefox %u` | `firefox 162.0.2-1` |
| Calculator | `omacalc.desktop` → `omacalc` | `omacalc 0.4.2-1` |
| Camera | `org.orchardlinux.camera.desktop` → `omacam` | `omacam 0.1.2-3` |
| Omactivity | `omactivity.desktop` → `omactivity` | `omactivity 0.1.1-1` |
| Omaweb | `org.orchardlinux.omaweb.desktop` → `omaweb %u` | `omaweb 0.1.1-3` |
| ZAP | `zaproxy.desktop` → `zaproxy` | `zaproxy 2.17.0-4` |
| Little Arms | `little-arms.desktop` → `little-arms %U` | Lanceur présent; paquet/version non relevés dans cette commande |
| Settings | `org.omarchy.settings.desktop` → `omarchy-settings` | Lanceur présent; paquet/version non relevés dans cette commande |
| Foot | `foot.desktop` → `foot` | Terminal présent |

Autres lanceurs présents : Foot Client/Server, `lstopo`, et les utilitaires caméra `qv4l2`/`qvidcap`. Un lanceur présent ne prouve pas encore son ouverture ni son utilisabilité au tactile.

## Audio et musique installés

Ces outils ont été ajoutés après le premier relevé :

| Outil | Paquet/version | Usage |
| --- | --- | --- |
| QMMP | `qmmp 2.4.2-1` | Lecteur audio avec interface et listes de lecture. |
| Audacity | `audacity 1:3.7.9-2` | Enregistrement et édition de formes d’onde audio. |
| mpv | `mpv 1:0.42.0-4` | Lecture audio et vidéo. |

PipeWire et FFmpeg étaient déjà présents. Les lanceurs `qmmp.desktop`, `audacity.desktop` et `mpv.desktop` ont été confirmés après installation. L’ouverture et la sortie audio n’ont pas encore été testées depuis l’écran.

**Sur le relevé SSH de l’installation `.5`, LMMS et Audacious étaient absents.** La transaction qui les incluait avait échoué avant installation parce que le miroir ARM avait renvoyé `404` pour `fluidsynth 2.6.3-1`. Le rootfs de la candidate `.3` contient maintenant les deux paquets; l’ouverture et le comportement restent à tester sur l’iPad.

## Assistant IA et outils de développement/sécurité

- **Mistral Vibe CLI** : installé sur la machine Omarchy hôte, pas dans l’image J81, version `3.2.7`; `vibe --version` répond via `~/.local/bin`. Aucun compte/API n’a été configuré; aucune clé ne doit entrer dans Git ou l’image.
- **Tests et réseau** : `nmap 7.993-2`, `wireshark-cli 5.0.0-1`, `tcpdump`, `iperf3`, `mtr`, `bind`, `whois`, `socat`, `curl`, `wget`.
- **Sécurité** : ZAP (`zaproxy 2.17.0-4`), `arch-audit`, `audit`, `clamav`, `lynis`, `nftables`, `rkhunter`, `yara`.
- **Diagnostic/développement** : `gdb`, `binutils`, `elfutils`, `strace`, `ltrace`, `git`, `python-pipx`, `jq`, `fzf`.
- **Connexion/matériel** : `libimobiledevice`, `libinput`, `pciutils`, `usbutils`, Bluetooth et NetworkManager.

## Outils présents par profil d’administration

Intersection réelle entre les paquets installés et les 15 profils de `tools/omarchy-admin-j81/profils.txt` (les noms répétés entre profils le sont volontairement) :

| Profil | Outils réellement installés |
| --- | --- |
| Léger | `iproute2`, `iputils`, `jq` |
| Système | `ltrace`, `procps-ng`, `psmisc`, `strace`, `util-linux` |
| Réseau | `bind`, `curl`, `ethtool`, `iperf3`, `iproute2`, `iputils`, `mtr`, `openssl`, `socat`, `tcpdump`, `wget`, `whois`, `wireshark-cli` |
| Stockage | `cryptsetup`, `dosfstools`, `e2fsprogs`, `mdadm`, `parted` |
| Sauvegarde | `tar`, `zstd` |
| Sécurité | `arch-audit`, `audit`, `clamav`, `lynis`, `nftables`, `rkhunter`, `yara` |
| Identités | `gnupg`, `libfido2` |
| Journaux | `fzf`, `jq` |
| Automatisation | `git`, `python-pipx` |
| Matériel | `libimobiledevice`, `libinput`, `pciutils`, `usbutils` |
| Diagnostic | `binutils`, `elfutils`, `gdb` |
| Conteneurs, virtualisation, supervision | Aucun des paquets proposés dans ces profils n’est installé. |

`sqlite` est le seul paquet du profil Services présent. Ces listes couvrent les paquets proposés par cet utilitaire, pas toutes les dépendances système installées.

Versions de composants relevées : `omarchy-a 0.6.2-4`, `quickshell 0.3.2.r7.g2b4501a-15`, `labwc 1:0.20.2-30`, `greetd 0.10.3-2.1`, `seatd 0.9.3-1`, `nmap 7.993-2` et `wireshark-cli 5.0.0-1`.

Le relevé initial n’a trouvé ni suite de traitement de texte ni éditeur classique (`nvim`, `vim`, `nano`), ni outil de dessin (GIMP, Krita, Inkscape, Pinta), ni lecteur musical. Depuis, QMMP, Audacity et mpv ont été installés. `Little Arms 0.1.2-1` est un client terminal/multiplexeur pour Rex. PipeWire et FFmpeg sont présents comme composants multimédia.

`greetd`, `seatd`, `bluetooth` et `NetworkManager` étaient actifs au moment du contrôle. `labwc`, `quickshell` et `foot` figuraient parmi les processus de session; aucun des lanceurs applicatifs de la liste ci-dessus n’était actif à cet instant.

L’unité `omarchy-channel-edge.service` était en échec. Son journal montre que la synchronisation des dépôts n’a pas pu résoudre `pkgs.omarchy.org`, `github.com` et `mirror.archlinuxarm.org`. Pacman a également demandé une clé PGP inconnue dans cette tentative. La synchronisation des bases a échoué et le service s’est terminé avec le code 1. Ne pas relancer cette bascule avant d’avoir décidé si le canal edge/noyau de développement est voulu et vérifié la connectivité et la confiance de la clé.

Ce relevé live corrige plusieurs écarts du snapshot ci-dessous : celui-ci ne contient que 533 paquets et est issu d’une ancienne image. L’iPad actuel a bien `zaproxy` et son lanceur `ZAP`; cette application n’est donc plus à identifier.

## Socle observé dans le snapshot

`tools/omarchy-admin-j81/image.json` contient 533 noms de paquets installés dans le snapshot Omarchy A 0.6.2-1. Il comprend notamment :

| Couche | Paquets relevés | Ce que cela établit |
| --- | --- | --- |
| Session graphique | `quickshell`, `labwc`, `greetd`, `seatd` | Les composants de session figurent dans le snapshot; le premier bureau a toutefois nécessité un contournement runtime de `seatd`. |
| Terminal et shell | `foot`, `bash`, `starship` | Un terminal et les composants de shell sont présents dans le snapshot. |
| Réseau et radio | `networkmanager`, `bluez`, `bluez-utils`, `wpa_supplicant` | Les composants logiciels sont inclus; cela ne valide pas les radios physiques du J81. |
| Audio et vidéo | `pipewire`, `wireplumber`, `ffmpeg`, `v4l-utils` | Des briques multimédia sont incluses; cela ne valide pas haut-parleurs, micros ou caméras. |
| Applications Omarchy/Orchard | `omarchy-a`, `omactivity`, `omacam`, `omacalc`, `omafox`, `omaweb`, `omarchy-speedtest` | Les paquets sont dans le relevé de l’image, sans preuve que chaque lanceur fonctionne sur l’appareil. |
| Applications générales | `firefox`, `folio-touch` | Les paquets figurent dans le snapshot; lancement et usage tactile restent à vérifier. |

Les captures publiées montrent Calculator, Camera, Firefox, Omactivity, Omaweb et une entrée nommée `ZAP`. Le relevé SSH réel relie maintenant cette dernière à `zaproxy` et `zaproxy.desktop`.

## Menu et état de validation

- La capture montre `Apps` dans le menu racine et une capture distincte de recherche d’applications.
- Le correctif du fournisseur `apps` est documenté; l’ouverture tactile effective de la liste reste à confirmer sur l’iPad déverrouillé.
- Le clavier physique Bluetooth a été signalé fonctionnel par l’utilisateur. Le clavier tactile AZERTY a été observé dans une session, mais sa persistance au démarrage reste à vérifier.
- La veille a été configurée pour retarder l’extinction de l’écran; le délai réel et la reprise tactile sont à retester après stabilisation du boot.
- Le relevé de paquets et de lanceurs est réel; l’ouverture de chaque application, le tactile dans chacune et la persistance après redémarrage restent à tester.

## Outil d’administration déjà présent

`tools/omarchy-admin-j81/` contient un menu texte `gum`, une commande `admin`, un instantané de paquets et 15 profils : léger, système, réseau, stockage, sauvegarde, sécurité, identités, journaux, automatisation, conteneurs, virtualisation, services, supervision, matériel et diagnostic.

L’outil peut afficher un bilan, préparer un plan et demander une installation explicite sur un J81 reconnu. Le snapshot compte 145 paquets dans le catalogue de profils. En mode hors ligne, l’outil s’appuie sur `image.json`; le plan n’est donc pas une mesure de l’état courant des dépôts. L’outil n’installe pas de profil automatiquement, ne flashe pas et ne configure pas les services.

## Ce qui n’est pas encore présent ou démontré

- Pas d’application OmarchyPad dédiée ni de tableau de bord graphique pour les diagnostics.
- Vibe est installé, mais pas encore connecté à un compte Mistral ou à une API. Ne pas enregistrer de clé dans Git.
- Sur l’installation `.5`, `nvim`, `vim` et `nano` étaient absents; LibreOffice, GIMP, Krita, Inkscape, Audacious et LMMS sont présents dans le manifeste `.3`.
- Pas de matrice vérifiée des applications qui s’ouvrent, sont utilisables au tactile et survivent à un redémarrage.
- Les applications audio nouvellement installées ne sont pas encore validées en lecture/enregistrement avec le matériel du J81.

## Catalogue présent dans la candidate `.3`

Le relevé SSH ci-dessus décrit l’installation précédente; il ne décrit pas le
manifeste de l’image en préparation. La candidate `.3` a été construite et
auditée par Orchard (2 800 fichiers de bureau vérifiés, matériel non validé).
Le manifeste local prévoit les interfaces graphiques suivantes :

| Section du menu Apps | Applications prévues | Remarque |
| --- | --- | --- |
| Bureau / navigation | Files, Firefox, Omaweb, Calculator, Camera, Settings, Omactivity | Lanceurs fournis par Omarchy A et Orchard. |
| Documents | LibreOffice, dictionnaires et orthographe française | Suite bureautique complète; démarrer un seul gros programme à la fois sur les 2 Go de RAM. |
| Dessin | GIMP, Krita, Inkscape | Retouche raster, peinture et dessin vectoriel. |
| Audio / vidéo | Audacious, Audacity, LMMS, QMMP, mpv | Écoute, montage/enregistrement, composition et lecture vidéo; pilotes et latence audio J81 à tester. |
| Réseau / sécurité graphique | OWASP ZAP, Wireshark Qt | ZAP est déjà une interface graphique; `.3` inclut le groupe `wireshark`, le service `dumpcap` à privilèges limités et un hook pacman. |
| Jeux | Prism Launcher, Luanti | Prism dépend de Java; fluidité et mémoire Minecraft restent à mesurer. |

Le lanceur Apps charge les fichiers `.desktop` présents dans le système et filtre
les entrées masquées. Les programmes sans interface propre (Nmap, tcpdump,
masscan, hashcat, binwalk, etc.) restent des commandes à lancer dans Foot : le
menu ne leur invente pas de faux boutons graphiques. L’archive `.3` confirme
les lanceurs attendus; seule une ouverture visuelle sur
l’iPad pourra valider le tactile, le rendu et la mémoire.

OWE est intégré comme service de fond animé du shell, pas comme un lanceur Apps.
Le paquet ARM64 est présent dans `.3`; son démarrage après disponibilité de
Quickshell est dans la source. Rendu, verrouillage et reprise sous Labwc ne sont
pas encore prouvés sur matériel.

## Améliorations applicatives proposées

1. Confirmer le menu `Apps` au tactile, ouvrir plusieurs applications, revenir au menu et répéter après redémarrage.
2. Créer une matrice d’applications avec nom du paquet, lanceur, statut de démarrage, usage tactile, langue, réseau requis et mémoire approximative.
3. Tester la lecture QMMP/mpv et l’entrée/sortie Audacity; confirmer Bluetooth audio si un casque ou haut-parleur est utilisé.
4. Lancer `vibe --setup` depuis le terminal tactile et authentifier le compte sans inscrire de secret dans Git.
5. Décider si l’on veut une mise à jour Omarchy complète pour resynchroniser les paquets nécessaires à LMMS; ne pas lancer `pacman -Sy` isolément.
6. Simplifier le parcours français : libellés, clavier AZERTY, recherche, retour au menu et réglages d’écran/veille.
7. Garder l’outil d’administration comme outil de maintenance, avec plans lisibles, contrôle du J81, dépendances, espace disponible et compte rendu expurgé.

La validation des interfaces et applications relève de M06 dans la [feuille de route](FEUILLE-DE-ROUTE.md); les résultats observés doivent aussi mettre à jour le [suivi](SUIVI.md).
