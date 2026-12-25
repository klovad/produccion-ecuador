from datetime import date
from decimal import Decimal

import pytest

from produccion_ecuador.fuentes.petroleo import Petroleo
from produccion_ecuador.fuentes.petroleo import parser as p
from produccion_ecuador.fuentes.petroleo.cuadro import FILAS
from produccion_ecuador.nucleo.cuadro import FormatoInesperado


def _hoja(cambios=None, meses=None):
    """Todas las filas del cuadro con el valor 1 en los tres meses, salvo `cambios`."""
    cambios = cambios or {}
    cuerpo = []
    for nombre, destino in FILAS:
        valores = cambios.get(destino, [1.0, 1.0, 1.0])
        cuerpo.append([None, f"{nombre} (3)", *valores])
    encabezado = meses or ["ene", "feb**", "mar"]
    return {
        p.HOJA: [
            [None, None, "2024", None, None],
            [None, None, *encabezado],
            *cuerpo,
            [None, "Fuente: ARCH, EP PETROECUADOR"],
        ]
    }


def test_lee_series_y_fin_de_mes(excel):
    valores = {(m, c): v for m, c, v in p.leer(excel(_hoja({"PROD_TOTAL": [5, 6, 7]})))}
    assert valores[date(2024, 2, 29), "PROD_TOTAL"] == Decimal(6)
    assert {c for _, c in valores} == {
        d for _, d in FILAS if d and not d.startswith("=")
    }


def test_guion_es_cero_en_volumen_y_se_omite_en_precio(excel):
    ruta = excel(
        _hoja({"EXPO_PRIVADAS": ["-", 1, 1], "=EXPO_PRIVADAS": [0, 1, 1],
               "PRECIO_EXPO_PRIVADAS": ["-", 0, 80.5]})
    )  # fmt: skip
    valores = {(m.month, c): v for m, c, v in p.leer(ruta)}
    assert valores[1, "EXPO_PRIVADAS"] == 0
    assert [m for m, c in valores if c == "PRECIO_EXPO_PRIVADAS"] == [3]


def test_la_fila_repetida_debe_coincidir(excel):
    with pytest.raises(FormatoInesperado, match="difiere de EXPO_TOTAL"):
        p.leer(excel(_hoja({"=EXPO_TOTAL": [1, 1, 2]})))


def test_fila_renombrada_detiene_la_carga(excel):
    hojas = _hoja()
    hojas[p.HOJA][3][1] = "TOTAL PAÍS"
    with pytest.raises(FormatoInesperado, match="TOTAL PAÍS"):
        p.leer(excel(hojas))


def test_celda_vacia_detiene_la_carga(excel):
    with pytest.raises(FormatoInesperado, match="se esperaba un número"):
        p.leer(excel(_hoja({"PROD_TOTAL": [1, None, 1]})))


def test_mes_fuera_de_orden(excel):
    with pytest.raises(FormatoInesperado, match="encabezado"):
        p.leer(excel(_hoja(meses=["ene", "mar", "abr"])))


@pytest.mark.parametrize(
    "texto, esperado",
    [("Petroamazonas EP(3)(4)(5)(6)", "Petroamazonas EP"), ("COMPAÑÍAS PRIVADAS*", "COMPAÑÍAS PRIVADAS"),
     (" - Producción Promedio Diaria", "Producción Promedio Diaria"), ("Ecoplus (89 RON)", "Ecoplus (89 RON)")],
)  # fmt: skip
def test_etiqueta_sin_notas(texto, esperado):
    assert p.etiqueta(texto) == esperado


def test_elige_el_archivo_de_la_serie():
    assert Petroleo().elegir(["otro.xlsx"]) == {}
    assert Petroleo().elegir(["SerieCifrasPetroleras.xlsx"]) == {
        "PETROLEO": "SerieCifrasPetroleras.xlsx"
    }
