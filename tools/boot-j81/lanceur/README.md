# Lanceur de démarrage J81

Deux scripts et une unité, pour que la tablette démarre sans commande à taper : dès qu'elle
apparaît en DFU, l'ordinateur envoie la chaîne.

## `ipad-launch.sh` — une tentative

Détecte le mode USB, décide, et lance `orchard launch --boot ibss` si l'appareil est en DFU.

| Code | Signification |
| --- | --- |
| 0 | démarré, ou rien à faire (Linux déjà en route, refroidissement) |
| 3 | pas en DFU (recovery ou absent) : un humain doit faire le combo |
| 4 | appareil occupé par une autre commande Orchard, après réessais |
| 5 | délai dépassé |
| 6 | échec inconnu |
| 7 | configuration invalide |

Garde-fous : verrou `flock` (un seul lancement à la fois), refroidissement entre deux
essais (60 s par défaut), réessai borné quand Orchard signale l'appareil occupé, journal
lisible et une ligne JSON par décision. Orchard envoie la chaîne de démarrage en RAM;
ce lanceur ne lance pas `install` et ne modifie pas le stockage persistant de l'iPad.

```sh
./ipad-launch.sh            # tente, avec notification et journal
./ipad-launch.sh --dry-run  # dit ce qu'il ferait, ne lance rien
```

Si Orchard n'est pas dans le `PATH` de cette session, indiquer son exécutable sans
installer ni activer la surveillance automatique :

```sh
ORCHARD_BIN=/chemin/vers/orchard ./ipad-launch.sh
```

Le lancement manuel ne fait rien en recovery ou si aucun appareil n'est en DFU. Le Pico
DFU Watch reste un afficheur/moniteur séparé : il ne relaie pas l'USB et n'exécute pas la
chaîne Orchard.

## `ipad-launch-watch.sh` — la surveillance

Sonde `lsusb` toutes les 3 s et suit une petite machine à états :

```
absent ──► recovery ──► DFU ──► Linux
   ▲          │           │        │
   └──────────┴───────────┴────────┘  (débranchement : tout est remis à zéro)
```

- `recovery` : prévient une fois qu'il faut le combo DFU, ne lance rien.
- `DFU` : lance une fois par branchement, jamais en boucle.
- `Linux` : silence.

```sh
./ipad-launch-watch.sh --once   # un seul cycle, pour tester
```

## Installation

```sh
./installer.sh --dry-run   # montre ce qui sera installé
./installer.sh             # copie dans ~/.local/lib/omarchypad/boot-j81 et active l'unité
./installer.sh --uninstall # retire tout
```

Tout reste dans le compte : `~/.local/lib/omarchypad/boot-j81/` et
`~/.config/systemd/user/ipad-launch-watch.service`. Aucun droit root.

## Réglages

| Variable | Défaut | Rôle |
| --- | --- | --- |
| `ORCHARD_BIN` | `orchard` du PATH | binaire utilisé |
| `ORCHARD_CACHE` | laissé à Orchard | cache des clés et firmwares |
| `ORCHARD_DATA` | laissé à Orchard | données des modèles |
| `STATE` | `~/.local/state/ipad` | journaux, verrou, horodatage |
| `WAIT` | 120 | secondes d'attente du DFU |
| `COOLDOWN` | 60 | secondes entre deux essais |
| `RETRIES` | 2 | réessais si l'appareil est occupé |
| `RETRY_DELAY` | 30 | secondes entre ces réessais |
| `INTERVAL` | 3 | période de sondage de la surveillance |

## Banc de test

Les décisions se testent sans tablette : deux faux outils (`lsusb` et `orchard`) simulent
les modes et les codes de sortie.

```sh
../tests/test-lanceur.sh
# → 10 cas : succès, recovery, absent, occupé puis libre, occupé tenace,
#   délai dépassé, refroidissement, Linux
```

Le banc vérifie aussi que rien n'est lancé en recovery et qu'un réessai provoque bien deux
appels. Il a été écrit après un échec réel : le 21 décembre, un lancement a été refusé avec
le code 6 parce qu'une installation Orchard tenait l'appareil — d'où le réessai borné.
