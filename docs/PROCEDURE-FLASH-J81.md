# Installation et reflash Omarchy A — iPad Air 2 J81

État consolidé le 22 décembre 2026 à partir de deux opérations observées sur le
même iPad Air 2 Wi‑Fi (`iPad5,3`, J81). La procédure initiale a remplacé le
système existant; le reflash `.3` a écrit la partition Linux déjà préparée.
Ces opérations ne sont pas interchangeables.

## Avertissement de données et cible

- **Installation initiale sur tout le stockage** : efface iPadOS et les données
  de l’iPad. Lors de l’essai, la sauvegarde iPadOS avait échoué et aucune
  sauvegarde n’était disponible.
- **Reflash de `0.6.4-j81.3`** : Orchard a remplacé les deux partitions Linux
  (`NO NAME`, vfat 1 Gio, et `omarchy-a`, ext4 63 Gio). L’installateur a indiqué
  que les données iPadOS restaient inchangées. Ce reflash n’est donc pas la
  preuve d’un nouvel effacement complet.
- L’essai couvre uniquement le J81 Wi‑Fi de 64 Go. Ne pas appliquer ces étapes
  à un autre modèle ou à une autre révision sans vérifier la documentation
  Orchard en vigueur.

## Fichiers et contrôles avant flash

1. Construire ou obtenir une release Orchard pour J81 / `apple-4k` et noter
   l’identifiant de release. Ne pas mettre l’image, les clés DFU, les caches ou
   les journaux bruts dans ce dépôt public.
2. Vérifier le manifeste et les empreintes des fichiers réellement utilisés.
   Pour la candidate documentée, les références sont dans
   [IMAGE-CANDIDATE-J81-0.6.4-j81.3.md](IMAGE-CANDIDATE-J81-0.6.4-j81.3.md) :
   SHA-256 du flux root `182fbf0c050cfe71328126f54bc25fa57147446c2acd31693bc280abdbd90ef9`
   et SHA-256 du manifeste `411a0a979f24ea3b286025ef792eb3ada87fa5820516dcbc72158c3972c1db38`.
3. Vérifier que l’iPad ciblé est bien le J81 attendu, que l’alimentation est
   stable et que l’ordinateur voit l’appareil en DFU (écran noir). Dans le relevé
   de l’essai `.3`, Orchard l’a identifié sur USB `8-1`, CPID `7001`.
4. **Arrêter** si la cible USB, le modèle, la release, le manifeste ou les
   empreintes ne correspondent pas. Ne pas répéter DFU en boucle; si la chaîne
   échoue au branchement, reconnecter une fois le câble côté iPad, remettre
   l’appareil en DFU puis réessayer.

## Installation initiale sur tout le stockage — 21 décembre

Outils observés : Orchard install-tools `v0.4.5` et CLI hôte `v0.4.37`. Dans
l’installateur interactif en DFU, la séquence ayant réussi était :

1. Dans « Next, make room », choisir « Skip this step » pour atteindre le mode
   d’installation sur tout le stockage.
2. Sélectionner l’intégralité du stockage, puis confirmer explicitement
   l’effacement d’iPadOS et des données.
3. Attendre la fin de l’écriture et de la vérification.
4. Vérifier les messages `Written and checked`, puis `Omarchy A is ready`.
5. Vérifier avec Orchard que l’état final est `mode: linux`, système
   `installed`.

Le premier flash a utilisé Omarchy A `0.6.2-j81.1`. La première tentative avec
les install-tools `v0.4.3` ne savait pas effacer l’installation iPadOS; le
passage à `v0.4.5` a permis de choisir le stockage complet. Les détails et
incidents figurent dans [PROBLEMES-ET-CORRECTIONS.md](PROBLEMES-ET-CORRECTIONS.md).

## Reflash de la candidate `.3` — 22 décembre

Le J81 avait déjà son stockage utilisateur affecté à Linux. La release
`0.6.4-j81.3` a été installée avec Orchard; forme de commande observée :

```sh
orchard install <release> --location 8-1 --no-split --yes --ssh --ios 15.8.8
```

