# Profil logiciel et configuration de l’image J81

État : proposition reproductible, fondée sur le relevé de l’installation du 21 décembre 2026 et sur les paquets ARM64 disponibles à cette date. Ce document est un profil de construction, pas une image flashable. Aucun paquet supplémentaire n’a été installé pendant cette préparation : la tablette n’était pas joignable par SSH et l’accès administrateur est à réparer.

## Cible et limites matérielles

- iPad Air 2 Wi‑Fi (`iPad5,3`, J81), `aarch64`, écran 1536 × 2048.
- 2 Gio de mémoire vive : le bureau, Firefox et une seule application lourde à la fois sont la cible réaliste.
- Environ 51 Go libres au relevé précédent; vérifier à nouveau avant toute installation.
- Rendu actuellement logiciel. L’activation de Zink/Powervr est une mission image distincte (M11), à tester avec un repli logiciel avant livraison.
- Le dépôt contient la documentation et des outils; il ne contient pas de recette complète pour reconstruire une image Omarchy A flashable. Ne pas transformer le profil ci-dessous en tarball ou firmware sans cette chaîne de construction.

## Configuration française attendue

| Réglage | Valeur cible | Preuve / état |
| --- | --- | --- |
| Langue Omarchy | `fr` | Déjà observée dans `~/.config/omarchy/language` |
| Locale système | `fr_FR.UTF-8` | Déjà observée; locale disponible |
| Fuseau horaire | `Europe/Paris` | Observé lors du relevé précédent |
| Clavier physique | `fr` / AZERTY | Clavier Bluetooth signalé fonctionnel; refaire une frappe de contrôle |
| Clavier tactile | AZERTY dans les rangées du clavier | Overlay utilisateur documenté dans [CLAVIER-AZERTY-J81.md](CLAVIER-AZERTY-J81.md); persistance après redémarrage encore à vérifier |
| Formats régionaux | français (date, nombres, monnaie, unités) | À vérifier dans une session graphique neuve |
| Dictionnaire | français, avec anglais disponible | `hunspell-fr` est disponible en ARM64; état installé sur la tablette à vérifier |
| Veille écran | 20–30 minutes d’inactivité | Réglage demandé; vérifier le délai du gestionnaire de veille et le verrouillage séparément |

La configuration doit être posée dans les fichiers utilisateur ou dans les entrées de construction prises en charge. Ne pas écrire dans `/usr/share/omarchy/`. La valeur de veille demandée est le délai avant extinction/veille de l’écran; elle ne doit pas être confondue avec la suspension système.

## Catalogue retenu

Les listes sont des profils, pas une commande d’installation. Garder les applications de base et sélectionner les applications de création selon la mémoire et l’usage. Les noms sont les noms de paquets Arch Linux ARM lorsqu’ils ont été identifiés.

| Domaine | Base à garder / ajouter | Compléments | État |
| --- | --- | --- | --- |
| Bureau | Firefox, Folio, Omarchy Settings, omacalc, foot | Vibe CLI via uv | Firefox/Folio et outils Omarchy observés; Vibe `3.2.7` installé pour l’utilisateur, authentification Mistral non faite |
| Écriture | `libreoffice-still` (traitement de texte) | `hunspell-fr` pour la correction; ajouter un éditeur simple léger après vérification du paquet ARM actif | À installer et vérifier sur écran tactile; LibreOffice pèse environ 466 Mio installé, donc optionnel sur 2 Gio |
| Dessin bitmap | `gimp` | `krita` (dessin au stylet/tactile) | Disponibles en ARM64; choisir GIMP ou Krita en premier, pas les deux pour l’image légère |
| Dessin vectoriel | `inkscape` | — | ARM64 disponible; application lourde, installation optionnelle |
| Audio | `qmmp`, `mpv`, `audacity` | `lmms`, `ardour`, `audacious` | QMMP/Audacity/mpv installés; LMMS/Audacious bloqués auparavant par un miroir désynchronisé (`fluidsynth` 404). Audacity édite/enregistre; LMMS compose; Ardour est une station plus exigeante |
| Sécurité et diagnostic | `nmap`, `wireshark-cli`, `tcpdump`, `nftables`, `lynis`, `clamav`, `arch-audit`, `gnupg`, `openssh`, `strace`, `lsof`, `htop`, `usbutils`, `libimobiledevice` | `yara`, `rkhunter`, `fail2ban`, `apparmor`, `usbguard`, `gdb`, `gitleaks` selon disponibilité | L’inventaire historique confirme nmap, Wireshark CLI, ZAP et une partie des outils. Vérifier les versions et les unités réellement actives après réparation de l’accès |
| Jeux | `prismlauncher`, Java ARM64 compatible, `luanti` | — | Prism ARM64 existe; voir la section Minecraft avant installation |

