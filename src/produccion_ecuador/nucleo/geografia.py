"""Resuelve el cantón que nombra el BCE a su código INEC vigente.

Se busca por provincia y nombre, no por código: en los archivos por ramas de 2018 a 2022 el
BCE numera mal cuatro cantones de Napo (Archidona viene como 1502 y es 1503), y cruzar por
código daría sus cifras a otro cantón. Los nombres están en `ref.alias_geografia`, que
también cubre los cantones que cambiaron de provincia (Salinas en Guayas → Santa Elena).
"""

import psycopg
from nucleo_ecuador.texto import normalizar_nombre


class CantonSinResolver(ValueError):
    pass


def alias_cantones(conn: psycopg.Connection) -> dict[tuple[str, str], str]:
    """(código de provincia, nombre normalizado) → código INEC del cantón."""
    filas = conn.execute(
        "SELECT contexto_inec, nombre_norm, codigo_inec FROM ref.alias_geografia"
        " WHERE tipo = 'CANTON'"
    )
    return {(p.strip(), n): c.strip() for p, n, c in filas}


def resolver(alias: dict[tuple[str, str], str], codigo: str, nombre: str) -> str:
    """`codigo` es el que trae el archivo; solo se usan sus dos dígitos de provincia."""
    try:
        return alias[(codigo[:2], normalizar_nombre(nombre))]
    except KeyError:
        raise CantonSinResolver(
            f"cantón {nombre!r} ({codigo}) no está en ref.alias_geografia"
        ) from None
