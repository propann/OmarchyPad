# Analyse de l’iPad, des outils et du démarrage

Relevé en lecture seule du 22 décembre 2026 sur iPad Air 2 Wi‑Fi (`J81`,
`iPad5,3`, A8X/T7001). Aucun exploit DFU, scan réseau, écriture de stockage,
build d’image ou flash n’a été lancé pendant ce relevé.

## État observé de la tablette

| Contrôle | Résultat observé | Limite |
| --- | --- | --- |
| Noyau / architecture | `7.3.0-rc1-orchard-apple-4k`, AArch64 | Version de noyau candidate; le relevé ne prouve pas l’autonomie au boot. |
| Stockage racine | `/dev/asp0n1p2`, 59 Gio; 7,8 Gio utilisés, 51 Gio disponibles | La partition occupe déjà la cible Linux prévue. Ne pas repartitionner pour gagner de la place. |
| Mémoire | 1,9 Gio total; environ 1,4 Gio disponibles; swap 3,8 Gio | Les applications lourdes restent à essayer une par une. |
| Réseau | Wi‑Fi `192.168.2.86/24`; USB `172.16.42.1/30` | Connectivité relevée, pas de test de débit dans ce relevé. |
| Services système en échec | Aucun | N’indique pas que chaque interface applicative a été testée. |
| Capture Wireshark | compte `azoth` dans `wireshark`; `/usr/bin/dumpcap` porte `cap_net_admin,cap_net_raw=eip` | Les prérequis locaux sont présents; aucune capture réelle n’a été lancée ici. |
| Pilote stockage actif | `apple-asp` sur `208040000.block`, module `asp`; `/dev/asp0n1` 59,6 Gio, partitions boot 512 Mio et root 59,1 Gio | Le système courant monte `/boot` et `/` depuis cette unité. `RO=0` est le drapeau du bloc, pas un essai d’écriture. Le noyau a aussi journalisé des demandes RTKit hors limites rejetées; ne pas en déduire une corruption. |

## Outils présents et niveau de validation

Versions lues avec `pacman -Q` sur l’iPad :

| Domaine | Paquets présents | Ce qui est établi |
| --- | --- | --- |
| Découverte et diagnostic | Nmap/Zenmap `7.993-2`, Gobuster `3.8.2-1`, Nikto `2.6.1-1`, traceroute, mtr | Zenmap avait déjà été ouvert sans scan. Les autres outils sont seulement confirmés installés. |
| Audit web | OWASP ZAP `2.17.0-4`, SQLMap `1.10.11-1` | Paquets présents; interface et usages non testés ici. |
| Analyse réseau | Wireshark Qt/CLI `5.0.0-1`, Aircrack-ng `1.7-8`, Bettercap `2.41.7-2`, Ettercap GTK `0.8.4.1-2` | Droits locaux de capture préparés pour dumpcap. Le mode moniteur de la radio interne, le driver et une capture live ne sont pas validés. Ettercap GTK n’a pas encore son ouverture tactile confirmée. |
| Mots de passe / hachages | Hydra `9.7-2`, Hashcat `1:6.2.6-2` | Présence seulement; aucun essai de connexion, cracking ou benchmark effectué. |
| Fonds / vidéo | FFmpeg `2:9.1-4`, mpv `1:0.42.0-4`, OWE `0.2.20-2` | Voir [ANIMATIONS-J81.md](ANIMATIONS-J81.md) pour les intros raccordées. |

La présence d’un paquet ne garantit ni compatibilité matérielle, ni droits
d’exécution, ni interface utilisable au doigt. Aucun outil n’a été dirigé vers
un réseau tiers; aucune opération de pentest n’a été effectuée dans ce relevé.

## Lecture des sources récupérées

Les sources restent dans `../recherche-boot-j81/sources/`, hors du dépôt public
OmarchyPad. Révisions présentes localement : Gaster `7ffffff`, ipwndfu
`0e28932`, palera1n `3ba32c4`.

- **Gaster** contient un chemin qui identifie `CPID 0x7001` et sélectionne des
  traitements/payloads non‑A9. C’est une indication de compatibilité dans le
  code, pas une validation de cette révision précise ni une voie de démarrage
  persistante.
- **palera1n** nomme iPad Air 2 dans son tableau d’appareils et expose
  `--pongo-shell`. Son propre prérequis est un ordinateur Linux ou macOS. Cela
  peut servir à comparer l’étape DFU → Pongo, mais ne rend pas le boot autonome.
- **ipwndfu** est un code historique; son README classe T7001 en prise en
  charge future. Ne pas le traiter comme un outil J81 prêt à l’emploi.

Aucun de ces dépôts n’a été compilé ou exécuté. Les empreintes Git complètes et
les sources sont inventoriées dans [PISTES-EXPLOIT-J81.md](PISTES-EXPLOIT-J81.md).

## Où se trouve le blocage de démarrage

