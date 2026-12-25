"""Lectores de las cuentas nacionales anuales (dos archivos, en millones de USD).

- Serie histórica (`retropolacion_1965_<año>`): PIB por gasto y por 33 industrias.
- Cuadros del PIB (`bam_pib_2018_<año>`): PIB por gasto (separa las ISFLSH), por producción
  y por ingreso. Cada hoja repite el cuadro en porcentajes y en tasas: se lee solo el primero.
"""

import re
from decimal import Decimal
from pathlib import Path

from produccion_ecuador.nucleo import cuadro as q

LISTA = "CN_ANUAL_33"
N_INDUSTRIAS = 33
TOLERANCIA = Decimal("0.001")  # musd

GASTO = {
    "Gasto de consumo final del Gobierno General": "CONSUMO_GOBIERNO",
    "Gasto de Consumo Final de los Hogares": "CONSUMO_HOGARES_ISFLSH",
    "Formación Bruta de Capital": "FORMACION_BRUTA_CAPITAL",
    "Formación bruta de capital fijo": "FBKF",
    "Variación de las existencias": "VARIACION_EXISTENCIAS",
    "Exportaciones": "EXPORTACIONES",
    "Importaciones": "IMPORTACIONES",
    "Producto Interno Bruto": "PIB",
}
TOTALES = ["VAB", "OTROS_ELEMENTOS_PIB", "PIB"]

_VAB = {
    "= VALOR AGREGADO BRUTO": "VAB",
    "+ Otros Elementos del PIB": "OTROS_ELEMENTOS_PIB",
    "= PRODUCTO INTERNO BRUTO": "PIB",
}
CUADRO_GASTO = {
    "Gasto de Consumo Final de los Hogares": "CONSUMO_HOGARES",
    "+ Gasto de Consumo Final del Gobierno General": "CONSUMO_GOBIERNO",
    "+ Gasto de Consumo Final de las ISFLSH": "CONSUMO_ISFLSH",
    "+ Formación Bruta de Capital Fijo": "FBKF",
    "+ Variación de Existencias": "VARIACION_EXISTENCIAS",
    "+ Exportaciones": "EXPORTACIONES",
    "- Importaciones": "IMPORTACIONES",
    "= PRODUCTO INTERNO BRUTO": "PIB",
}
CUADRO_PRODUCCION = {
    "Producción": "PRODUCCION",
    "- Consumo Intermedio": "CONSUMO_INTERMEDIO",
} | _VAB
CUADRO_INGRESO = {
    "Remuneraciones": "REMUNERACIONES",
    "+ Otros impuestos sobre la producción": "OTROS_IMPUESTOS_PRODUCCION",
    "+ Excedente Bruto de Explotación": "EXCEDENTE_EXPLOTACION",
    "+ Ingreso Mixto": "INGRESO_MIXTO",
} | _VAB
CUADROS = {
    "PIB_Gasto_Corriente": ("NOMINAL", CUADRO_GASTO),
    "PIB_Gasto_CM": ("REAL_2018", CUADRO_GASTO),
    "PIB Producción_Corriente": ("NOMINAL", CUADRO_PRODUCCION),
    "PIB Producción_CM": ("REAL_2018", CUADRO_PRODUCCION),
    "PIB Ingreso_Corriente": ("NOMINAL", CUADRO_INGRESO),
}


def _sin_nota(texto: str) -> str:
    """'Gasto de Consumo Final de los Hogares (1)' → sin la llamada a la nota al pie."""
    return re.sub(r"\s*\(\d\)$", "", texto)


def _sin_repetir(cifras: list[q.Cifra], ruta: Path) -> list[q.Cifra]:
    """Varias hojas repiten el PIB, el VAB y los otros elementos: queda una copia, y es un
    error que no coincidan."""
    unicas: dict[tuple, q.Cifra] = {}
    for c in cifras:
        llave = (c.periodo, c.clasificacion, c.codigo, c.medida)
        if abs(unicas.setdefault(llave, c).valor - c.valor) > TOLERANCIA:
            raise q.FormatoInesperado(
                f"{ruta.name}: {c.codigo} {c.periodo.fin.year} difiere entre hojas"
            )
    return list(unicas.values())


def leer_historica(ruta: Path) -> list[q.Cifra]:
    hojas = q.abrir_hojas(ruta, ["Serie Gasto nominal", "Serie Gasto real",
                                 "Serie VAB nominal", "Serie VAB real"])  # fmt: skip
    out = []
    for hoja, filas in hojas.items():
        nominal = hoja.endswith("nominal")
        medida = "NOMINAL" if nominal else "REAL_2018"
        donde = f"{ruta.name}/{hoja}"
        nombres, datos = q.tabla(filas, "Año" if nominal else "Años", q.anio, donde)
        if "Gasto" in hoja:
            nombres = [_sin_nota(n) for n in nombres]
            if nombres != list(GASTO):
                raise q.FormatoInesperado(f"{donde}: encabezado {nombres}")
            destinos = [("CONCEPTO", c) for c in GASTO.values()]
        else:
            if len(nombres) != N_INDUSTRIAS + 3 or not nombres[-1].endswith("PIB"):
                raise q.FormatoInesperado(f"{donde}: encabezado {nombres}")
            # La hoja nominal trae los códigos 01-33 en este mismo orden; CN_D1 compara
            # el nombre de cada industria con el catálogo.
            destinos = [(LISTA, f"{i:02d}") for i in range(1, N_INDUSTRIAS + 1)]
            destinos += [("CONCEPTO", c) for c in TOTALES]
        for periodo, valores in datos:
            for nombre, destino, valor in zip(nombres, destinos, valores, strict=True):
                v = q.numero(valor, f"{donde} {periodo.fin.year} {nombre}")
                out.append(q.Cifra(periodo, *destino, nombre, medida, "BRUTO", v))
    return _sin_repetir(out, ruta)


def leer_cuadros(ruta: Path) -> list[q.Cifra]:
    out = []
    for hoja, filas in q.abrir_hojas(ruta, CUADROS).items():
        medida, conceptos = CUADROS[hoja]
        donde = f"{ruta.name}/{hoja}"
        inicio = next(
            (i for i, f in enumerate(filas) if q.limpio(f[0]) == "Variable"), None
        )
        if inicio is None or "Millones de USD" not in {
            q.limpio(f[0]) for f in filas[:inicio]
        }:
            raise q.FormatoInesperado(f"{donde}: no hay cuadro en millones de USD")
        periodos = [q.anio(q.limpio(c)) for c in filas[inicio][1:] if q.limpio(c)]
        if not periodos or None in periodos:
            raise q.FormatoInesperado(f"{donde}: años {filas[inicio]}")
        cuerpo = filas[inicio + 1 : inicio + 1 + len(conceptos)]
        if [_sin_nota(q.limpio(f[0])) for f in cuerpo] != list(conceptos):
            raise q.FormatoInesperado(
                f"{donde}: conceptos {[q.limpio(f[0]) for f in cuerpo]}"
            )
        for fila in cuerpo:
            nombre = _sin_nota(q.limpio(fila[0]))
            for periodo, valor in zip(periodos, fila[1:]):
                v = q.numero(valor, f"{donde} {periodo.fin.year} {nombre}")
                out.append(q.Cifra(periodo, "CONCEPTO", conceptos[nombre],
                                   nombre.lstrip("+-= "), medida, "BRUTO", v))  # fmt: skip
    return _sin_repetir(out, ruta)
