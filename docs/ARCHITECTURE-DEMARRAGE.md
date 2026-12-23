# Architecture du démarrage normal — J81

État au 21 décembre 2026, 20 h. Ce document organise les briques existantes en une chaîne
de démarrage lisible, fixe ce que « démarrer normalement » veut dire, et nomme ce qui
manque. Les faits marqués **observé** viennent de l'appareil, avec la date et la mesure.

## 1. Ce que « démarrage normal » veut dire

Quatre scénarios, chacun avec un geste humain et un seuil. Un scénario est **acquis**
seulement si son seuil est tenu plusieurs fois de suite.

| Scénario | Geste | Attendu | État |
| --- | --- | --- | --- |
| **S1 — Reprise** | Ouvrir l'étui, ou appuyer Home/Power | Écran en moins de 5 s, session verrouillée, Wi-Fi revenu | **Acquis** : 3 cycles observés, réveil 2,7 s |
| **S2 — Allumage à froid avec hôte** | Brancher le câble, allumer | Détection automatique, Omarchy en moins de 20 s, **sans combo** | **Partiel** : la détection et le lancement fonctionnent (11 s), mais le combo DFU reste nécessaire |
| **S3 — Allumage sans hôte** | Allumer | Omarchy en moins de 60 s, aucun ordinateur | **Non commencé** (hôte embarqué) |
| **S4 — Redémarrage logiciel** | « Redémarrer » depuis la session | Retour à la session en moins de 30 s, sans câble ni combo | **Non testé** (`kexec`) |

Le scénario qui compte au quotidien est **S1** : il est acquis. Les suivants couvrent la
batterie vidée, le transport et la maintenance. Aucun ne donne un démarrage à froid sans
matériel : voir [DEMARRAGE-J81.md](DEMARRAGE-J81.md).

## 2. Les cinq couches et leurs contrats

Chaque couche garantit une chose précise, et rien de plus. Un incident se localise en
testant les couches dans l'ordre.

| Couche | Rôle | Contrat | Ce qu'elle ne garantit pas |
| --- | --- | --- | --- |
| **L0 — Stockage et bootrom** | SecureROM lit un iBSS signé dans le stockage | Soit un iBSS valide mène à recovery, soit un iBSS invalide fait attendre en DFU | Ne charge jamais de code non signé |
| **L1 — Hôte** | Détecte l'appareil et envoie la chaîne | Sur DFU : lance en moins de 15 s, journalise, ne boucle pas | Ne peut pas créer un DFU si l'appareil est en recovery |
| **L2 — Chargeur** | m1n1 lit le stockage et démarre l'entrée BLS | Entrée par défaut = système installé, `autoboot=1` | Ne survit pas à une coupure d'alimentation |
| **L3 — Système** | Linux, services, session | `seatd`, `greetd`, `labwc` montent sans intervention ; veille `s2idle` opérationnelle | Ne corrige pas un défaut présent dans l'image |
| **L4 — Usage** | Écran, tactile, verrou, boutons | Reprise par Home/Power, verrou après inactivité | Ne démarre pas un appareil éteint |

## 3. Les briques, leur état, leur preuve

| Brique | Couche | État | Preuve | Reste à faire |
| --- | --- | --- | --- | --- |
| Système installé, entrée BLS par défaut | L2 | **Acquise** | `omarchy-a-6f925d02-7.3.0-rc1-orchard-apple-4k`, démarrages du 21/12 | — |
| Clés de démarrage de l'appareil | L1 | **Acquise**, non sauvegardée | Cache local, 2 entrées, `0600` | Copie hors machine (risque n°1) |
| Détection DFU + lancement auto | L1 | **Acquise** | `rc=0` en 11 s le 21/12 à 12:20 | Gérer le verrou appareil et le délai ; publier |
| `seatd` correct dans l'image | L3 | **Manquante** | L'override runtime vit dans `/run`, donc disparaît au reboot ; `seatd` n'a pas redémarré | Poser le drop-in dans l'image (M02) |
| Veille et réveil | L3/L4 | **Acquise** | 3 cycles le 21/12 : 585 s, 448 s, 2 831 s ; réveil en 2,7 s, `wakeup_irq=66`, géré par `omarchy-powerd` | Vérifier tactile et Wi-Fi après réveil, consigner |
| Firmwares Apple | L2/L3 | **Présents** | `gfx-t7001.bin`, `t7001-oscar.bin`, `isp-s5l8960x.bin` dans `/usr/lib/firmware/apple` | Activer les pilotes concernés |
| GPU par Zink | L3 | **Non activé** | Ligne de commande noyau : `fbcon=map:9 vt.global_cursor_default=0` seulement | Option `powervr exp_hw_support=1 a8_pm_blocks=61` dans l'image (M11) |
| DFU sans combo | L0/L1 | **Hypothèse** | Aucun essai | Protocole encadré avec sauvegarde (M03) |
| Hôte embarqué | L1 | **Non commencé** | — | Matériel dédié (M03) |
| `kexec` | L3 | **Non testé** | — | Correctif ASP/RTKit (M03) |
| Procédure de reprise | Toutes | **Partielle** | — | Fiche publiée : clés, restauration, cas « ne répond plus » |

