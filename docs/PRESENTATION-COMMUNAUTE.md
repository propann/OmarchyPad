# Présentation communautaire — OmarchyPad

Textes prêts à copier dans un salon communautaire ou une section de présentation. Les trois versions donnent le même état du projet au 23 décembre 2026. Vérifier les liens et la feuille de route avant publication.

## Français

### OmarchyPad : Omarchy A sur un iPad Air 2

On documente une expérience un peu folle : faire tourner Omarchy A sur un iPad Air 2 Wi‑Fi (J81 / iPad5,3), en partant d’un appareil dont l’accès à iPadOS était verrouillé. L’installation Linux sur le stockage interne a réussi et laisse environ 51 Gio libres. Le bureau Labwc et Zenmap ARM64 s’ouvrent; on a publié une capture réelle de Zenmap avec le clavier tactile AZERTY. Aucun scan n’était lancé sur cette capture.

Le gros morceau reste le démarrage : aujourd’hui, l’iPad doit être placé en DFU et relancé depuis un ordinateur avec Orchard. Le démarrage autonome depuis l’iPad n’est pas démontré. On explore aussi un petit analyseur USB/DFU à base de RP2040 et écran OLED; cette piste est expérimentale et ne démarre pas encore l’iPad.

Le dépôt contient les observations, les étapes de flash, les captures, les problèmes rencontrés et les prochaines missions. C’est un journal de bring-up pour un appareil précis, pas une image prête à flasher ni une promesse de compatibilité. Le remplacement d’iPadOS efface les données; le projet ne prétend pas contourner le verrouillage d’activation ou un compte Apple.

