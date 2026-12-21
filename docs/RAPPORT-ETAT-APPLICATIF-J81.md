# Rapport d’état applicatif — iPad Air 2 J81

**Relevé et contrôle après installation :** 21 décembre 2026

**Méthode :** relevé SSH en lecture seule, puis vérification après installations ciblées

**Cible confirmée :** Apple iPad Air 2 Wi‑Fi, architecture `aarch64`

## Résumé

Le système répond par SSH. Il annonce Omarchy A `0.6.2-4`, le noyau `7.3.0-rc1-orchard-apple-4k` et **674 paquets gérés par pacman** après l’ajout ciblé de l’outillage audio. Les lanceurs Files, Firefox, Calculator, Camera, Omactivity, Omaweb, ZAP, Little Arms, Settings, Foot, QMMP, Audacity et mpv sont présents. ZAP est identifié sans ambiguïté comme `zaproxy`.

La racine dispose de 59 Go, dont environ 8 Go utilisés et 51 Go libres. Vibe CLI `3.2.7` est installé pour l’utilisateur, la commande `vibe` est dans le PATH des nouveaux shells, mais aucune authentification Mistral/API n’est configurée. `greetd`, `seatd`, Bluetooth et NetworkManager étaient actifs au dernier relevé. La présence des lanceurs ne prouve pas encore leur fonctionnement au tactile.

## Applications et versions relevées

| Application | Paquet | Version relevée | État vérifié |
| --- | --- | --- | --- |
| Files | `folio-touch` | `0.4.0.402.gf791569d306-1` | Paquet et lanceur présents |
| Firefox | `firefox` | `162.0.2-1` | Paquet et lanceur présents |
| Calculator | `omacalc` | `0.4.2-1` | Paquet et lanceur présents |
| Camera | `omacam` | `0.1.2-3` | Paquet et lanceur présents |
| Omactivity | `omactivity` | `0.1.1-1` | Paquet et lanceur présents |
| Omaweb | `omaweb` | `0.1.1-3` | Paquet et lanceur présents |
| ZAP | `zaproxy` | `2.17.0-4` | Paquet et lanceur présents |
| Little Arms | non relevé | non relevée | Lanceur présent |
| Settings | `omarchy-settings` | non relevée | Lanceur présent |
| Foot | `foot` | non relevée | Lanceur présent |
| QMMP | `qmmp` | `2.4.2-1` | Installé; ouverture à tester |
| Audacity | `audacity` | `1:3.7.9-2` | Installé; enregistrement à tester |
| mpv | `mpv` | `1:0.42.0-4` | Installé; lecture à tester |
| Vibe CLI | `mistral-vibe` via uv | `3.2.7` | `vibe --version` répond; authentification à faire |

Les outils `nmap 7.993-2` et `wireshark-cli 5.0.0-1` sont également installés. Vibe n’est pas un paquet pacman ni un lanceur graphique : c’est un outil CLI installé par uv dans le compte utilisateur.

La commande `vibe` correspond à Mistral Vibe CLI, installé par `uv tool install --python 3.14 mistral-vibe==3.2.7`; le binaire répond à `vibe --version`. Vibe est un outil CLI, pas une application graphique. Il faudra lancer `vibe --setup` dans le terminal pour authentifier le compte ou configurer une API.

Pas de traitement de texte ni d’éditeur simple, ni d’application de dessin repérés. QMMP, Audacity et mpv sont installés comme lecteur/audio et outils multimédia. LMMS et Audacious restent absents : l’installation groupée initiale a échoué avant transaction à cause d’un `404` du miroir sur `fluidsynth 2.6.3-1`. L’installation ciblée sans ces deux paquets a réussi. Le renouvellement des bases pourrait demander une mise à jour Omarchy complète; aucune mise à jour générale n’a été lancée.

## Écriture, dessin et musique

| Usage | État du relevé | Détail |
| --- | --- | --- |
| Traitement de texte | Aucun logiciel repéré | Aucun paquet ou lanceur LibreOffice Writer, AbiWord, OnlyOffice ou équivalent repéré. Aucun éditeur texte classique (`nvim`, `vim`, `nano`) n’est installé. |
| Dessin | Aucune application repérée | Aucun paquet ou lanceur GIMP, Krita, Inkscape, Pinta ou équivalent repéré. `omacam` est le lanceur Camera; `qv4l2`/`qvidcap` sont des utilitaires vidéo, pas des outils de dessin. |
| Musique | Lecteur et édition audio installés | QMMP lit la musique; Audacity sert à enregistrer/éditer; mpv lit les médias. Pas encore de station de production musicale : LMMS n’a pas pu être installé à cause du `404` sur `fluidsynth`. PipeWire et FFmpeg sont aussi présents comme infrastructure. |

`Little Arms 0.1.2-1` est un client Linux pour Rex, décrit comme terminal/multiplexeur. Ce n’est ni un traitement de texte ni une application de création graphique.

## État de la session et des services

La session graphique utilise `labwc 1:0.20.2-30` et `quickshell 0.3.2.r7.g2b4501a-15`. Au moment du relevé, les processus applicatifs visibles parmi les noms contrôlés étaient `labwc`, `quickshell` et `foot`; Firefox, Files, Calculator, Camera, Omactivity, Omaweb et ZAP n’étaient pas lancés.

Les services `greetd`, `seatd`, `bluetooth` et `NetworkManager` étaient actifs. Une unité était en échec : `omarchy-channel-edge.service`. Son journal montre un échec DNS pendant la synchronisation des dépôts (`pkgs.omarchy.org`, GitHub et le miroir Arch Linux ARM), puis une erreur de clé PGP inconnue. La synchronisation des bases a échoué et le service s’est terminé avec le code 1. La bascule edge/noyau de développement n’a pas été relancée.

## Conclusion et suite

La tablette contient désormais navigateur, fichiers, calculatrice, caméra, applications Omarchy, ZAP, outils réseau, lecteur QMMP, éditeur audio Audacity, mpv et Vibe CLI. La priorité applicative est maintenant de tester le parcours réel sur l’écran : ouvrir `Apps`, lancer chaque application, vérifier tactile/clavier, revenir au menu, puis répéter après redémarrage.

Le service de bascule edge est un sujet réseau et de confiance de paquets distinct du menu Apps. Il faut d’abord décider si ce canal est souhaité et vérifier la résolution DNS et la clé attendue avant toute nouvelle tentative. L’authentification de Vibe reste à faire; sa clé API ne doit jamais être enregistrée dans Git. LMMS peut être repris après décision sur une mise à jour système complète via `omarchy update`.

Les commandes, lanceurs et détails du snapshot historique sont dans l’[inventaire applicatif](INVENTAIRE-APPLICATIONS.md). Le [suivi du projet](SUIVI.md) garde la liste des fonctions restant à valider.
