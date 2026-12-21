# Rapport d’état applicatif — iPad Air 2 J81

**Relevé :** 21 décembre 2026, 17:23 CET

**Méthode :** connexion SSH en lecture seule sur le lien USB

**Cible confirmée :** Apple iPad Air 2 Wi‑Fi, architecture `aarch64`

## Résumé

Le système répond par SSH. Il annonce Omarchy A `0.6.2-4`, le noyau `7.3.0-rc1-orchard-apple-4k` et **643 paquets installés**. Les lanceurs Files, Firefox, Calculator, Camera, Omactivity, Omaweb, ZAP, Little Arms, Settings et Foot sont présents. ZAP est identifié sans ambiguïté comme `zaproxy`.

La racine dispose de 59 Go, dont 7,1 Go utilisés et 52 Go libres. `greetd`, `seatd`, Bluetooth et NetworkManager étaient actifs. Cela confirme la présence logicielle des applications et services, mais pas leur fonctionnement au tactile. Aucun des lanceurs applicatifs relevés n’était en cours d’exécution lors de la lecture des processus.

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

Les outils `nmap 7.993-2` et `wireshark-cli 5.0.0-1` sont également installés. Aucun paquet ni lanceur portant un nom Mistral, Ollama, OpenAI, assistant ou ChatGPT n’a été trouvé lors du contrôle ciblé.

## Écriture, dessin et musique

| Usage | État du relevé | Détail |
| --- | --- | --- |
| Traitement de texte | Aucun logiciel repéré | Aucun paquet ou lanceur LibreOffice Writer, AbiWord, OnlyOffice ou équivalent repéré. Aucun éditeur texte classique (`nvim`, `vim`, `nano`) n’est installé. |
| Dessin | Aucune application repérée | Aucun paquet ou lanceur GIMP, Krita, Inkscape, Pinta ou équivalent repéré. `omacam` est le lanceur Camera; `qv4l2`/`qvidcap` sont des utilitaires vidéo, pas des outils de dessin. |
| Musique | Aucun lecteur ou logiciel de production repéré | Pas de lanceur ou paquet mpv, VLC, Audacity, Ardour, LMMS ou lecteur similaire. PipeWire et FFmpeg sont présents comme infrastructure audio/vidéo, pas comme interface de bibliothèque musicale. |

`Little Arms 0.1.2-1` est un client Linux pour Rex, décrit comme terminal/multiplexeur. Ce n’est ni un traitement de texte ni une application de création graphique.

## État de la session et des services

La session graphique utilise `labwc 1:0.20.2-30` et `quickshell 0.3.2.r7.g2b4501a-15`. Au moment du relevé, les processus applicatifs visibles parmi les noms contrôlés étaient `labwc`, `quickshell` et `foot`; Firefox, Files, Calculator, Camera, Omactivity, Omaweb et ZAP n’étaient pas lancés.

Les services `greetd`, `seatd`, `bluetooth` et `NetworkManager` étaient actifs. Une unité était en échec : `omarchy-channel-edge.service`. Son journal montre un échec DNS pendant la synchronisation des dépôts (`pkgs.omarchy.org`, GitHub et le miroir Arch Linux ARM), puis une erreur de clé PGP inconnue. La synchronisation des bases a échoué et le service s’est terminé avec le code 1. La bascule edge/noyau de développement n’a pas été relancée.

## Conclusion et suite

La tablette contient déjà un ensemble utilisable sur le papier : navigateur, fichiers, calculatrice, caméra, applications Omarchy, ZAP et outils réseau. La priorité applicative est maintenant de tester le parcours réel sur l’écran : ouvrir `Apps`, lancer chaque application, vérifier tactile/clavier, revenir au menu, puis répéter après redémarrage.

Le service de bascule edge est un sujet réseau et de confiance de paquets distinct du menu Apps. Il faut d’abord décider si ce canal est souhaité et vérifier la résolution DNS et la clé attendue avant toute nouvelle tentative. L’intégration Mistral reste un travail à concevoir; sa clé API ne doit jamais être enregistrée dans Git.

Les commandes, lanceurs et détails du snapshot historique sont dans l’[inventaire applicatif](INVENTAIRE-APPLICATIONS.md). Le [suivi du projet](SUIVI.md) garde la liste des fonctions restant à valider.
