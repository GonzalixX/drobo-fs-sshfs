#!/bin/sh
# Endurece el sshd de la DroboApp OpenSSH: sólo clave pública, sin root, sin contraseña.
#
# EJECUTAR SÓLO CUANDO TODAS LAS PERSONAS HAYAN CONFIRMADO QUE ENTRAN CON SU CLAVE.
# Mantén otra sesión SSH abierta mientras lo ejecutas.
#
# Uso:  sudo sh endurecer-sshd.sh [ruta/a/sshd_config]
set -eu

CONF=${1:-/mnt/DroboFS/Shares/DroboApps/openssh/etc/sshd_config}
if [ ! -f "$CONF" ]; then
  CONF=$(find / -name sshd_config -path '*DroboApps*' 2>/dev/null | head -n 1)
fi
[ -n "$CONF" ] && [ -f "$CONF" ] || { echo "No encuentro sshd_config. Pásalo como argumento." >&2; exit 1; }

APPDIR=$(dirname "$(dirname "$CONF")")
SSHD=$(find "$APPDIR" -type f -name sshd 2>/dev/null | head -n 1)

BAK="$CONF.bak.$(date +%Y%m%d%H%M%S)"
cp "$CONF" "$BAK"
echo "Copia de seguridad: $BAK"

# Cambia la directiva si existe (comentada o no); si no, la añade al final.
poner() {
  clave=$1; valor=$2
  if grep -Eq "^[#[:space:]]*$clave[[:space:]]" "$CONF"; then
    sed -i -E "s|^[#[:space:]]*$clave[[:space:]].*|$clave $valor|" "$CONF"
  else
    echo "$clave $valor" >> "$CONF"
  fi
  echo "  $clave $valor"
}

echo "Aplicando:"
poner PubkeyAuthentication            yes
poner AuthorizedKeysFile              .ssh/authorized_keys
poner PasswordAuthentication          no
poner ChallengeResponseAuthentication no
poner PermitEmptyPasswords            no
poner PermitRootLogin                 no
poner MaxAuthTries                    3
poner LoginGraceTime                  30
poner X11Forwarding                   no

# Validar antes de reiniciar; si falla, restaurar.
if [ -n "$SSHD" ]; then
  if ! "$SSHD" -t -f "$CONF"; then
    echo "La configuración no valida. Restaurando copia." >&2
    cp "$BAK" "$CONF"
    exit 1
  fi
  echo "Configuración válida."
else
  echo "Aviso: no encuentro el binario sshd para validar (sshd -t)." >&2
fi

if [ -x "$APPDIR/service.sh" ]; then
  "$APPDIR/service.sh" restart
  echo "sshd reiniciado. Prueba a entrar desde OTRA terminal antes de cerrar esta."
else
  echo "Reinicia el servicio manualmente (no encuentro $APPDIR/service.sh)."
fi
