#!/bin/sh
# Resumen rápido del estado del Drobo FS. No cambia nada.
# Uso:  sh estado.sh

titulo() { printf '\n== %s ==\n' "$1"; }

titulo "Sistema"
uname -a
uptime

titulo "Capacidad"
df -h /mnt/DroboFS 2>/dev/null || df -h

titulo "Shares"
ls -1 /mnt/DroboFS/Shares 2>/dev/null

titulo "DroboApps instaladas"
for d in /mnt/DroboFS/Shares/DroboApps/*/; do
  [ -d "$d" ] && printf '  %s\n' "$(basename "$d")"
done
ls /mnt/DroboFS/Shares/DroboApps/*.tgz 2>/dev/null && echo "  (hay .tgz pendientes de instalar: reinicia el Drobo)"

titulo "Servicios SSH"
ps | grep -E '[s]shd|[d]ropbear' || echo "  ningún servidor SSH en ejecución"

titulo "Puertos escuchando"
netstat -tln 2>/dev/null | awk 'NR>2 {print "  "$4}'

titulo "Usuarios con claves autorizadas"
for ak in /mnt/DroboFS/home/*/.ssh/authorized_keys; do
  [ -f "$ak" ] || continue
  u=$(echo "$ak" | awk -F/ '{print $5}')
  printf '  %-12s %s clave(s)\n' "$u" "$(grep -c . "$ak")"
done

titulo "Autenticación sshd"
CONF=/mnt/DroboFS/Shares/DroboApps/openssh/etc/sshd_config
[ -f "$CONF" ] && grep -E '^(PasswordAuthentication|PubkeyAuthentication|PermitRootLogin)' "$CONF" | sed 's/^/  /'
