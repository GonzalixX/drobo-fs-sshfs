# 06 · Acceso remoto y seguridad

El Drobo no va a recibir más actualizaciones, así que la regla es **exponer lo mínimo**: un único puerto, sólo SSH, sólo con clave.

## Router

| Regla | Valor |
|---|---|
| Protocolo | TCP |
| Puerto externo | `2222` (cualquier puerto alto; evita la mayoría del ruido de bots contra el 22) |
| Destino | `192.168.1.2:22` |

Además:

- **IP fija para el Drobo** (reserva DHCP en el router o IP estática en Dashboard), para que la regla no deje de apuntar a él.
- Si la IP pública del estudio cambia, usar un **DDNS** (muchos routers lo traen integrado) y poner ese nombre en lugar de la IP en la ruta UNC.
- **No** reenviar los puertos de SMB (139/445), ni el de Dashboard, ni ningún otro.
- Si el router lo permite, limitar el origen de la regla o activar protección contra fuerza bruta.

## Endurecer sshd

Cuando **todas** las personas han confirmado que entran con su clave, se desactiva la contraseña. En `DroboApps/openssh/etc/sshd_config` (si no aparece: `find / -name sshd_config 2>/dev/null`):

```
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys
PasswordAuthentication no
ChallengeResponseAuthentication no
PermitRootLogin no
PermitEmptyPasswords no
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no
```

Lo aplica [`scripts/drobo/endurecer-sshd.sh`](../scripts/drobo/endurecer-sshd.sh): hace copia con fecha, cambia o añade cada directiva, valida con `sshd -t` y sólo entonces reinicia el servicio. Si la validación falla, restaura la copia. La referencia completa está en [`config/sshd_config.recomendado`](../config/sshd_config.recomendado).

> Mantén una sesión SSH abierta mientras reinicias `sshd`. Si algo sale mal, la sesión existente no se corta y puedes deshacerlo.

## SMB1 fuera de los clientes

Durante la investigación activé el **cliente SMB1** en mi portátil para poder ver los shares del Drobo como al principio. SMB1 está obsoleto e inseguro (es el protocolo que explotaba WannaCry) y con SSHFS no hace falta, así que se desactiva:

```powershell
# PowerShell como administrador
.\scripts\windows\desactivar-smb1.ps1
```

Esto no afecta a la unidad `Z:`: SSHFS no usa SMB.

## Pendiente / mejoras posibles

- Que el reenvío de puertos admita sólo las IPs de casa de cada persona, si son estables.
- Una VPN (WireGuard en el router) delante de SSH, si el router lo soporta: el Drobo dejaría de ser visible desde Internet.
- Copia de seguridad automática del share `Proyectos` a un disco externo o a un almacenamiento en la nube.

Siguiente: [07 · Lo que descarté](07-descartado.md)
