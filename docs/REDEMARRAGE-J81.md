# Redémarrer le J81 sans DFU

État au 25 décembre 2026. **Codé et testé sur PC, pas encore essayé sur la tablette.**

## En bref

| Niveau | Relance | Ordinateur ? | État |
| --- | --- | --- | --- |
| **Doux** (`soft-reboot`) | Tous les services et le bureau; le noyau continue | Non | Prêt à essayer |
| **Chaud** (`kexec`) | Tout, noyau compris | Non | Attend un noyau avec [linux#617](https://github.com/OrchardLinux/linux/pull/617) |
| **Complet** | Le SoC | Oui, DFU | Inchangé |

Une tablette éteinte ou à plat demande toujours le DFU et l’ordinateur. Aucun de ces
niveaux n’y change rien : voir [DEMARRAGE-J81.md](DEMARRAGE-J81.md).

## Pourquoi « Redémarrer » tombait sur l’écran câble

Le bouton appelle `systemctl reboot`, qui réinitialise le SoC. La SecureROM reprend la
main, ne trouve pas m1n1 (l’ordinateur l’envoie en RAM à chaque fois) et affiche la
récupération. La solution est de ne pas réinitialiser le SoC.

## Installer sur la tablette, sans reflasher

```sh
cd tools/boot-j81/redemarrage
./installer.sh --dry-run
sudo ./installer.sh
omarchypad-redemarrer etat
omarchypad-redemarrer doux
```

Fermer son travail avant : toutes les applications s’arrêtent. **Preuve attendue** : le
bureau revient sans câble, `uptime` n’est pas remis à zéro, et
`systemctl show -p ActiveEnterTimestamp greetd` donne l’heure de la relance. Vérifier
aussi tactile, Wi-Fi et son.

Retour arrière : `sudo ./installer.sh --uninstall`. Rien n’est modifié dans
`/usr/share/omarchy`.

### Le piège de l’écran noir

`/run` survit au soft-reboot. greetd y note dans `/run/greetd.run` que la session
automatique a déjà été ouverte, et ne la rouvre pas. Une règle `tmpfiles.d` efface ce
marqueur. Essai avec un vrai systemd 255 en conteneur et un faux greetd : sans la règle
la session ne revient pas, avec elle la session se rouvre.

### Limites du soft-reboot

Il ne change pas de noyau et ne répare ni un pilote bloqué ni un gel du noyau. Après une
mise à jour du noyau, `omarchypad-redemarrer etat` signale le noyau en attente.

## Passer à kexec

La PR linux#617 (24 décembre, ouverte à cette date) ajoute l’arrêt propre des pilotes du
T7001. Son auteur rapporte trois redémarrages sur trois sur un J81, environ 15 s jusqu’à
SSH. Le reste est déjà dans la branche `main` d’OrchardLinux/linux : `CONFIG_KEXEC_FILE`,
l’arrêt des cœurs (`apple,cpu-start`) et l’arrêt du stockage ASP.

**Voie simple** : attendre la fusion, puis `omarchy update` et un redémarrage complet.

**Voie rapide**, sur l’ordinateur, sans toucher au noyau actuel :

```sh
git clone https://github.com/OrchardLinux/linux ~/Work/linux-j81
cd ~/Work/linux-j81
git fetch origin pull/617/head:kexec-t7001 && git switch kexec-t7001
orchard build --device j81
```

Puis, tablette allumée et branchée, avec les chemins affichés par la construction :

```sh
orchard kernel add --kernel <Image> --modules <lib/modules/VERSION> --dtb <t7001-j81.dtb>
orchard launch --list
orchard launch --entry <dev-…>
```

L’entrée d’origine reste celle par défaut. `--dtb` compte : le nouveau noyau 7.4 ne doit
pas démarrer avec le device tree du 7.3.

Ensuite, trois essais, tablette branchée à l’ordinateur et données sauvegardées :

```sh
sudo omarchypad-redemarrer chaud --essai
sudo omarchypad-redemarrer valider
```

Après trois essais validés sur ce noyau, le bouton Redémarrer passe à kexec au démarrage
suivant. Un autre noyau repart de zéro, avec le soft-reboot en attendant.

**Risque** : un gel pendant le saut, avec arrêt brutal possible. Combo DFU et
`orchard launch` ramènent le système. Ne pas lancer l’essai avec le noyau 7.3 actuel : il
n’a pas ces correctifs.

Le noyau armé occupe quelques dizaines de Mio de RAM en permanence.

## Dans la prochaine image

`appliquer-correctifs.sh` pose tout cela (C5); `audit-image.sh --cible` le vérifie. C1 et C4
sont devenus inutiles sur l’amont récent, qui corrige `seatd` et retire l’unité `edge` :
le script le détecte.

Deux tests amont de `test_orchard_repository.py` échouent alors, car ils comparent la
liste exacte des paquets et voient `kexec-tools` en plus. C’est attendu.

## Sources

- [linux#617](https://github.com/OrchardLinux/linux/pull/617), [orchard#972](https://github.com/OrchardLinux/orchard/issues/972)
- [Redémarrage rapide, notes Orchard](https://github.com/OrchardLinux/orchard/blob/main/docs/bring-up/fast-restart.md)
- [systemd-soft-reboot(8)](https://man.archlinux.org/man/core/systemd/systemd-soft-reboot.service.8.en)
