# Branches et contributions

## Branches permanentes

- `main` : contenu public stable, relu et prêt à servir de référence.
- `develop` : intégration des changements en cours; elle démarre sur le même commit que `main`.

## Branches de travail

Créer chaque branche depuis `develop` et ouvrir une pull request vers `develop` :

- `feat/<sujet>` pour une fonctionnalité;
- `fix/<sujet>` pour une correction;
- `docs/<sujet>` pour la documentation;
- `chore/<sujet>` pour l’entretien du dépôt.

Garder une branche focalisée sur un seul sujet. Ne pas pousser directement sur `main`; ne pas forcer une branche partagée ni réécrire l’historique publié. Décrire le résultat, les limites, les fichiers ajoutés et les vérifications réellement effectuées dans chaque pull request.

## Promotion

Après revue et vérifications sur `develop`, préparer une pull request `develop` → `main`. Une release doit pointer vers un commit identifié; ne pas associer un tag à une image ou à un essai matériel différent de celui documenté. Les versions et empreintes des artefacts doivent être consignées dans la documentation sans publier les artefacts eux-mêmes.

## Hygiène avant chaque push public

1. Examiner `git status` et `git diff --stat`.
2. Vérifier les fichiers ajoutés, le diff final et les liens internes.
3. Rechercher secrets, clés, adresses, identifiants matériels, journaux et fichiers binaires générés.
4. Contrôler que `.gitignore` couvre les nouvelles sorties locales.
5. Vérifier chaque affirmation de statut par une preuve datée et indiquer les validations non réalisées.
