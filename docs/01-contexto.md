# 01 · Contexto

## El aparato

En el estudio había un **Drobo FS**: un NAS de 5 bahías con su propio sistema de protección de datos (*BeyondRAID*) y un Linux embebido (ARM + BusyBox) por debajo. Se usaba como "nube local" para compartir proyectos, pero llevaba tiempo sin usarse.

### Ficha del Drobo FS

| | |
|---|---|
| Fabricante | Data Robotics, Inc. (renombrada Drobo, Inc. en 2011) |
| Modelo | Drobo FS · `DRDS2A21` |
| Lanzamiento | 6 de abril de 2010 · 699 $ sin discos |
| Bahías | 5 × SATA 3,5" |
| Red | 1 × Gigabit Ethernet |
| Protocolos de fábrica | CIFS/SMB y AFP |
| Usuarios | hasta 10 |
| Protección | BeyondRAID, redundancia simple o doble (se cambia con un clic) |
| Capacidad máxima | 16 TB (discos de hasta 4 TB; volumen máximo de 16 TB) |
| Plataforma | SoC ARM de Marvell con Linux (BusyBox); ampliable con *DroboApps* |

### Una empresa que ya no existe

| Fecha | Hecho |
|---|---|
| 2005 | Se funda Data Robotics en California |
| 2011 | Pasa a llamarse Drobo, Inc. |
| 2013–2015 | Se fusiona con Connected Data y vuelve a separarse como Drobo, Inc. |
| Agosto de 2018 | La compra **StorCentric** (también dueña de Nexsan y Retrospect) |
| 2020–2021 | Sin existencias de ningún modelo |
| Junio de 2022 | StorCentric se acoge al **Capítulo 11** (concurso de acreedores con reorganización) |
| 27 de enero de 2023 | Fin del soporte y de la venta de productos |
| Abril de 2023 | Sin comprador, el caso pasa al **Capítulo 7**: liquidación |
| Febrero de 2024 | Cae la web de Drobo, con su base de conocimiento y descargas |

Consecuencias prácticas:

- No hay firmware nuevo, ni soporte, ni descargas oficiales: la web y el portal de DroboApps ya no existen. Lo que queda son copias comunitarias y Wayback Machine.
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

## Fuentes

- [Drobo — Wikipedia](https://en.wikipedia.org/wiki/Drobo): historia corporativa y tabla de modelos (número de modelo, fecha, capacidades).
- [Drobo FS 5-Bay NAS Released — StorageReview (2010)](https://www.storagereview.com/news/drobo-fs-5-bay-nas-released): lanzamiento, precio, BeyondRAID, protocolos y DroboApps.
- [StorCentric shifts to Chapter 7 bankruptcy — AppleInsider (2023)](https://appleinsider.com/articles/23/05/15/drobo-parent-company-storcentric-shifts-to-chapter-7-bankruptcy)
- [StorCentric and Drobo in Chapter 7 — TidBITS (2023)](https://tidbits.com/2023/05/16/storcentric-and-drobo-in-chapter-7-start-looking-for-drobo-and-retrospect-replacements/)

Siguiente: [02 · Acceso SSH al Drobo](02-acceso-ssh-al-drobo.md)
