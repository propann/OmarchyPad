# OmarchyPad — Omarchy A sur iPad Air 2 J81

Prototype expérimental documentant le démarrage et l’installation d’Omarchy A sur un **iPad Air 2 Wi‑Fi (iPad5,3 / J81)**. Le résultat publié ici décrit une installation réalisée sur un appareil précis; il ne constitue pas une image prête à flasher ni une promesse de compatibilité pour d’autres iPad.

Le projet part d’un iPad volontairement laissé verrouillé sous iPadOS, avec l’objectif de lui donner une seconde chance en explorant un remplacement complet par Linux.

## Résultat observé

Le 21 décembre 2026, Omarchy A `0.6.2-j81.1` a été installé sur le stockage interne de 64 Go avec les outils Orchard v0.4.5 et le CLI hôte v0.4.37. Orchard a écrit puis vérifié l’image et a signalé `Omarchy A is ready`; l’appareil a ensuite été vu en mode Linux avec le système installé. Le premier démarrage graphique a nécessité un correctif temporaire en mémoire pour `seatd`.

Le démarrage autonome depuis l’iPad n’est pas validé. Après une coupure, la chaîne de démarrage dépend encore d’un ordinateur, d’USB et du mode DFU. Voir la [procédure observée](docs/PROCEDURE-FLASH-J81.md) et le [suivi des validations et limites](docs/SUIVI.md).

## Avant toute manipulation

La procédure efface le stockage interne sélectionné et remplace iPadOS. La tentative de sauvegarde documentée a échoué avant l’effacement; aucune sauvegarde iPadOS n’était disponible. Ne pas continuer sans accepter explicitement la perte des données et sans vérifier le modèle exact, l’alimentation et les fichiers utilisés.

## Contenu

- [`docs/PROCEDURE-FLASH-J81.md`](docs/PROCEDURE-FLASH-J81.md) — étapes réellement suivies et contrôles de sortie.
- [`docs/SUIVI.md`](docs/SUIVI.md) — état, limites connues et prochaines validations.
- [`docs/PROBLEMES-ET-CORRECTIONS.md`](docs/PROBLEMES-ET-CORRECTIONS.md) — incidents observés, contournements et corrections en attente.
- [`docs/CAPTURES.md`](docs/CAPTURES.md) — captures du menu, de la recherche et de l’accueil.
- [`docs/BRANCHES.md`](docs/BRANCHES.md) — stratégie Git pour les contributions.
- [`tools/omarchy-admin-j81/`](tools/omarchy-admin-j81/) — menu facultatif de diagnostics et de profils de paquets ARM64.

Les images de système, firmwares, clés de démarrage, caches, captures brutes et journaux machine ne sont pas distribués dans ce dépôt. Le petit catalogue `image.json` du module d’administration est un relevé de paquets de l’image Omarchy A 0.6.2-1; sur la tablette, le script interroge le système démarré.

## Références amont

- [Orchard — contrat de démarrage](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md)
- [Orchard — outils hôte](https://github.com/OrchardLinux/tools)
- [Omarchy A](https://github.com/OrchardLinux/omarchy-a)

Le CLI Orchard utilisé pour l’essai est une version historique épinglée dans le compte rendu; vérifier la documentation amont actuelle avant d’installer ou de mettre à jour des outils.

## Licence

Les fichiers originaux sont publiés sous [MIT](LICENSE). Cette licence ne remplace pas celles des composants, marques, fonds d’écran ou autres éléments tiers visibles dans les captures.
