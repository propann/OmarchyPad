# Démarrage du J81 — ce qui est prouvé, ce qui ne l’est pas

État au 21 décembre 2026. Cette fiche sépare trois résultats souvent confondus : le
démarrage à froid, la relance après redémarrage et la reprise après veille. Elle cite les
sources amont lues au commit `78f9b2f` du dépôt Orchard ; ces pages évoluent, les revérifier
avant de conclure.

Statuts employés : **observé** (vu sur l’appareil, daté), **reproduit** (vu plusieurs fois),
**à vérifier**, **non résolu**.

> **25 décembre 2026** — Redémarrer une tablette *allumée* sans DFU devient possible, et la
> piste `kexec` décrite plus bas a un correctif amont essayé sur J81. Voir
> [REDEMARRAGE-J81.md](REDEMARRAGE-J81.md). Le démarrage à froid reste inchangé.

## Les trois résultats

| Résultat | État au 21 décembre 2026 | Preuve |
| --- | --- | --- |
| Démarrage à froid (appareil éteint, sans ordinateur) | **Non démontré**, et structurellement impossible en l’état | Chaque mise sous tension observée est repassée par l’écran câble/récupération ; aucune entrée Linux n’est lancée depuis le stockage. |
| Relance après redémarrage, depuis l’ordinateur | **Reproduit** | Plusieurs relances réussies le 21 décembre (10:42, 10:49, 11:43, 12:20 heure locale), toujours via DFU et Orchard. |
| Reprise après veille (écran éteint, sans ordinateur) | **Non résolu** sur cette installation | `systemd-suspend.service` en échec (`Device or resource busy`) ; l’amont annonce pourtant `s2idle` fonctionnel sur J81 (voir [MATERIEL-J81.md](MATERIEL-J81.md)). |

La troisième ligne est la plus utile au quotidien : une tablette qui se réveille sans
ordinateur est utilisable, même si elle ne démarre pas seule. La deuxième est un confort
de mise au point. La première est le vrai verrou.

## Mise à jour après exploration DFU du 22 décembre 2026

Le comportement signalé reste le même : sans DFU ni hôte, l’iPad ne démarre pas Omarchy.
Le diagnostic lancé depuis DFU a confirmé que le disque utilisateur n’est pas le blocage :
`asp0n1` est entièrement partagé entre le boot Linux (512 Mio) et sa racine Linux
(59,1 Gio), sans partition Apple/APFS. La racine ext4 a 50,1 Gio disponibles.

Le volume de boot contient bien une entrée BLS par défaut, le noyau, l’initrd, le DTB et
le splash, mais pas de chargeur `m1n1` persistant. Le lancement réussi en RAM a suivi
gaster → iBSS/iBEC patchés → m1n1 → Linux en 112,7 s. Cela confirme que la chaîne dépend
encore de l’hôte, même si les fichiers de l’entrée Linux sont sur le stockage interne.
Le protocole de contrôle et les relevés protégés en lecture seule sont dans
[EXPLORATION-DFU-J81.md](EXPLORATION-DFU-J81.md).

Une tentative `orchard dfu enter` depuis Omarchy n’a pas pu lancer le redémarrage vers la
récupération : la commande distante a demandé un mot de passe sudo, qu’elle ne peut pas
saisir sans interaction. Le combo Home/Power a ensuite mis l’iPad en DFU. L’inspection
ultérieure des règles sudoers en RAM a trouvé une règle valide pour `azoth`; le message
prouve un besoin d’authentification, pas la perte de l’autorisation. Le hook tmpfiles
resté configuré pour `tablet` après la mise à jour est un défaut distinct à corriger.

Le diagnostic a aussi relevé trois CPU en `spin-table`, sans nœud PSCI. Le helper
`orchard-warm-restart` fourni dans le payload est documenté pour une expérience kexec
non fusionnée, testée uniquement sur J71t/S8003; sa remise en état des CPU et contrôleurs
n’est pas portée au T7001/J81. Il n’a pas été lancé sur cette tablette. Un redémarrage
Linux → Linux reste donc une piste de portage, distincte du démarrage à froid sans hôte.

