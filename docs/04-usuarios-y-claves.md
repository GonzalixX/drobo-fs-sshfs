# 04 · Usuarios y claves

## Modelo

- **Una cuenta por persona** en el Drobo (creada desde Drobo Dashboard, que crea el usuario Linux y su home en `/mnt/DroboFS/home/<usuario>`), con acceso al share `Proyectos`.
- **Una clave por portátil**. Si se pierde un portátil se borra su línea de `authorized_keys` y nada más cambia.
- Las contraseñas sólo se usan para la administración inicial; al final se desactivan en SSH ([06](06-acceso-remoto-y-seguridad.md)).

## 1. El usuario genera su clave (en su portátil)

```powershell
.\scripts\windows\2-generar-clave.ps1
```

Que equivale a:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.ssh" | Out-Null
ssh-keygen -t ed25519 -C "<nombre>-drobo" -f "$env:USERPROFILE\.ssh\id_rsa"
```

Dos detalles que no son obvios:

- **El fichero se llama `id_rsa` aunque la clave sea ed25519.** Los prefijos de clave de SSHFS-Win (`\\sshfs.k\` y `\\sshfs.kr\`) buscan exactamente `%USERPROFILE%\.ssh\id_rsa`. El nombre del fichero no tiene que ver con el algoritmo; OpenSSH lee el tipo del propio contenido.
- **Sin passphrase.** SSHFS-Win no puede pedirla al montar la unidad. La protección es la cuenta de Windows del portátil (y BitLocker, si está activo).

El usuario envía al administrador **sólo** el fichero `id_rsa.pub`. La privada no sale nunca del portátil.

## 2. El administrador autoriza la clave (en el Drobo)

La primera vez, copiar los scripts al Drobo (por ejemplo a tu home):

```powershell
scp -P 2222 scripts/drobo/*.sh <admin>@<IP_PUBLICA_O_DDNS>:~/
```

Y después, por cada clave:

```sh
sudo sh ~/alta-clave.sh <usuario> "ssh-ed25519 AAAA... nombre-drobo"
```

> Si `sudo` no está en el `PATH`, usar la ruta de la DroboApp: `/mnt/DroboFS/Shares/DroboApps/sudo/bin/sudo`.

El script crea `~/.ssh` si falta, añade la clave sin duplicarla y deja los permisos que OpenSSH exige (`700` en `.ssh`, `600` en `authorized_keys`, propietario el usuario). Si los permisos son más abiertos, `sshd` ignora el fichero en silencio y la conexión pide contraseña.

Alternativa sin script, desde el portátil del administrador mientras aún se permite contraseña:

```powershell
Get-Content .\id_rsa.pub | ssh <usuario>@192.168.1.2 "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys"
```

## 3. Probar

```powershell
ssh -p 2222 <usuario>@<IP_PUBLICA_O_DDNS>   # desde fuera
ssh <usuario>@192.168.1.2                    # desde la oficina
```

Si entra sin pedir contraseña, la clave funciona y ya se puede montar la unidad ([05](05-cliente-windows.md)).

## Baja de un portátil o persona

```sh
sudo sh ~/baja-clave.sh <usuario> <comentario-de-la-clave>
```

o editar `/mnt/DroboFS/home/<usuario>/.ssh/authorized_keys` y borrar la línea. Para una persona que se va, además se desactiva o elimina su usuario en Dashboard.

Siguiente: [05 · Cliente Windows](05-cliente-windows.md)
