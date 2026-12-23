# Plan de l’image J81 suivante

Mise à jour : 22 décembre 2026. La dernière image installée est `0.6.4-j81.3`.
La préparation locale vise une image complète pour l’iPad Air 2 Wi‑Fi (`J81`,
`apple-4k`, ARM64). Ce document remplace le vieux plan `.2`, qui précédait le
flash de `.5` et ne correspond plus aux branches de travail actuelles.

Les candidates `0.6.4-j81.1`, `.2` et `.3` ont été construites et auditées
localement par Orchard : 266 116, 266 120 et 266 125 membres; chacune vérifie
2 800 fichiers de bureau et 19 entrées privilégiées; `hardware_validated=false`.
La `.3` contient le groupe Wireshark, le service `dumpcap` à capacités limitées,
le hook pacman et le catalogue complet d’applications.
Le build `.2` a aussi exposé un scriptlet Firefox non fatal qui attend
`/dev/stdin`. Une première `.3` a été rejetée après substitution de la politique
appartenant au paquet Omarchy A; la substitution a été retirée. Le build `.3`
final passe l’audit avec le fichier exact du paquet. Voir la
[fiche candidate `.3`](IMAGE-CANDIDATE-J81-0.6.4-j81.3.md). Cette candidate est
maintenant l’image installée de référence; le présent document conserve le plan
de la prochaine image complète et ne déclenche pas de flash.

## État de départ prouvé

- Le stockage utilisateur de 64 Go est déjà entièrement consacré à Linux :
  partition de démarrage 512 Mio et racine d’environ 59,1 Gio, sans APFS. La
  prochaine image doit garder ce profil Orchard; il n’est pas utile de
  repartitionner pour récupérer de l’espace. L’installation Orchard redimensionne
  ext4 sur la partition cible avec `resize2fs`; la taille de l’image ext4 locale
  avant installation ne réduit donc pas la capacité cible.
- `.3` a été installée avec succès. La racine observée a 51 Gio libres.
  L’installation d’une nouvelle image remplacera cet état; ne supprimer aucune
  candidate connue avant que la suivante ait été construite et auditée.
- Le lancement à froid autonome n’est pas acquis : m1n1 n’est pas persistant.
  La prochaine image ne change pas cette contrainte de chaîne de démarrage.
- Le code français, le compte `azoth`, le clavier AZERTY, les réglages sudo,
  `seatd` et les options GPU sont déjà présents dans le checkout image local.
  Le comportement GPU et les services doivent encore être revérifiés dans
  l’archive puis sur l’iPad.

## Contenu attendu

| Domaine | Préparation locale | Validation restante |
| --- | --- | --- |
| Stockage | Profil `apple-4k` inchangé; l’installeur redimensionne ext4 sur la partition cible | Vérifier le manifeste `root-image.json`, le profil `apple-4k` et le protocole d’installation; aucun repartitionnement. |
| Langue et compte | Français, AZERTY, `azoth`, nom `xenomorph`, session et droits admin | Inspecter les fichiers de l’archive et vérifier l’écran/tactile après démarrage. |
| Bureau | Omarchy A, Labwc, Quickshell, Apps dynamique | Ouvrir le menu Apps, lancer et fermer les applications principales au doigt. |
| Bureautique / dessin | LibreOffice, GIMP, Krita, Inkscape | Vérifier lanceurs, ouverture et mémoire; tester chaque app seule. |
| Musique / vidéo | Audacious, Audacity, LMMS, QMMP, mpv | Vérifier interfaces, sorties audio et enregistrement sur le matériel J81. |
| Jeux | Prism Launcher, Java 21/25, Luanti | Vérifier les lanceurs; Minecraft reste conditionné à la mémoire et aux performances. |
| Administration | Outils CLI réseau, sécurité, diagnostic et récupération dans `system/packages.txt` | Auditer disponibilité ARM64; ne pas activer de services de sécurité sans configuration. |
| Capture graphique | Wireshark Qt et lanceur présents; `azoth` rejoint le groupe `wireshark`; `dumpcap` reçoit seulement `CAP_NET_RAW` et `CAP_NET_ADMIN` via un service dédié | Groupe, service activé, hook, script et lanceur présents et audités dans `.3`; vérifier les capacités effectives et la capture sur J81 après un flash autorisé. |
| Fonds vidéo | Préparation existante de 40 vidéos de thèmes; intros raccordées sur les 23 thèmes J81 et comportement officiel (une fois au démarrage/changement, pas en boucle continue) | Garder les assets et l’intégration pour la prochaine candidate. Une fois construite, vérifier rendu, sélection, rotation et limites des boucles sous Labwc. |

