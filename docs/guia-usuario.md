# Conectarse al Drobo — guía para el estudio

Cuando termines tendrás en *Este equipo* una unidad **Proyectos (Z:)** que se conecta sola cada vez que enciendes el portátil, en el estudio o en casa. Se usa como cualquier carpeta.

Sólo hay que hacerlo **una vez por portátil**. Tarda unos 10 minutos.

---

## Paso 1 · Instalar dos programas

Descarga e instala, en este orden, aceptando todo por defecto:

1. **WinFsp** → <https://github.com/winfsp/winfsp/releases> (el fichero `.msi`)
2. **SSHFS-Win** → <https://github.com/winfsp/sshfs-win/releases> (el `.msi` que termina en `x64`)

## Paso 2 · Crear tu llave

Abre **PowerShell** (botón Inicio → escribe *PowerShell*) y pega esto cambiando `TUNOMBRE`:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.ssh" | Out-Null
ssh-keygen -t ed25519 -C "TUNOMBRE-drobo" -f "$env:USERPROFILE\.ssh\id_rsa"
```

Cuando pregunte por la *passphrase*, pulsa **Enter dos veces** (sin escribir nada).

Esto crea dos ficheros en `C:\Users\<tú>\.ssh\`:

- `id_rsa` → **tu llave privada. No se envía a nadie.**
- `id_rsa.pub` → la parte pública. **Envíasela a Gonzalo.**

> Sí, se llama `id_rsa` aunque sea de otro tipo: es el nombre que busca el programa de la unidad.

## Paso 3 · Esperar el OK

Gonzalo añade tu llave al Drobo y te avisa. Para comprobar que funciona, en PowerShell (cambia `TUUSUARIO` y `DIRECCION`):

```powershell
ssh -p 2222 TUUSUARIO@DIRECCION
```

Si entra sin pedir contraseña, todo bien. Escribe `exit` para salir.

## Paso 4 · Añadir la unidad

1. Abre el **Explorador de archivos** → clic derecho en **Este equipo** → **Conectar unidad de red**.
2. **Unidad:** `Z:`
3. **Carpeta:** (cambia `TUUSUARIO` y `DIRECCION`)

   ```
   \\sshfs.kr\TUUSUARIO@DIRECCION!2222\mnt\DroboFS\Shares\Proyectos
   ```

4. Marca **Conectar de nuevo al iniciar sesión** → **Finalizar**.
5. Opcional: clic derecho sobre la unidad → **Cambiar nombre** → `Proyectos`.

Listo.

---

## Si algo no va

- **La unidad sale con una X roja:** haz doble clic sobre ella; se reconecta en cuanto hay Internet.
- **"No se encuentra el nombre de red":** revisa que la carpeta del paso 4 está escrita exactamente igual (el `!` antes de `2222` es importante) y avisa a Gonzalo.
- **Has cambiado de portátil o lo has perdido:** avisa para retirar la llave antigua.

Los archivos están en el Drobo del estudio, no en la nube de nadie. Si se borra algo en `Z:`, se borra en el Drobo para todos.
