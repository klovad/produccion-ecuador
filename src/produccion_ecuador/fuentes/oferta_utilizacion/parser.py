"""Lector de la tabla de oferta y utilización (`mcn_tou_2018_<año>.xlsx`), en miles de USD.

Una hoja de oferta (`Of_C18`) y una de utilización (`Dm_C18`) por año. Cada producto ocupa
tres filas: Total, 1 (nacional) y 2 (importado). No se leen las hojas a precios del año
anterior (`N-1`) ni los subtotales; estos últimos se usan para comprobar la lectura.
"""

import re
from dataclasses import dataclass
from decimal import Decimal
from pathlib import Path

from produccion_ecuador.nucleo import cuadro as q

A_MILLONES = Decimal("0.001")
N_INDUSTRIAS = 76
COMPONENTES = {"1": "NACIONAL", "2": "IMPORTADO"}
AJUSTES = {"Ajuste CIF/FOB": "AJUSTE_CIF_FOB", "Compras Directas": "COMPRAS_DIRECTAS"}

# Columnas que no son de una industria: posición → (encabezado, código de dim_flujo). El
# código es None en los subtotales.
FLUJOS_OFERTA = {
    1: ("Bienes (CIF)", "IMP_BIENES"),
    2: ("Servicios", "IMP_SERVICIOS"),
    3: ("Ajuste CIF / FOB", "IMP_AJUSTE"),
    4: ("Total", None),
    84: ("Total de las Industrias (pb)", None),
    85: ("Oferta total (pb)", None),
    86: ("Impuestos indirectos sobre productos", "IMPUESTOS_INDIRECTOS"),
    87: ("Subsidios sobre productos", "SUBSIDIOS"),
    88: ("Derechos arancelarios", "ARANCELES"),
    89: ("Impuesto al valor agregado (IVA)", "IVA"),
    90: ("Márgenes comerciales", "MARGENES"),
    91: ("Oferta total (pc)", None),
}
FLUJOS_UTILIZACION = {
    85: ("Total de las Industrias (pc)", None),
    87: ("Gasto de autoconsumo final de los hogares residentes (pc)", "CF_AUTOCONSUMO"),
    88: ("Gasto de consumo final de los hogares residentes (pc)", "CF_HOGARES"),
    89: ("Total (pc)", None),
    90: ("Gasto de Consumo Individual del Gobierno General", "CF_GOB_INDIVIDUAL"),
    91: ("Gasto de Consumo Colectivo del Gobierno General", "CF_GOB_COLECTIVO"),
    92: ("Total (pc)", None),
    93: ("Total gasto de consumo final de las Instituciones sin Fines de Lucro que sirven a los hogares (pc)", "CF_ISFLSH"),
    94: ("Formación bruta de capital fijo", "FBKF"),
    95: ("Variación de existencias", "EXISTENCIAS"),
    96: ("Total (pc)", None),
    97: ("Bienes (FOB)", "EXP_BIENES"),
    98: ("Servicios", "EXP_SERVICIOS"),
    99: ("Total (pc)", None),
    100: ("Utilización total (pc)", None),
}  # fmt: skip


@dataclass(frozen=True)
class Tabla:
    prefijo: str  # del código de flujo de las industrias
    producto: int  # columna del código de producto; siguen el nombre y el componente
    flujos: dict[int, tuple[str, str | None]]
    total: int  # columna del total de la fila

    @property
    def industrias(self) -> range:
        return range(self.producto + 3, self.producto + 3 + N_INDUSTRIAS)


TABLAS = {
    "Of": Tabla("PROD_", 5, FLUJOS_OFERTA, 91),
    "Dm": Tabla("CI_", 6, FLUJOS_UTILIZACION, 100),
}


@dataclass(frozen=True)
class Celda:
    periodo: q.Periodo
    flujo: str
    codigo_producto: str
    origen: str
    industria: str  # vacío si el flujo no es de una industria
    producto: str
    valor: Decimal  # millones de USD


