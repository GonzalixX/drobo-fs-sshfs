# Drobo FS → nube local del estudio

Recuperación de un **Drobo FS** de 2010 abandonado (NAS descatalogado; su fabricante se liquidó en 2023 y con él desaparecieron el soporte, las descargas y la web) y su puesta en marcha como **unidad de red cifrada** en los portátiles Windows de un pequeño estudio de escritura familiar (5 usuarios).

El resultado final: cada persona abre el Explorador de archivos y ve una unidad `Z:` llamada *Proyectos* que se conecta sola al iniciar sesión, en la oficina o desde casa, sobre SSH con autenticación por clave.

```
 Portátil Windows                         Router                      Drobo FS
┌──────────────────────┐            ┌───────────────┐          ┌──────────────────────────┐
│ Explorador: Z:\      │            │ NAT           │          │ DroboApp OpenSSH (sftp)  │
│  └ SSHFS-Win         │── SSH ────▶│ :2222 ──▶ :22 │─────────▶│ /mnt/DroboFS/Shares/     │
│     └ WinFsp (FUSE)  │  (clave    └───────────────┘          │    Proyectos             │
│ ~/.ssh/id_rsa        │   ed25519)                            │ ~usuario/.ssh/           │
└──────────────────────┘                                       │    authorized_keys       │
                                                               └──────────────────────────┘
```

## Qué hice

| Fase | Trabajo |
|---|---|
| **Arqueología** | Identificar el modelo, recuperar Drobo Dashboard, entender el framework de *DroboApps* (paquetes `.tgz` que el firmware instala al arrancar) y localizar paquetes comunitarios archivados en GitHub, porque la web oficial ya no existe. |
| **Acceso a la shell** | Primero Dropbear y después la DroboApp de **OpenSSH** (con `sftp-server`) más **sudo**. A partir de ahí, administración por terminal como en cualquier Linux embebido. |
| **Almacenamiento** | Bajar el nivel de protección de *Dual Disk Redundancy* a redundancia simple para recuperar capacidad útil (detalle y riesgos en [docs/03](docs/03-almacenamiento-y-redundancia.md)). |
| **Usuarios y claves** | Una cuenta por persona en el Drobo y una clave ed25519 por portátil. Contraseñas fuera del día a día. |
| **Cliente Windows** | WinFsp + SSHFS-Win → el share montado como unidad de red persistente, con nombre amigable en el Explorador. |
| **Acceso remoto** | Reenvío de puerto en el router (externo `2222` → interno `22`), endurecimiento de `sshd_config` y retirada de SMB1 en los clientes. |
| **Entrega** | Una [guía corta para los usuarios](docs/guia-usuario.md) y scripts para que dar de alta un portátil sean tres comandos. |

Descartado por el camino (y por qué) en [docs/07-descartado.md](docs/07-descartado.md): ownCloud, WebDAV/SabreDAV y SMB1.

## Estructura

```
docs/
  01-contexto.md                  El aparato, el problema y el punto de partida
  02-acceso-ssh-al-drobo.md       DroboApps, Dropbear → OpenSSH, sudo, primeros pasos en la shell
  03-almacenamiento-y-redundancia.md
  04-usuarios-y-claves.md         Alta de personas y claves públicas
  05-cliente-windows.md           WinFsp + SSHFS-Win, prefijos UNC, unidad persistente
  06-acceso-remoto-y-seguridad.md Router, hardening de sshd, SMB1
  07-descartado.md                ownCloud, WebDAV, SMB1… y por qué no
  08-resolucion-de-problemas.md   Errores reales que aparecieron y su causa
  guia-usuario.md                 El entregable para el estudio (versión limpia)
scripts/
  windows/                        PowerShell, en cada portátil
    1-instalar-dependencias.ps1   WinFsp + SSHFS-Win (winget)
    2-generar-clave.ps1           Clave ed25519 en ~/.ssh/id_rsa, .pub al portapapeles
    3-montar-unidad.ps1           Unidad Z: persistente con nombre amigable (+ tarea de reconexión)
    diagnostico.ps1               Revisa software, clave, red, login y ruta; no cambia nada
    desmontar-unidad.ps1
    desactivar-smb1.ps1
  drobo/                          sh compatible con BusyBox, en el Drobo
    alta-clave.sh / baja-clave.sh Gestión de authorized_keys con permisos correctos
    endurecer-sshd.sh             Sólo clave pública; valida con sshd -t y restaura si falla
    estado.sh                     Capacidad, apps, servicios, puertos y claves
config/
  sshd_config.recomendado         Directivas de endurecimiento
  ssh_config.ejemplo              Alias "drobo" para el cliente OpenSSH de Windows
  drobo.config.example.ps1        Parámetros de la instalación (copiar a drobo.config.ps1)
```

## Alta de un portátil nuevo (resumen)

```powershell
# 0) Rellenar los parámetros una vez
Copy-Item config\drobo.config.example.ps1 config\drobo.config.ps1
notepad config\drobo.config.ps1

# 1) Instalar WinFsp y SSHFS-Win
.\scripts\windows\1-instalar-dependencias.ps1

# 2) Generar la clave del portátil y enviar la .pub al administrador
.\scripts\windows\2-generar-clave.ps1

# 3) (Administrador, en el Drobo) autorizar la clave
#    (copiados antes con scp, ver docs/04)  sudo sh ~/alta-clave.sh <usuario> "<contenido de la .pub>"

# 4) Montar la unidad Z: con nombre "Proyectos" y reconexión al iniciar sesión
.\scripts\windows\3-montar-unidad.ps1

# Si algo falla
.\scripts\windows\diagnostico.ps1
```

Si PowerShell bloquea los scripts: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`.

## Datos sensibles

Este repositorio **no** contiene IPs públicas, contraseñas ni claves. Los valores reales van en `config/drobo.config.ps1`, que está en `.gitignore`. La guía original en Word/PDF se queda fuera del control de versiones por el mismo motivo; [docs/guia-usuario.md](docs/guia-usuario.md) es su versión depurada.

## Herramientas

Drobo Dashboard · DroboApps (OpenSSH, sudo, Dropbear) · BusyBox · OpenSSH para Windows · [WinFsp](https://github.com/winfsp/winfsp) · [SSHFS-Win](https://github.com/winfsp/sshfs-win) · PowerShell · router doméstico con NAT

## Licencia

[MIT](LICENSE).

---

Trabajo realizado en agosto de 2025. Me apoyé en documentación y foros de la comunidad (los repos archivados de DroboApps, las issues de WinFsp/SSHFS-Win, Super User) y en mi experiencia con Linux y la terminal.
