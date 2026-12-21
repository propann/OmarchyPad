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
| Inventaire applicatif live | Relevé SSH effectué le 21 décembre 2026 | 643 paquets, lanceurs présents pour Files, Firefox, Calculator, Camera, Omactivity, Omaweb, ZAP et autres; versions et état dans le [rapport applicatif](RAPPORT-ETAT-APPLICATIF-J81.md) et l’[inventaire détaillé](INVENTAIRE-APPLICATIONS.md). Cela ne valide pas encore les clics tactiles ni le lancement de chaque app. |
| Services en échec | 1 unité signalée; cause observée | `omarchy-channel-edge.service` n’a pas résolu les hôtes des dépôts, a échoué pendant la synchronisation des bases et s’est terminé avec le code 1. Aucune relance effectuée; voir [inventaire](INVENTAIRE-APPLICATIONS.md). |
| Démarrage autonome depuis l’iPad | Non démontré | Après redémarrage, la relance observée a requis l’ordinateur, Orchard et DFU. |
| Compatibilité amont actuelle | J81 listé comme pris en charge; boot autonome non établi | La [matrice Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/compatibility.md) liste l’iPad Air 2 Wi‑Fi (`j81`, `iPad5,3`). Le [contrat de boot](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md) décrit le chargement de m1n1 par l’hôte; son autoboot sélectionne l’entrée une fois ce chargeur lancé. Cela ne démontre pas un démarrage à froid sans hôte. |
| Matériel et stabilité longue | Incomplets | Tactile physique, boutons, capteurs, réseau et session prolongée à qualifier séparément. |

## Procédure qui a réussi

Le chemin reproductible observé est résumé dans [PROCEDURE-FLASH-J81.md](PROCEDURE-FLASH-J81.md). Le point critique est de séparer trois résultats : écriture/vérification de l’image, démarrage du bureau, et démarrage autonome après coupure. Seul le premier a été validé sans réserve; le premier bureau a dépendu d’un contournement runtime, et le démarrage autonome n’est pas prouvé.

Les captures de l’interface, l’[inventaire applicatif](INVENTAIRE-APPLICATIONS.md) et le relevé des incidents sont disponibles dans [CAPTURES.md](CAPTURES.md), [INVENTAIRE-APPLICATIONS.md](INVENTAIRE-APPLICATIONS.md) et [PROBLEMES-ET-CORRECTIONS.md](PROBLEMES-ET-CORRECTIONS.md).

## Prochaines étapes

Les missions et critères de sortie sont tenus dans [FEUILLE-DE-ROUTE.md](FEUILLE-DE-ROUTE.md). Priorités immédiates : corriger `seatd` à la source, rechercher le chemin de boot J81, puis bâtir et auditer une image candidate avant tout nouveau flash.

## Politique de preuve

- Un build réussi ne prouve pas le démarrage matériel.
- Une capture d’écran ne prouve pas le tactile physique.
- Un lancement par ordinateur ne prouve pas l’autonomie au démarrage.
- « Pris en charge » dans une matrice de compatibilité amont ne prouve pas chaque fonction matérielle ni le démarrage autonome.
- Les journaux, captures brutes, identifiants matériels, clés et artefacts d’installation restent hors du dépôt public.
