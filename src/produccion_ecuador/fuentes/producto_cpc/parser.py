"""Lector de `correlacionador_productos.xlsx`: CPC 2.0 ↔ producto, industria y clase CIIU."""

import re
from dataclasses import dataclass
from pathlib import Path

from produccion_ecuador.nucleo import cuadro as q

HOJA = "Clasificador CAB Móvil"
COLUMNAS = {
    "ciiu": "CIIU4_ 4D",
    "cpc": "CPC2_9D",
    "cpc_nombre": "DESCRIPCION_CPC2_9D",
    "codigo_industria": "CÓDIGO DE INDUSTRIA ECUATORIANO_CIE",
    "industria": "DESCRIPCIÓN DE CIE",
    "codigo_producto": "CPE Publicación",
    "producto": "CPE Publicación Descripción",
}


@dataclass(frozen=True)
class Correspondencia:
    ciiu: str  # clase de 4 dígitos; vacío si la fuente no la trae
    cpc: str
    cpc_nombre: str
    codigo_industria: str
    industria: str
    codigo_producto: str
    producto: str


def leer(ruta: Path) -> list[Correspondencia]:
    filas = [[q.limpio(c) for c in f] for f in q.abrir_hojas(ruta, [HOJA])[HOJA]]
    inicio = next((i for i, f in enumerate(filas) if COLUMNAS["cpc"] in f), None)
    if inicio is None:
        raise q.FormatoInesperado(f"{ruta.name}: no hay encabezado {COLUMNAS['cpc']}")
    encabezado = filas[inicio]
    if faltan := [c for c in COLUMNAS.values() if encabezado.count(c) != 1]:
        raise q.FormatoInesperado(f"{ruta.name}: columnas {faltan}")
    posicion = {campo: encabezado.index(c) for campo, c in COLUMNAS.items()}

    vistas: dict[tuple, Correspondencia] = {}
    for n, f in enumerate(filas[inicio + 1 :], inicio + 2):
        if not any(f):
            continue
        c = Correspondencia(**{campo: f[k] for campo, k in posicion.items()})
        # El SIFMI es un cálculo contable, sin CPC: la fuente lo trae con código 0.
        if c.cpc == "0":
            continue
        if (
            not re.fullmatch(r"\d{9}", c.cpc)
            or not re.fullmatch(r"([A-U]\d{4})?", c.ciiu)
            or not all((c.cpc_nombre, c.industria, c.producto))
        ):
            raise q.FormatoInesperado(f"{ruta.name}, fila {n}: {c}")
        llave = (c.cpc, c.codigo_industria, c.codigo_producto)
        # La fuente repite algunas filas idénticas.
        if vistas.setdefault(llave, c) != c:
            raise q.FormatoInesperado(f"{ruta.name}, fila {n}: {llave} con otros datos")
    if not vistas:
        raise q.FormatoInesperado(f"{ruta.name}: sin filas")
    return list(vistas.values())
