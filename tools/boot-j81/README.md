# Outils de démarrage J81

Deux commandes en lecture seule, pour savoir où en est le démarrage et documenter la
veille sans bricoler à la main. Aucune n'écrit sur l'appareil, aucune ne demande de droits
root, aucune ne lance la chaîne de démarrage.

## `etat.sh`

Ce que voit l'ordinateur : mode USB de l'appareil, état du service de détection, dernière
trace du lanceur. Si l'appareil est sous Linux et répond en SSH, ajoute uptime, batterie,
état de `seatd` et `greetd`, nombre de cycles de veille et le dernier.

```sh
./etat.sh          # lisible
./etat.sh --json   # une ligne, pour un script ou un tableau de bord
```

Variables : `J81_SSH_HOST` (défaut `ipad`), `J81_SSH_CONF` (défaut `~/.ssh/orchard.conf`),
`J81_LAUNCH_LOG`, `J81_WATCH_UNIT`.

Lecture des modes USB observés sur ce modèle : `1227` DFU, `1281` recovery (écran câble),
`4145`/`4146` Linux.

## `diagnostic-veille.sh`

Rapport de veille/réveil destiné à être collé tel quel dans un rapport : états
`/sys/power`, réglages `sleep.conf.d` et `logind.conf.d`, cycles effectués par
`omarchy-powerd`, transitions noyau, unités en échec, services de session, alimentation.

```sh
./diagnostic-veille.sh
```

Sortie volontairement expurgée : noms de pilotes, de services et de compteurs, aucune clé,
aucun identifiant matériel, aucun journal complet.

## `capturer-tactile.sh`

Prouve ou infirme un contact tactile en lisant directement les événements du noyau, sans
`libinput` ni droits root (le compte doit être dans le groupe `input`). Compter les
événements ne suffit pas : le script distingue un simple trafic d'un vrai contact
(`BTN_TOUCH`, suivi de contact, positions absolues).

```sh
./capturer-tactile.sh 10     # toucher l'écran pendant la capture
```

Code de sortie : 0 si un contact est détecté, 1 sinon, 2 si le paramètre est invalide.

## `audit-image.sh`

Audit d'une image **avant** flash : la configuration attendue est-elle dans l'archive ?
Lit l'archive en flux (aucune extraction sur disque, aucun root), vérifie le socle (unité
`seatd`, liaison `greetd`, réglages de veille et de `logind`, sudo, locale, clavier compilé)
et les correctifs de la prochaine image (drop-in `seatd`, option `powervr`, réessai de
l'unité `edge`).

```sh
./audit-image.sh --archive out/releases/0.6.2-j81.1/rootfs.tar.zst
./audit-image.sh --archive ... --cible      # les correctifs deviennent exigés
./audit-image.sh --root /chemin/rootfs-extrait
```

Sans `--cible`, les correctifs sont signalés `info` et ne font pas échouer l'audit : c'est
un inventaire. Avec `--cible`, tout manque donne un code de sortie 1.

## `recette-post-flash.sh`

Recette **après** flash, sur la tablette : `seatd` sans override runtime, socket, `greetd`,
session, unités en échec, `renderD128` et option GPU, `s2idle` et cycles effectués, clavier
fourni par l'image, réseau, batterie. Deux points restent explicitement `À FAIRE` parce
qu'ils demandent un humain : les rangées AZERTY à l'écran et un appui tactile.

```sh
./recette-post-flash.sh     # code 0 si tout tient, 1 sinon
```

## `verifier-paquets.sh`

Vérifie qu'une liste de paquets existe dans les dépôts binaires ARM, avec ses versions, en
une seule requête à l'appareil. Sert à garantir qu'un build ne s'arrêtera pas sur un paquet
manquant, et à figer les versions d'un manifeste.

```sh
./verifier-paquets.sh /chemin/packages-extra.txt
# → nom, version, dépôt, OK ; puis « 142 paquets vérifiés, 0 manquants »
```

Code de sortie 1 s'il manque un paquet, 2 si l'appareil ne répond pas.

## `lanceur/` — le démarrage automatisé

`lanceur/ipad-launch.sh` fait une tentative depuis le DFU, avec verrou, refroidissement,
réessai borné et journal ; `lanceur/ipad-launch-watch.sh` surveille l'USB et déclenche au
bon moment ; `lanceur/installer.sh` installe les deux dans le compte avec une unité
systemd utilisateur. Les codes de sortie et les réglages sont documentés dans
`lanceur/README.md`.

```sh
./tests/test-lanceur.sh        # 10 cas, avec de faux lsusb et orchard
```

## `redemarrage/` — redémarrer sans DFU

S'installe **sur la tablette**. Contrairement aux outils ci-dessus, il écrit dans `/etc` et
`/usr/local`, et se retire avec `installer.sh --uninstall`. Voir
[docs/REDEMARRAGE-J81.md](../../docs/REDEMARRAGE-J81.md).

```sh
./tests/test-redemarrage.sh    # 21 cas, sans tablette
```

## `appliquer-correctifs.sh`

Pose les correctifs C1, C2, C4 et C5 dans un arbre de construction `omarchy-a`, en démonstration
par défaut. Refuse un arbre déjà modifié (un seul écrivain à la fois) sauf `--force`, et ne
duplique rien au second passage.

```sh
./appliquer-correctifs.sh /chemin/omarchy-a            # montre
./appliquer-correctifs.sh /chemin/omarchy-a --appliquer
```

## Ce que ces outils ne font pas

- Ils ne **lancent pas** la tablette : c'est le rôle du service de détection côté hôte.
- Ils ne **modifient** rien : ni module, ni unité, ni ligne de commande du noyau.
- Ils ne remplacent pas une mesure : un cycle de veille réussi ne prouve pas que le
  tactile et le Wi-Fi reviennent au réveil.

## Prérequis

`bash`, `lsusb` (`usbutils`), `systemctl --user` pour l'état du service, et une entrée SSH
fonctionnelle vers l'appareil pour la partie système (`~/.ssh/orchard.conf` est réécrit par
Orchard).

## Vérifications faites

Les neuf scripts passent `bash -n` et `shellcheck -S warning`, et ont été exécutés sur
l'appareil le 21 décembre 2026 vers 20 h 25 : mode `Linux / Omarchy`, service actif,
3 cycles de veille, réveil par IRQ 66 en 2,7 s, Wi-Fi connecté et Internet joignable après
réveil. La capture tactile a tourné sans erreur, mais aucun contact n'a encore été
enregistré : le verdict reste à obtenir avec un appui réel.
