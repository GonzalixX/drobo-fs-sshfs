# 03 · Almacenamiento y redundancia

## BeyondRAID en dos líneas

Drobo no usa RAID clásico: reparte los datos entre discos de distinto tamaño y reserva espacio para sobrevivir a fallos de disco. Ofrece dos niveles:

| Modo | Sobrevive a | Espacio reservado para protección |
|---|---|---|
| **Single Disk Redundancy** (por defecto) | 1 disco caído | ≈ el disco más grande |
| **Dual Disk Redundancy** | 2 discos caídos a la vez | ≈ los dos discos más grandes |

El aparato estaba en **Dual Disk Redundancy**: con 5 bahías, eso deja una parte muy grande de la capacidad bruta inutilizada para un uso que es de oficina pequeña.

## El cambio

Desde **Drobo Dashboard → Capacidad / Ajustes del volumen**, desmarcar *Dual Disk Redundancy*. El Drobo reorganiza los datos en segundo plano (puede tardar horas; las luces parpadean en verde/ámbar mientras tanto) y al terminar la capacidad libre aumenta.

Reglas que seguí:

- **Copia de lo importante antes** de cambiar el nivel de protección.
- **No apagar ni sacar discos** mientras el Drobo está redistribuyendo.
- Comprobar en Dashboard que todas las bahías están en verde antes de dar el trabajo por terminado.

## Riesgo asumido

Con redundancia simple, si falla un disco el Drobo sigue funcionando, pero hasta que se reconstruye con un disco nuevo **un segundo fallo pierde datos**. Para un estudio pequeño es un intercambio razonable siempre que:

- Haya una **copia de seguridad externa** de lo crítico (la redundancia no es un backup: no protege de borrados, ransomware ni de que el propio Drobo muera).
- Alguien mire el Dashboard o las luces de vez en cuando y cambie un disco en ámbar/rojo cuanto antes.

Comprobación rápida desde la shell:

```sh
df -h /mnt/DroboFS
```

Siguiente: [04 · Usuarios y claves](04-usuarios-y-claves.md)
