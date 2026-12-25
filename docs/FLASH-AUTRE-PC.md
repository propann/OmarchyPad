# Flasher depuis un autre PC

État au 25 décembre 2026. Étapes assemblées depuis la doc Orchard et nos essais; ce
parcours complet n’a **pas encore été déroulé**.

**Le flash efface les partitions Linux de la tablette, fichiers personnels compris.**
Copier d’abord ce qui compte. L’iPad doit être un Air 2 Wi-Fi (J81).

## 1. Préparer le PC (Linux ou Mac)

```sh
curl -fsSL https://github.com/OrchardLinux/tools/releases/latest/download/install.sh | sh -s -- --cli
orchard doctor
```

Ouvrir un nouveau terminal si `orchard` n’est pas trouvé.

## 2. Flasher

**Image officielle**, rien d’autre à copier :

```sh
orchard install omarchy-a --no-split --ssh
```

**Ou notre image `0.6.4-j81.3`** (français, `azoth`, applications déjà là). Elle n’est pas
sur Git : trop grosse et non publiable en l’état. Copier par clé USB le dossier de la
release depuis le PC qui l’a construite, puis :

```sh
orchard install <release> --no-split --ssh
```

`--no-split` garde le découpage actuel. Attendre `Omarchy A is ready`.

## 3. Tout installer, sur la tablette

Connecter le Wi-Fi, ouvrir le terminal :

```sh
git clone -b feat/redemarrage-j81 https://github.com/propann/OmarchyPad.git
cd OmarchyPad
./tools/apres-flash.sh
```

Deux réponses à donner : `n` à « Perform full system upgrade? », puis `OUI` avant
l’installation des outils.

## 4. Vérifier

```sh
omarchypad-redemarrer etat
omarchypad-redemarrer doux
```

Preuve attendue : le bureau revient sans câble. Suite dans
[REDEMARRAGE-J81.md](REDEMARRAGE-J81.md) et [BLACKARCH-J81.md](BLACKARCH-J81.md).

L’image officielle est en anglais, sans nos applications ni nos réglages : voir
[PROFIL-IMAGE-J81.md](PROFIL-IMAGE-J81.md).