- Dépôt : https://github.com/propann/OmarchyPad
- Bannière pixel-art originale : `docs/assets/omarchypad-pixel-art.webp`
- Captures, dont Zenmap sous Labwc : `docs/CAPTURES.md`
- Démarrage et limites observées : `docs/DEMARRAGE-J81.md`
- Procédure de flash, versions Orchard, empreintes et contrôles : `docs/PROCEDURE-FLASH-J81.md`
- Scripts de diagnostic et recette post-flash : `tools/boot-j81/README.md`
- Sources amont nécessaires à une nouvelle construction : [Omarchy A](https://github.com/OrchardLinux/omarchy-a) et [outils Orchard](https://github.com/OrchardLinux/tools)
- Feuille de route : `docs/FEUILLE-DE-ROUTE.md`

La relance observée depuis un iPad déjà en DFU utilisait Orchard CLI `v0.4.37` et install-tools `v0.4.5` :

```sh
orchard launch --boot ibss --json --wait 120 --cache <dossier-cache>
```

La commande d’installation et les contrôles de stockage sont dans `docs/PROCEDURE-FLASH-J81.md`. La release locale flashée n’est pas incluse dans le dépôt; une reproduction complète demande de reconstruire ou d’obtenir une release Orchard compatible et de vérifier ses empreintes. Cette précision évite de faire croire qu’un clone Git suffit à flasher.

Curieux d’avoir vos retours sur le support matériel du J81, Labwc/tactile et la façon de rendre cette expérience reproductible.

## English

### OmarchyPad: Omarchy A on an iPad Air 2

We are documenting a slightly wild experiment: running Omarchy A on a Wi‑Fi iPad Air 2 (J81 / iPad5,3), starting with a device whose access to iPadOS was locked. Linux was installed on the internal storage, with about 51 GiB free. The Labwc desktop and the ARM64 build of Zenmap open; the repository includes a real screenshot showing Zenmap with the AZERTY on-screen keyboard. No scan was running in that screenshot.

Booting is still the main challenge. For now, the iPad has to be put into DFU and started from a computer using Orchard. Standalone boot from the iPad has not been demonstrated. We are also exploring a small RP2040/OLED USB and DFU analyzer; this is experimental and does not boot the iPad.

The repository contains observations, flashing steps, screenshots, known issues and numbered next tasks. It is a bring-up log for one specific device, not a ready-to-flash image or a compatibility guarantee. Replacing iPadOS erases data; this project does not claim to bypass Activation Lock or an Apple account.

- Repository: https://github.com/propann/OmarchyPad
- Original pixel-art banner: `docs/assets/omarchypad-pixel-art.webp`
- Screenshots, including Zenmap under Labwc: `docs/CAPTURES.md`
- Boot flow and known limits: `docs/DEMARRAGE-J81.md`
- Flash procedure, Orchard versions, checksums and post-flash checks: `docs/PROCEDURE-FLASH-J81.md`
- Diagnostic scripts and post-flash checklist: `tools/boot-j81/README.md`
- Upstream source needed to build a new release: [Omarchy A](https://github.com/OrchardLinux/omarchy-a) and [Orchard tools](https://github.com/OrchardLinux/tools)
- Roadmap: `docs/FEUILLE-DE-ROUTE.md`

The observed launch from an iPad already in DFU used Orchard CLI `v0.4.37` and install-tools `v0.4.5`:

```sh
orchard launch --boot ibss --json --wait 120 --cache <cache-directory>
```

The install command and storage checks are documented in `docs/PROCEDURE-FLASH-J81.md`. The locally flashed release is not included in this repository; a full reproduction requires building or obtaining a compatible Orchard release and checking its hashes. Cloning this Git repository alone is not enough to flash a device.

We would love feedback on J81 hardware support, Labwc and touch input, and ways to make this experiment reproducible.

## Español

### OmarchyPad: Omarchy A en un iPad Air 2

Estamos documentando un experimento un poco loco: ejecutar Omarchy A en un iPad Air 2 Wi‑Fi (J81 / iPad5,3), partiendo de un dispositivo cuyo acceso a iPadOS estaba bloqueado. Linux se instaló en el almacenamiento interno y quedan unos 51 GiB libres. Se abren el escritorio Labwc y Zenmap para ARM64; el repositorio incluye una captura real de Zenmap con el teclado táctil AZERTY. En esa captura no se estaba ejecutando ningún escaneo.

El arranque sigue siendo el reto principal. Por ahora hay que poner el iPad en modo DFU e iniciarlo desde un ordenador con Orchard. No hemos demostrado un arranque autónomo desde el propio iPad. También estamos explorando un pequeño analizador USB/DFU con RP2040 y pantalla OLED; es experimental y todavía no arranca el iPad.

El repositorio reúne observaciones, pasos de flasheo, capturas, problemas conocidos y próximas tareas numeradas. Es un diario de puesta en marcha para un dispositivo concreto, no una imagen lista para flashear ni una garantía de compatibilidad. Sustituir iPadOS borra los datos; el proyecto no afirma eludir el Bloqueo de activación ni una cuenta de Apple.

- Repositorio: https://github.com/propann/OmarchyPad
- Banner original en pixel art: `docs/assets/omarchypad-pixel-art.webp`
- Capturas, incluida Zenmap en Labwc: `docs/CAPTURES.md`
- Arranque y límites conocidos: `docs/DEMARRAGE-J81.md`
- Procedimiento de flasheo, versiones de Orchard, hashes y comprobaciones: `docs/PROCEDURE-FLASH-J81.md`
- Scripts de diagnóstico y lista de comprobación posterior: `tools/boot-j81/README.md`
- Fuentes necesarias para construir otra versión: [Omarchy A](https://github.com/OrchardLinux/omarchy-a) y [herramientas Orchard](https://github.com/OrchardLinux/tools)
- Hoja de ruta: `docs/FEUILLE-DE-ROUTE.md`

El arranque observado desde un iPad ya en modo DFU utilizó Orchard CLI `v0.4.37` e install-tools `v0.4.5`:

```sh
orchard launch --boot ibss --json --wait 120 --cache <directorio-de-cache>
```

El comando de instalación y las comprobaciones del almacenamiento están en `docs/PROCEDURE-FLASH-J81.md`. La versión flasheada, guardada localmente, no está incluida en este repositorio; para reproducir todo hay que construir u obtener una versión compatible de Orchard y verificar sus hashes. Clonar este repositorio Git por sí solo no basta para flashear un dispositivo.

Nos interesan vuestros comentarios sobre el soporte del hardware J81, Labwc y la pantalla táctil, y cómo hacer reproducible este experimento.
