#!/bin/sh
# Autoriza una clave pública SSH para un usuario del Drobo.
# Uso (como root o con la DroboApp de sudo):
#   sudo sh alta-clave.sh <usuario> "ssh-ed25519 AAAA... comentario"
#   sudo sh alta-clave.sh <usuario> /ruta/a/id_rsa.pub
# Compatible con BusyBox sh.
set -eu

[ $# -eq 2 ] || { echo "Uso: $0 <usuario> <clave-publica|fichero.pub>" >&2; exit 2; }
USUARIO=$1
CLAVE=$2
[ -f "$CLAVE" ] && CLAVE=$(cat "$CLAVE")

case "$CLAVE" in
  ssh-ed25519\ *|ssh-rsa\ *|ecdsa-sha2-*\ *) ;;
  *) echo "Eso no parece una clave pública SSH." >&2; exit 1 ;;
esac

# Home del usuario: /etc/passwd y, si no, la ruta habitual del Drobo FS
HOME_U=$(awk -F: -v u="$USUARIO" '$1==u {print $6}' /etc/passwd)
[ -n "$HOME_U" ] || HOME_U="/mnt/DroboFS/home/$USUARIO"
[ -d "$HOME_U" ] || { echo "No existe el home $HOME_U. ¿Está creado el usuario en Drobo Dashboard?" >&2; exit 1; }

SSH_DIR="$HOME_U/.ssh"
AK="$SSH_DIR/authorized_keys"
mkdir -p "$SSH_DIR"
touch "$AK"

# Evitar duplicados (se compara tipo + clave, sin el comentario)
CUERPO=$(echo "$CLAVE" | awk '{print $1" "$2}')
if grep -qF "$CUERPO" "$AK"; then
  echo "La clave ya estaba autorizada para $USUARIO."
else
  echo "$CLAVE" >> "$AK"
  echo "Clave añadida a $AK"
fi

# Permisos que exige sshd (si no, ignora el fichero y pide contraseña)
chown -R "$USUARIO" "$SSH_DIR"
chmod 700 "$SSH_DIR"
chmod 600 "$AK"
# Con StrictModes, el home tampoco puede ser escribible por grupo/otros
chmod go-w "$HOME_U"

echo "Claves autorizadas de $USUARIO:"
awk '{print "  - "$1" ..."substr($2,length($2)-8)" "$3}' "$AK"
