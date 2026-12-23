# Pico DFU Watch

Moniteur passif de l’entrée DFU d’un iPad, autour d’un Waveshare RP2040-Zero.
Il expose une console USB CDC et un tableau de bord OLED 0,91″ SSD1306
128×32. Il relève la connexion/déconnexion, le VID/PID et les descripteurs
USB standards. Il repère l’interface DFU (classe `FE`, sous-classe `01`,
protocole `02`) et chronomètre la durée de présence USB. L’OLED affiche l’état
DFU et le minuteur; la console donne les détails d’interface et d’évènements.
Il affiche aussi l’uptime et la température interne estimée du RP2040.

## Modes USB

Deux builds sont disponibles :

- **CDC + hôte PIO** (mode par défaut) : USB-C natif vers l’ordinateur pour la
  console; l’iPad se branche sur le port hôte câblé sur GP2/GP3.
- **Hôte USB natif expérimental** : la prise USB-C du Pico est utilisée pour
  l’iPad; la console CDC est désactivée et l’écran/LED donnent le retour. Le
  firmware est compilé avec `-DDFU_WATCH_NATIVE_USB_HOST=ON`. Cette variante
  lit les descripteurs seulement; elle ne lance pas Orchard ni l’exploit de
  boot. Il faut un adaptateur USB-C OTG adapté et un câble USB vers Lightning.

Le RP2040 prend en charge les rôles USB hôte et périphérique, et Waveshare
mentionne un adaptateur OTG pour son RP2040-Zero. Le passage au mode hôte coupe
donc la console USB-C utilisée par le PC. La variante native a été compilée,
mais le couple Pico/adaptateur/iPad n’a pas encore été essayé. Vérifier que
l’adaptateur fournit bien le VBUS nécessaire au Pico et à l’iPad; un câble
USB-C ordinaire n’est pas un remplacement garanti.

L’analyse utilise uniquement les descripteurs USB standard. Elle ne lit pas
le numéro de série et n’envoie aucune requête DFU, notamment pas `DNLOAD` ou
`DETACH`. Elle ne modifie pas l’iPad et ne peut pas, à elle seule, le démarrer.
En DFU l’écran de l’iPad reste normalement noir; le retour physique est donc
fourni par l’OLED du Pico et par sa console CDC.

## Brochage

- **Console et alimentation du Pico** : USB-C natif du RP2040-Zero vers
  l’ordinateur (`/dev/ttyACM*`). Ce port sert au CDC et alimente la carte.
- **OLED SSD1306 I²C** : SDA sur GP6, SCL sur GP7 (I²C1), VCC sur 3V3,
  GND sur GND. L’adresse est détectée à `0x3C` ou `0x3D`.
- **USB hôte PIO** : GP2 → résistance série 22 Ω → D+ du connecteur USB-A
  femelle; GP3 → 22 Ω → D−. Garder les deux fils de données courts et côte à
  côte. La masse de ce connecteur rejoint GND du Pico.
- **VBUS de la prise hôte** : fournir son 5 V depuis une alimentation régulée
  et protégée contre les surintensités. Relier le 5 V externe à VBUS de la
  prise USB-A femelle, jamais au 3V3 ou au VBUS/VSYS du Pico. Relier les masses
  ensemble. Le câble USB-A vers Lightning de l’iPad se branche dans cette prise.
- **Mesure VBUS facultative** : prise VBUS 5 V → résistance 100 kΩ → GP26;
  GP26 → résistance 100 kΩ → GND. Ajouter 10 nF entre GP26 et GND. Le diviseur
  présente environ 2,5 V à l’ADC quand VBUS vaut 5 V; le firmware annonce la
  tension estimée. Ne jamais envoyer les 5 V directement sur GP26.
- **Retour lumineux** : la WS2812 déjà montée sur GP16 est pilotée par PIO1;
  aucune LED ni résistance externe n’est à ajouter. USB PIO utilise PIO0.

```mermaid
flowchart LR
  PC[Ordinateur] <-->|USB-C natif: CDC + alimentation Pico| P[Pico RP2040-Zero]
  P -->|GP6 SDA, GP7 SCL, 3V3, GND| O[OLED SSD1306]
  P -->|GP2 -- 22 ohm| DP[D+ USB-A femelle]
  P -->|GP3 -- 22 ohm| DM[D- USB-A femelle]
  P -->|GP16 interne| LED[WS2812 intégrée]
  V[Alimentation 5 V protégée] -->|VBUS uniquement| USB[Prise USB-A femelle]
  G[GND commun] --- P
  G --- USB
  G --- O
  USB -->|câble USB-A vers Lightning| IP[iPad J81 en DFU]
  USB -. mesure optionnelle, diviseur 100k/100k .-> ADC[GP26 ADC0]
```

### Ordre de montage

Matériel nécessaire pour le port hôte : un connecteur USB-A femelle de breakout,
deux résistances 22 Ω, une alimentation 5 V régulée (4,75 à 5,25 V) avec
limitation de courant et protection contre les courts-circuits, ainsi qu’un câble de données USB-A vers
Lightning. Pour la télémétrie VBUS : deux résistances 100 kΩ et un condensateur
10 nF. Une protection ESD USB faible capacité sur D+/D− est recommandée si le
montage devient permanent.