## Profil sécurité : utile et maîtrisable

La tablette est une machine ARM64 d’administration et de test, pas une image Kali. Garder les dépôts Arch Linux ARM/Omarchy configurés par le système; ne pas ajouter les dépôts Kali à Arch, car les paquets et dépendances ne forment pas une base compatible. Installer seulement des paquets ARM64 construits pour les dépôts actifs.

L’inventaire doit distinguer présence d’un paquet, lancement réussi et service actif. Pour un profil tablette, privilégier les outils d’audit local, d’observation réseau, de diagnostic USB, de chiffrement et de dépannage. Les outils de scan réseau ne s’emploient que sur les appareils et réseaux autorisés. Ne pas activer automatiquement des démons comme fail2ban, netdata, nginx ou un collecteur : décider de leur besoin et de leur exposition d’abord.

Les métapaquets Kali complets ne sont pas un objectif raisonnable sur 2 Gio. Si un outil spécialisé est requis, vérifier son existence ARM64 et ses dépendances individuellement, puis consigner son usage et son poids. `zaproxy` est déjà présent d’après le relevé, mais son fonctionnement tactile reste à valider.

## Minecraft : essai possible, performance très improbable

Prism Launcher publie une version ARM64 et Arch Linux ARM propose un paquet `prismlauncher`. Minecraft Java prend en charge les processeurs ARM64 sous Linux. Mais les exigences publiées par Mojang indiquent 8 Go de RAM minimum avec GPU dédié et 12 Go avec GPU intégré; la tablette n’a que 2 Gio et le rendu GPU n’est pas encore activé/validé. Il serait donc trompeur de promettre une partie jouable.

Plan d’essai, après réparation de l’accès admin et validation du GPU : installer Prism depuis le dépôt ARM actif, choisir un runtime Java `aarch64` compatible avec la version de Minecraft, démarrer une instance vanilla avec distance d’affichage minimale, puis relever la stabilité, la mémoire et les images par seconde. Ne pas télécharger de lanceur ou de runtime non vérifié. Luanti peut fournir une expérience de blocs légère, mais ce n’est pas Minecraft.

## Blocages et ordre d’exécution

1. Réparer l’accès administrateur par une voie locale connue, sans continuer les essais de mots de passe à distance.
2. À la prochaine connexion, relire locale, fuseau, disposition clavier, RAM, espace, paquets installés et miroirs. Le dernier relevé SSH connu n’est pas une preuve de l’état actuel.
3. Synchroniser/mettre à jour via `omarchy update` uniquement. Une mise à jour complète peut toucher le noyau et redémarrer les services; elle n’a pas été lancée dans cette préparation.
4. Installer par petites transactions : dictionnaire et éditeur léger; un outil de dessin; création audio; outils de sécurité manquants; jeux en dernier.
5. Ouvrir chaque application depuis le menu `Apps`, tester tactile/clavier, audio, veille/réveil et redémarrage. Mettre à jour [SUIVI.md](SUIVI.md) avec les preuves observées.
6. Pour fabriquer le firmware, fournir la recette complète de construction Omarchy A (source de l’image, paquets, overlays, services, signature et cible de sortie). Le profil de paquets seul ne permet pas de produire une image sûre à flasher.

## Sources de disponibilité et exigences

- [Arch Linux ARM — GIMP](https://archlinuxarm.org/packages/aarch64/gimp), [Krita](https://archlinuxarm.org/packages/aarch64/krita), [Inkscape](https://archlinuxarm.org/packages/aarch64/inkscape), [LMMS](https://archlinuxarm.org/packages/aarch64/lmms) et [Prism Launcher](https://archlinuxarm.org/packages/aarch64/prismlauncher) : disponibilité ARM64.
- [Arch Linux ARM — LibreOffice](https://archlinuxarm.org/packages/aarch64/libreoffice-still), [Hunspell français](https://archlinuxarm.org/packages/aarch64/hunspell-fr), [Audacious](https://archlinuxarm.org/packages/aarch64/audacious) et [Ardour](https://archlinuxarm.org/packages/aarch64/ardour) : disponibilité ARM64.
- [Prism Launcher — téléchargements Linux](https://prismlauncher.org/download/linux/) : version ARM64 officielle.
- [Minecraft — édition Java et exigences système](https://www.minecraft.net/en-us/store/minecraft-java-bedrock-edition-pc) : ARM64/Linux et mémoire minimale publiée.
