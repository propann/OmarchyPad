# Animations des thèmes sur le J81

## Source et préparation locale

Les vidéos viennent des thèmes Omarchy déjà installés sur le poste de préparation (`/usr/share/omarchy/themes`). Le script [`scripts/prepare-theme-videos.py`](../scripts/prepare-theme-videos.py) conserve les chemins et noms officiels :

```text
<theme>/backgrounds/intros/<nom>.mp4
<theme>/backgrounds/loops/<nom>.mp4
```

Il retire l’audio et encode en H.264 `yuv420p`, 12 images/s, avec un grand côté limité à 960 px. Le ratio original est conservé : la vidéo peut donc être affichée en portrait ou paysage par le moteur sans générer deux variantes qui ne seraient pas sélectionnées automatiquement par Omarchy. Le script écrit un manifeste `manifest.tsv` dans son dossier de sortie.

Commande de préparation :

```bash
python scripts/prepare-theme-videos.py \
  /usr/share/omarchy/themes \
  .build-cache/omarchypad-theme-videos
```

## Résultat préparé

- 40 vidéos de 24 thèmes, intros et boucles selon la disponibilité officielle.
- Taille des sources : environ 189 Mio.
- Taille réencodée : environ 8,5 Mio.
- Contrôle `ffprobe` : 40/40 en H.264, maximum 960 × 960, 12 i/s.
- Les fichiers préparés restent dans `.build-cache/` et ne sont pas ajoutés au dépôt public.
- Le J81 fournit 23 thèmes. Anduril Bluechip n’y est pas installé; ses clips restent dans le paquet local mais ne sont pas copiés sur la tablette.

## Installation sur la tablette

Le chemin d’overlay de thème attendu est :

```text
~/.config/omarchy/themes/<theme>/backgrounds/{intros,loops}/<nom>.mp4
```

Le nom de la vidéo doit correspondre au fond fixe associé. La procédure officielle Omarchy recherche une intro dans le dossier `intros` adjacent au fond sélectionné; les boucles vont dans `loops`. Ne pas copier ces vidéos dans `/usr/share/omarchy/`.

Le transfert et le raccordement Omarchy se lancent depuis la racine du dépôt avec :

```bash
scripts/install-theme-videos-j81.sh
```

Le script place les clips dans `~/.config/omarchy/themes/`, puis expose les fichiers déjà installés d’Omarchy dans ces overlays par liens symboliques. Il ne copie pas les fonds statiques ni les réglages et ne modifie rien sous `/usr/share/omarchy/`. L’adresse et la clé sont surchargeables par `J81_SSH_TARGET` et `J81_SSH_KEY`.

Le helper `omarchy-theme-bg-boot-intro` provient du poste Omarchy; sa résolution a une adaptation minimale pour chercher les vidéos dans les overlays utilisateur et dans les fonds intermédiaires `current/theme/backgrounds` de l’image A. Le code officiel l’appelle une fois au démarrage du bureau; `omarchy-theme-bg-set` résout ensuite le clip correspondant au fond choisi et passe ce chemin au shell pour la transition. Il s’agit d’intros ponctuelles : aucune vidéo n’est lancée en continu. L’Image Picker Labwc du J81 désactive seulement la préparation anticipée des intros; un service utilisateur couvre la session actuelle et suit les changements de fond. Au prochain démarrage de Labwc, le PATH utilisateur rendra le helper directement disponible au shell officiel. Le fond Tokyo Night personnalisé est relié au clip officiel correspondant.

État vérifié après installation :

- 39 fichiers vidéo physiques copiés sur les thèmes présents sur le J81, dont 27 intros et 12 boucles; deux alias Nord raccordent les noms de fonds du J81 aux clips officiels.
- Les 27 associations intro/fond des thèmes installés sont résolues par le helper officiel adapté; aucune association nommée manquante. Les deux clips Nord ont des alias de nom pour les fonds de cette image. Anduril Bluechip n’existe pas dans le système J81 et son overlay a été retiré; le clip source reste dans la préparation locale.
- Le service d’intro a terminé et OWE est revenu à l’image fixe, avec `owe-render` arrêté.
- Les clips sont encodés pour portrait/paysage en conservant le ratio source. Une rotation réelle en paysage reste à observer sur l’appareil.

## Limite de rendu connue

Sur le J81, le rendu continu passe par Mesa `llvmpipe`. Les essais déjà documentés ont montré une forte charge CPU même avec des vidéos réduites. Les boucles sont donc installées au bon endroit, mais restent à tester et ne sont pas activées en permanence; privilégier les intros ponctuelles jusqu’à qualification du coût des boucles.
