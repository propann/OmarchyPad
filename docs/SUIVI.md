# Suivi public — OmarchyPad

Mis à jour le 21 décembre 2026. Ce journal distingue les faits observés des fonctions qui
restent à qualifier.

## État

| Sujet | État | Preuve / limite |
| --- | --- | --- |
| Image Omarchy A J81 | Construite et auditée localement | Release `0.6.2-j81.1`; artefacts privés/non publiés dans ce dépôt. |
| Flash du stockage interne | Réussi | Orchard v0.4.5 a écrit et vérifié l’image; statut `linux` / `installed`. |
| Premier bureau | Réussi avec contournement runtime | `seatd` avait besoin d’un accès d’écriture à `/run`; correction uniquement en mémoire. |
| Chaîne de démarrage | Documentée; autonomie non démontrée | Trois résultats séparés (à froid, relance, veille) et citations amont dans [DEMARRAGE-J81.md](DEMARRAGE-J81.md). Aucune entrée Linux n’est lancée depuis le stockage interne. |
| Lancement depuis l’ordinateur | Réussi et mesuré | Détection DFU puis `Starting Omarchy A`, `rc=0` en 11 s, le 21 décembre à 12:20 (heure locale), sans terminal interactif. Journal local non publié. |
| Veille / reprise | Non résolu sur cette installation | `systemd-suspend.service` échoue avec « Device or resource busy » ; l’amont annonce `s2idle` fonctionnel sur J81. Voir [MATERIEL-J81.md](MATERIEL-J81.md). |
| Mise à jour du système | Réussie | `omarchy update` exécuté; espace libre suffisant constaté après l’installation des paquets documentés localement. |
| Menu d’applications | Configuration en cours de validation | L’extension utilisateur a été corrigée pour utiliser le fournisseur `apps`; après redémarrage du shell, il faut confirmer le clic tactile sur l’iPad déverrouillé. |
| Clavier tactile AZERTY | Observé dans la session | Overlay utilisateur (binaire recompilé), aucun fichier de `/usr/share/omarchy` modifié. Persistance après relance de Labwc et frappe au doigt à vérifier. Voir [CLAVIER-AZERTY-J81.md](CLAVIER-AZERTY-J81.md). |
| Rendu graphique | Rendu logiciel | Le pilote `powervr` refuse l’A8X par défaut; l’option noyau qui active Zink est documentée en amont et reste à essayer (M11). |
| Inventaire applicatif live | Relevé SSH effectué le 21 décembre 2026, puis outils ajoutés | 674 paquets pacman; Vibe CLI 3.2.7, QMMP, Audacity et mpv installés. Versions et état dans le [rapport applicatif](RAPPORT-ETAT-APPLICATIF-J81.md) et l’[inventaire par section](INVENTAIRE-APPLICATIONS.md). Tactile et ouverture réelle des apps restent à vérifier. |
| Services en échec | 2 unités signalées; causes observées | `omarchy-channel-edge.service` : échec DNS pendant la synchronisation des dépôts, code 1, non relancé. `systemd-suspend.service` : « Device or resource busy ». Voir [inventaire](INVENTAIRE-APPLICATIONS.md) et [MATERIEL-J81.md](MATERIEL-J81.md). |
| Démarrage autonome depuis l’iPad | Non démontré | Après redémarrage, la relance observée a requis l’ordinateur, Orchard et DFU. |
| Compatibilité amont actuelle | J81 listé comme pris en charge; boot autonome non établi | La [matrice Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/compatibility.md) liste l’iPad Air 2 Wi‑Fi (`j81`, `iPad5,3`). Le [contrat de boot](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md) décrit le chargement de m1n1 par l’hôte; son autoboot sélectionne l’entrée une fois ce chargeur lancé. Cela ne démontre pas un démarrage à froid sans hôte. |
| Matériel et stabilité longue | Incomplets | Tactile physique, boutons, capteurs, réseau et session prolongée à qualifier séparément; plan de test dans [MATERIEL-J81.md](MATERIEL-J81.md). |

## Procédure qui a réussi

Le chemin reproductible observé est résumé dans [PROCEDURE-FLASH-J81.md](PROCEDURE-FLASH-J81.md). Le point critique est de séparer trois résultats : écriture/vérification de l’image, démarrage du bureau, et démarrage autonome après coupure. Seul le premier a été validé sans réserve; le premier bureau a dépendu d’un contournement runtime, et le démarrage autonome n’est pas prouvé.

Les captures de l’interface, l’[inventaire applicatif](INVENTAIRE-APPLICATIONS.md) et le relevé des incidents sont disponibles dans [CAPTURES.md](CAPTURES.md), [INVENTAIRE-APPLICATIONS.md](INVENTAIRE-APPLICATIONS.md) et [PROBLEMES-ET-CORRECTIONS.md](PROBLEMES-ET-CORRECTIONS.md). Le détail de la chaîne de démarrage et de ses limites est dans [DEMARRAGE-J81.md](DEMARRAGE-J81.md).

## Prochaines étapes

Les missions et critères de sortie sont tenus dans [FEUILLE-DE-ROUTE.md](FEUILLE-DE-ROUTE.md). Priorités immédiates : corriger `seatd` à la source (M02), réparer la veille (M08), dérouler la matrice matérielle (M07), puis reconstruire et auditer une image candidate (M04) avant tout nouveau flash.

## Politique de preuve

- Un build réussi ne prouve pas le démarrage matériel.
- Une capture d’écran ne prouve pas le tactile physique.
- Un lancement par ordinateur ne prouve pas l’autonomie au démarrage.
- Une option amont documentée ne prouve pas son effet sur notre appareil.
- « Pris en charge » dans une matrice de compatibilité amont ne prouve pas chaque fonction matérielle ni le démarrage autonome.
- Les journaux, captures brutes, identifiants matériels, clés et artefacts d’installation restent hors du dépôt public.
