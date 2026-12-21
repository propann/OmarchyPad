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

Voir [`docs/SUIVI.md`](docs/SUIVI.md), source de vérité du statut. Le flash de l’image `0.6.2-j81.1` a été observé comme réussi le 21 décembre 2026. Le premier bureau a nécessité un contournement runtime de `seatd`. Le démarrage autonome après coupure n’est pas démontré. Les tests matériels et fonctionnels restent incomplets.

La feuille de route et ses critères de sortie sont dans [`docs/FEUILLE-DE-ROUTE.md`](docs/FEUILLE-DE-ROUTE.md). Toute mission achevée doit mettre à jour le suivi et citer la preuve, sans transformer une hypothèse en fait.

## Références principales

- [Orchard — compatibilité](https://github.com/OrchardLinux/orchard/blob/main/docs/compatibility.md)
- [Orchard — contrat de démarrage](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md)
- [Orchard — expériences du chargeur](https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/bootloader/experiments.md)
- [Orchard — outils hôte](https://github.com/OrchardLinux/tools)

Vérifier ces pages amont avant toute conclusion sur la prise en charge actuelle : elles évoluent.
