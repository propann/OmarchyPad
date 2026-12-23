# Exploration DFU et stockage — J81

État au 22 décembre 2026. Cette fiche sépare les observations sur l’appareil des
capacités annoncées par Orchard. L’objectif est de comprendre le stockage et la chaîne
de démarrage sans écrire dans les partitions avant d’avoir relevé leur état.

## État observé

- La candidate `0.6.2-j81.5` a démarré sur le J81 et reste conservée localement.
- Les anciennes images locales `.3` et `.4` ont été supprimées; elles occupaient environ
  5 Go. Le répertoire des releases ne contient plus que `.5` (environ 4,7 Go).
- Le flash `.5` avait été lancé avec `--no-split --yes`; ces options ne demandent pas
  l’effacement d’iPadOS. L’inspection directe faite ensuite en RAM montre toutefois que
  le disque utilisateur est maintenant entièrement partitionné pour Linux. Cette table
  ne permet pas de dater à quelle installation les anciennes partitions Apple ont été
  retirées.
- `orchard dfu enter --location 8-1` a reconnu l’iPad Air 2 sous Omarchy et affiché le
  combo DFU. La transition logicielle vers la récupération a échoué avec une demande de
  mot de passe sudo côté appareil après `omarchy update`; Orchard attend maintenant le
  combo physique. Le J81 a ensuite été mis en DFU par les boutons.
- `orchard dfu status` a relevé `dfuIDLE`, statut `0`.
- `orchard run hardware-check --location 8-1` a démarré Linux en RAM par gaster,
  iBSS/iBEC patchés et m1n1. Durée totale : 112,7 s; temps de travail appareil : 20,3 s.
- Le garde-fou `/run/storage-fence` était présent. Toutes les namespaces `asp` et
  partitions retournaient `1` à `blockdev --getro`.
- La table GPT de `/dev/asp0n1` : disque 64 000 000 000 octets; `asp0n1p1` 512 Mio
  (Linux extended boot); `asp0n1p2` 59,1 Gio (Linux root). Aucune partition Apple/APFS
  n’y apparaît. Les namespaces `asp0n2` à `asp0n10` sont de petites zones séparées,
  également en lecture seule; elles ne doivent pas être touchées.
- `hardware-check storage` a réussi : lecture de 1 Gio en 3 s, sans rendre le disque
  inscriptible. Le système de fichiers ext4 de la racine, monté `ro,noload` puis
  démonté, rapporte 58,1 Gio de taille, 8,0 Gio utilisés et 50,1 Gio disponibles.
- Le volume de boot monté en lecture seule contient le défaut BLS, le noyau, l’initrd,
  le DTB et le splash. Aucun `m1n1` persistant n’y figure.
- Dans le device tree du payload diagnostic, PSCI est absent et les trois CPU ont
  `enable-method=spin-table`.
- Aucune partition n’a été modifiée pendant ces contrôles.

## Relevé non destructif à faire en DFU

1. Relever le mode avec `orchard devices` et l’état avec `orchard dfu status`.
2. Démarrer le payload de diagnostic depuis la RAM :

   ```sh
   orchard run hardware-check
   orchard shell
   ```

3. Avant de lire le stockage, vérifier le garde-fou de lecture seule :

   ```sh
   ls /run/storage-fence
   cat /run/storage-fence.warn 2>/dev/null
   for d in /sys/class/block/nvme* /sys/class/block/asp*; do
       [ -e "$d" ] && echo "${d##*/} $(blockdev --getro /dev/${d##*/})"
   done
   ```

   `/run/storage-fence` doit exister et chaque disque interne doit renvoyer `1` à
   `blockdev --getro`.
4. Consigner `cat /proc/partitions` et `sfdisk -l /dev/asp0n1`. Sur A8/A8X, `asp0n1`
   est l’espace utilisateur; les autres espaces `asp0n*` contiennent les données de
   firmware et ne doivent pas être touchés.
5. Ne pas lancer `sfdisk --delete`, `blockdev --setrw`, `mkfs` ou l’installateur avant
   d’avoir sauvegardé ce relevé et confirmé la cible.

La procédure officielle d’Orchard indique que le payload `hardware-check` démarre en
RAM, maintient les disques internes en lecture seule et permet d’inspecter `asp0n1`.
Pour donner tout le disque à Linux, l’installateur propose « Use the whole iPad instead »
et demande une confirmation distincte « Erase iPadOS ». Voir [la procédure Orchard de
suppression d’iOS](https://github.com/OrchardLinux/orchard/blob/main/docs/remove-ios.md).

## Pistes de démarrage à distinguer

- Le succès observé utilise `--boot ibss` : Orchard exploite le DFU et envoie la chaîne
  iBSS/iBEC → m1n1 → Linux depuis l’ordinateur.
- `autoboot=1` concerne le choix de l’entrée Linux une fois m1n1 lancé; il ne fournit pas
  à lui seul un chargeur persistant au démarrage à froid.
- La documentation Orchard actuelle dit que m1n1 ne réside pas encore sur l’appareil et
  que l’hôte le démarre. Sa matrice du chargeur indique également que le backend de
  stockage Linux J81 reste à porter. Voir [le contrat de boot](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md) et
  [les expériences du chargeur](https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/bootloader/experiments.md).
- Le test de DFU automatique ne peut donc pas être conclu par un simple réglage de
  `loader.conf`. Les essais retenus doivent noter séparément : arrêt/redémarrage, état
  USB, entrée DFU, envoi d’iBSS/m1n1 et démarrage du système.

## Conclusion et prochaine étape

La capacité du disque utilisateur est déjà allouée à Linux; un nouvel effacement ou
reflash ne la fera pas augmenter. Le blocage au démarrage à froid est dans la chaîne de
boot : le volume persistant contient une entrée Linux, mais pas de chargeur m1n1, et
l’hôte doit injecter m1n1 par DFU.

Le payload contient `orchard-warm-restart`, mais Orchard documente son handover kexec
comme expérimental, non fusionné et testé uniquement sur J71t/S8003. Le chemin dépend
de la gestion CPU et de la remise en état des contrôleurs propres au SoC. Sur ce J81,
le diagnostic a relevé spin-table sans PSCI et le stockage ANS1 T7001; le handover J81
n’est pas implémenté dans cette expérience. **L’outil n’a pas été exécuté sur le J81**
pour éviter un redémarrage kexec non pris en charge. Voir [fast restart Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/fast-restart.md).

L’essai logiciel `orchard dfu enter` depuis le système installé a aussi besoin d’une
authentification sudo interactive que le transport distant n’a pas fournie. Les règles
sudoers ont été lues en mode lecture seule; une règle valide pour `azoth` est présente.

Étape suivante : documenter une correction de l’accès administrateur pour les opérations
de maintenance, puis étudier les changements amont nécessaires à un chargeur persistant
sur J81. Ne pas relancer un formatage « whole iPad » pour récupérer de l’espace : il n’y
a pas de partition utilisateur Apple restante sur `asp0n1`.
