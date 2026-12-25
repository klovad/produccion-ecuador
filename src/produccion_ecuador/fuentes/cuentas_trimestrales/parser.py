"""Lectores del boletín de cuentas nacionales trimestrales (tres archivos).

Los archivos vienen en miles de USD; se devuelven en millones. No se leen los índices, los
precios, las variaciones ni las contribuciones: salen de los niveles.
"""

from decimal import Decimal
from pathlib import Path

from produccion_ecuador.nucleo import cuadro as q

A_MILLONES = Decimal("0.001")
LISTA = "CN_TRIMESTRAL_20"
N_INDUSTRIAS = 20

# hoja → (medida, ajuste)
HOJAS_VAB = {
    "Of_Corr_brut_agr": ("NOMINAL", "BRUTO"),
    "Of_Corr_ajus_agr": ("NOMINAL", "AJUSTADO"),
    "Of_Cad_brut_agr": ("REAL_2018", "BRUTO"),
    "Of_Cad_ajus_agr": ("REAL_2018", "AJUSTADO"),
}
HOJAS_PETROLERO = {h.replace("_agr", "_pet"): v for h, v in HOJAS_VAB.items()}
HOJAS_GASTO = {
    "Dem_Corr_bru": ("NOMINAL", "BRUTO"),
    "Dem_Corr_ajus": ("NOMINAL", "AJUSTADO"),
    "Dem_Cad_bru": ("REAL_2018", "BRUTO"),
    "Dem_Cad_ajus": ("REAL_2018", "AJUSTADO"),
}

TOTALES = {
    "VAB TOTAL": "VAB",
    "Otros Elementos del PIB": "OTROS_ELEMENTOS_PIB",
    "PIB": "PIB",
}
PETROLERO = {
    "Valor Agregado Petrolero": "VAB_PETROLERO",
    "Valor Agregado no Petrolero": "VAB_NO_PETROLERO",
    "Otros Elementos del PIB": "OTROS_ELEMENTOS_PIB",
    "PIB": "PIB",
}
GASTO_REAL = {
    "PIB": "PIB",
    "Gasto de Consumo final Hogares (*)": "CONSUMO_HOGARES_ISFLSH",
    "Gasto de Consumo final Gobierno General": "CONSUMO_GOBIERNO",
    "FBKF": "FBKF",
    "Exportaciones de bienes y servicios (FOB)": "EXPORTACIONES",
    "Importaciones de bienes y servicios (FOB)": "IMPORTACIONES",
}
GASTO_NOMINAL = GASTO_REAL | {"Variación de existencias": "VARIACION_EXISTENCIAS"}
# Sumas de las demás columnas: se comprueba que estén, no se guardan.
SUMAS = {"Oferta final", "Demanda interna", "Utilización final"}


def _leer(ruta: Path, hojas: dict, esquina: str, columnas) -> list[q.Cifra]:
    """`columnas(nombres, medida, donde)` → [(clasificación, código) o None] por columna."""
    out = []
    ultimo = None
    for hoja, filas in q.abrir_hojas(ruta, hojas).items():
        medida, ajuste = hojas[hoja]
        donde = f"{ruta.name}/{hoja}"
        nombres, datos = q.tabla(filas, esquina, q.trimestre, donde)
        destinos = columnas(nombres, medida, donde)
        periodos = [p for p, _ in datos]
        if ultimo is not None and periodos != ultimo:
            raise q.FormatoInesperado(f"{donde}: no trae los trimestres de las otras")
        ultimo = periodos
        for periodo, valores in datos:
            for nombre, destino, valor in zip(nombres, destinos, valores, strict=True):
                if destino is None:
                    continue
                v = q.numero(valor, f"{donde} {periodo.fin} {nombre}", A_MILLONES)
                out.append(q.Cifra(periodo, *destino, nombre, medida, ajuste, v))
    return out


def _industrias(nombres: list[str], medida: str, donde: str):
    if len(nombres) != N_INDUSTRIAS + 3 or nombres[N_INDUSTRIAS:] != list(TOTALES):
        raise q.FormatoInesperado(f"{donde}: encabezado {nombres}")
    # El BCE no publica código: es el orden de la columna. CN_D1 compara el nombre.
    return [(LISTA, f"{i:02d}") for i in range(1, N_INDUSTRIAS + 1)] + [
        ("CONCEPTO", c) for c in TOTALES.values()
    ]


def _gasto(nombres: list[str], medida: str, donde: str):
    nominal = medida == "NOMINAL"
    esperados = GASTO_NOMINAL if nominal else GASTO_REAL
    if sorted(nombres) != sorted([*esperados, *(SUMAS if nominal else ())]):
        raise q.FormatoInesperado(f"{donde}: encabezado {nombres}")
    return [("CONCEPTO", esperados[n]) if n in esperados else None for n in nombres]


def _petrolero(nombres: list[str], medida: str, donde: str):
    if nombres != list(PETROLERO):
        raise q.FormatoInesperado(f"{donde}: encabezado {nombres}")
    return [("CONCEPTO", c) for c in PETROLERO.values()]


def leer_vab(ruta: Path) -> list[q.Cifra]:
    return _leer(ruta, HOJAS_VAB, "Industrias", _industrias)


def leer_gasto(ruta: Path) -> list[q.Cifra]:
    return _leer(ruta, HOJAS_GASTO, "Variables", _gasto)


def leer_petrolero(ruta: Path) -> list[q.Cifra]:
    return _leer(ruta, HOJAS_PETROLERO, "Industrias", _petrolero)
