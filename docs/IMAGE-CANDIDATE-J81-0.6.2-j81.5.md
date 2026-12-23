# Candidate J81 — Omarchy A 0.6.2-j81.5

État au 22 décembre 2026 : **image construite, auditée et flashée; contrôles système initiaux passés**.

## Résultat de build

- Cible de construction : `apple-4k`, architecture `aarch64`, iPad Air 2 Wi-Fi J81.
- Release Orchard : `0.6.2-j81.5`.
- Paquet Omarchy A : `0.6.2.r1.g85c6a0c-1`.
- Root compressé : 2 232 105 345 octets; taille développée : 8 543 490 048 octets.
- SHA-256 de `root.blocks.zst` :
  `a4b97524fbc8fa4c6632cc5f5f0bcae6510fdf11dae828e316c323e08f76ac04`.
- SHA-256 du manifeste `release.toml` :
  `ff36ab08fa114f08df751a2d0dc3d5dc5246fef9f6249691e616eba4f23361dc`.
- `orchard build` terminé avec succès; `release.audit` : `passed=true`,
  `hardware_validated=false`, 2800 fichiers desktop vérifiés et 19 entrées privilégiées
  vérifiées.
- Les artefacts de release (environ 4,7 Go au total) restent locaux et hors Git.

## Flash et contrôles sur le J81

- Orchard a confirmé la cible `iPad Air 2 (Wi-Fi)`, `j81`, puce `7001`, mode DFU.
- Installation lancée par Orchard depuis le DFU; écriture terminée et Orchard a affiché
  **« Omarchy A is ready »**. `orchard devices` indique ensuite `mode=linux`,
  `system=installed`.
- Le flash `.5` a été lancé avec `--no-split --yes`; cette invocation réinstalle dans les
  partitions Linux existantes et ne demande pas l’effacement d’iPadOS.
- Inspection directe en payload RAM le 22 décembre : le disque utilisateur `asp0n1` fait
  64 000 000 000 octets et ne contient que `asp0n1p1` (512 Mio, boot Linux) et
  `asp0n1p2` (59,1 Gio, racine Linux). Aucune partition Apple/APFS n’y apparaît. Le
  système ext4 monté en `ro,noload` rapporte 50,1 Gio disponibles. La capacité utilisateur
  est donc déjà entièrement attribuée à Linux; la date où les partitions Apple ont été
  retirées n’est pas établie par le flash `.5`.
- Depuis le compte `azoth` : groupe `wheel`, locale `fr_FR.UTF-8`, `seatd` et `greetd`
  actifs, `/run/omarchy-session/ready.json` présent.
- Le délai de session `idle.lock=1800` et `idle.screensaver=0` est présent dans
  `~/.config/omarchy-ipad/shell.json`.
- Les 20 outils de sécurité ajoutés ont été confirmés par `pacman -Q`. Les règles sudoers
  et tmpfiles ont les propriétaires et modes attendus; `sudo -v` a réussi avec le mot de
  passe configuré. Aucune commande privilégiée n’a été exécutée pendant ce contrôle.
- Le surveillant DFU de l’ordinateur a été réactivé; il voit l’iPad en Linux et ne lance
  rien dans cet état.

Le build audit garde `hardware_validated=false` : ce champ décrit l’audit automatisé
de la release et n’a pas été modifié après le flash. Après les contrôles logiciels,
l’utilisateur confirme que la tablette fonctionne correctement à l’écran et qu’une mise
à jour a également abouti. La version et la commande de mise à jour ne sont pas
consignées. Les essais individuels du tactile, du clavier, de l’audio et de la reprise
après veille ne sont pas détaillés séparément dans ce rapport.

## Corrections incluses

- Le drop-in persistant de `seatd` donne accès à `/run`; son fonctionnement au premier
  démarrage de cette candidate reste à confirmer sur l’iPad.
- Le profil ajoute les outils de sécurité et d’administration ARM64 prévus.
- Le défaut de session Omarchy règle `idle.lock=1800` (30 minutes) et
  `idle.screensaver=0`; l’écran baisse puis passe au noir à l’échéance selon
  `omarchy-powerd`. Le délai et la reprise physique restent à confirmer après flash.
- La politique de session vise `azoth`. Un hook pacman post-transaction restaure sa règle
  sudo et son tmpfiles après une mise à niveau de `omarchy-a`; ce scénario n’a pas encore
  été exercé sur la candidate.
- Les réglages français et les correctifs de session et clavier sont inclus dans le
  paquet Omarchy A indiqué ci-dessus.
- Le plugin Omarchy pour Vibe est présent, mais la CLI Mistral Vibe n’est pas dans le
  profil paquet et aucune clé API n’est configurée. L’installer et la configurer reste
  une étape après flash; aucune clé ne doit entrer dans l’image ou le dépôt.

## Provenance locale du générateur ext4

La construction `.4` avait échoué à `mke2fs` avec un espace de travail `/work` limité à
12 GiB. La candidate `.5` a été construite avec une worktree locale et isolée d’Orchard,
commit `966c5e105ffff950e1dc0eea5bc1833a92fce84a`, où cette limite est passée à 20 GiB.
Le générateur ext4 a alors terminé et l’audit de release a passé. Cette modification
reste locale; elle n’a pas été poussée à Orchard.

## Contrôles complémentaires

1. Tester séparément Apps, clavier AZERTY, tactile, Wi-Fi, Bluetooth, audio et le
   verrouillage après 30 minutes si ces validations doivent être consignées.
2. Vérifier le réveil après veille et une relance via le surveillant DFU côté ordinateur.
   Celui-ci ne rend pas le démarrage autonome et ne remplace ni le combo DFU ni l’hôte.
3. Le résultat `hardware_validated=false` de l’audit logiciel reste inchangé; il ne
   reflète pas la confirmation utilisateur faite après flash.

Voir aussi [la procédure de flash](PROCEDURE-FLASH-J81.md), [le suivi](SUIVI.md) et
[l’architecture de démarrage](ARCHITECTURE-DEMARRAGE.md).
