# Parámetros de la instalación. Copiar a drobo.config.ps1 (ignorado por git) y rellenar.

$DroboConfig = @{
    # Usuario de esta persona en el Drobo (creado en Drobo Dashboard)
    Usuario      = 'NOMBRE_USUARIO'

    # Dirección pública del estudio (IP o nombre DDNS). Dentro de la oficina, sin NAT loopback,
    # puede usarse la IP local del Drobo con Puerto = 22.
    Host         = 'IP_PUBLICA_O_DDNS'

    # Puerto externo reenviado por el router al 22 del Drobo
    Puerto       = 2222

    # Ruta absoluta del share en el Drobo (prefijo sshfs.kr => relativa a /)
    Ruta         = '/mnt/DroboFS/Shares/Proyectos'

    # Letra y nombre visible de la unidad en el Explorador
    Letra        = 'Z'
    Nombre       = 'Proyectos'
}
