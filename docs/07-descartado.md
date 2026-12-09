# 07 · Lo que descarté

Probé varias vías antes de quedarme con SSH + SSHFS. Lo dejo escrito porque explica la decisión final.

## ownCloud como DroboApp

**Idea:** instalar ownCloud en el Drobo y mapear su WebDAV (`/owncloud/remote.php/dav/files/<usuario>/`) como unidad de red, que Windows soporta de serie.

**Qué pasó:** el paquete se instalaba, pero el servicio web no llegaba a responder en la IP del Drobo. Además:

- Es una versión de ownCloud de hace muchos años, con PHP y Apache igual de antiguos, en un aparato sin parches. Exponerlo a Internet era añadir superficie de ataque.
- Exige base de datos, certificados TLS válidos y `trusted_domains`; mucho mantenimiento para un estudio de 5 personas.
- El cliente WebDAV de Windows tiene límites de tamaño de fichero y problemas conocidos con certificados autofirmados.

## WebDAV/SabreDAV

Mismo planteamiento con un servidor WebDAV ligero. La app no estaba disponible entre los paquetes que pude recuperar para este modelo.

## SMB1

Es lo que el Drobo FS habla de fábrica. Funciona en la LAN activando el cliente SMB1 en Windows, pero:

- Obliga a reactivar en cada portátil un protocolo que Microsoft desactiva por seguridad.
- No sirve para acceso remoto: abrir SMB a Internet no es una opción.

## Por qué SSH + SSHFS

- **Un solo servicio** expuesto, cifrado y con autenticación por clave.
- El Drobo sólo tiene que ejecutar `sshd` + `sftp-server`: poco código, poca memoria.
- En Windows es una **unidad de red normal**: los usuarios no aprenden nada nuevo.
- Altas y bajas son una línea en `authorized_keys`.
- Funciona igual dentro y fuera de la oficina.
