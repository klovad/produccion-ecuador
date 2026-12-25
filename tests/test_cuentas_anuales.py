from decimal import Decimal

import pytest

from produccion_ecuador.fuentes.cuentas_anuales import parser as p
from produccion_ecuador.nucleo.cuadro import FormatoInesperado


def _historica(pib_vab=100.0):
    industrias = [f"Industria {i}" for i in range(1, 34)]
    totales = ["Valor Agregado Bruto (VAB)", "Otros Elemento del PIB", "TOTAL PIB"]
    gasto = [n + (" (1)" if "Hogares" in n else "") for n in p.GASTO]
    hojas = {}
    for sufijo, esquina in (("nominal", "Año"), ("real", "Años")):
        hojas[f"Serie Gasto {sufijo}"] = [
            [esquina, *gasto], [2023, *[1.0] * 7, 100.0], ["2024 (p)", *[1.0] * 7, 100.0],
            ["Notas:"],
        ]  # fmt: skip
        hojas[f"Serie VAB {sufijo}"] = [
            [esquina, *industrias, *totales],
            [None, *[f"{i:02d}" for i in range(1, 34)], "VAB", "OEPIB", "PIB"],
            [2023, *[1.0] * 33, 33.0, 67.0, pib_vab],
            ["2024 (p)", *[1.0] * 33, 33.0, 67.0, 100.0],
            ["(p) provisional"],
        ]
    return hojas


def test_historica_no_repite_el_pib(excel):
    cifras = p.leer_historica(excel(_historica()))
    llaves = [(c.periodo.fin, c.clasificacion, c.codigo, c.medida) for c in cifras]
    assert len(llaves) == len(set(llaves)) == 2 * 2 * (8 + 33 + 2)
    assert {c.periodo.fin.year for c in cifras if c.periodo.provisional} == {2024}


def test_historica_con_pib_distinto_entre_hojas(excel):
    with pytest.raises(FormatoInesperado, match="difiere entre hojas"):
        p.leer_historica(excel(_historica(pib_vab=101.0)))


def _cuadros():
    return {
        hoja: [
            ["Millones de USD"],
            ["Variable", 2023, "2024 (p)"],
            *[[c + (" (1)" if "ISFLSH" in c else ""), 10.0, 11.0] for c in conceptos],
            ["Notas:"],
            ["Estructura porcentual %"],
            ["Variable", 2023, "2024 (p)"],
            *[[c, 99.0, 99.0] for c in conceptos],
        ]
        for hoja, (_, conceptos) in p.CUADROS.items()
    }


def test_cuadros_lee_solo_el_de_millones(excel):
    cifras = p.leer_cuadros(excel(_cuadros()))
    assert {c.valor for c in cifras} == {Decimal(10), Decimal(11)}
    nominales = {c.codigo for c in cifras if c.medida == "NOMINAL"}
    assert {"CONSUMO_ISFLSH", "REMUNERACIONES", "CONSUMO_INTERMEDIO"} <= nominales


def test_cuadros_con_un_concepto_nuevo(excel):
    hojas = _cuadros()
    hojas["PIB Ingreso_Corriente"][3][0] = "+ Otro concepto"
    with pytest.raises(FormatoInesperado, match="conceptos"):
        p.leer_cuadros(excel(hojas))
