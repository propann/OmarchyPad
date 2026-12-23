# Installation complète dès le premier démarrage

État au 21 décembre 2026. Décision : l'image candidate `0.6.2-j81.2` doit contenir **tout
ce que l'unité de test a reçu après son flash**, pour éviter une séance d'installation
manuelle à chaque réinstallation.

## Ce qui a été mesuré

| Mesure | Valeur |
| --- | --- |
| Paquets dans l'image `0.6.2-j81.1` | **531** (`packages.lock` de la release, confirmé dans l'archive) |
| Paquets sur la tablette, le 21 décembre | **674** (`pacman -Qq`) |
| Paquets ajoutés après le flash | **143** |
| Paquets à intégrer à l'image | **142** (le noyau est exclu, voir plus bas) |
| Volume installé de ces 142 paquets | **2,37 Gio** |
| Rootfs décompressé, avant → après | 4,06 Gio → ≈ 6,4 Gio |
| Archive compressée, avant → après | 1,41 Gio → ≈ 2,2 Gio (estimation) |

Aucun paquet de l'image n'est absent de la tablette : l'image est bien un sous-ensemble.
Le noyau `linux-orchard-apple-4k` est **exclu** : il est fourni par l'installateur Orchard,
et le contrat du projet interdit d'installer un noyau Arch dans ce rootfs.

## Où sont ces paquets

Tous viennent de dépôts binaires ARM vus par l'appareil : **aucun AUR**, donc aucun besoin
de `yay` pendant le build.

| Dépôt | Paquets |
| --- | --- |
| `extra` | 134 |
| `core` | 7 |
| `omarchy` | 1 (`little-arms`) |

Contenu, par usage : outils réseau et sécurité (`nmap`, `wireshark-cli`, `tcpdump`,
`aircrack-ng`, `hydra`, `hashcat`, `zaproxy`, `lynis`, `clamav`, `yara`, `nikto`,
`gobuster`), développement et diagnostic (`gdb`, `clang22`, `binutils`, `strace`, `ltrace`,
`pocl`, `uv` via `python-pipx`), multimédia (`audacity`, `mpv`, `qmmp`, `openal`),
bureautique et base (`jre21-openjdk`, `postgresql-libs`, `mariadb-libs`, `bind`,
`freerdp`, `cifs-utils`), plus leurs dépendances.

## Comment l'intégrer

Deux emplacements possibles dans l'arbre de construction, à trancher par celui qui le tient :

1. **`system/packages.txt`** — la liste Arch userspace de la distribution. C'est le
   mécanisme prévu, et le plus simple : ajouter les 142 noms sous une section commentée
   « outils et applications de l'unité J81 ».
2. **Un fichier dédié** lu par `system/assemble-rootfs`, pour garder la liste amont intacte.

Recommandation : l'option 1. Le fichier est déjà la liste des paquets du rootfs, et un
commentaire daté suffit à expliquer l'ajout.

La liste prête à copier est tenue hors du dépôt, avec les 142 entrées et le dépôt de
chacune : elle contient des versions qui bougeront, et un manifeste figé dans Git
vieillirait mal. `tools/boot-j81/verifier-paquets.sh` la relit et redonne les versions du
jour.

## Vérifications avant de lancer le build

```sh
# 1. Les 142 paquets existent-ils tous, avec quelles versions ?
./tools/boot-j81/verifier-paquets.sh <liste>
# → attendu : « 142 paquets vérifiés, 0 manquants »

# 2. Après construction, l'archive contient-elle bien tout ?
./tools/boot-j81/audit-image.sh --archive <release>/rootfs.tar.zst --cible --paquets <liste>
# → attendu : manifeste de paquets PASS, plus aucun correctif manquant
```

Le 21 décembre, `verifier-paquets.sh` a répondu **142 paquets vérifiés, 0 manquants** sur
l'unité de test.

## Ce qui n'est pas dans l'image, volontairement

| Élément | Pourquoi | Où |
| --- | --- | --- |
| Noyau `linux-orchard-apple-4k` | fourni par l'installateur Orchard | étape firmware de l'installation |
| Firmwares Apple (`gfx`, `oscar`, `isp`) | recette privée, non publiable ; l'installateur les pousse (2,5 Mo) | `/usr/lib/firmware/apple` après flash |
| Vibe CLI | installé dans l'espace utilisateur par `uv`, ce n'est pas un paquet pacman | après flash, par l'utilisateur |
| Clés de démarrage | propres à l'appareil, jamais dans une image | cache de l'ordinateur |
| Overlay clavier AZERTY | remplacé par la correction à la source (C3 du plan) | image |

## Risques

- **Taille** : +2,37 Gio installés, archive estimée à ~2,2 Gio. Le flash écrit davantage
  (l'essai du 21 décembre a pris 182 s) ; prévoir une marge sur la durée et sur l'espace.
- **Surface d'attaque** : embarquer des outils d'administration et de sécurité augmente la
  surface par défaut. Ils restent sans service activé, mais ce n'est pas neutre pour une
  image publiée : à garder hors d'une éventuelle image publique.
- **Build** : plus de paquets à télécharger et à vérifier, donc build plus long ; l'audit
  d'archive évite de flasher une image incomplète.
- **Versions** : elles bougeront entre deux builds ; le manifeste doit être recalculé à
  chaque construction, jamais recopié.

## Voir aussi

- [PLAN-PROCHAINE-IMAGE.md](PLAN-PROCHAINE-IMAGE.md) — les quatre correctifs de configuration.
- `tools/boot-j81/verifier-paquets.sh`, `tools/boot-j81/audit-image.sh`.