La chaîne démontrée est : ordinateur → DFU/checkm8 → iBSS/iBEC → m1n1 envoyé
en mémoire → Linux. Au redémarrage ou après coupure, la ROM ne retrouve pas
automatiquement un m1n1 installé et relanceable sur la tablette. Le réglage
`autoboot=1` concerne le choix d’entrée une fois m1n1 déjà lancé; ce n’est pas
un déclencheur matériel pour démarrer m1n1 à froid. Il n’y a pas de « secret »
logiciel caché établi par les sources consultées.

Une piste sérieuse est le travail public `ipad-nixos` sur la même carte J81.
Correction de l’état amont relevé dans le commit précédent : le backend ANS1
T7001/J81 a depuis passé un essai matériel ciblé. Dans un payload expérimental
distinct, il a sondé dix namespaces; elles sont toutes apparues `ro=1`, et une
lecture contrôlée de 4 096 octets depuis USERAREA a réussi. Le patch enlève
`WRITE_UNLOCK`, bloque écritures et flushes, et remplace des chemins de crash
par des erreurs. Le test ne démontre ni écriture, ni montage d’un système de
fichiers, ni persistance de m1n1. Le payload de contrôle normal a été gardé
identique selon leur rapport. C’est une preuve J81 concrète d’accès Linux en
lecture seule au stockage, pas une solution de boot autonome prête à installer.

La capacité USERAREA rapportée par leur essai est 128 Go; notre appareil expose
64 000 000 000 octets sur `asp0n1`. Le résultat justifie l’étude du même pilote
et des gardes de sûreté, mais ne permet pas de transposer une table de
partition, une taille de namespace ou une image entre les deux appareils.

Cette piste améliore le diagnostic du stockage : elle peut aider à comprendre
les namespaces Apple et les prérequis d’un chargeur Linux qui lit depuis ANS1.
Elle ne résout pas la première étape de démarrage. Chez eux comme dans notre
chaîne observée, checkm8/Pongo/m1n1 est encore lancé depuis un ordinateur; un
pilote Linux ne s’exécute qu’après que la chaîne a déjà atteint Linux.

Notre propre état réduit le travail nécessaire : le noyau Omarchy actuel utilise
déjà `apple-asp` et monte les deux partitions de `asp0n1`. Il n’y a donc aucune
raison d’importer ou de remplacer ce pilote pour la capacité de stockage déjà
observée. Une comparaison de code peut encore expliquer les garde-fous,
différences de namespaces et journaux RTKit, mais l’ANS1 expérimental ne
fournit pas à lui seul un nouveau premier étage de boot.

Le contrat Orchard situe aussi la persistance de m1n1 avant l’autoboot BLS; le
support et les essais amont ne prouvent pas un démarrage J81 sans ordinateur.
Le redémarrage rapide par kexec documenté par Orchard concerne d’autres SoC et
ne ferme pas le cas T7001. Un Raspberry Pi pourrait automatiser l’hôte et le
câble/protocole requis, mais resterait un boot assisté par hôte; un ESP ne
remplace pas à lui seul un hôte Linux capable de préparer les payloads et le
transport USB.

### Prochaines analyses, sans écriture sur la tablette

1. Comparer les étapes Orchard/Gaster et palera1n/Pongo sur papier et dans le
   code : qui charge iBSS/iBEC, qui remet m1n1 et ce que chaque payload lit.
2. Examiner dans `ipad-nixos` l’ANS1 J81, son DTS et les barrières de lecture
   seule; distinguer explicitement « compilé » de « exécuté sur le matériel ».
3. Vérifier si une chaîne de démarrage persistante peut être relancée par la
   ROM sur ce modèle, avec quelles contraintes de signature/DFU, avant toute
   proposition de changement de partition ou d’essai d’écriture.
4. Garder la voie Pi comme prototype d’automatisation tethered distinct de
   l’objectif de démarrage autonome.

## Fonds animés à intégrer à la prochaine image

La préparation de 40 vidéos de thèmes et le raccordement des intros sont
conservés comme travail pour le prochain cycle d’image : 39 fichiers sont
installés sur les 23 thèmes du J81, tandis que le paquet local garde aussi
l’asset du thème absent. Le détail des codecs, chemins, helper officiel et
validation se trouve dans [ANIMATIONS-J81.md](ANIMATIONS-J81.md). Ils sont
inscrits au contenu attendu de la prochaine image; aucune nouvelle image ni
procédure de flash n’est lancée dans cette étape. Les boucles ne sont pas
activées en lecture continue.

## Sources amont consultées

- [Contrat de démarrage Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md)
- [Expériences du chargeur Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/bootloader/experiments.md)
- [Redémarrage rapide Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/fast-restart.md)
- [État du projet iPad NixOS](https://github.com/mattonik/ipad-nixos/blob/main/docs/project-status.md) — résultat ANS1 J81 en lecture seule
- [palera1n](https://github.com/palera1n/palera1n/blob/main/README.md)
