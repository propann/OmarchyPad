# Feuille de route OmarchyPad

État consolidé le 22 décembre 2026. Les missions sont numérotées pour que les agents et
contributeurs puissent se répartir le travail sans perdre le contexte. Les priorités
indiquent l’ordre logique, pas une promesse de délai.

Chaque état renvoie à une fiche. Un état sans preuve datée vaut « à faire ».

## Missions

| ID | Priorité | Mission | Critère de sortie | État au 22 décembre 2026 |
| --- | --- | --- | --- | --- |
| M01 | P0 | Fixer les faits et le protocole de preuve | Modèle, versions, état connu et limites sourcés dans le suivi; aucune affirmation sans statut | **Fait.** Fiches datées, statuts explicites, sources amont citées. |
| M02 | P0 | Corriger durablement `seatd` dans la source de l’image | Nouvelle image construite; service et socket vérifiés après démarrage sans surcharge runtime | **Correctif inclus, service vérifié actif le 22 décembre.** `greetd` et la session sont prêts sans contournement runtime; socket séparé inactif comme attendu avec le service actif. |
| M03 | P0 | Établir la chaîne de démarrage J81 | Démarrage autonome prouvé **ou** blocage amont documenté avec pistes testables; trois résultats séparés | **Piste stockage renforcée.** Le payload ANS1 expérimental d’ipad-nixos a sondé dix namespaces en lecture seule et lu 4 096 octets sur USERAREA du J81. Cela ne change pas la chaîne d’entrée checkm8/Pongo/m1n1 qui reste tethered. Prochaine analyse : comparer leurs DTS, pilote et garde-fous au stockage déjà utilisé par notre noyau, sans reprendre leurs tailles ni essayer d’écriture. Voir [ANALYSE-OUTILS-ET-DEMARRAGE-J81.md](ANALYSE-OUTILS-ET-DEMARRAGE-J81.md). |
| M04 | P1 | Construire et auditer une image candidate | Manifeste de versions, empreintes, espace disque, paquets et configuration; aucun secret ni artefact non autorisé dans Git | **`0.6.4-j81.1`, `.2` et `.3` construites et auditées en local** (266 116/266 120/266 125 membres, 2 800 fichiers de bureau, 19 entrées privilégiées). Artefacts gardés hors Git; fiche `.3` consigne SHA, applications, avertissements et limites. |
| M05 | P1 | Reflasher et valider le démarrage de base | Image auditée flashée sur la cible confirmée; boot, journaux utiles expurgés et résultat daté consignés | **`0.6.4-j81.3` flashée et démarrée** le 22 décembre sur J81/`apple-4k`; Orchard annonce « Written and checked » puis « Omarchy A is ready ». Services, locale, compte, stockage et SSH vérifiés. |
| M06 | P1 | Valider l’interface et les applications | Menu Apps, recherche, icônes et lanceurs du [catalogue](INVENTAIRE-APPLICATIONS.md), tactile, clavier AZERTY et veille/réveil testés sur l’appareil | **Partielle.** L’utilisateur confirme que le bureau démarre et fonctionne. Zenmap et Ettercap GTK ont été installés depuis les paquets ARM64; Zenmap est ouvert dans Labwc sans scan. Le clic de chaque application, le clavier Bluetooth/AZERTY, audio, OWE, capture et veille post-update restent à qualifier. |
| M07 | P1 | Valider le matériel | Wi‑Fi, Bluetooth, audio, caméras, capteurs, boutons, batterie et charge testés individuellement; limites recensées | **À faire**, plan de test dérivé de la matrice amont dans [MATERIEL-J81.md](MATERIEL-J81.md). |
| M08 | P2 | Valider stabilité et récupération | Session prolongée, redémarrage logiciel, extinction, veille/reprise et procédure de récupération documentés | **Partielle.** Veille et reprise **acquises** (3 cycles, réveil 2,7 s). Reste : confirmer les périphériques au réveil, session longue, fiche de récupération. |
| M09 | P2 | Préparer une release reproductible | Documentation relue, liens vérifiés, empreintes publiables, captures nettoyées, `develop` intégrée puis PR vers `main` | **À faire.** |
| M10 | P1 | Rendre le lancement assisté depuis l’ordinateur reproductible | Détection de l’appareil, lancement automatique et journal vérifiés à froid comme à chaud; installation et retrait documentés | **Prouvé une fois** (détection DFU → `Starting Omarchy A`, `rc=0`, 11 s le 21 décembre à 12:20). Reste : documentation publiable, test à froid, limites (verrou appareil, délai). |
| M11 | P2 | Activer le GPU (Zink) sur A8X | Option appliquée par l’image, bureau dessiné sur le GPU, repli logiciel vérifié | **À faire par l’image.** Recette amont pour le même SoC; un accès admin distant non interactif n’est pas établi. Firmware `gfx-t7001.bin` déjà présent. |
| M12 | P1 | Préparer le profil logiciel français de l’image | Réglages français persistants, catalogue ARM64 sélectionné, applications ouvertes au tactile, contraintes mémoire et source de construction consignées | **Profil installé et mis à jour vers Omarchy A 0.6.3.** Locale, verrou 30 min, compte et paquet principal confirmés. Les tests UI après update restent à faire après reconnexion; vérifier le hook tmpfiles et son utilisateur cible dans les prochains relevés. |
| M13 | P1 | Rétablir et valider les fonds vidéo/animés | Les intros se déclenchent au démarrage et au changement de fond; rotation paysage observée; charge des boucles mesurée | **Travail gardé pour la prochaine image.** 39 fichiers H.264 sont raccordés aux 23 thèmes J81 (27 intros, 12 boucles); 27 associations résolues. Le comportement suit le modèle officiel : intro au démarrage/changement, pas de lecture continue. Reste rotation paysage et qualification des boucles. Aucun nouveau flash n’est lancé. Voir [ANIMATIONS-J81.md](ANIMATIONS-J81.md). |
| M14 | P1 | Définir la piste Kalimarchy adaptée au J81 | Source exacte identifiée; architecture ARM64, intégration graphique Labwc et stratégie Kali sans mélange de dépôts démontrées avant installation | **Recherche documentée.** Le thème Kali Omarchy vise Xfce; la VM Omarchy/Kali vise QEMU avec intégration Hyprland/Walker. Aucune compatibilité J81 démontrée. Deux GUI de sécurité Arch/ARM64 sont ajoutées, sans installation d’une image Kali. Voir [PISTES-KALIARCHY.md](PISTES-KALIARCHY.md). |
| M15 | P2 | Personnaliser l’interface tactile via plugins intégrés | Menu Apps, accueil, dock et barre qualifiés au toucher; une extension intégrée activée et validée sans régression de veille | **Inventaire réalisé, options prêtes.** Quickshell expose 45 plugins de première partie (24 activés, 21 désactivés), aucun tiers. La commande `omarchy plugin` est absente du port Labwc; la liste IPC fonctionne. Voir [PLUGINS-ET-PIMP-J81.md](PLUGINS-ET-PIMP-J81.md). |
| M16 | P2 | Préparer le démarrage assisté depuis l’hôte Linux actuel | Orchard CLI disponible, accès USB prêt, lanceur manuel limité au DFU et route `ibss`; aucune surveillance persistante imposée | **Prêt côté hôte.** Orchard compilé localement sait `launch --boot ibss`; `orchard doctor` confirme maintenant la règle USB prête. Aucun iPad n’est branché en ce moment. Le Pico ne relaie pas l’USB et ne peut pas exécuter Orchard; le Pi ARM64 reste une option de remplacement du PC. Voir [OUTILS-ANALYSE-ET-PISTE-HOTE-J81.md](OUTILS-ANALYSE-ET-PISTE-HOTE-J81.md) et [lanceur J81](../tools/boot-j81/lanceur/README.md). |
| M17 | P2 | Construire un moniteur Pico pour DFU et préparer un hôte de démarrage | RP2040-Zero; détection passive; minuteur; retours OLED/RGB; mode USB natif expérimental | **Version CDC flashée, écran OLED détecté; variante native hôte compilée, non flashée.** La variante native bascule l’USB-C en hôte, coupe CDC, garde OLED/LED et lit les descripteurs. Câble OTG + Lightning et alimentation restent à valider; aucune requête d’exploit n’est envoyée et aucun boot iPad n’est fait par le Pico. Voir [`tools/pico-usb-analyzer`](../tools/pico-usb-analyzer/README.md). |
| M18 | P0 | Redémarrer sans DFU depuis une tablette allumée | Doux : trois relances avec bureau, tactile et Wi-Fi revenus. Chaud : trois essais kexec validés sur un même noyau | **Codé, testé sur PC; à essayer sur la tablette.** Voir [REDEMARRAGE-J81.md](REDEMARRAGE-J81.md). |
| M19 | P2 | Ajouter BlackArch à Omarchy A | Dépôt en dernier, un profil installé, une mise à jour Omarchy réussie ensuite | **Préparé; à essayer.** Voir [BLACKARCH-J81.md](BLACKARCH-J81.md). |

