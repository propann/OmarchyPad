# Feuille de route OmarchyPad

État consolidé le 21 décembre 2026. Les missions sont numérotées pour que les agents et contributeurs puissent se répartir le travail sans perdre le contexte. Les priorités indiquent l’ordre logique, pas une promesse de délai.

## Missions

| ID | Priorité | Mission | Critère de sortie | État |
| --- | --- | --- | --- | --- |
| M01 | P0 | Fixer les faits et le protocole de preuve | Modèle, versions, état connu et limites sourcés dans le suivi; aucune affirmation sans statut | Documentation alignée; protocole posé |
| M02 | P0 | Corriger durablement `seatd` dans la source de l’image | Nouvelle image construite; service et socket vérifiés après démarrage sans surcharge runtime | À faire |
| M03 | P0 | Établir la chaîne de démarrage J81 | Identifier précisément Pongo/iBoot/m1n1, partitions et comportement après extinction; essais consignés séparément; démarrage autonome prouvé ou blocage amont documenté | Recherche amont commencée; test matériel à faire |
| M04 | P1 | Construire et auditer une image candidate | Manifeste de versions, empreintes, espace disque, paquets et configuration; aucun secret ni artefact non autorisé dans Git | À faire |
| M05 | P1 | Reflasher et valider le démarrage de base | Image auditée flashée sur la cible confirmée; boot, journaux utiles expurgés et résultat daté consignés | À faire après M02–M04 |
| M06 | P1 | Valider l’interface et les applications | Menu Apps, recherche, applications du [catalogue](INVENTAIRE-APPLICATIONS.md), tactile, clavier AZERTY et veille/réveil testés sur l’appareil; besoin d’un assistant IA évalué sans secret dans Git | Incomplet |
| M07 | P1 | Valider le matériel | Wi‑Fi, Bluetooth, audio, caméras, capteurs, boutons, batterie et charge testés individuellement; limites recensées | Incomplet |
| M08 | P2 | Valider stabilité et récupération | Session prolongée, redémarrage logiciel, extinction, reprise et procédure de récupération documentés | À faire |
| M09 | P2 | Préparer une release reproductible | Documentation relue, liens vérifiés, empreintes publiables, captures nettoyées, branche `develop` intégrée puis PR vers `main` | À faire |

## Ordre de travail recommandé

1. M01 : corriger/compléter les faits, garder une fiche par test et relever les versions exactes.
2. M02 et M03 : examiner les sources de l’image et les sources Orchard amont; séparer le défaut graphique de `seatd` du problème de lancement autonome.
3. M04 : produire une image candidate et son manifeste localement, puis effectuer une revue de contenu avant toute publication.
4. M05 à M08 : tester sur l’appareil, une fonction et un résultat à la fois. Une commande de lancement depuis le PC ne compte pas comme un démarrage autonome.
5. M09 : publier les conclusions vérifiées et préparer la promotion de `develop` vers `main`.

## Fiche minimale pour chaque essai

- Mission et date; appareil/cible et mode de démarrage.
- Versions, commit ou empreintes utiles; alimentation et connexion si pertinentes.
- Étapes reproductibles et résultat exact observé.
- Résultat : **réussi**, **échoué**, **inconclusif** ou **non exécuté**.
- Preuve expurgée et emplacement; risques ou limites; prochaine action.

Un résultat sur une seule unité J81 ne garantit pas les autres révisions ou modèles. Une réussite de build ne prouve ni le boot matériel ni le fonctionnement des périphériques.
