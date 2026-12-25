# Outil d’administration J81

Menu texte et commande `admin` pour consulter des informations système, préparer un plan de paquets ou demander l’installation explicite d’un profil sur un iPad J81 sous Omarchy A.

```bash
./admin bilan
./admin plan leger
./admin voir systeme
./menu
```

L’installation exige un terminal interactif, une confirmation littérale `OUI`, une vérification finale du modèle J81 et le compte utilisateur (sans lancer le script avec `sudo`). Elle appelle `sudo pacman -S --needed`; elle ne met pas à jour toute la distribution.

`image.json` est un instantané de catalogue issu de l’image Omarchy A 0.6.2-1, réduit aux paquets installés et aux noms nécessaires aux profils proposés. Il sert uniquement au plan hors ligne sur PC et ne reflète pas forcément les dépôts actuels. Sur l’iPad reconnu, `admin` lit les paquets installés et les dépôts du système démarré. Vérifier les dépendances, conflits et espace disque affichés avant de confirmer.

`activer-blackarch` ajoute le dépôt BlackArch, nécessaire aux profils `ba-*`. Voir
[docs/BLACKARCH-J81.md](../../docs/BLACKARCH-J81.md).

Ce petit utilitaire ne flashe pas l’appareil, ne configure aucun service et n’active pas de profil automatiquement.
