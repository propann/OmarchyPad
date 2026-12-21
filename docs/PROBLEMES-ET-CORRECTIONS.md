# Problèmes observés et corrections

État consolidé au 21 décembre 2026. Un contournement temporaire est séparé d’une correction persistante.

| Problème | Cause constatée | Action / résultat | État |
| --- | --- | --- | --- |
| L’essai initial ne pouvait pas remplacer tout le stockage | Les install-tools Orchard v0.4.3 utilisés au premier essai ne savaient pas effacer iPadOS. | Refaire l’installation avec les install-tools v0.4.5; choisir l’installation sur tout le stockage et confirmer l’effacement. L’écriture et la vérification ont réussi. | Résolu pour le flash documenté. |
| L’exploit DFU ne passait pas au premier branchement | La connexion USB ne permettait pas de poursuivre la chaîne. | Reconnecter le câble côté iPad, remettre l’appareil en DFU et reprendre une fois. | Contourné lors de l’essai; éviter les relances en boucle. |
| Le premier bureau ne démarrait pas | `seatd.service` ne pouvait pas créer son socket dans `/run` avec le durcissement présent dans l’image. | Surcharge systemd temporaire en mémoire, réinitialisation du marqueur runtime `greetd`, puis redémarrage de `greetd`. La session Labwc a démarré. | Contournement seulement; corriger et revalider la source de release avant un nouveau flash. |
| Après redémarrage, l’iPad retournait à l’écran câble/récupération | Le démarrage autonome du J81 n’a pas été démontré; l’entrée Linux était relancée depuis l’ordinateur. | Utiliser Orchard et DFU pour relancer le système. | Non résolu sur l’iPad; le flash réussi ne rend pas le démarrage autonome. |
| `Apps` donnait l’impression de ne rien faire | L’entrée par défaut appelait `omarchy-shell omarchy.dock apps`, qui renvoyait seulement à l’accueil. | Une extension utilisateur rétablit l’entrée `Apps` comme sous-menu du fournisseur d’applications. Le shell a été redémarré après création du fichier pour charger la configuration. | Le test tactile final de la liste reste à confirmer sur l’iPad déverrouillé. |
| Le clavier tactile apparaissait en QWERTY | La disposition du clavier physique et les rangées compilées de wvkbd sont des configurations distinctes. | Installer un binaire wvkbd AZERTY comme surcharge utilisateur, sans modifier `/usr/share/omarchy`. | Résultat observé dans la session; la procédure de démarrage de Labwc doit préserver l’overlay. |

## Leçons retenues

- Vérifier séparément le flash, le premier démarrage graphique, la reprise après redémarrage, les entrées tactiles et la stabilité prolongée.
- Préférer un correctif source persistant à une surcharge dans `/run`; signaler explicitement tout contournement temporaire.
- Après une modification de configuration d’un shell long-vivant, confirmer que le processus a bien chargé le fichier avant de conclure.
- Ne publier ni image, firmware, clé de démarrage, identifiant matériel, capture brute ni journal complet avec des données de session.
