# Inventaire applicatif — image Omarchy A J81

État documentaire au 21 décembre 2026. Ce document sépare le relevé live SSH du snapshot historique conservé dans le dépôt.

## Relevé réel par SSH

Le 21 décembre 2026, une connexion SSH sur le lien USB a confirmé `Apple iPad Air 2 (Wi‑Fi)`, architecture `aarch64`, noyau `7.3.0-rc1-orchard-apple-4k`. Le système répondait et annonçait **643 paquets installés**. `df -h /` indiquait 59 Go au total, 7,1 Go utilisés et 52 Go disponibles.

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

Versions de composants relevées : `omarchy-a 0.6.2-4`, `quickshell 0.3.2.r7.g2b4501a-15`, `labwc 1:0.20.2-30`, `greetd 0.10.3-2.1`, `seatd 0.9.3-1`, `nmap 7.993-2` et `wireshark-cli 5.0.0-1`.

Le relevé ciblé n’a trouvé ni suite de traitement de texte ni éditeur classique (`nvim`, `vim`, `nano`), ni outil de dessin (GIMP, Krita, Inkscape, Pinta), ni lecteur ou logiciel musical (mpv, VLC, Audacity, Ardour, LMMS). `Little Arms 0.1.2-1` est un client terminal/multiplexeur pour Rex. PipeWire et FFmpeg sont présents comme composants multimédia, sans interface de lecture musicale.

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
- Pas de preuve d’intégration de Mistral ou d’un autre assistant IA dans les applications de l’iPad. Aucun réglage d’API ne doit être commité; une clé éventuelle doit rester dans une configuration locale ignorée par Git.
- Pas de matrice vérifiée des applications qui s’ouvrent, sont utilisables au tactile et survivent à un redémarrage.
- Pas de mesure publiée de la place disque, de la consommation mémoire ou des performances par application.

## Améliorations applicatives proposées

1. Confirmer le menu `Apps` au tactile, ouvrir plusieurs applications, revenir au menu et répéter après redémarrage.
2. Créer une matrice d’applications avec nom du paquet, lanceur, statut de démarrage, usage tactile, langue, réseau requis et mémoire approximative.
3. Vérifier la liste réelle des lanceurs sur l’iPad et expliquer l’entrée `ZAP` avant de l’ajouter au catalogue.
4. Simplifier le parcours français : libellés, clavier AZERTY, recherche, retour au menu et réglages d’écran/veille.
5. Si un assistant Mistral est retenu, choisir d’abord une interface compatible avec le petit écran, définir les données envoyées, stocker la clé hors dépôt et mesurer l’usage réseau et mémoire.
6. Garder l’outil d’administration comme outil de maintenance, avec plans lisibles, contrôle du J81, dépendances, espace disponible et compte rendu expurgé.

La validation des interfaces et applications relève de M06 dans la [feuille de route](FEUILLE-DE-ROUTE.md); les résultats observés doivent aussi mettre à jour le [suivi](SUIVI.md).
