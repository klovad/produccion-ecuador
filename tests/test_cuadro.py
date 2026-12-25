from datetime import date
from decimal import Decimal

import pytest

from produccion_ecuador.nucleo import cuadro as q


def test_periodos():
    assert q.trimestre("2026.III").fin == date(2026, 9, 30)
    assert q.mes("2024.feb").fin == date(2024, 2, 29)
    assert q.anio("2023") == q.Periodo(date(2023, 12, 31))
    assert q.anio("2024 (p)") == q.Periodo(date(2024, 12, 31), provisional=True)
    assert q.trimestre("2026.V") is None
    assert q.mes("2026.set") is None
    assert q.anio("(p) provisional") is None


def test_numero_rechaza_lo_que_no_es_numero():
    assert q.numero(1234.5, "x", Decimal("0.001")) == Decimal("1.2345")
    for malo in (None, "-", "1,5", True):
        with pytest.raises(q.FormatoInesperado):
            q.numero(malo, "x")


def test_tabla_termina_en_la_nota_al_pie():
    filas = [
        ("Título", None),
        ("Fecha", "Total", None),
        ("2020.ene", 1.0, None),
        ("2020.feb", 2.0, None),
        (None, None, None),
        ("Nota: algo", None, None),
    ]
    nombres, datos = q.tabla(filas, "Fecha", q.mes, "x")
    assert nombres == ["Total"]
    assert [v for _, v in datos] == [(1.0,), (2.0,)]


@pytest.mark.parametrize("celda", ["2020.set", "2020.ene"])
def test_tabla_rechaza_periodo_desconocido_o_repetido(celda):
    filas = [("Fecha", "Total"), ("2020.ene", 1.0), (celda, 2.0)]
    with pytest.raises(q.FormatoInesperado):
        q.tabla(filas, "Fecha", q.mes, "x")


def test_hoja_faltante(excel):
    with pytest.raises(q.FormatoInesperado, match="faltan las hojas"):
        q.abrir_hojas(excel({"A": [["x"]]}), ["B"])
