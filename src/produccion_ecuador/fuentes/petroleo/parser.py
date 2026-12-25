"""Lector de `SerieCifrasPetroleras.xlsx`: una hoja, una fila por serie y una columna por mes.

Las filas se reconocen por su posición y su nombre (`cuadro.FILAS`): si el BCE agrega, quita
o renombra una, la carga se detiene.
"""

import calendar
import re
from datetime import date
from decimal import Decimal
from pathlib import Path

from produccion_ecuador.fuentes.petroleo.cuadro import FILAS
from produccion_ecuador.nucleo import cuadro as q

HOJA = "Petróleo"
TOLERANCIA = Decimal("0.01")  # entre las dos veces que el cuadro trae una serie


def etiqueta(valor) -> str:
    """'EP Petroecuador (2)' → 'EP Petroecuador': sin viñeta ni llamadas a notas al pie."""
    texto = re.sub(r"\s*(\(\d+\)|\*)+$", "", q.limpio(valor))
    return texto.lstrip("- ").strip()


def _meses(filas: list[tuple], donde: str) -> tuple[int, list[date]]:
    """El año solo está en enero y algún mes lleva una llamada a nota ('sep**')."""
    i = next((k for k, f in enumerate(filas) if etiqueta(f[2]) == "ene"), None)
    if not i:
        raise q.FormatoInesperado(f"{donde}: no hay fila de meses")
    out: list[date] = []
    anio = None
    for a, m in zip(filas[i - 1][2:], filas[i][2:]):
        if m is None:
            break
        anio = q.limpio(a) or anio
        n = len(out) % 12
        if etiqueta(m) != q.MESES[n] or (
            out and int(anio) != out[0].year + len(out) // 12
        ):
            raise q.FormatoInesperado(f"{donde}: encabezado {anio} {m!r}")
        out.append(date(int(anio), n + 1, calendar.monthrange(int(anio), n + 1)[1]))
    return i, out


def leer(ruta: Path) -> list[tuple[date, str, Decimal]]:
    """[(fin de mes, código de serie, valor)]. En un precio, 0 o '-' significa que no hubo
    exportación: se omite. En un volumen, '-' es 0."""
    donde = f"{ruta.name}/{HOJA}"
    filas = q.abrir_hojas(ruta, [HOJA])[HOJA]
    i, meses = _meses(filas, donde)
    cuerpo = []
    for f in filas[i + 1 :]:
        if q.limpio(f[1]).startswith("Fuente"):
            break
        if q.limpio(f[1]):
            cuerpo.append(f)
    nombres = [etiqueta(f[1]) for f in cuerpo]
    esperados = [e for e, _ in FILAS]
    if nombres != esperados:
        distintas = [(e, n) for e, n in zip(esperados, nombres) if e != n][:1]
        raise q.FormatoInesperado(
            f"{donde}: {len(nombres)} filas de {len(esperados)}; primera distinta {distintas}"
        )
    series: dict[str, list[Decimal]] = {}
    for f, (nombre, destino) in zip(cuerpo, FILAS):
        if destino is None:
            continue
        valores = [
            Decimal(0) if q.limpio(v) == "-" else q.numero(v, f"{donde} {nombre} {m}")
            for v, m in zip(f[2:], meses, strict=False)
        ]
        if destino.startswith("="):
            pares = zip(series[destino[1:]], valores, strict=True)
            if any(abs(a - b) > TOLERANCIA for a, b in pares):
                raise q.FormatoInesperado(
                    f"{donde}: {nombre!r} difiere de {destino[1:]}"
                )
        else:
            series[destino] = valores
    return [
        (m, codigo, v)
        for codigo, valores in series.items()
        for m, v in zip(meses, valores, strict=True)
        if v or not codigo.startswith("PRECIO_")
    ]
