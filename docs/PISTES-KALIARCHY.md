# Piste « Kalimarchy » / Kali sur Omarchy

Mis à jour le 22 décembre 2026. Aucune installation Kali ni aucun changement
de la tablette n’a été fait pendant cette recherche.

## Nom et projet recherché

Les recherches GitHub pour `Kalimarchy` et `Kaliarchy` n’ont pas trouvé de dépôt
public portant exactement ce nom. La piste médiatique trouvée est une démo de
BayouChud intitulée « Puts Omarchy on Kali Linux » et marquée « KALIARCHY ».
L’article miroir décrit un bureau en fonctionnement, mais ne donne pas de
source publique reproductible. Un dépôt nommé `Kali-Omarchy-Theme` existe : il
est explicitement une couche de thème et d’outils pour Kali Xfce, pas Omarchy.

## Projets publics proches

| Projet | Ce que c’est | Compatibilité J81 à ce stade |
| --- | --- | --- |
| [`r3b1s/omarchy-kali-vm`](https://github.com/r3b1s/omarchy-kali-vm) | Paquet AUR qui intègre une VM Kali QEMU/Docker dans Omarchy, avec affichage SPICE et entrée de menu. | Non établie. Le dépôt parle d’images Kali QEMU, Docker et Omarchy/Arch x86; il ne déclare pas de cible Apple A8X/ARM64. Ne pas installer sur J81 sans vérifier l’image VM, l’architecture de QEMU et l’accélération disponible. |
| [`Ankit-ku-panda/Kali-Omarchy-Theme`](https://github.com/Ankit-ku-panda/Kali-Omarchy-Theme) | Kali Omarchy 2.0.1 : 22 palettes, menu Rofi, raccourcis et intégrations pour Kali Linux Xfce. Le README précise que ce n’est pas Omarchy et que cela n’installe pas Hyprland. | Ne convient pas directement à Omarchy A sous Labwc; son installateur vise Kali/Xfce et APT. Son code pourrait inspirer un port Labwc, à auditer et adapter avant usage. |
| [`ciprianotoor/omarchy-kali-linux-theme`](https://github.com/ciprianotoor/omarchy-kali-linux-theme) | Autre dépôt de thème repéré dans la recherche GitHub. | Portée et compatibilité non vérifiées; le nom indique un thème, pas un port du système sur J81. |

## État sur l’iPad

Le J81 reste sous Omarchy A; aucune image Kali, VM Kali ou dépôt APT Kali n’a
été installé. Deux interfaces de sécurité ARM64 ont été ajoutées aux paquets
Arch disponibles : Zenmap pour Nmap et Ettercap GTK. Zenmap a été lancé dans
Labwc sans lancer de scan. Le lanceur Ettercap existe, mais son interface n’a
pas encore été ouverte. ZAP et Wireshark Qt étaient déjà présents. Ces outils
ne constituent pas Kali Linux.

## Choix techniques possibles à étudier

1. **VM Kali depuis Omarchy A** : conserver le système qui démarre déjà et
   vérifier si une image Kali ARM64 QEMU peut fonctionner avec les ressources
   et les capacités de virtualisation du J81. Aucune preuve ne montre que le
   dépôt Omarchy-Kali-VM ou sa VM x86 convienne à A8X.
2. **Environnement Kali ARM64 dans Omarchy A** : étudier un rootfs isolé et
   les outils compatibles, sans mélanger les dépôts APT de Kali aux paquets
   Arch/Omarchy. Cela ne transforme pas le système en Kali. C’est la voie la
   plus réaliste pour garder le système qui démarre déjà, mais la compatibilité
   du conteneur/rootfs avec le noyau J81 est encore à établir.
3. **Port complet de l’interface Omarchy sur Kali ARM64** : chantier distinct
   qui nécessite un rootfs Kali, les paquets graphiques adaptés à Labwc et un
   port explicite du shell Omarchy A. Rien de cela n’est fourni par le thème
   Xfce repéré.

Le chemin Kali/Omarchy QEMU vise une VM Kali précompilée, QEMU conteneurisé,
SPICE et une intégration Hyprland/Walker; son README ne documente pas le J81.
L’architecture de l’image QEMU et l’accélération de virtualisation sur A8X
doivent être prouvées avant de retenir cette voie.

Le J81 est actuellement sur Omarchy A `0.6.4-j81.3`, mis à jour en
`omarchy-a 0.6.3-1`. Un remplacement complet serait un chantier de port distinct
et ne résoudrait pas le boot autonome. La prochaine étape utile est de choisir
un prototype isolé Kali ARM64, puis de mesurer architecture, espace disque,
réseau et démarrage graphique avant d’ajouter une intégration Labwc.

## Références

- [Article miroir sur la démo « KALIARCHY »](https://www.omarchyarchive.com/posts/bayouchud-omarchy-on-kali-linux/)
- [VM Kali intégrée à Omarchy](https://github.com/r3b1s/omarchy-kali-vm)
- [Thème Kali/Xfce inspiré d’Omarchy](https://github.com/Ankit-ku-panda/Kali-Omarchy-Theme)
- [Dépôt de thème Kali repéré](https://github.com/ciprianotoor/omarchy-kali-linux-theme)
