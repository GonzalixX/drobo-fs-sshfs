# 02 · Acceso SSH al Drobo

## Cómo funcionan las DroboApps

El firmware del Drobo FS tiene un mecanismo de "apps": paquetes `.tgz` que se copian en la **raíz del share `DroboApps`**. Al arrancar, el sistema:

1. Detecta `<app>.tgz` en `/mnt/DroboFS/Shares/DroboApps/`.
2. Lo descomprime en `/mnt/DroboFS/Shares/DroboApps/<app>/`.
3. Ejecuta su `service.sh start` (y en adelante en cada arranque).
4. **Borra el `.tgz`.** Que el fichero desaparezca tras reiniciar es la señal de que se ha instalado, no un error.

Requisitos para que lo detecte:

- El `.tgz` debe estar en la raíz del share, no dentro de otra carpeta.
- El nombre debe coincidir con el de la app (`openssh.tgz`, `dropbear.tgz`, `sudo.tgz`).
- Dentro del tarball, una única carpeta con el nombre de la app.
- Desmontar el share en Windows antes de reiniciar, para asegurar que la copia se ha escrito.

Como el repositorio oficial de DroboApps ya no existe, los paquetes los saqué de **copias comunitarias archivadas en GitHub** (proyectos de la antigua comunidad *DroboPorts*). Conviene verificar el contenido del tarball antes de copiarlo al aparato.

## Primero Dropbear, después OpenSSH

1. **Dropbear** fue lo primero que conseguí arrancar: un servidor SSH mínimo. Sirvió para tener una shell y explorar el sistema.
2. Para montar unidades con SSHFS hace falta **SFTP**, y lo robusto es el `sftp-server` de **OpenSSH**. Instalé la DroboApp de OpenSSH; su configuración queda en `DroboApps/openssh/etc/` (`sshd_config` y `ssh_config`).
3. Añadí la DroboApp de **sudo** para administrar con mi usuario sin entrar como root. Su binario queda en `/mnt/DroboFS/Shares/DroboApps/sudo/bin/sudo`.

Prueba desde la LAN:

```powershell
ssh <usuario>@192.168.1.2
```

## Primeros pasos en la shell

Al entrar, el prompt es un `$` y `ls` no devuelve nada: es BusyBox y estás en un home vacío. Orientarse:

```sh
pwd                             # dónde estoy
ls -la                          # incluye ocultos
cd /mnt/DroboFS/Shares && ls    # los shares: Proyectos, Public, DroboApps…
ls /mnt/DroboFS/home            # homes de los usuarios creados en Dashboard
df -h /mnt/DroboFS              # capacidad
netstat -tln                    # puertos escuchando (ss no existe en BusyBox)
ps | grep -E 'sshd|dropbear'    # servicios SSH vivos
```

Rutas clave:

| Ruta | Qué es |
|---|---|
| `/mnt/DroboFS/Shares/Proyectos` | El share de trabajo que se monta en Windows |
| `/mnt/DroboFS/Shares/DroboApps/` | Apps instaladas |
| `/mnt/DroboFS/Shares/DroboApps/openssh/etc/sshd_config` | Configuración del servidor SSH |
| `/mnt/DroboFS/home/<usuario>/.ssh/authorized_keys` | Claves autorizadas de cada persona |

Para un resumen rápido del estado hay [`scripts/drobo/estado.sh`](../scripts/drobo/estado.sh).

## Reiniciar sólo el servicio

Tras tocar `sshd_config` no hace falta reiniciar el Drobo entero:

```sh
sudo /mnt/DroboFS/Shares/DroboApps/openssh/service.sh restart
```

> Antes de reiniciar `sshd` con cambios de autenticación, deja **otra sesión SSH abierta**. Si la nueva configuración te deja fuera, la sesión antigua sigue viva para deshacerlo.

Siguiente: [03 · Almacenamiento y redundancia](03-almacenamiento-y-redundancia.md)
