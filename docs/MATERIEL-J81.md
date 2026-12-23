# Matériel J81 — matrice amont et état observé chez nous

État au 21 décembre 2026. Deux colonnes à ne pas confondre : ce que la matrice Orchard
annonce pour ce modèle (mesuré par d’autres sur d’autres J81) et ce que **notre**
installation a réellement montré. La colonne amont sert de plan de test, pas de preuve.

Sources amont : `docs/devices/j81/device.toml` du dépôt Orchard au commit `78f9b2f`
(généré depuis `devices/j81/device.toml`), et pour le même SoC A8X la fiche J82.

## Matrice

| Fonction | Amont (J81, mesures datées) | Chez nous, observé | État |
| --- | --- | --- | --- |
| Affichage | ✅ Liaison `adbe` prend le panneau, 60 Hz (linux#166, 2026-12-04) | Connecteur `eDP-1` en 1536×2048, rétroéclairage 2047/2047, barre et icônes dessinées | **Observé** |
| Rendu GPU | ❌ par défaut (rendu logiciel) ; ✅ avec l’option noyau `powervr.exp_hw_support=1`, labwc passe par Zink (orchard#581, 2026-12-05) | Pilote `powervr` chargé sans usage, seul `card1` exposé ; aucune option GPU dans la ligne de commande ; firmware `gfx-t7001.bin` présent | **À activer par l’image** (M11) : l’essai à chaud demande root, non disponible en SSH |
| Tactile | ✅ pilote lié | Nœud `iPad5,3 Touchscreen` (`/dev/input/event2`), compte `azoth` dans le groupe `input` ; paquet `libinput 1:1.33.1-1` présent mais **sans binaire en ligne de commande** ; capture directe possible avec `tools/boot-j81/capturer-tactile.sh` | **À vérifier** : aucun appui physique encore enregistré |
| Boutons | ✅ écran éteint/allumé par Power, Home ou Power (2026-11-20) | Capture d’événements `gpio-keys` faite en démarrage RAM (dossier C1), pas encore sur l’installation | **À vérifier** |
| Rétroéclairage | ✅ pilote lié | Valeur 2047/2047 lue | **Observé** (réglage non testé) |
| Accéléromètre / gyroscope / boussole | ✅ via la puce M8 (`apple-oscar`), **avec le firmware `t7001-oscar.bin`** placé dans `/usr/lib/firmware/apple` | Firmware `t7001-oscar.bin` **présent** dans `/usr/lib/firmware/apple` | **À vérifier** (pilote non testé) |
| Capteur de lumière | ✅ deux CT819 sur i2c2 (2026-11-26) | Non testé | **À vérifier** |
| Wi‑Fi | ✅ pilote lié | Non testé ; la liaison de travail est l’USB | **À vérifier** |
| Bluetooth | ✅ clavier Bluetooth avec pavé tactile (2026-11-20) | Clavier Bluetooth signalé fonctionnel par l’utilisateur | **Observé** (déclaration) |
| Audio | ✅ haut‑parleurs et micros ; prise casque non prise en charge | Non testé | **À vérifier** |
| Caméras | ✅ ISP A7, arrière 2592×1944 à 10,5 i/s, avant 1280×960 à 12 i/s (2026-12-06), avec réserves | Non testé (`omacam` installé) | **À vérifier** |
| Batterie / charge | ✅ charge 1500 mA sur port Mac, contrôle par la PMU (2026-11-21) | Non testé | **À vérifier** |
| Veille / reprise | ✅ `s2idle` depuis l’inactivité et depuis Power, 5 sur 5, ~2 %/h ; réveil par Home ou Power (2026-11-20) | 3 cycles propres le 21/12 : 585 s, 448 s, 2 831 s ; réveil par IRQ 66 en 2,7 s ; `omarchy-powerd` seul décideur | **Acquise** ; vérifier tactile et Wi-Fi après réveil |
| Réseau et série USB | ✅ | Utilisés (SSH par USB) | **Observé** |
| Hôte USB | ❌ aucun pilote | — | Hors périmètre |
| Touch ID | ❌ données chiffrées pour la Secure Enclave | — | Hors périmètre |
| Décodage H.265 matériel | ❌ aucun pilote | — | Hors périmètre |
| Clavier Smart Connector | – pas de matériel | — | Sans objet |
| Cellulaire | – version Wi‑Fi | — | Sans objet |

## Trois pistes concrètes, par ordre de valeur

### 1. Veille : faite, reste à confirmer le réveil complet

La veille fonctionne désormais sur cette installation (3 cycles, réveil en 2,7 s). Ce qui
reste n’est pas la mise en veille mais ce qui revient au réveil : tactile, Wi-Fi, Bluetooth
et son. L’échec `Device or resource busy` consigné plus tôt correspond à un démarrage
antérieur au contournement de `seatd`.

À faire sur l’appareil, avec un accès root et sans casser la session :

```sh
systemctl list-jobs                       # voir si une unité bloque la transition
journalctl -b -u systemd-suspend -u systemd-logind --no-pager
cat /sys/power/wakeup_count; cat /sys/power/state
grep . /sys/kernel/debug/suspend_stats/* 2>/dev/null
for f in /sys/devices/*/power/wakeup; do printf '%s %s\n' "$(cat "$f")" "$f"; done | grep enabled
```

Puis, quand une hypothèse est posée, un essai contrôlé avec réveil programmé
(`rtcwake -m mem -s 30`) et vérification de l’écran, du tactile et du réseau au retour.
Ne pas conclure sur un simple `echo mem > /sys/power/state` réussi : il faut le réveil.

### 2. Activer le GPU (Zink) par option, sans recompiler

Sur le même SoC A8X, la fiche J82 donne la recette complète : options
`powervr exp_hw_support=1 a8_pm_blocks=61` appliquées au démarrage ; labwc et Quickshell
dessinent alors sur le GPU via Zink, glmark2 passe toutes ses scènes sans délai d’attente,
et la veille/reprise reste propre (regas999, 2026-12-10, orchard#774). Réserves connues :
mpv affiche un écran noir sur le format 10 bits, le WebGL de Chromium ne dessine rien, et
les scènes dépassant 61 blocs de paramètres bloquent encore (linux#298, linux#454).

À tester d’abord à chaud, en tant que root, sans toucher à l’image :

```sh
printf 'options powervr exp_hw_support=1 a8_pm_blocks=61\n' > /etc/modprobe.d/powervr.conf
modprobe -r powervr 2>/dev/null; modprobe powervr || true
journalctl -b -k | grep -i powervr | tail -20
```

Un redémarrage peut être nécessaire : dans ce cas, garder la modification dans l’image
candidate (mission M04) plutôt que de bricoler l’installation courante. Le rendu logiciel
reste le repli ; ne pas livrer une image où le bureau dépend du GPU sans avoir vérifié le
repli.

### 3. Compléter les firmwares Apple

L’accéléromètre/gyroscope exige `t7001-oscar.bin` dans `/usr/lib/firmware/apple`, et les
caméras `isp-s5l8960x.bin` / `adc-athena` selon la fiche amont. Vérifier leur présence dans
l’image avant de conclure qu’un capteur « ne marche pas » :

```sh
ls -l /usr/lib/firmware/apple/ 2>/dev/null
dmesg | grep -iE 'oscar|isp|firmware' | tail -20
```

## Précautions

- Une réussite sur une unité ne vaut pas pour les autres révisions ; une fonction annoncée
  ✅ en amont n’est pas une preuve pour notre appareil.
- Les noms, dates et numéros de suivi ci‑dessus viennent des fiches amont ; ils servent à
  retrouver les essais d’origine, pas à valider notre installation.
- Toute mesure publiée doit rester expurgée : pas de numéro de série, d’identifiant
  matériel, de clé ni de journal brut.

## Références

- <https://github.com/OrchardLinux/orchard/blob/main/docs/devices/j81.md>
- <https://github.com/OrchardLinux/orchard/blob/main/docs/compatibility.md>
- <https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/gpu/installed-checks.md>
- Suivi de ce dépôt : [SUIVI.md](SUIVI.md) — missions : [FEUILLE-DE-ROUTE.md](FEUILLE-DE-ROUTE.md)
