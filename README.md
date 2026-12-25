# OmarchyPad — Omarchy A sur iPad Air 2 J81

Prototype expérimental documentant le démarrage et l’installation d’Omarchy A sur un **iPad Air 2 Wi‑Fi (iPad5,3 / J81)**. Le résultat publié ici décrit une installation réalisée sur un appareil précis; il ne constitue pas une image prête à flasher ni une promesse de compatibilité pour d’autres iPad.

<p align="center">
  <img src="docs/assets/omarchypad-pixel-art.webp" alt="Illustration pixel art d’un iPad sous Omarchy relié à un hôte et à un analyseur OLED" width="100%">
  <br><em>OmarchyPad — une seconde vie Linux pour le J81, avec démarrage DFU assisté.</em>
</p>

Le projet part d’un iPad dont l’accès à iPadOS était verrouillé et explore une seconde chance par remplacement complet avec Linux. Le dépôt ne décrit pas de contournement d’un verrouillage d’activation ou d’un compte Apple.

## Résultat observé

Le 22 décembre 2026, la candidate Omarchy A `0.6.4-j81.3` a été flashée sur un iPad Air 2 Wi‑Fi J81 et déclarée prête par Orchard. Le volume Linux ext4 utilise la partition de 63 Gio et laisse 51 Gio disponibles. Omarchy a ensuite été mis à jour en `0.6.3-1`; les applications et le matériel restent en cours de validation. Le démarrage autonome n’est pas démontré. La [procédure de flash](docs/PROCEDURE-FLASH-J81.md) distingue l’installation initiale sur tout le stockage de ce reflash Linux.

Le démarrage autonome depuis l’iPad n’est pas validé. Le contrat Orchard décrit un lancement où l’hôte charge m1n1; son option d’autodémarrage sélectionne ensuite l’entrée Linux, mais ne prouve pas qu’un iPad éteint peut démarrer sans l’hôte. En revanche, une fois l’iPad en DFU, la relance depuis l’ordinateur a été observée à plusieurs reprises et mesurée à 11 secondes. Voir la [chaîne de démarrage](docs/DEMARRAGE-J81.md), la [procédure observée](docs/PROCEDURE-FLASH-J81.md), le [suivi](docs/SUIVI.md) et la [feuille de route numérotée](docs/FEUILLE-DE-ROUTE.md).

```mermaid
flowchart LR
  D[DFU manuel] --> H[Hôte Linux + Orchard]
  H --> M[m1n1 chargé depuis l’hôte]
  M --> L[Omarchy A sur le stockage interne]
  L --> W[Labwc et applications ARM64]
  L -. redémarrage autonome non démontré .-> D
```

## Avant toute manipulation

La procédure efface le stockage interne sélectionné et remplace iPadOS. La tentative de sauvegarde documentée a échoué avant l’effacement; aucune sauvegarde iPadOS n’était disponible. Ne pas continuer sans accepter explicitement la perte des données et sans vérifier le modèle exact, l’alimentation et les fichiers utilisés.

## Contenu

