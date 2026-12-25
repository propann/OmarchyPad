# Omarchy A + BlackArch sur J81

État au 25 décembre 2026 : préparé, **pas encore essayé sur la tablette**.

BlackArch convient là où Kali ne convient pas : c’est un dépôt pacman qui s’ajoute à Arch
Linux ARM et se dit compatible aarch64. Pas de VM ni de second système.

## Règles retenues

1. Omarchy A reste la base. BlackArch vient **en dernier** dans `pacman.conf` : un nom
   présent dans Arch vient d’Arch, donc bureau, Mesa et labwc ne sont pas remplacés.
2. Pas de groupe complet `blackarch`, trop gros pour 51 Go libres et 2 Go de RAM.
3. Pas de `--overwrite='*'`, même si le site le suggère : il écraserait des fichiers
   d’Omarchy.
4. Mise à jour par `omarchy update`, comme avant.

## Mise en route, sur la tablette

```sh
omarchy update
cd tools/omarchy-admin-j81
sudo ./activer-blackarch
./admin plan ba-web
./admin installer ba-web
```

Profils ajoutés : `ba-web`, `ba-reseau`, `ba-secrets`, `ba-analyse`. La disponibilité de
chaque paquet en aarch64 n’est **pas vérifiée** : `admin plan` la donne, et `installer`
refuse un profil incomplet. Retirer alors le nom absent de `profils.txt`.

Pas de profil radio : l’hôte USB ne marche pas sur J81, donc pas de clé Wi-Fi externe, et
le mode moniteur du Wi-Fi interne n’est pas vérifié.

N’utiliser ces outils que sur ses propres machines ou avec une autorisation écrite.

## Dans l’image

Ne figer un profil dans l’image qu’après l’avoir essayé sur la tablette. D’ici là, le
dépôt s’active après le flash, en une commande.

Source : [BlackArch, installation](https://blackarch.org/downloads.html).