## 4. Le chemin d'un allumage, aujourd'hui

```
Power ─► SecureROM ─► iBSS signé (stockage) ─► iBoot ─► écran câble (recovery)
                                                          │
                                        combo DFU (Home+Power, ~20 s)
                                                          ▼
ordinateur ─► détection USB ─► orchard launch --boot ibss ─► iBSS/iBEC patchés
                                                          ▼
                                        m1n1 ─► entrée BLS ─► Omarchy
```

Points de rupture, par ordre de probabilité : combo oublié ou mal chronométré ; appareil
déjà pris par une autre commande Orchard ; clés absentes du cache ; `seatd` en échec après
un flash neuf.

## 5. Ce qui reste à construire, dans l'ordre

| # | Chantier | Couche | Critère de sortie |
| --- | --- | --- | --- |
| 1 | `seatd` dans l'image (M02) | L3 | Démarrage neuf sans aucune surcharge, `seatd` actif |
| 2 | Sauvegarde des clés hors machine | L1 | Deux copies, empreintes notées, restauration testée |
| 3 | Durcissement du lanceur (verrou, délai, trace) | L1 | 10 lancements consécutifs, aucun blocage |
| 4 | GPU dans l'image (M11) | L3 | Bureau sur Zink, repli logiciel vérifié |
| 5 | DFU sans combo (M03-B) | L0 | Allumage par Power seul → DFU détecté |
| 6 | Hôte embarqué (M03-C) | L1 | Un allumage complet sans ordinateur |
| 7 | `kexec` (M03-D) | L3 | Redémarrage depuis la session sans câble |

## 6. Garde-fous déjà en place

- **Pas de boucle de lancement** : refroidissement de 60 s entre deux tentatives, verrou
  par appareil, message explicite en cas d'échec.
- **Verrou appareil** : une commande Orchard à la fois ; un lancement concurrent sort en
  code 6 au lieu d'écraser une installation en cours.
- **Veille encadrée par un seul démon** : `omarchy-powerd` possède l'écran, le verrou et la
  veille ; `logind` est configuré pour ne rien décider seul (`HandlePowerKey=ignore`,
  `IdleAction=ignore`), ce qui évite deux décideurs concurrents.
- **Pas d'hibernation** : `AllowHibernation=no`, rien ne restaure d'image sur ces appareils.

## 7. Limites assumées

- Aucun démarrage à froid sans matériel : la SecureROM n'exécute que du code signé par
  Apple, et l'exploit utilisé est tetheré par nature.
- Un accès root sur l'appareil n'est pas ouvert en SSH (`sudo` demande un mot de passe) :
  toute correction de couche L3 passe par l'image ou par une action sur la tablette.
- Les mesures viennent d'une unité. Elles ne valent pas pour une autre révision.

## 8. Voir aussi

- [DEMARRAGE-J81.md](DEMARRAGE-J81.md) — chaîne observée et dix méthodes recensées.
- [MATERIEL-J81.md](MATERIEL-J81.md) — matrice amont et état observé.
- [FEUILLE-DE-ROUTE.md](FEUILLE-DE-ROUTE.md) — missions M02, M03, M08, M10, M11.
- `tools/boot-j81/` — état et diagnostic reproductibles.
