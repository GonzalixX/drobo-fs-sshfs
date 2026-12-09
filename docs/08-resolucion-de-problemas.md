# 08 · Resolución de problemas

Errores que aparecieron de verdad durante el trabajo, con su causa. Primer paso siempre:

```powershell
.\scripts\windows\diagnostico.ps1
```

## `net use` → *Error de sistema 67: No se encuentra el nombre de red especificado*

Es el error genérico de SSHFS-Win; casi siempre es uno de estos:

| Causa | Comprobación / solución |
|---|---|
| No existe `%USERPROFILE%\.ssh\id_rsa` | Los prefijos `sshfs.k`/`sshfs.kr` buscan ese nombre exacto. Si la clave se llama `id_ed25519`, copiarla como `id_rsa` (y `.pub`). |
| La clave tiene passphrase | SSHFS-Win no puede pedirla. Quitarla: `ssh-keygen -p -f $env:USERPROFILE\.ssh\id_rsa` |
| La clave no está autorizada en el Drobo | `ssh -i $env:USERPROFILE\.ssh\id_rsa -p 2222 usuario@host` debe entrar sin contraseña. |
| Puerto mal escrito | En la UNC el puerto va con `!`, no con `:` → `usuario@host!2222` |
| Puerto cerrado / router | `Test-NetConnection host -Port 2222` debe dar `TcpTestSucceeded : True` |
| Ruta inexistente | Con `sshfs.kr` la ruta es absoluta: `\mnt\DroboFS\Shares\Proyectos` |

## WinFsp en `Program Files (x86)` y SSHFS-Win en `Program Files`

Normal (ver [05](05-cliente-windows.md)). Para ejecutar el diagnóstico de WinFsp:

```powershell
& "C:\Program Files (x86)\WinFsp\bin\diag.bat"
```

En PowerShell una ruta entre comillas sólo es una cadena; para ejecutarla hace falta el operador `&`. La sección *FILE SYSTEM FILTERS* necesita PowerShell como administrador (si no, `0x80070005 Acceso denegado`).

En la salida, lo importante es que existan las claves `HKLM\SOFTWARE\WinFsp\Services\sshfs.kr` (con `Credentials = 0` → usa clave) y que `WinFsp.Np` esté en `NetworkProvider\Order`.

## Entro por SSH pero `ls` no muestra nada

Es BusyBox en un home vacío. `cd /mnt/DroboFS/Shares && ls`. Ver [02](02-acceso-ssh-al-drobo.md).

## Pide contraseña aunque he añadido la clave

Permisos. `sshd` ignora `authorized_keys` si `~/.ssh` o el fichero son escribibles por otros o el propietario no es el usuario:

```sh
sudo chown -R <usuario> /mnt/DroboFS/home/<usuario>/.ssh
sudo chmod 700 /mnt/DroboFS/home/<usuario>/.ssh
sudo chmod 600 /mnt/DroboFS/home/<usuario>/.ssh/authorized_keys
```

`alta-clave.sh` ya lo hace. Para ver por qué rechaza: `ssh -vvv ...` en el cliente.

## La DroboApp no se instala

- ¿El `.tgz` está en la raíz de `DroboApps` y con el nombre exacto?
- ¿Se desmontó el share antes de reiniciar?
- Si tras reiniciar sigue el `.tgz` y no hay carpeta, mirar el log dentro de la carpeta de la app o en `/var/log`.

## La unidad aparece con una X roja tras arrancar

El portátil inició sesión antes de tener red. Abrirla suele reconectarla; para automatizarlo, `3-montar-unidad.ps1 -TareaReconexion`.

## El nombre de la unidad es larguísimo

`Proyectos (\\sshfs.kr\usuario@host!2222\mnt\DroboFS\Shares) (Z:)` → clic derecho → *Cambiar nombre*, o volver a ejecutar `3-montar-unidad.ps1`, que lo deja en `Proyectos`.