- [`docs/PROCEDURE-FLASH-J81.md`](docs/PROCEDURE-FLASH-J81.md) — étapes réellement suivies et contrôles de sortie.
- [`tools/boot-j81/`](tools/boot-j81/README.md) — scripts de diagnostic reproductibles et recette de contrôle après flash.
- [`docs/ANIMATIONS-J81.md`](docs/ANIMATIONS-J81.md) — préparation des vidéos officielles pour les thèmes, profils portrait/paysage et limites du rendu OWE.
- [`docs/PLUGINS-ET-PIMP-J81.md`](docs/PLUGINS-ET-PIMP-J81.md) — plugins Quickshell présents, état activé, limites du CLI Labwc et pistes tactiles.
- [`docs/FLASH-AUTRE-PC.md`](docs/FLASH-AUTRE-PC.md) — flasher depuis n’importe quel PC, puis tout installer en un script.
- [`docs/REDEMARRAGE-J81.md`](docs/REDEMARRAGE-J81.md) — redémarrer une tablette allumée sans DFU : soft-reboot, puis kexec.
- [`docs/BLACKARCH-J81.md`](docs/BLACKARCH-J81.md) — ajouter les outils BlackArch à Omarchy A.
- [`docs/DEMARRAGE-J81.md`](docs/DEMARRAGE-J81.md) — chaîne de démarrage observée, dix méthodes recensées, pourquoi l’hôte reste nécessaire.
- [`docs/ARCHITECTURE-DEMARRAGE.md`](docs/ARCHITECTURE-DEMARRAGE.md) — quatre scénarios de démarrage, cinq couches, état des briques et ordre des chantiers.
- [`docs/PLAN-PROCHAINE-IMAGE.md`](docs/PLAN-PROCHAINE-IMAGE.md) — correctifs de configuration et critères de la prochaine image.
- [`docs/PAQUETS-IMAGE-J81.md`](docs/PAQUETS-IMAGE-J81.md) — installation complète dès le premier démarrage : 142 paquets, dépôts et volume.
- [`docs/MATERIEL-J81.md`](docs/MATERIEL-J81.md) — matrice amont du J81 confrontée à l’état observé, et pistes concrètes (veille, GPU, firmwares).
- [`docs/CLAVIER-AZERTY-J81.md`](docs/CLAVIER-AZERTY-J81.md) — diagnostic du clavier tactile QWERTY, correction en overlay, réinstallation et retour arrière.
- [`docs/SUIVI.md`](docs/SUIVI.md) — état, limites connues et prochaines validations.
- [`docs/PROBLEMES-ET-CORRECTIONS.md`](docs/PROBLEMES-ET-CORRECTIONS.md) — incidents observés, contournements et corrections en attente.
- [`docs/CAPTURES.md`](docs/CAPTURES.md) — captures du menu, de la recherche et de l’accueil.
- [`docs/PRESENTATION-COMMUNAUTE.md`](docs/PRESENTATION-COMMUNAUTE.md) — présentation courte prête à partager, en français, anglais et espagnol.
- [`docs/BRANCHES.md`](docs/BRANCHES.md) — stratégie Git pour les contributions.
- [`AGENTS.md`](AGENTS.md) — contexte et règles communs aux agents IA.
- [`docs/FEUILLE-DE-ROUTE.md`](docs/FEUILLE-DE-ROUTE.md) — missions numérotées et critères de sortie.
- [`docs/INVENTAIRE-APPLICATIONS.md`](docs/INVENTAIRE-APPLICATIONS.md) — applications et outils réels regroupés par section, avec versions et manques.
- [`docs/RAPPORT-ETAT-APPLICATIF-J81.md`](docs/RAPPORT-ETAT-APPLICATIF-J81.md) — compte rendu du relevé SSH réel de la tablette.
- [`docs/PROFIL-IMAGE-J81.md`](docs/PROFIL-IMAGE-J81.md) — profil français, catalogue logiciel, sécurité ARM64 et évaluation Minecraft pour la prochaine image.
- [`tools/omarchy-admin-j81/`](tools/omarchy-admin-j81/) — menu facultatif de diagnostics et de profils de paquets ARM64.
- [`tools/boot-j81/`](tools/boot-j81/) — état du démarrage et diagnostic de veille, en lecture seule.

Les images de système, firmwares, clés de démarrage, caches, captures brutes et journaux machine ne sont pas distribués dans ce dépôt. `image.json` est un ancien relevé de paquets de l’image Omarchy A 0.6.2-1; voir l’[inventaire SSH actuel](docs/INVENTAIRE-APPLICATIONS.md) pour l’état live de la tablette.

## Références amont

- [Orchard — contrat de démarrage](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md)
- [Orchard — compatibilité des appareils](https://github.com/OrchardLinux/orchard/blob/main/docs/compatibility.md)
- [Orchard — expériences du chargeur](https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/bootloader/experiments.md)
- [Orchard — outils hôte](https://github.com/OrchardLinux/tools)
- [Omarchy A](https://github.com/OrchardLinux/omarchy-a)

Le CLI Orchard utilisé pour l’essai est une version historique épinglée dans le compte rendu; vérifier la documentation amont actuelle avant d’installer ou de mettre à jour des outils.

## Licence

Les fichiers originaux sont publiés sous [MIT](LICENSE). Cette licence ne remplace pas celles des composants, marques, fonds d’écran ou autres éléments tiers visibles dans les captures.
