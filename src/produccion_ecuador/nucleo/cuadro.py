"""Lectura de los cuadros de cuentas nacionales del BCE (Excel).

Forma común: una fila de encabezado con los nombres, una fila por periodo y notas al pie.
La lectura es estricta: un encabezado, un periodo o una celda que no se espera detiene la
carga en lugar de adivinar.
"""

from __future__ import annotations

import calendar
import re
from collections.abc import Callable, Iterable
from dataclasses import dataclass
from datetime import date
from decimal import Decimal
from pathlib import Path

import openpyxl

TRIMESTRES = {"I": 3, "II": 6, "III": 9, "IV": 12}
MESES = ("ene", "feb", "mar", "abr", "may", "jun",
         "jul", "ago", "sep", "oct", "nov", "dic")  # fmt: skip
PRECISION = Decimal("1e-10")  # la de las columnas NUMERIC(_, 10)


class FormatoInesperado(ValueError):
    pass


@dataclass(frozen=True)
class Periodo:
    fin: date
    provisional: bool = False


@dataclass(frozen=True)
class Cifra:
    """Un valor de un cuadro. `clasificacion` es CONCEPTO o la lista de industrias."""

    periodo: Periodo
    clasificacion: str
    codigo: str
    etiqueta: str
    medida: str
    ajuste: str
    valor: Decimal


def limpio(valor) -> str:
    return "" if valor is None else " ".join(str(valor).split())


def trimestre(texto: str) -> Periodo | None:
    """'2026.III' → 2026-09-30."""
    if not (m := re.fullmatch(r"(\d{4})\.(I|II|III|IV)", texto)):
        return None
    anio, mes = int(m[1]), TRIMESTRES[m[2]]
    return Periodo(date(anio, mes, calendar.monthrange(anio, mes)[1]))


def mes(texto: str) -> Periodo | None:
    """'2026.oct' → 2026-10-31."""
    m = re.fullmatch(r"(\d{4})\.([a-z]{3})", texto)
    if not m or m[2] not in MESES:
        return None
    anio, n = int(m[1]), MESES.index(m[2]) + 1
    return Periodo(date(anio, n, calendar.monthrange(anio, n)[1]))


def anio(texto: str) -> Periodo | None:
    """'2023' → 2023-12-31; '2024 (p)' → lo mismo, marcado como provisional."""
    if not (m := re.fullmatch(r"(\d{4})( \(p\))?", texto)):
        return None
    return Periodo(date(int(m[1]), 12, 31), provisional=bool(m[2]))


def numero(valor, donde: str, escala: Decimal = Decimal(1)) -> Decimal:
    if isinstance(valor, bool) or not isinstance(valor, (int, float)):
        raise FormatoInesperado(f"{donde}: se esperaba un número y hay {valor!r}")
    return (Decimal(repr(valor)) * escala).quantize(PRECISION)


def nombres_hojas(ruta: Path) -> list[str]:
    libro = openpyxl.load_workbook(ruta, read_only=True)
    try:
        return libro.sheetnames
    finally:
        libro.close()


def abrir_hojas(ruta: Path, hojas: Iterable[str]) -> dict[str, list[tuple]]:
    libro = openpyxl.load_workbook(ruta, data_only=True, read_only=True)
    try:
        if faltan := [h for h in hojas if h not in libro.sheetnames]:
            raise FormatoInesperado(f"{ruta.name}: faltan las hojas {faltan}")
        return {h: list(libro[h].iter_rows(values_only=True)) for h in hojas}
    finally:
        libro.close()


def tabla(filas: list[tuple], esquina: str, periodo: Callable[[str], Periodo | None],
          donde: str) -> tuple[list[str], list[tuple[Periodo, tuple]]]:  # fmt: skip
    """Devuelve (nombres de las columnas, [(periodo, valores)]) de un cuadro cuya fila de
    encabezado empieza con `esquina`. El cuadro termina en la primera nota al pie."""
    inicio = next(
        (i for i, f in enumerate(filas) if f and limpio(f[0]) == esquina), None
    )
    if inicio is None:
        raise FormatoInesperado(f"{donde}: no hay encabezado {esquina!r}")
    nombres = [limpio(c) for c in filas[inicio]]
    while nombres and not nombres[-1]:
        nombres.pop()
    datos = []
    for fila in filas[inicio + 1 :]:
        celda = limpio(fila[0]) if fila else ""
        if p := periodo(celda):
            datos.append((p, fila[1 : len(nombres)]))
        elif datos and celda:
            if not celda.startswith(("Nota", "Elaboración", "(")):
                raise FormatoInesperado(f"{donde}: periodo no reconocido {celda!r}")
            break
    fines = [p.fin for p, _ in datos]
    if not datos or fines != sorted(set(fines)):
        raise FormatoInesperado(f"{donde}: periodos vacíos, repetidos o desordenados")
    return nombres[1:], datos
