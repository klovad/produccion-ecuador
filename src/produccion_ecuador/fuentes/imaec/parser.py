"""Lector del IMAEc (Excel mensual, índice 2018 = 100).

No se leen las hojas de variaciones ni de contribuciones: salen del índice.
"""

from pathlib import Path

from produccion_ecuador.nucleo import cuadro as q

ACTIVIDAD = {
    "Agricultura, ganadería, silvicultura y pesca": "AGRICULTURA_PESCA",
    "Petróleo y minas": "PETROLEO_MINAS",
    "Manufactura": "MANUFACTURA",
    "Construcción": "CONSTRUCCION",
    "Comercio": "COMERCIO",
    "Servicios": "SERVICIOS",
    "Impuestos netos sobre los productos": "IMPUESTOS_NETOS",
    "IMAEc": "IMAEC",
}
PETROLERO = {
    "IMAEc Petrolero": "PETROLERO",
    "IMAEc no petrolero": "NO_PETROLERO",
    "Impuestos netos sobre los productos": "IMPUESTOS_NETOS",
    "IMAEc": "IMAEC",
}
# hoja → (ajuste, columnas)
HOJAS = {
    "Of_Ivol_brut_clas": ("BRUTO", ACTIVIDAD),
    "Of_Ivol_ajus_clas": ("AJUSTADO", ACTIVIDAD),
    "Of_Ivol_comp_cic": ("CICLO", ACTIVIDAD),
    "Of_Ivol_brut_clas_pet": ("BRUTO", PETROLERO),
    "Of_Ivol_ajus_clas_pet": ("AJUSTADO", PETROLERO),
    "Of_Ivol_comp_cic_pet": ("CICLO", PETROLERO),
}
TOLERANCIA = q.Decimal("0.000001")


def leer(ruta: Path) -> list[tuple]:
    """[(fin de mes, código, nombre, ajuste, índice)], sin repetir las dos series que
    traen ambos cortes."""
    out: dict[tuple, tuple] = {}
    meses = None
    for hoja, filas in q.abrir_hojas(ruta, HOJAS).items():
        ajuste, columnas = HOJAS[hoja]
        donde = f"{ruta.name}/{hoja}"
        nombres, datos = q.tabla(filas, "Fecha", q.mes, donde)
        if nombres != list(columnas):
            raise q.FormatoInesperado(f"{donde}: encabezado {nombres}")
        if meses not in (None, [p for p, _ in datos]):
            raise q.FormatoInesperado(f"{donde}: no trae los meses de las otras")
        meses = [p for p, _ in datos]
        for periodo, valores in datos:
            for nombre, valor in zip(nombres, valores, strict=True):
                indice = q.numero(valor, f"{donde} {periodo.fin} {nombre}")
                llave = (periodo.fin, columnas[nombre], ajuste)
                previa = out.setdefault(
                    llave, (periodo.fin, columnas[nombre], nombre, ajuste, indice)
                )
                if abs(previa[4] - indice) > TOLERANCIA:
                    raise q.FormatoInesperado(f"{donde}: {nombre} difiere entre cortes")
    return list(out.values())
