# Suivi public — OmarchyPad

Mis à jour le 21 décembre 2026. Ce journal distingue les faits observés des fonctions qui restent à qualifier.

## État

| Sujet | État | Preuve / limite |
| --- | --- | --- |
| Image Omarchy A J81 | Construite et auditée localement | Release `0.6.2-j81.1`; artefacts privés/non publiés dans ce dépôt. |
| Flash du stockage interne | Réussi | Orchard v0.4.5 a écrit et vérifié l’image; statut `linux` / `installed`. |
| Premier bureau | Réussi avec contournement runtime | `seatd` avait besoin d’un accès d’écriture à `/run`; correction uniquement en mémoire. |
| Mise à jour du système | Réussie | `omarchy update` exécuté; espace libre suffisant constaté après l’installation des paquets documentés localement. |
| Menu d’applications | Configuration en cours de validation | L’extension utilisateur a été corrigée pour utiliser le fournisseur `apps`; après redémarrage du shell, il faut confirmer le clic tactile sur l’iPad déverrouillé. |
| Démarrage autonome depuis l’iPad | Non démontré | Après redémarrage, la relance observée a requis l’ordinateur, Orchard et DFU. |
| Matériel et stabilité longue | Incomplets | Tactile physique, boutons, capteurs, réseau et session prolongée à qualifier séparément. |

## Procédure qui a réussi

Le chemin reproductible observé est résumé dans [PROCEDURE-FLASH-J81.md](PROCEDURE-FLASH-J81.md). Le point critique est de séparer trois résultats : écriture/vérification de l’image, démarrage du bureau, et démarrage autonome après coupure. Seul le premier a été validé sans réserve; le premier bureau a dépendu d’un contournement runtime, et le démarrage autonome n’est pas prouvé.

Les captures de l’interface et le relevé des incidents sont disponibles dans [CAPTURES.md](CAPTURES.md) et [PROBLEMES-ET-CORRECTIONS.md](PROBLEMES-ET-CORRECTIONS.md).

## Prochaines étapes

1. Corriger durablement `seatd` dans la source de release puis reconstruire et auditer une nouvelle image.
2. Refaire le flash J81 avec les versions et empreintes exactes consignées dans le manifeste de cette nouvelle release.
3. Valider sur l’appareil les contrôles tactiles, boutons, capteurs, réseau, veille/réveil et une session prolongée.
4. Documenter séparément tout mécanisme de lancement côté ordinateur; ne pas le présenter comme un démarrage autonome de l’iPad.
5. Ne publier de nouvelle image ou d’artefact que si sa licence, son intégrité et son contenu ont été vérifiés.

## Politique de preuve

- Un build réussi ne prouve pas le démarrage matériel.
- Une capture d’écran ne prouve pas le tactile physique.
- Un lancement par ordinateur ne prouve pas l’autonomie au démarrage.
- Les journaux, captures brutes, identifiants matériels, clés et artefacts d’installation restent hors du dépôt public.