## La chaîne réellement observée le 21 décembre 2026

1. Mise sous tension : la **SecureROM** affiche l’écran câble (mode récupération). Rien ne
   démarre depuis le stockage interne.
2. **Combo DFU** (Home + Power ~10 s, puis Home seul ~10 s) : l’appareil apparaît en DFU
   (`05ac:1227`), écran noir.
3. **Exploit DFU** (gaster, piloté par Orchard) : la chaîne d’iBoot est détournée.
4. **iBSS et iBEC patchés**, puis assemblés en images propres à cet appareil avec les clés
   de démarrage lues en DFU (pas une signature Apple : une personnalisation avec les clés
   de l’appareil) ; le DeviceTree (`t7001-j81`) et le *trust cache* suivent.
5. **m1n1** est chargé par l’ordinateur, puis démarre.
6. m1n1 lit le stockage, sélectionne l’entrée BLS
   (`omarchy-a-6f925d02-7.3.0-rc1-orchard-apple-4k`) et démarre le noyau
   `7.3.0-rc1-orchard-apple-4k` (paquet `linux-orchard-apple-4k 0.4.5-1`).
7. Le bureau Omarchy A apparaît.

Commande utilisée pendant l’essai (CLI hôte v0.4.37, install-tools v0.4.5) :

```sh
orchard launch --boot ibss --json --wait 120 --cache <dossier-cache>
```

Sortie observée le 21 décembre à 12:20:26 (heure locale), sans terminal interactif :

```
✓ iPad Air 2 (Wi-Fi) in DFU mode
{"event":"done","started":"Omarchy A"}
fin (rc=0)
```

## Ce que les sources amont disent

- `docs/devices/j81/device.toml`, section Boot : **Methods** `checkm8-pongo`,
  **Platform** `apple-4k, 4096-byte pages`, **Device tree** `t7001-j81`. La méthode
  documentée en amont est donc l’exploit checkm8 associé à Pongo ; l’essai du 21 décembre
  a utilisé l’autre voie d’entrée dans m1n1, celle par iBoot (`--boot ibss`).
  `docs/boot-contract.md` (§Essais) rappelle que **les deux voies** existent : Pongo, et
  iBoot via `launcher-kit` (`./launch boot --bare`) puis le client par le proxy.
- `docs/boot-contract.md` : « `orchard launch` | `autoboot=1` | m1n1 boots the default by
  itself. **The host hands it over and exits**, like pressing power. »
- `docs/boot-contract.md` : « With `autoboot=1` nothing here needs a host, as in Asahi’s
  model; **once m1n1 can stay on the device**, autoboot becomes its normal start. »

Traduction utile : `autoboot=1` ne rend pas l’appareil autonome, il rend m1n1 autonome
**une fois que m1n1 tourne**. L’autonomie suppose donc que m1n1 (ou un équivalent) soit
déjà sur l’appareil au moment de la mise sous tension — ce qui n’est pas le cas ici.

## Pourquoi l’ordinateur reste nécessaire

La SecureROM n’exécute que du code signé par Apple et ne charge aucun chargeur depuis le
stockage. Il n’existe donc pas de « réglage » à trouver : sans un chargeur persistant
exécutable par la SecureROM, chaque mise sous tension exige l’exploit DFU et l’envoi de la
chaîne par un ordinateur.

Deux conséquences à assumer explicitement :

- **Signer soi-même une image de démarrage n’est pas possible.** Le contrôle repose sur une
  clé privée détenue par Apple ; aucune astuce de format, d’en-tête ou de « faux serveur de
  signature » ne la remplace. Toute piste de ce type est hors périmètre (voir
  [FEUILLE-DE-ROUTE.md](FEUILLE-DE-ROUTE.md), section *Hors périmètre*).
- **Le verrou est matériel et amont**, pas propre à cette installation : il tombe si le
  projet Orchard trouve un moyen de faire persister m1n1 sur l’appareil, ou si un chargeur
  équivalent voit le jour pour le t7001.

## Ce qui peut être gagné sans ordinateur

