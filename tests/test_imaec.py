from datetime import date

import pytest

from produccion_ecuador.fuentes.imaec import parser as p
from produccion_ecuador.nucleo.cuadro import FormatoInesperado


def _hojas(total_petrolero=100.0):
    hojas = {}
    for h, (_, columnas) in p.HOJAS.items():
        total = total_petrolero if h.endswith("_pet") else 100.0
        valores = [90.0] * (len(columnas) - 1) + [total]
        hojas[h] = [["Fecha", *columnas], ["2018.ene", *valores], ["Nota: x"]]
    return hojas


def test_una_fila_por_serie_y_ajuste(excel):
    filas = p.leer(excel(_hojas()))
    assert len(filas) == 3 * 10
    assert {f[0] for f in filas} == {date(2018, 1, 31)}
    assert {f[3] for f in filas} == {"BRUTO", "AJUSTADO", "CICLO"}


def test_total_distinto_entre_cortes(excel):
    with pytest.raises(FormatoInesperado, match="difiere entre cortes"):
        p.leer(excel(_hojas(total_petrolero=101.0)))