## Ordre de travail recommandé

1. **M06** : vérifier visuellement la session, toucher le menu Apps et lancer les
   applications principales; l’état SSH et les réglages de l’image sont déjà confirmés.
2. **M07 et M08** : dérouler les essais matériel et veille/réveil après ce nouveau flash,
   notamment tactile, Wi‑Fi, Bluetooth et audio.
3. **M07** : dérouler la matrice de [MATERIEL-J81.md](MATERIEL-J81.md) une fonction à la
   fois, en consignant chaque essai avec sa preuve.
4. **M03** : ne pas y investir plus que la vérification du blocage et le suivi des pistes
   amont. Le démarrage à froid dépend d’un chargeur persistant qui n’existe pas encore.
5. **M04** : candidat `.3` audité; conserver son manifeste, ses empreintes et ses limites dans le suivi.
6. **M05** : `.3` flashée et contrôles système initiaux passés; préserver ses références comme état installé jusqu’à validation de la prochaine candidate.
7. **M06, M09** : compléter l’usage applicatif et publier une release reproductible.
8. **M13** : vérifier `command -v owe`, `owed.service`, l’ouverture du sélecteur,
   lecture, arrêt/reprise et verrou sous Labwc. Le paquet ARM64 et le lancement après IPC
   sont préparés dans l’image candidate; le résultat matériel reste à établir.

