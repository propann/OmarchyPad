# Installation Omarchy A sur iPad Air 2 J81 — procédure observée

**État :** essai destructif réussi le 21 décembre 2026 sur un iPad Air 2 Wi‑Fi de 64 Go (`iPad5,3`, J81). Cette fiche consigne le chemin qui a fonctionné sur cet appareil; elle ne remplace pas les consignes Orchard actuelles.

## Conditions et portée

- Image installée : Omarchy A `0.6.2-j81.1`.
- Outils observés : Orchard install-tools v0.4.5 et CLI hôte v0.4.37.
- Le stockage entier de l’iPad a été choisi. iPadOS et ses données ont été effacés.
- La sauvegarde iPadOS préalable a échoué (`com.apple.mobilebackup2`, `Invalid service`). Aucun fichier de sauvegarde n’a été créé.
- Les artefacts de release ont été contrôlés par manifeste et SHA-256 avant l’installation. Ils ne sont volontairement pas inclus ici.

**Arrêt obligatoire :** ne pas poursuivre si le modèle n’est pas le J81 Wi‑Fi attendu, si l’effacement complet n’est pas voulu, si les artefacts ne correspondent pas aux manifestes de leur release, ou si les instructions Orchard ont changé.

## Étapes validées

1. Préparer sur l’ordinateur les outils Orchard et les artefacts de la release; contrôler la cible, les versions, les tailles et les empreintes avant d’ouvrir l’installateur.
2. Connecter l’iPad et démarrer l’installateur interactif en DFU avec les install-tools v0.4.5 et l’option `--busy-cpu` utilisée pendant l’essai.
3. Dans « Next, make room », choisir « Skip this step » pour atteindre le choix du stockage complet.
4. Sélectionner l’installation sur tout le stockage, puis confirmer explicitement le remplacement d’iPadOS et l’effacement des données.
5. Si l’exploit DFU ne passe pas, reconnecter une fois le câble côté iPad, remettre l’appareil en DFU (écran noir), puis reprendre la chaîne. Ne pas relancer en boucle après un échec.
6. Attendre la fin de l’écriture et de la vérification sur l’appareil. Les messages attendus lors de l’essai étaient `Written and checked` et `Omarchy A is ready`.
7. Vérifier depuis Orchard l’état final (`mode: linux`, système `installed`) avant de considérer le flash réussi.

## Premier démarrage graphique

Sur la release `0.6.2-j81.1`, `seatd.service` n’arrivait pas à créer son socket dans `/run` en raison du durcissement du service. Le premier bureau a démarré après un contournement temporaire limité à `/run`, le réarmement du marqueur runtime de `greetd`, puis le redémarrage de `greetd`. `seatd`, `greetd` et `labwc` ont alors été observés actifs.

Ce correctif était en mémoire et n’a pas modifié le système flashé. Il disparaît au redémarrage. La release conserve donc ce défaut; préparer un correctif persistant et le vérifier avant de produire une image destinée à un nouvel essai.

## Après le flash

Le flash réussi ne prouve pas un démarrage autonome. La relance observée après redémarrage a nécessité l’ordinateur, Orchard et le DFU. L’autodémarrage de m1n1 sur J81 n’est pas démontré par cet essai. Les tests tactiles physiques, boutons, capteurs, réseau et stabilité prolongée restent séparés du résultat de l’écriture.

## Références

- [Compatibilité Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/compatibility.md) — J81 est listé comme pris en charge; cela ne prouve pas le démarrage autonome.
- [Contrat de démarrage Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md) — l’hôte place m1n1 sur l’appareil; `autoboot=1` lui fait démarrer l’entrée par défaut. Cela reste distinct d’un démarrage à froid sans hôte.
- [Expériences Orchard du chargeur](https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/bootloader/experiments.md) — vérifier les résultats propres au SoC/J81 avant de tirer une conclusion matérielle.
- [Outils hôte Orchard](https://github.com/OrchardLinux/tools)
- [Suivi de ce dépôt](SUIVI.md)