| Gain | Comment | État |
| --- | --- | --- |
| Reprise après veille | `s2idle` : réveil par Home ou Power, sans hôte | **Acquise** : 3 cycles le 21 décembre (585 s, 448 s, 2 831 s), réveil par IRQ 66 en 2,7 s. |
| Redémarrage à chaud sans recâbler | `kexec` depuis Linux vers le noyau suivant | Piste de recherche ; ne remplace pas un démarrage à froid (voir ci-dessous). |
| Relance après redémarrage assistée | L’ordinateur détecte l’appareil en DFU et lance la chaîne seul | **Prouvé** le 21 décembre (`rc=0` en 11 s) ; à documenter et publier (mission M10). |

Point important sur `kexec` : il permet de repasser d’un noyau Linux à un autre **sans
repasser par la chaîne DFU**, donc sans ordinateur *une fois Linux déjà lancé* — par
exemple après une mise à jour de noyau, ou pour retrouver un système de secours. Il ne
permet pas de démarrer un appareil éteint.

Sur cette installation, `CONFIG_KEXEC` et `CONFIG_KEXEC_FILE` sont présents. La lecture du
pilote montre en revanche que son arrêt passe par RTKit/ASP et interrompt la chaîne
d’exécution attendue par kexec ; c’est une **analyse de code, pas un essai**. Des travaux
amont sur un autre SoC (J71t) traitent ce point : piste documentée, pas solution acquise.
Tant qu’un essai kexec n’a pas réussi et n’a pas été consigné, considérer ce gain comme
**non testé**.

## Les méthodes recensées

Toutes les voies examinées, avec ce qu’elles exigent réellement. Aucune ligne n’est
théorique : chacune correspond à une option de l’outillage utilisé (`orchard launch --boot`,
`orchard dfu`, `orchard recovery`) ou à un comportement du matériel.

| Méthode | Exige | Donne | Statut |
| --- | --- | --- | --- |
| `--boot ibss` | DFU + ordinateur + clés de l’appareil | iBSS/iBEC patchés, m1n1, entrée Linux | **Utilisée et mesurée** (11 s) |
| `--boot palera1n` / `--boot checkra1n` | DFU + ordinateur | Autres implémentations de l’exploit, même résultat | Repli, non essayé ici |
| `--boot autogo` (recovery-autogo) | DFU déjà pwned | Chaîne plus courte ; méthode utilisée en amont sur des SoC plus anciens | Non déclarée pour ce modèle (`chains` vide dans la donnée Orchard) |
| kDFU depuis iPadOS (`--kloader`) | Un iPadOS démarré et modifié | Passage en DFU sans combo | Sans objet : iPadOS a été effacé |
| `orchard dfu enter` | Linux déjà lancé | Retour en recovery, `auto-boot` désactivé | Outil de service, pas un chemin d’autonomie |
| `kexec` | Linux lancé + correctif des pilotes Apple | Redémarrage de noyau sans ordinateur | Non testé |
| `s2idle` (veille) | Configuration noyau correcte | Réveil par Home ou Power, sans combo ni ordinateur | **En échec ici**, fonctionnel en amont |
| DFU automatique par firmware invalide | Écriture dans le stockage, avec sauvegarde | Allumage par Power seul, puis attente USB | **Hypothèse**, voir ci-dessous |
| Hôte embarqué (Raspberry Pi ou Android en OTG) | Matériel dédié, câble adapté | Plus d’ordinateur ; combo conservé | Précédent amont sur un SoC plus ancien (hôte Pico) |
| Chargeur persistant dans le stockage | Signature Apple | Démarrage à froid natif | **Fermé** |

## Le chemin retenu

Ordre choisi par valeur et par risque, à suivre sans sauter d’étape.

1. **Réparer la veille.** C’est le seul mode où rallumer ne demande ni combo ni
   ordinateur. Crédible : l’amont mesure `s2idle` fonctionnel sur ce modèle. *Réussi si*
   deux cycles veille → 30 s → réveil donnent écran, tactile et réseau, sans message
   d’échec. Voir [MATERIEL-J81.md](MATERIEL-J81.md).