## Hors périmètre

Ces pistes ont été examinées et sont fermées. Les rouvrir sans fait nouveau fait perdre du
temps et de la crédibilité au projet.

- **Contourner un verrouillage d’activation ou un compte Apple.** Le dépôt ne documente
  aucune méthode de ce type. L’appareil de l’essai était verrouillé sur iPadOS ; la seule
  voie suivie a été le remplacement complet du système.
- **Signer soi-même une image de démarrage.** Le contrôle de la SecureROM repose sur une
  clé privée Apple. Aucun format, en-tête ou service imité ne remplace cette signature ;
  « se faire passer pour Apple » n’est pas réalisable, et ne doit pas être présenté comme
  une piste.
- **Publier images, firmwares, clés de démarrage, caches ou journaux bruts.** Les clés
  d’iBSS/iBEC sont propres à l’appareil et se réacquièrent en DFU ; elles ne sortent pas de
  l’ordinateur qui les détient.
- **Promettre un support d’autres modèles.** Une réussite sur un J81 ne vaut pas pour une
  autre révision ni pour un autre SoC.
- **Chercher un démarrage non tetheré sur A8X.** L’exploit utilisé est tetheré par nature
  et aucun untether logiciel n’existe à ce jour. Les seuls leviers réels sont l’état
  d’échec de la SecureROM (attendre en DFU plutôt qu’en recovery) et un hôte embarqué.

## Écarts et manques relevés — audit du 21 décembre 2026

Vérifications faites sur le dépôt lui-même (pas sur l’appareil) :

| Contrôle | Résultat |
| --- | --- |
| Liens internes des fiches | Aucun lien cassé (documents et images) |
| Compteurs annoncés | `image.json` = 533 paquets installés et 145 entrées de dépôts ; `profils.txt` = 15 profils et 145 paquets : conformes aux valeurs citées |
| Captures publiées | Trois fichiers WebP présents, référencés, sans identifiant visible |
| Secrets et artefacts | Aucun binaire, image, clé ni journal suivi par Git |
| Branches | `develop` et `main` alignées sur `origin` ; travail en cours sur une branche `docs/*` non poussée |

Manques à combler, par mission :

1. **M04** — candidate, versions, empreinte et contenu sont documentés dans
   [IMAGE-CANDIDATE-J81-0.6.2-j81.2.md](IMAGE-CANDIDATE-J81-0.6.2-j81.2.md). L’audit
   matériel reste à faire; les artefacts restent locaux et hors Git.
2. **M05** — la procédure de flash décrit l’essai, pas encore la **recette de contrôle**
   reproductible (état attendu, commandes de vérification, critères d’échec).
3. **M08** — pas de fiche de récupération publiée (réacquisition des clés en DFU,
   restauration par l’ordinateur, cas « la tablette ne répond plus »).
4. **M10** — l’outillage de lancement assisté n’est pas encore décrit dans le dépôt, alors
   qu’il est prouvé sur la machine de l’essai.
5. **M06** — pas de matrice d’applications (ouverture, usage tactile, langue, réseau,
   persistance) ; l’inventaire recense les paquets, pas les usages.
6. **M07** — aucun essai matériel consigné pour cette installation ; la fiche amont sert de
   plan, pas de preuve.

## Fiche minimale pour chaque essai

- Mission et date; appareil/cible et mode de démarrage ;
- Versions, commit ou empreintes utiles; alimentation et connexion si pertinentes.
- Étapes reproductibles et résultat exact observé.
- Résultat : **réussi**, **échoué**, **inconclusif** ou **non exécuté**.
- Preuve expurgée et emplacement; risques ou limites; prochaine action.

Un résultat sur une seule unité J81 ne garantit pas les autres révisions ou modèles. Une
réussite de build ne prouve ni le boot matériel ni le fonctionnement des périphériques.
