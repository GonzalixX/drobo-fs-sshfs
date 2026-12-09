# 05 · Cliente Windows: el Drobo como unidad Z:

## Piezas

- **[WinFsp](https://github.com/winfsp/winfsp)**: el equivalente a FUSE en Windows. Permite que un programa en modo usuario aparezca como sistema de archivos.
- **[SSHFS-Win](https://github.com/winfsp/sshfs-win)**: `sshfs` (cliente SFTP) empaquetado sobre WinFsp, que además se registra como **proveedor de red** de Windows. Gracias a eso funcionan `net use` y el asistente "Conectar unidad de red" con rutas `\\sshfs...\`.

Instalación (el script usa `winget` y, si no está, indica los MSI oficiales):

```powershell
.\scripts\windows\1-instalar-dependencias.ps1
```

Versiones usadas: WinFsp 2.1 y SSHFS-Win 3.7.

> WinFsp se instala bajo `C:\Program Files (x86)\WinFsp\` aunque el sistema sea de 64 bits, y SSHFS-Win bajo `C:\Program Files\`. Es normal: WinFsp usa un único MSI con un esquema *side-by-side* que contiene los binarios x64 dentro de esa carpeta.

## La ruta UNC

```
\\<prefijo>\<usuario>@<host>[!<puerto>]\<ruta>
```

| Prefijo | Autenticación | Ruta relativa a |
|---|---|---|
| `sshfs` | contraseña | home del usuario |
| `sshfs.r` | contraseña | raíz `/` |
| `sshfs.k` | clave `id_rsa` | home del usuario |
| **`sshfs.kr`** | **clave `id_rsa`** | **raíz `/`** |

Elegí **`sshfs.kr`**: autenticación por clave (no hay contraseña que guardar ni que se caduque) y ruta absoluta, para apuntar directamente al share:

```
\\sshfs.kr\<usuario>@<IP_PUBLICA_O_DDNS>!2222\mnt\DroboFS\Shares\Proyectos
```

El `!2222` es el puerto externo del router. Usar la dirección pública (o un nombre DDNS) también dentro de la oficina hace que la misma unidad funcione en todas partes, siempre que el router soporte *NAT loopback*; si no, en la oficina se usa la IP local.

## Montar

```powershell
.\scripts\windows\3-montar-unidad.ps1
```

El script:

1. Comprueba que existen WinFsp, SSHFS-Win y `~\.ssh\id_rsa`.
2. Prueba el puerto SSH antes de nada (diagnóstico claro si el router no responde).
3. Hace `net use Z: \\sshfs.kr\... /persistent:yes`: Windows recuerda la unidad y la reconecta al iniciar sesión.
4. Le pone un **nombre amigable**. Por defecto el Explorador muestra
   `Proyectos (\\sshfs.kr\usuario@host!2222\mnt\DroboFS\Shares) (Z:)`;
   el script la renombra a `Proyectos (Z:)` con la API del Shell, que lo guarda en `_LabelFromReg` dentro de `HKCU\...\Explorer\MountPoints2`.
5. Opcionalmente (`-TareaReconexion`) registra una tarea programada al iniciar sesión que vuelve a montar la unidad si Windows no lo hizo (típico en portátiles que arrancan antes de tener Wi‑Fi).

Equivalente manual: Explorador → *Este equipo* → *Conectar unidad de red* → letra `Z:`, carpeta la ruta UNC de arriba, marcar *Conectar de nuevo al iniciar sesión*. Para renombrar: clic derecho en la unidad → *Cambiar nombre*.

## Desmontar

```powershell
.\scripts\windows\desmontar-unidad.ps1
```

Siguiente: [06 · Acceso remoto y seguridad](06-acceso-remoto-y-seguridad.md)
