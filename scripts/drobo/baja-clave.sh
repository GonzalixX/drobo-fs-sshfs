#!/bin/sh
# Retira una clave (por su comentario, p. ej. "ana@PORTATIL-drobo") del authorized_keys de un usuario.
# Uso:  sudo sh baja-clave.sh <usuario> <comentario>
set -eu

[ $# -eq 2 ] || { echo "Uso: $0 <usuario> <comentario-de-la-clave>" >&2; exit 2; }
USUARIO=$1
COMENTARIO=$2

HOME_U=$(awk -F: -v u="$USUARIO" '$1==u {print $6}' /etc/passwd)
[ -n "$HOME_U" ] || HOME_U="/mnt/DroboFS/home/$USUARIO"
AK="$HOME_U/.ssh/authorized_keys"
[ -f "$AK" ] || { echo "No existe $AK" >&2; exit 1; }

N=$(awk -v c="$COMENTARIO" '$3==c' "$AK" | wc -l)
[ "$N" -gt 0 ] || { echo "No hay ninguna clave con comentario '$COMENTARIO'." >&2; exit 1; }

BAK="$AK.bak.$(date +%Y%m%d%H%M%S)"
cp "$AK" "$BAK"
awk -v c="$COMENTARIO" '$3!=c' "$BAK" > "$AK"
chown "$USUARIO" "$AK"
chmod 600 "$AK"
echo "Retirada(s) $N clave(s) '$COMENTARIO' de $USUARIO (copia en $BAK)."
