#!/usr/bin/env bash
# Banc de test du redémarrage, sans tablette : fausse racine, faux kexec et systemctl.
# Usage : ./tests/test-redemarrage.sh
set -u
ici=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
src=$ici/../redemarrage/racine
outil=$src/usr/local/bin/omarchypad-redemarrer
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
echecs=0 cas=0
export OMARCHYPAD_RACINE=$t/r OMARCHYPAD_NOYAU=7.4.0-test OMARCHYPAD_UID=0 APPELS=$t/appels
export OMARCHYPAD_SYSTEMCTL=$t/systemctl OMARCHYPAD_KEXEC=$t/kexec
r=$OMARCHYPAD_RACINE

cat >"$t/systemctl" <<'S'
#!/bin/sh
echo "systemctl $*" >>"$APPELS"
S
cat >"$t/kexec" <<'S'
#!/bin/sh
echo "kexec $*" >>"$APPELS"
[ -z "${KEXEC_ECHOUE:-}" ] || exit 1
cp "$3" "$OMARCHYPAD_RACINE/vu-image"; cp "${4#--initrd=}" "$OMARCHYPAD_RACINE/vu-initrd"
echo 1 >"$OMARCHYPAD_RACINE/sys/kernel/kexec_loaded"
S
chmod +x "$t/systemctl" "$t/kexec"

neuf() { # une tablette J81 saine, noyau gzip, deux initrd, un second noyau
  rm -rf "$r"; : >"$APPELS"
  mkdir -p "$r"/{proc/device-tree/chosen,proc/sys/kernel/random,sys/kernel,var/tmp,var/lib,etc/tmpfiles.d,boot/loader/entries,boot/t/a,boot/t/b}
  printf 'apple,j81\0apple,t7001\0' >"$r/proc/device-tree/compatible"
  echo 'root=PARTUUID=AAAA-1 rw quiet' >"$r/proc/cmdline"
  echo boot-1 >"$r/proc/sys/kernel/random/boot_id"; echo 0 >"$r/sys/kernel/kexec_loaded"
  cp "$src"/etc/tmpfiles.d/*.conf "$r/etc/tmpfiles.d/"
  { head -c 56 /dev/zero; printf 'ARMd'; head -c 100 /dev/zero; } >"$t/Image"
  gzip -c "$t/Image" >"$r/boot/t/a/linux"; printf UN >"$r/boot/t/a/initrd"; printf DEUX >"$r/boot/t/a/splash"
  printf 'title T\nversion 7.4.0-test\nlinux /t/a/linux\ninitrd /t/a/initrd\ninitrd /t/a/splash\noptions root=PARTUUID=aaaa-1 rw\n' >"$r/boot/loader/entries/a.conf"
  printf 'version 7.5.0\nlinux /t/b/linux\ninitrd /t/b/initrd\noptions root=PARTUUID=aaaa-1\n' >"$r/boot/loader/entries/b.conf"
}
essai_reussi() { # DÉMARRAGE : essai, puis retour par kexec, puis validation
  "$outil" chaud --essai && echo "$1" >"$r/proc/sys/kernel/random/boot_id" &&
    : >"$r/proc/device-tree/chosen/linux,booted-from-kexec" && "$outil" valider
} >/dev/null 2>&1
ok() { cas=$((cas + 1)); if eval "$2"; then echo "ok   $1"; else echo "RATÉ $1"; echecs=$((echecs + 1)); fi; }
code() { "$@" >"$t/sortie" 2>&1; echo $?; }

neuf; "$outil" auto >/dev/null
ok 'sans preuve, le bouton fait un soft-reboot' '[[ $(cat "$APPELS") == "systemctl soft-reboot --no-wall" ]]'
neuf; rm "$r"/etc/tmpfiles.d/*; c=$(code "$outil" auto)
ok 'sans la règle greetd, refus (écran noir évité)' '[[ $c == 1 && ! -s $APPELS ]]'
neuf; c=$(code "$outil" chaud)
ok 'kexec refusé tant que rien n’est prouvé' '[[ $c == 1 && ! -s $APPELS ]]'
neuf; "$outil" chaud --essai >/dev/null
ok 'essai : kexec chargé puis lancé' 'grep -q "^kexec -s -l " "$APPELS" && tail -1 "$APPELS" | grep -qx "systemctl kexec --no-wall"'
ok 'noyau décompressé' 'cmp -s "$t/Image" "$r/vu-image"'
ok 'initrd concaténés dans l’ordre' '[[ $(cat "$r/vu-initrd") == UNDEUX ]]'
ok 'ligne de commande du noyau reprise' 'grep -q -- "--command-line=root=PARTUUID=AAAA-1 rw quiet" "$APPELS"'
ok 'aucun reste dans /var/tmp' '[[ -z $(ls "$r/var/tmp") ]]'
c=$(code "$outil" valider); ok 'valider refusé sans redémarrage' '[[ $c == 1 ]]'
echo boot-2 >"$r/proc/sys/kernel/random/boot_id"; c=$(code "$outil" valider)
ok 'valider refusé après un retour par DFU' '[[ $c == 1 ]] && grep -q "ne vient pas de kexec" "$t/sortie"'
neuf; essai_reussi b2; essai_reussi b3; : >"$APPELS"; "$outil" auto >/dev/null
ok 'deux preuves ne suffisent pas' 'grep -q soft-reboot "$APPELS"'
essai_reussi b4; : >"$APPELS"; "$outil" auto >/dev/null
ok 'trois preuves : le bouton passe à kexec' '[[ $(cat "$APPELS") == "systemctl kexec --no-wall" ]]'
: >"$APPELS"; OMARCHYPAD_NOYAU=7.5.0 "$outil" auto >/dev/null
ok 'nouveau noyau : retour au soft-reboot' 'grep -q soft-reboot "$APPELS"'
echo 0 >"$r/sys/kernel/kexec_loaded"; "$outil" armer >/dev/null
ok 'armer recharge après démarrage' '[[ $(cat "$r/sys/kernel/kexec_loaded") == 1 ]]'
neuf; c=$(code "$outil" armer); ok 'armer ne fait rien sans preuve' '[[ $c == 0 && ! -s $APPELS ]]'
neuf; printf 'apple,j71t\0' >"$r/proc/device-tree/compatible"; c=$(code "$outil" chaud --essai)
ok 'autre appareil refusé' '[[ $c == 1 && ! -s $APPELS ]]'
neuf; echo MZpasuneimage >"$r/boot/t/a/linux"; c=$(code "$outil" chaud --essai)
ok 'mauvaise image refusée' '[[ $c == 1 && ! -s $APPELS ]]'
neuf; cp "$r/boot/loader/entries/a.conf" "$r/boot/loader/entries/c.conf"; c=$(code "$outil" chaud --essai)
ok 'entrée ambiguë refusée' '[[ $c == 1 && ! -s $APPELS ]]'
neuf; c=$(KEXEC_ECHOUE=1 code "$outil" chaud --essai)
ok 'échec de chargement : pas de saut' '[[ $c == 1 ]] && ! grep -q systemctl "$APPELS"'
neuf; c=$(OMARCHYPAD_UID=1000 code "$outil" chaud --essai); ok 'essai sans root refusé' '[[ $c == 1 && ! -s $APPELS ]]'
neuf; c=$(code "$outil" etat); ok 'etat ne change rien' '[[ $c == 0 && ! -s $APPELS ]]'

echo "$cas cas, $echecs échec(s)"; exit $((echecs > 0))
