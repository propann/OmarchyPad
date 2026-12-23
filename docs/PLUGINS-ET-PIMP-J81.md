# Plugins Omarchy et pistes de personnalisation du J81

## État relevé sur la tablette

Inventaire demandé à Quickshell par `omarchy-shell shell listPlugins` après connexion SSH :

- 45 plugins de première partie connus du shell : 24 activés, 21 désactivés.
- Aucun plugin tiers découvert dans `~/.config/omarchy/plugins/`.
- La barre intégrée `omarchy.bar` est active.
- `omarchy plugin list` n’est pas pris en charge par le CLI du port Labwc. L’IPC Quickshell `listPlugins` fonctionne.

Plugins activés : Audio, Background, Bar, Battery, Bluetooth, Capture flash, Clock, Dev gallery, Disk speed test, Display, Home screen, Idle, Image picker, Indicators, Lock Screen, Network, Night Light, Notifications, Omarchy menu, On-screen display, Polkit Agent, Power, Speed Test et Wi-Fi QR.

Plugins désactivés : Active window, Agents, Clipboard, Control center, Dock, Dropbox, Elsewhen, Emojis, Keyboard layout, Media, Microphone, Omarchy update, On-screen keyboard, Overflow, Reminders, Remote Session, Spacer, System tray, Tailscale, Weather et Workspaces.

La configuration effective actuelle place en haut : menu, horloge, indicateurs DND/Stay Awake, audio, Bluetooth, réseau, écran et alimentation. Les raccourcis de l’écran d’accueil sont Folio, Foot et Omarchy Settings. Le fichier `shell.json` n’est pas présent; le shell expose une configuration par défaut.

## Pimper le système sans ajouter de dépendances

1. **Accueil tactile** : enrichir le dock avec Firefox, Krita, Audacity, Prism Launcher ou les applications utilisées souvent; activer le Dock si l’accueil actuel ne suffit pas.
2. **Confort quotidien** : ajouter presse-papiers et Emojis, puis tester le clavier visuel et les menus avec les doigts en portrait et paysage.
3. **Barre utile** : garder batterie, réseau, Bluetooth, luminosité et volume visibles; placer les raccourcis moins fréquents dans le tiroir ou le menu.
4. **Musique** : activer le plugin Media si le lecteur utilisé expose MPRIS, puis vérifier les boutons pause/suivant/précédent.
5. **Apparence** : les intros sont maintenant raccordées aux thèmes installés. Les boucles vidéo restent à mesurer avant activation, car le rendu logiciel `llvmpipe` a déjà saturé le CPU.
6. **Petits outils** : Wi-Fi QR, Speed Test, Disk speed test, Night Light, rappels et capture flash sont déjà intégrés; ils peuvent être exposés depuis le menu ou la barre selon l’espace tactile.

## Plugins tiers et compatibilité

Le catalogue public Omarchy propose des extensions QML, mais le mécanisme de commande `omarchy plugin` n’est pas disponible dans ce port J81. Il n’y a donc pas de plugin tiers installé ou activable par le flux officiel sur cette image. La documentation actuelle décrit `omarchy plugin add/enable` pour les versions qui fournissent ce CLI et précise que les plugins tiers s’exécutent dans le processus du shell avec les accès du compte utilisateur. Ne pas installer un plugin du catalogue sur le J81 avant de vérifier son manifeste, ses versions de Qt/Quickshell et son fonctionnement sous Labwc.

Références : [manuel officiel des plugins](https://omarchy.org/manual/shell-plugins/) et [référence du shell](https://github.com/omacom/omarchy/blob/quattro/docs/omarchy-shell.md).

## Ordre suggéré

1. Valider à l’écran le menu Apps, le clavier et la rotation portrait/paysage.
2. Si ces points sont stables, personnaliser l’accueil tactile et le dock avec les lanceurs réellement utilisés.
3. Activer un plugin intégré à la fois (Clipboard, Emojis, Media ou Reminders) et vérifier RAM, tactile et retour après veille.
4. N’évaluer un plugin tiers qu’après qualification explicite de compatibilité avec Omarchy A 0.6.3, Quickshell et Labwc.