def _columnas(filas: list[tuple], t: Tabla, donde: str) -> dict[int, tuple[str, str]]:
    """Posición → (código de flujo, industria) de las columnas que se cargan."""
    i = next((k for k, f in enumerate(filas) if q.limpio(f[t.producto]) == "CPE"), None)
    if not i:
        raise q.FormatoInesperado(f"{donde}: no hay encabezado CPE")
    codigos, nombres = filas[i - 1], [q.limpio(c) for c in filas[i]]
    out = {}
    for n, c in enumerate(t.industrias, 1):
        if q.limpio(codigos[c]) != f"{n:02d}" or not nombres[c]:
            raise q.FormatoInesperado(f"{donde}: industria {n:02d}, columna {c}")
        out[c] = (f"{t.prefijo}{n:02d}", nombres[c])
    for c, (nombre, codigo) in t.flujos.items():
        if nombres[c] != nombre:
            raise q.FormatoInesperado(f"{donde}: columna {c} es {nombres[c]!r}")
        if codigo:
            out[c] = (codigo, "")
    return out


def _leer_hoja(
    filas: list[tuple], t: Tabla, periodo: q.Periodo, donde: str
) -> list[Celda]:
    columnas = _columnas(filas, t, donde)
    cuerpo = [
        f for f in filas if q.limpio(f[t.producto + 2]) in ("Total", *COMPONENTES)
    ]  # fmt: skip
    if not cuerpo or len(cuerpo) % 3:
        raise q.FormatoInesperado(
            f"{donde}: {len(cuerpo)} filas; deben ser tres por producto"
        )
    *cuerpo, total, _, _ = cuerpo
    if q.limpio(total[t.producto + 1]).replace("_", " ") != "Total CPE":
        raise q.FormatoInesperado(f"{donde}: la última fila no es Total CPE")
    out: list[Celda] = []
    vistos = set()
    sumas = dict.fromkeys(columnas, Decimal(0))
    for k in range(0, len(cuerpo), 3):
        producto = q.limpio(cuerpo[k][t.producto + 1])
        codigo = q.limpio(cuerpo[k][t.producto]) or AJUSTES.get(producto)
        if not codigo or codigo in vistos:
            raise q.FormatoInesperado(f"{donde}: producto {codigo!r} {producto!r}")
        vistos.add(codigo)
        for f, componente in zip(
            cuerpo[k : k + 3], ("Total", *COMPONENTES), strict=True
        ):
            if (q.limpio(f[t.producto + 1]), q.limpio(f[t.producto + 2])) != (producto, componente):  # fmt: skip
                raise q.FormatoInesperado(f"{donde}: filas del producto {codigo}")
            if componente == "Total":
                continue
            valores = {
                c: q.numero(f[c], f"{donde} {codigo} columna {c}") for c in columnas
            }
            if sum(valores.values()) != q.numero(f[t.total], f"{donde} {codigo}"):
                raise q.FormatoInesperado(
                    f"{donde}: {codigo} {componente} no suma su total"
                )
            for c, v in valores.items():
                sumas[c] += v
                if v:
                    flujo, industria = columnas[c]
                    out.append(Celda(periodo, flujo, codigo, COMPONENTES[componente],
                                     industria, producto, v * A_MILLONES))  # fmt: skip
    for c, suma in sumas.items():
        if suma != q.numero(total[c], f"{donde} total, columna {c}"):
            raise q.FormatoInesperado(f"{donde}: la columna {c} no suma su total")
    return out


def leer(ruta: Path) -> list[Celda]:
    """Solo las celdas distintas de cero."""
    hojas = {}
    for h in q.nombres_hojas(ruta):
        if m := re.fullmatch(r"(Of|Dm)_C(\d\d)(p?)", h):
            hojas[h] = (TABLAS[m[1]], q.anio(f"20{m[2]}" + (" (p)" if m[3] else "")))
    periodos = [
        sorted(p.fin for t, p in hojas.values() if t is x) for x in TABLAS.values()
    ]
    if not periodos[0] or periodos[0] != periodos[1]:
        raise q.FormatoInesperado(f"{ruta.name}: hojas {sorted(hojas)}")
    datos = q.abrir_hojas(ruta, hojas)
    return [c for h, (t, p) in hojas.items() for c in _leer_hoja(datos[h], t, p, f"{ruta.name}/{h}")]  # fmt: skip