1. Pico débranché, relier l’OLED à GP6/GP7, 3V3 et GND; vérifier le brochage
   sérigraphié de l’écran, qui varie selon le fabricant.
2. Construire la prise USB-A hôte avec les deux résistances de 22 Ω sur les
   lignes de données. Le projet Pico-PIO-USB recommande ces résistances série.
3. Relier VBUS de la prise à la source 5 V protégée et réunir les masses. Ne
   pas réunir cette source avec le 5 V du câble USB-C du Pico.
4. Ajouter le diviseur de mesure si souhaité, en vérifiant les deux résistances
   avant de connecter GP26.
5. Alimenter le Pico par son USB-C vers l’ordinateur, puis contrôler l’OLED et
   la mesure VBUS sans iPad. Brancher l’iPad en dernier.

Le montage utilise une prise USB-A femelle dédiée à l’iPad. Il n’utilise pas
un hub USB branché en intermédiaire et ne met pas le Pico en série entre l’iPad
et l’ordinateur qui exécute Orchard.

| Broche de la prise USB-A femelle | Signal à relier |
| --- | --- |
| 1 | +5 V externe protégé, VBUS |
| 2 | D− ← GP3 à travers 22 Ω |
| 3 | D+ ← GP2 à travers 22 Ω |
| 4 | GND commun |

Repérer les broches par les labels GP imprimés sur la carte, pas par le
numérotage d’un Pico standard. P1 de la documentation Waveshare expose aussi
GP26 pour l’ADC. Le diviseur mesure uniquement le 5 V sur VBUS; il ne prouve
ni la continuité D+/D− ni le mode DFU de l’iPad.

> Vérifier les marquages et le montage avant de connecter un périphérique à
> l’hôte PIO. Ne pas utiliser le Pico comme alimentation de la tablette.

## Écrans

Le petit OLED alterne toutes les quatre secondes entre :

1. état de l’hôte, VID/PID, présence d’une interface DFU et durée de connexion;
2. uptime, température interne approximative et état de VBUS hôte;
3. version USB, interfaces/endpoints et classe de l’interface.

La console CDC accepte `?` pour l’aide et `s` pour imprimer l’état complet,
dont les classes, protocoles, nombre de configurations et durée de connexion.
Le minuteur mesure la présence USB depuis l’énumération; il ne mesure pas le
temps écoulé depuis l’appui sur les boutons DFU. La température est une
estimation du capteur thermique interne, pas une mesure ambiante.

La LED RGB indique l’état : bleu = attente, ambre = périphérique USB détecté,
vert = interface DFU détectée, rouge = erreur d’initialisation de l’hôte.

## État matériel

La console CDC et le capteur interne ont été vérifiés sur le Pico. L’OLED et
le port USB hôte PIO n’ont pas encore été validés avec un câblage réel. Le
prochain essai doit suivre le câblage ci-dessus, d’abord sans iPad, puis observer
une session DFU et une déconnexion. Ne pas alimenter l’iPad depuis le rail du
Pico.

Références matérielles : [schéma Waveshare RP2040-Zero](https://files.waveshare.com/upload/4/4c/RP2040_Zero.pdf),
[Wiki Waveshare](https://www.waveshare.com/wiki/RP2040-Zero),
[Pico-PIO-USB](https://github.com/sekigon-gonnoc/Pico-PIO-USB).

## Compilation

Prérequis: Pico SDK avec le sous-module TinyUSB, `arm-none-eabi-gcc`, CMake,
Make ou Ninja, `picotool` et Pico-PIO-USB.

```sh
export PICO_SDK_PATH="/chemin/vers/recherche-boot-j81/sources/pico-sdk"
export PICO_PIO_USB_PATH="/chemin/vers/recherche-boot-j81/sources/Pico-PIO-USB"
cmake -S tools/pico-usb-analyzer -B build/pico-usb-analyzer \
  -G 'Unix Makefiles' -DPICO_NO_PICOTOOL=1
cmake --build build/pico-usb-analyzer
picotool uf2 convert build/pico-usb-analyzer/pico_usb_analyzer.elf \
  build/pico-usb-analyzer/pico_usb_analyzer.uf2 --family rp2040 --platform rp2040
picotool info build/pico-usb-analyzer/pico_usb_analyzer.uf2
```

Build expérimental qui réutilise la prise USB-C native comme hôte (console CDC
désactivée) :

```sh
cmake -S tools/pico-usb-analyzer -B build/pico-usb-analyzer-native \
  -G 'Unix Makefiles' -DPICO_NO_PICOTOOL=1 -DDFU_WATCH_NATIVE_USB_HOST=ON
cmake --build build/pico-usb-analyzer-native
picotool uf2 convert build/pico-usb-analyzer-native/pico_usb_analyzer.elf \
  build/pico-usb-analyzer-native/pico_usb_analyzer_native.uf2 \
  --family rp2040 --platform rp2040
```

La lecture du diviseur GP26 reste désactivée par défaut pour éviter de lire une
entrée flottante. Après câblage vérifié du diviseur 100 kΩ/100 kΩ, l’activer
avec `-DDFU_WATCH_VBUS_SENSE=ON` dans une configuration CMake dédiée.