`<release>` représente la release vérifiée localement; les chemins d’artefacts
restent propres à la machine et ne sont pas publiés. `--location 8-1` cible
l’appareil repéré sur le bus USB, `--no-split` conserve la disposition en place,
et les options SSH/iOS correspondent au profil Orchard utilisé pour cette
installation. Vérifier leur sens dans `orchard install --help` et la doc amont
du commit/outillage avant de les réutiliser : les options peuvent évoluer.

Orchard a pris 248,1 secondes, terminé par `Written and checked`, puis indiqué
`Omarchy A is ready`. Il a effacé les deux partitions Linux mentionnées plus
haut et annoncé que les données iPadOS restaient inchangées. Orchard a ensuite
détecté l’appareil en mode `linux`, système `installed`.

## Contrôles après écriture

1. Confirmer l’état `linux / installed` dans Orchard, puis attendre l’ouverture
   du bureau. Distinguer le bureau confirmé du démarrage autonome : le J81 a
   encore nécessité l’ordinateur et DFU après arrêt/redémarrage.
2. Contrôler à distance sans changer de fichiers : services `greetd`, `seatd`,
   réseau et stockage; vérifier l’absence de services en échec.
3. Confirmer la capacité : disque `asp0n1` de 64 000 000 000 octets, partition
   boot de 536 870 912 octets, partition racine de 63 461 916 672 octets.
   Après `.3`, `/` affichait 59 Gio au total, 7,5 Gio utilisés et 51 Gio libres.
4. Contrôler la locale `fr_FR.UTF-8`, SSH, les paquets et le menu graphique.
   La présence d’un paquet ou d’un fichier `.desktop` ne valide pas l’ouverture
   tactile; inscrire séparément les résultats de l’écran.
5. Si les dépôts sont accessibles, mettre Omarchy à jour avec `omarchy update`.
   Ne pas employer `pacman -Syu` ni `yay -Syu`. Après l’update réussie du
   22 décembre, `omarchy-a 0.6.3-1` était installé; `pacman -Qu` ne montrait
   aucune mise à jour lorsque la base des dépôts a été vérifiée ensuite.

Le système `.3` dispose de 51 Gio libres. La mise à jour Omarchy, les paquets
ajoutés ensuite et la validation tactile restent distincts de l’écriture de
l’image candidate. Voir [SUIVI.md](SUIVI.md) pour l’état le plus récent.

## Animations — constat après le reflash

Le 22 décembre, le service utilisateur `owed.service` était actif et OWE
`0.2.20-2` répondait. En revanche, le fond actif était une image fixe
`0-liftoff.webp`; aucune vidéo ou GIF n’était présent dans les thèmes installés
ou les dossiers utilisateur examinés. `owe status` signalait `source_kind=still`,
aucun média chargé et aucun travail vidéo; `owe render-status` montrait zéro
sortie et aucun renderer actif. Le fichier
`/usr/share/omarchy/bin/omarchy-theme-bg-boot-intro` appelé par l’unité n’existe
pas sur cette image, donc l’unité démarrait sans chemin d’introduction.

Conclusion limitée aux éléments observés : le service est installé, mais aucun
média animé n’est sélectionné ni fourni par les thèmes de cette image. Une
nouvelle mise à jour n’était pas disponible dans les dépôts synchronisés au
moment du contrôle. Il reste à ajouter un clip autorisé dans le dossier
utilisateur et à vérifier que `owe` le rend sous Labwc; ce test n’est pas encore
fait.

## Limites et références

- Un message `Omarchy A is ready` prouve la fin de l’installation rapportée par
  Orchard, pas le démarrage autonome, les applis tactiles ni l’audio.
- Un redémarrage normal peut revenir au mode câble/récupération; le lancement
  observé passe encore par DFU et l’ordinateur. Voir
  [DEMARRAGE-J81.md](DEMARRAGE-J81.md).
- [Compatibilité Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/compatibility.md)
  et [contrat de démarrage](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md) :
  vérifier les options actuelles avant une nouvelle installation.
- [OWE amont](https://github.com/omacom/owe) : moteur pour images, GIF et vidéos;
  les contrôles ci-dessus montrent seulement son état sur cette session J81.
