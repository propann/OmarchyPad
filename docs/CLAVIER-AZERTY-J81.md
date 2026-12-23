# Clavier tactile AZERTY du J81

État au 21 décembre 2026. Le clavier tactile d’Omarchy A s’affichait en QWERTY ; il affiche
maintenant les rangées AZERTY, sans modification du système flashé et sans droits root.

## Diagnostic

Deux réglages distincts portent le nom « clavier » :

- la **disposition XKB** de la session, déjà en `fr` dans Labwc et Quickshell ;
- les **rangées dessinées** par le clavier tactile `wvkbd` (variante `mobintl`), compilées
  dans le binaire.

`XKB_DEFAULT_LAYOUT=fr` ne change donc rien à l’affichage du clavier tactile : c’est le
binaire qui doit être recompilé. C’est la raison pour laquelle le clavier restait QWERTY
malgré une session en français.

## Correction appliquée

1. Générateur de disposition et patch `wvkbd` corrigés pour produire les rangées AZERTY en
   portrait, paysage et téléphone.
2. Binaire AArch64 recompilé (wvkbd v0.20) et installé **dans l’espace utilisateur**, sous
   `~/.local/share/omarchy-a-azerty`.
3. Configuration Labwc utilisateur appelant ce binaire ; l’autostart utilisateur redirige
   `OMARCHY_PATH` vers cet overlay tout en reprenant le reste de l’autostart Omarchy fourni.
4. Configurations utilisateur précédentes conservées en `~/.config/labwc/*.before-azerty`.

Aucun fichier sous `/usr/share/omarchy` n’a été modifié, aucun paquet installé, aucun
reflash effectué. L’overlay appartient au compte `azoth` et disparaît si l’on réinstalle
l’image.

## Vérifications faites

| Contrôle | Résultat |
| --- | --- |
| Source wvkbd v0.20 | Téléchargée depuis l’URL épinglée dans le PKGBUILD ; SHA‑256 `330e7d41e2ccf3f984af701c0d055d919cff66710dfe05ce9d77e4ae6e1adc16` |
| Générateur (`friendly-layout.py --test`) | Largeurs, rangées AZERTY, chiffres, modificateurs et flèches cohérents |
| Tests du projet (`tests/test_keyboard_layout.py`) | 2 tests réussis ; patch identique au générateur |
| Compilation | AArch64, via l’image de construction locale utilisée pour le desktop |
| Configuration Labwc | XML valide ; scripts utilisateur valides |
| Binaire utilisateur | Actif ; un seul processus `wvkbd` ; clavier laissé masqué après contrôle |
| Binaire produit | SHA‑256 `82eee1df920204d512771a30b7b81c4e07e4c6b59e1821b4ae9f8869f3241ddd` |
| Affichage | Captures avant/après : rangées QWERTY puis AZERTY, lettres visibles |

**Limite :** la capture prouve l’affichage, pas la frappe. Il reste à saisir un texte
accentué au doigt, puis à vérifier la persistance après une relance de Labwc, puisque la
configuration prend effet au démarrage de la session.

## Réinstallation sur l’appareil

Le binaire n’est pas publié dans ce dépôt (artefact de build local). Sur l’appareil, avec
le compte `azoth`, et avec le dossier de correction copié localement :

```sh
./install-user-overlay.sh
```

Le script installe le binaire sous `~/.local`, sauvegarde les configurations Labwc
existantes, puis relance le clavier. Il ne demande pas les droits root et n’écrit pas hors
du répertoire personnel.

## Retour en arrière

```sh
mv ~/.config/labwc ~/.config/labwc.azerty
mv ~/.config/labwc.before-azerty ~/.config/labwc     # si la sauvegarde existe
rm -rf ~/.local/share/omarchy-a-azerty
```

Puis relancer la session Labwc. Le clavier fourni par l’image revient, en QWERTY.

## À faire pour que la correction survive proprement

La correction tient aujourd’hui à un overlay utilisateur : elle ne suit pas une
réinstallation. Pour la rendre durable, deux voies, à trancher dans la mission M04 :

1. intégrer les rangées AZERTY dans le paquet du clavier au moment de la construction de
   l’image (voie propre, mais qui touche une dépendance amont) ;
2. conserver l’overlay utilisateur et l’installer par un script documenté après flash
   (voie actuelle, sans risque pour l’image).

Tant que ce choix n’est pas fait, considérer le clavier AZERTY comme **observé dans la
session**, pas comme acquis après réinstallation.

## Références

- wvkbd : <https://github.com/jjsullivan5196/wvkbd>
- Suivi : [SUIVI.md](SUIVI.md) — problèmes connus : [PROBLEMES-ET-CORRECTIONS.md](PROBLEMES-ET-CORRECTIONS.md)