2. **Obtenir un démarrage en DFU sans combo.** La SecureROM n’exécute que du code signé,
   mais elle choisit son mode d’échec : si le firmware qu’elle doit charger dans le
   stockage n’est plus valide, elle attend en DFU au lieu d’afficher l’écran câble.
   L’allumage se réduirait alors à un appui sur Power, l’ordinateur prenant la suite tout
   seul. *Expérience encadrée* : inventaire des partitions, **sauvegarde vérifiée par
   empreinte et copie hors de l’appareil**, altération volontaire et réversible d’un
   en-tête, puis observation du mode obtenu. *Réussi si* l’identifiant USB observé est
   celui du DFU ; *échec attendu* : retour en recovery, restauration immédiate. Le combo
   DFU reste disponible dans tous les cas, le bootrom étant en ROM. **Ne pas tenter sans
   sauvegarde, ni sur un appareil qui compte.**
3. **Hôte embarqué**, seulement si l’usage nomade l’exige. Précédent documenté en amont
   sur un SoC plus ancien : un microcontrôleur jouant le rôle d’hôte USB. Sur A8X,
   l’exploit est plus tolérant, un petit Linux suffirait.
4. **`kexec`**, en dernier, pour la maintenance du noyau.

Ce que ce chemin ne donne pas : un démarrage à froid sans aucun matériel. Cela
demanderait un chargeur exécutable par la SecureROM, donc signé par Apple.

## Ce qui reste à tester (mission M03)

1. Vérifier que la relance assistée depuis l’ordinateur fonctionne aussi **à froid** :
   appareil éteint → allumage → écran câble → combo DFU → lancement automatique.
   État : **à vérifier** (seuls des départs depuis un DFU déjà établi ont été observés).
2. Confirmer ce qui revient au réveil : écran, tactile, Wi-Fi, Bluetooth, son. État :
   veille et réveil **acquis**, périphériques à vérifier un par un.
3. Trancher la voie d’entrée : `--boot ibss` (utilisée ici) ou Pongo, la méthode annoncée
   en amont pour ce modèle ; consigner les différences observées.
4. Suivre la piste `kexec` uniquement comme confort de redémarrage à chaud, en la séparant
   du débat sur le démarrage à froid.

## Preuves et références

- Relance assistée du 21 décembre 2026, 12:20:26 (heure locale) : journal du lanceur,
  `rc=0`, message `Starting Omarchy A` — emplacement consigné dans
  [SUIVI.md](SUIVI.md), journal non publié.
- Orchard, `docs/boot-contract.md` (§Chargement, §Essais) et `docs/devices/j81/device.toml` :
  <https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md>,
  <https://github.com/OrchardLinux/orchard/blob/main/docs/devices/j81.md>.
- Orchard, matrice de compatibilité : <https://github.com/OrchardLinux/orchard/blob/main/docs/compatibility.md>
  — J81 y figure comme installable ; cela ne prouve pas un démarrage à froid sans hôte.
- Orchard, expériences du chargeur : <https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/bootloader/experiments.md>

## État amont revérifié — 22 décembre 2026

La version actuelle du contrat Orchard indique que l’installation des entrées BLS et
l’amorçage par le gestionnaire m1n1 sont implémentés. Le matériel cité pour cette
validation est toutefois le J71b; l’autoboot par défaut n’y est encore indiqué que comme
testé unitairement. Cela confirme une voie d’investigation à suivre, mais pas une solution
pour le J81. Sur notre J81, le volume boot contient déjà une entrée Linux, alors que le
contrôle en lecture seule n’a trouvé aucun m1n1 persistant; la chaîne connue continue donc
à dépendre de l’envoi de m1n1 par l’hôte. Prochaine vérification amont utile : déterminer
si Orchard prévoit une installation persistante de m1n1 sur J81/A8X et quels essais
matériels le démontrent, avant toute écriture sur la tablette.

Sources revérifiées : [contrat de démarrage Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md)
(statut daté du 1er novembre 2026) et [expériences du chargeur](https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/bootloader/experiments.md).
