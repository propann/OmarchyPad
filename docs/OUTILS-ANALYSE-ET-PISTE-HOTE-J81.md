# Outils iPad NixOS récupérés et piste d’un hôte Pi

État au 22 décembre 2026. La copie de référence se trouve hors de ce dépôt,
dans `../recherche-boot-j81/sources/ipad-nixos/`.

## Récupération locale

Le dépôt public [mattonik/ipad-nixos](https://github.com/mattonik/ipad-nixos)
annonce une licence MIT. Une copie Git peu profonde et sparse a été récupérée
au commit `e34f8b6bfdbc302f010a7f41d10e7e77535613ef` (2026-12-07), limitée à
`tools/`, quelques scripts de diagnostic et les fichiers de licence/contexte.
Le répertoire fait environ 2,2 Mio. Aucun payload Pongo, firmware, clé,
capture privée ou artefact de build n’a été retenu dans cette copie finale.
Les scripts n’ont pas été exécutés.

## Outils utiles repérés

| Outil amont | Usage observé dans le code | Limite pour OmarchyPad |
| --- | --- | --- |
| `tools/check_offline.py` | Lance une liste explicite de vérifications hôte, sans USB, réseau, build Nix ni connexion tablette; classe les dépendances manquantes comme ignorées. | Cette liste référence beaucoup de chemins de kernel/boot absents du clone sparse et ne teste pas le boot autonome. Ne pas lancer telle quelle dans cette copie partielle. |
| `tools/audit_public.py` | Scanne les fichiers texte suivis par Git pour repérer MAC, secrets Wi-Fi, clés privées, identifiants matériels, chemins privés et longs dumps hexadécimaux. | Bon contrôle de publication, pas une analyse de boot; ce n’est pas une garantie qu’aucun secret n’existe. |
| `boot/j81_preflight.sh` | Vérifie en lecture seule un ensemble de préconditions d’essais GPU via leur console telnet. | Spécifique à leurs payloads GPU de test et à leur système RAM; pas un contrôle générique de notre iPad. |
| `boot/j81_readonly_snapshot.py` | Capture noyau, mémoire, DT, adresses de ressources, affichage et extraits dmesg depuis leur console, puis écrit des fichiers privés mode `0600`. | Le relevé peut contenir des informations matérielles privées et exige leur client telnet et un payload compatible; il ne faut pas l’exécuter contre OmarchyPad tel quel. |
| `boot/session_evidence.py` | Crée un manifeste local horodaté et hache des artefacts avant une session manuelle; n’accède pas à l’appareil. | Écrit une trace privée contenant chemins locaux et empreintes; à adapter avant usage dans OmarchyPad. |
| `tools/ghidra/*` | Petits scripts Ghidra pour trouver références, immédiats et fonctions dans un binaire chargé. | Nécessite Ghidra et un binaire acquis légalement; aucun firmware ni binaire d’iPad n’a été importé. |

Les utilitaires tels que `boot/load_m1n1.py`, les scripts Pongo/ROM et les
outils `pmu-peek` ont été repérés dans l’arbre public mais ne font pas partie de
la copie sparse finale; plusieurs envoient un payload, lisent des registres ou
extraient des données sensibles. Aucun n’a été exécuté. La copie n’est pas
intégrée à OmarchyPad et reste à la révision amont indiquée.

## Piste distincte : Orchard sur un hôte Linux ARM64

Orchard publie un CLI Linux pour `aarch64` et sa route J81 sait prendre un
appareil en DFU, charger Pongo puis m1n1 et lancer l’entrée installée. Un
Raspberry Pi avec Linux 64 bits est donc une piste plausible pour remplacer le
poste x86/Mac comme hôte d’un lancement reproductible; le dépôt iPad NixOS lui-
même indique aussi Linux/macOS comme hôtes de build/boot.

Cela automatiserait une **relance assistée** une fois l’iPad présenté en DFU.
Ça ne supprime pas l’entrée DFU : la documentation Orchard indique que la ROM
entre en DFU par les boutons et que son outil guide cette étape; l’ordinateur
ne fait pas tourner un agent Linux sur l’iPad avant d’avoir déjà franchi la
chaîne DFU/checkm8. Le Pi resterait donc un hôte externe. Un ESP seul n’est pas
un remplacement équivalent du CLI Linux/Mac et de sa chaîne de préparation.

### Vérifications à faire avant un prototype Pi

1. Confirmer l’image Linux ARM64 et l’architecture du Pi disponible.
2. Confirmer l’installation du CLI Orchard ARM64 et ses dépendances USB sur ce
   modèle de Pi; `orchard doctor` sert à relever les prérequis, sans lancer de
   boot.
3. Vérifier la détection explicite du J81/CPID 7001 en DFU et la route
   `ibss`/Gaster documentée, sans sélectionner la commande `install`.
4. Préparer plus tard un lanceur borné à `orchard launch`, avec journaux
   expurgés et aucune action d’écriture/installation. D’abord tester le chemin
   en manuel et vérifier la cible avant toute automatisation.
5. Garder l’entrée physique en DFU comme étape manuelle tant qu’une méthode
   sûre et démontrée de l’effectuer n’existe pas.

Ce prototype ne résoudrait pas le démarrage autonome depuis une tablette
éteinte; il testerait la voie pratique « Pi déjà prêt + iPad mis en DFU ».
L’état du boot autonome reste inchangé.

## Pico et ESP : rôle envisageable

| Carte | Capacité utile | Compatibilité avec le J81 | Conclusion |
| --- | --- | --- | --- |
| Raspberry Pi Pico / RP2040 | Microcontrôleur; peut fournir un hôte USB avec une implémentation PIO et du câblage/alimentation adaptés. | Les implémentations Pico `checkm8-a5` trouvées ciblent CPID A5/A5X `8940`, `8942`, `8945`, pas le T7001 (`7001`) du J81. Ne lance pas Orchard CLI Linux. | Pas un remplaçant direct du PC pour ce J81. Un port inédit de checkm8 vers T7001 serait un projet distinct, sans support établi. |
| ESP32-S3 | USB OTG hôte full-speed; capable d’énumérer et piloter des périphériques USB compatibles avec ses bibliothèques. | Aucun port Gaster/palera1n/Orchard pour exploiter le T7001 n’a été trouvé. USB host seul ne fournit pas l’implémentation checkm8, le chargeur Pongo/m1n1 ni les outils Orchard. | Faisable seulement comme développement firmware spécialisé; nettement plus de code à écrire et valider qu’un hôte Linux. |
| SBC Raspberry Pi sous Linux ARM64 | Peut exécuter le CLI Orchard Linux/aarch64 et ses outils USB comme un ordinateur normal. | Route logicielle plausible pour le J81, une fois que la tablette est déjà entrée en DFU. Aucun modèle Pi ni run J81 n’a été testé. | Meilleur candidat pour automatiser un lancement assisté; toujours tethered et DFU physique requis. |

Les docs Orchard décrivent le Pico comme déclencheur checkm8 dans la route
ancienne A5 où le timing USB est serré. Cela ne constitue pas un support Pico
pour A8X/T7001. Espressif documente bien USB host sur ESP32-S3, mais au niveau
contrôleur/API; cela ne prouve pas l’existence d’un exploit checkm8 J81 porté
sur ESP. La décision raisonnable pour le prochain essai logiciel est donc un
SBC Linux ARM64. Le Pico ou l’ESP restent des pistes de portage de microcode,
pas des alternatives prêtes à utiliser.

## Besoins d’un port autonome vers Pico

Le travail du PC actuel comporte plus que « envoyer quelques octets en USB » :

1. Attendre l’iPad déjà en DFU et identifier son interface, sa génération et
   son CPID. Le Pico doit être hôte USB, fournir VBUS convenablement et gérer
   les déconnexions/réénumérations du J81.
2. Porter la séquence Gaster pour T7001. Dans le code récupéré, Gaster dépend de
   `libusb` côté hôte et enchaîne quatre états (`RESET`, `SETUP`, `SPRAY`,
   `PATCH`); il construit/émet aussi des payloads pour les SoC non-A9, dont
   T7001. Le RP2040 n’exécute pas `libusb`: il faudrait un pilote USB host PIO
   et une couche de transferts de contrôle compatible avec les temporisations
   et les resets de la ROM.
3. Après le marqueur DFU compromis, continuer le protocole de boot utilisé par
   Orchard. La route `ibss` ne s’arrête pas à checkm8 : elle envoie les images
   Apple patchées et m1n1, puis m1n1 ouvre l’entrée Linux. Il faut donc stocker
   ou lire à la demande les composants compatibles avec **cet** iPad et garder
   ses clés propres à l’appareil en local et privées.
4. Gérer les deux réénumérations USB, les erreurs, les délais et une indication
   claire d’état; un redémarrage du Pico ne doit jamais provoquer une
   installation ou un flash du stockage.

Le Pico RP2040 classique annonce 264 Kio de SRAM et 2 Mio de flash. Il a un
contrôleur USB 1.1 qui peut servir d’hôte, mais la carte n’apporte pas un port
USB host prêt à brancher comme un SBC; l’implémentation PIO/câblage et
l’alimentation VBUS sont à traiter. Ces contraintes ne démontrent pas à elles
seules que le port est impossible; elles montrent que le résultat nécessite
beaucoup plus qu’un wrapper autour de Gaster.

### Découpage proposé

- **P0 — cadrer la cible** : vérifier le modèle exact (RP2040/Pico, Pico W ou
  Pico 2), le stockage disponible, l’alimentation USB host et le câblage
  Lightning; conserver les clés et firmware hors Git.
- **P1 — prototype USB sans exploit** : construire un petit firmware qui
  énumère uniquement un périphérique USB de test et journalise des événements
  branchement/débranchement. Puis vérifier la lecture de descripteurs DFU sur
  un appareil de test autorisé, sans requêtes d’exploit ni écriture de stockage.
- **P2 — décision de port** : comparer le timing/contrôle de bus nécessaire à
  Gaster T7001 avec PIO-USB. Si le host stack n’offre pas les transferts requis,
  arrêter le port Pico et utiliser le Pi Linux ARM64.
- **P3 — seulement si P2 passe** : concevoir le partage de rôle. Le plus simple
  serait encore un Pi qui garde Orchard, firmware et clés, avec le Pico limité
  à une fonction USB spécialisée. Un Pico seul devrait également porter le
  reste de la chaîne `ibss` et ses composants, ce qui alourdit fortement
  stockage, mises à jour et gestion des secrets.

Conclusion de l’étude : coder un **détecteur/sondeur DFU non destructif** sur
Pico est un premier prototype raisonnable; coder « tout Orchard » sur Pico ne
l’est pas comme première étape. Le démarrage autonome reste hors d’atteinte de
ces deux prototypes tant que la ROM exige de repasser par DFU et qu’aucun
chargeur initial persistant n’existe.

État de préparation du poste Omarchy : `cmake`, `make`, `picotool`,
`arm-none-eabi-gcc` et Newlib sont disponibles; le sous-module TinyUSB est
récupéré à la révision épinglée par le Pico SDK. Le projet évolue dans
[`tools/pico-usb-analyzer`](../tools/pico-usb-analyzer/README.md) vers un
analyseur généraliste: VID/PID, descripteurs USB standard appareil et
configuration, interfaces/endpoints, uptime, température interne estimée et
état OLED. Le premier firmware CDC `cafe:4011` fonctionne sur le Waveshare
RP2040-Zero. L’analyseur généraliste est flashé; picocom confirme `USB host
ready`, périphérique absent, OLED absente et environ 27 °C au capteur interne.
Le firmware Pico DFU Watch CDC+PIO a été flashé le 23 décembre : le Pico réapparaît
en USB (`cafe:4011`), la console répond et son initialisation trouve l’OLED. Aucun
périphérique n’est attaché au port PIO. GP2/GP3 ne sont pas encore raccordés à une
prise hôte. La lecture VBUS du firmware alors flashé n’est pas exploitable sans son
diviseur GP26; le nouveau build la désactive par défaut.

Une seconde configuration TinyUSB a été compilée pour l’USB-C natif en mode hôte.
Elle remplace CDC, conserve l’OLED/LED et n’a pas été flashée ni essayée avec un
adaptateur. Elle permet un essai sans souder de prise GP2/GP3 si un adaptateur OTG
alimente bien le montage; elle n’embarque toujours pas Orchard ni l’exploit/chargeur
J81.

## Préparation du boot sur l’hôte actuel

Le binaire Orchard compilé localement expose `launch --boot ibss` pour la route déjà
utilisée sur le J81. `orchard doctor` confirme l’accès USB prêt et le dernier relevé
`orchard devices` ne voit aucun appareil. Le lanceur manuel existe dans
`tools/boot-j81/lanceur/ipad-launch.sh`; on peut lui passer le chemin du binaire via
`ORCHARD_BIN=/chemin/vers/orchard`. Il vérifie d’abord le PID DFU (`05ac:1227`), refuse
recovery/absence, puis lance la route `ibss`. Il n’appelle jamais `install`.

Cette préparation n’active aucun service de surveillance automatique.
Quand l’iPad sera mis manuellement en DFU et branché directement à l’hôte Linux, le
lanceur manuel pourra démarrer Omarchy en RAM. Le Pico ne se place pas entre l’iPad et
l’hôte : son firmware actuel ne relaie pas le bus USB, et le RP2040 ne remplace donc pas
Orchard pour cette chaîne.

## Références amont

- [iPad NixOS — dépôt et licence MIT](https://github.com/mattonik/ipad-nixos)
- [Orchard Tools — Linux x86_64 et aarch64](https://github.com/OrchardLinux/tools)
- [Orchard — installation et routes DFU](https://github.com/OrchardLinux/tools/blob/main/docs/install.md)
- [Orchard — entrée DFU et commandes bas niveau](https://github.com/OrchardLinux/tools/blob/main/docs/low-level.md)
- [Orchard — contrat de démarrage](https://github.com/OrchardLinux/orchard/blob/main/docs/boot-contract.md)
- [checkm8-a5 sur RP2040](https://github.com/HenryGetz/rpico_checkm8-a5) — A5/A5X, pas T7001
- [Documentation ESP32-S3 USB Host](https://docs.espressif.com/projects/esp-idf/en/latest/esp32s3/api-reference/peripherals/usb_host.html)
- [Documentation Raspberry Pi Pico](https://www.raspberrypi.com/documentation/microcontrollers/pico-series.html) — RP2040, RAM et USB 1.1 host/device
- [Documentation Waveshare RP2040-Zero](https://www.waveshare.com/wiki/RP2040-Zero) — carte, USB-C et brochage
