# 01 · Contexto

## El aparato

En el estudio había un **Drobo FS**: un NAS de 5 bahías con su propio sistema de protección de datos (*BeyondRAID*) y un Linux embebido (ARM + BusyBox) por debajo. Se usaba como "nube local" para compartir proyectos, pero llevaba tiempo apagado o sin usar:

- **Drobo** dejó de existir como empresa (la matriz, StorageCraft/Drobo, entró en quiebra en 2023). No hay firmware nuevo, ni soporte, ni descargas oficiales: la web y el portal de DroboApps ya no responden.
- El acceso original era por **SMB1** desde Windows, protocolo que Windows 10/11 trae desactivado por seguridad.
- Nadie recordaba usuarios, contraseñas ni cómo se conectaba.

En resumen: varios TB de discos en buen estado, funcionando, y completamente inútiles.

## Objetivo

1. Que cada persona tuviera la carpeta del estudio **como una unidad más del Explorador de Windows**, sin programas que aprender.
2. Que se conectara **sola al iniciar sesión**, en la oficina y fuera.
3. Que fuera **seguro** aunque el aparato no reciba parches: nada de SMB1 expuesto, nada de contraseñas débiles a Internet.
4. Recuperar **capacidad** útil, que la configuración de protección se estaba comiendo.

## Punto de partida

| Elemento | Estado |
|---|---|
| Hardware | Encendido, discos sanos, IP fija en la LAN (`192.168.1.2` en los ejemplos) |
| Gestión | Drobo Dashboard (aplicación de escritorio) con usuario administrador |
| Shares | `Proyectos`, `Public`, `DroboApps` |
| Acceso shell | Ninguno |
| Clientes | Portátiles Windows 11 |

## Enfoque

Tratarlo como lo que es: **un Linux pequeño con discos**. Si consigo una shell y un servidor SSH con SFTP, el resto (usuarios, claves, permisos, acceso remoto) es administración Linux estándar, y en Windows existe [SSHFS-Win](https://github.com/winfsp/sshfs-win) para montar SFTP como unidad de red. Eso evita depender de cualquier software de Drobo más allá del Dashboard.

Siguiente: [02 · Acceso SSH al Drobo](02-acceso-ssh-al-drobo.md)