Le menu Apps découvre les lanceurs `.desktop`. Les outils CLI restent dans Foot,
car leur créer une pseudo-interface graphique n’apporterait pas un parcours
fiable au tactile. OWE est une intégration de fond, pas une application Apps.

## Branches et sources locales

- Checkout image : `/home/azoth/Work/omarchypad-recovery-j81`, branche
  `codex/j81-azoth-fr-image`, base `85c6a0c` plus les changements image et
  capture en cours. Les modifications de français, clavier, GPU, sudo, `seatd` et
  packages de la branche voisine `omarchypad-image-j81-build` sont déjà
  présentes ici; la comparaison a confirmé que cette branche ne doit pas
  remplacer les ajouts locaux de sécurité et d’installation.
- Recette de paquets : `/home/azoth/Work/OrchardLinux-packages-work`, branche
  `feat/j81-owe-backgrounds`, checkout local non publié. `omarchy-a` passe à
  `0.6.3-2`, avec OWE et Wireshark Qt dans `depends_aarch64`.
- Outil Orchard : `/home/azoth/Work/orchard-j81-build-tool`, branche locale
  `codex/j81-root-image-workspace`. Le correctif de génération utilise le
  montage de sortie sur disque comme espace de travail plutôt qu’un tmpfs de
  taille fixe; son test unitaire est passé et le build Orchard `.1` l’a exercé.
- Runner Orchard local : branche `codex/j81-distribution-pongo-inputs` dans
  `preparation-j81/compilation/orchard-tools-current`; les composants Pongo,
  m1n1 et outils sont fournis depuis le cache local.
- Aucun dépôt distant n’a été modifié. La branche `docs/brief-roadmap` porte
  les mises à jour de suivi en cours.

## Construction et critères d’acceptation

1. `orchard build --explain` doit confirmer l’usage de la recette locale
   `OrchardLinux-packages-work` et le profil `apple-4k`.
2. Construire via `orchard build`, jamais en exécutant directement un script
   producteur. Vérifier que l’archive contient les paquets OWE, Wireshark Qt,
   les applications créatives et les règles de compte/clavier/`seatd`/GPU.
3. Contrôler le manifeste, la taille et l’intégrité de l’image; garder `.3` en
   place comme retour connu jusqu’à la fin des essais.
4. Ne pas flasher pendant cette préparation. Le flash sera un essai séparé,
   après audit de l’archive et vérification de la capacité de stockage.
5. Après un éventuel flash autorisé : contrôler Apps, tactile, clavier, langue,
   Wi‑Fi, Bluetooth, audio, veille/réveil et fonds vidéo, puis inscrire chaque
   résultat dans `SUIVI.md` avec sa preuve.

## Bloquants connus

- Le premier audit de `0.6.4-j81.1` a montré que Wireshark Qt seul ne suffisait
  pas : `azoth` n’était pas membre du groupe `wireshark`, et l’archive ext4 ne
  conservait pas les capabilities de `dumpcap`. La candidate `.2` ajoute le
  groupe, un service de démarrage et un hook pacman; capture matérielle encore
  à valider sur l’iPad.
- OWE `0.2.20-2` fournit les binaires et le service ARM64. Son moteur Wayland
  est distinct de sa politique Hyprland; le comportement de lecture et de
  verrou sous Labwc doit être essayé sur le J81.
- Les gros outils graphiques ont une empreinte mémoire importante sur 2 Go de
  RAM. Le profil de l’image les installe, mais l’usage simultané n’est pas
  garanti.
- Le paquet source et les outils de build sont des branches locales. Pas de
  publication ni de push avant revue complète.
