"""Lectores de las cuentas regionales del BCE: VAB por provincia y cantón.

- Boletín (`Boletin_retropolacion_regionales_2007_<año>`): total por provincia y cantón, en
  millones de USD.
- Por ramas (`corrientes_<año>`): 14 ramas por cantón, un año por archivo, en miles de USD.
"""

import re
from dataclasses import dataclass
from decimal import Decimal
from pathlib import Path

from produccion_ecuador.nucleo import cuadro as q

A_MILLONES = Decimal("0.001")
N_RAMAS = 14
SECCIONES = ["A", "B", "C", "D-E", "F", "G", "H-J", "I", "K", "L-M-N", "O", "P", "Q",
             "R-S-T-U"]  # fmt: skip
LLAVES = ["CÓDIGO PROVINCIA", "PROVINCIA", "CÓDIGO CANTÓN", "CANTÓN"]
TOTAL = "TOTAL"


@dataclass(frozen=True)
class Valor:
    periodo: q.Periodo
    nivel: str  # PROVINCIA o CANTON
    codigo: str  # tal como viene en el archivo
    nombre: str
    rama: str  # TOTAL o 01-14
    etiqueta_rama: str
    valor: Decimal


def _encabezado(filas: list[tuple], primera: str, donde: str) -> tuple[int, list[str]]:
    i = next((k for k, f in enumerate(filas) if q.limpio(f[0]) == primera), None)
    if i is None:
        raise q.FormatoInesperado(f"{donde}: no hay encabezado {primera!r}")
    nombres = [q.limpio(c) for c in filas[i]]
    while not nombres[-1]:
        nombres.pop()
    return i, nombres


def _territorios(filas: list[tuple], digitos: int, columna: int, donde: str) -> list[tuple]:  # fmt: skip
    """Filas cuyo código tiene `digitos` cifras; un código repetido es un error."""
    out = [f for f in filas if re.fullmatch(rf"\d{{{digitos}}}", q.limpio(f[columna]))]
    codigos = [q.limpio(f[columna]) for f in out]
    if not out or len(codigos) != len(set(codigos)):
        raise q.FormatoInesperado(f"{donde}: códigos vacíos o repetidos")
    return out


def leer_boletin(ruta: Path) -> list[Valor]:
    """El 0 del total significa que el cantón o la provincia no existía ese año: se omite."""
    out = []
    hojas = q.abrir_hojas(ruta, ["VAB provincial", "VAB cantonal"])
    for hoja, nivel, llaves, digitos in (
        ("VAB provincial", "PROVINCIA", ["COD.", "Provincia"], 2),
        ("VAB cantonal", "CANTON", LLAVES, 4),
    ):
        donde = f"{ruta.name}/{hoja}"
        i, nombres = _encabezado(hojas[hoja], llaves[0], donde)
        n = len(llaves)
        periodos = [q.anio(x) for x in nombres[n:]]
        if nombres[:n] != llaves or not periodos or None in periodos:
            raise q.FormatoInesperado(f"{donde}: encabezado {nombres}")
        for f in _territorios(hojas[hoja][i + 1 :], digitos, n - 2, donde):
            codigo, nombre = q.limpio(f[n - 2]), q.limpio(f[n - 1])
            for periodo, celda in zip(periodos, f[n:]):
                v = q.numero(celda, f"{donde} {codigo} {periodo.fin.year}")
                if v:
                    out.append(Valor(periodo, nivel, codigo, nombre, TOTAL, TOTAL, v))
    return out


def leer_ramas(ruta: Path) -> list[Valor]:
    """El año y la marca de provisional salen del nombre: `corrientes_2024_cant_p.xlsx`.
    Aquí un 0 sí es un dato: el cantón no tiene esa rama."""
    m = re.fullmatch(r"corrientes_(\d{4})(?:_cant_)?([dp])\.xlsx", ruta.name)
    if not m:
        raise q.FormatoInesperado(f"nombre de archivo {ruta.name}")
    periodo = q.anio(m[1] + (" (p)" if m[2] == "p" else ""))
    # El nombre de la hoja cambia de mayúsculas entre años.
    hoja = next(
        (h for h in q.nombres_hojas(ruta) if h.lower() == "vab cantonal por secciones ciiu"),
        None,
    )  # fmt: skip
    if hoja is None:
        raise q.FormatoInesperado(f"{ruta.name}: no hay hoja por secciones CIIU")
    donde = f"{ruta.name}/{hoja}"
    filas = q.abrir_hojas(ruta, [hoja])[hoja]
    i, nombres = _encabezado(filas, LLAVES[0], donde)
    ramas = nombres[4:-1]
    secciones = [q.limpio(c) for c in filas[i - 2][4 : 4 + N_RAMAS]]
    if (
        nombres[:4] != LLAVES
        or nombres[-1] != "ECONOMÍA TOTAL"
        or len(ramas) != N_RAMAS
        or secciones != SECCIONES
    ):
        raise q.FormatoInesperado(f"{donde}: encabezado {nombres} {secciones}")
    destinos = [(f"{k:02d}", n) for k, n in enumerate(ramas, 1)] + [(TOTAL, TOTAL)]
    out = []
    for f in _territorios(filas[i + 1 :], 4, 2, donde):
        codigo, nombre = q.limpio(f[2]), q.limpio(f[3])
        for (rama, etiqueta), celda in zip(destinos, f[4:]):
            v = q.numero(celda, f"{donde} {codigo} {etiqueta}", A_MILLONES)
            out.append(Valor(periodo, "CANTON", codigo, nombre, rama, etiqueta, v))
    return out
