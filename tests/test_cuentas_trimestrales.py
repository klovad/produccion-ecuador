from decimal import Decimal

import pytest

from produccion_ecuador.fuentes.cuentas_trimestrales import parser as p
from produccion_ecuador.nucleo.cuadro import FormatoInesperado

INDUSTRIAS = [f"Industria {i}" for i in range(1, 21)]


def _vab(encabezado):
    return {
        h: [["Industrias", *encabezado], ["Trimestres"],
            ["2020.I", *[1000.0] * 20, 20000.0, 500.0, 20500.0],
            ["Nota: x"]]
        for h in p.HOJAS_VAB
    }  # fmt: skip


def test_vab_en_millones_y_por_posicion(excel):
    cifras = p.leer_vab(excel(_vab([*INDUSTRIAS, *p.TOTALES])))
    assert len(cifras) == 4 * 23
    primera = cifras[0]
    assert (primera.clasificacion, primera.codigo) == ("CN_TRIMESTRAL_20", "01")
    assert (primera.etiqueta, primera.valor) == ("Industria 1", Decimal(1))
    assert {c.codigo: c.valor for c in cifras if c.clasificacion == "CONCEPTO"} == {
        "VAB": Decimal(20),
        "OTROS_ELEMENTOS_PIB": Decimal("0.5"),
        "PIB": Decimal("20.5"),
    }


def test_vab_con_una_industria_de_menos(excel):
    hojas = _vab([*INDUSTRIAS[:-1], *p.TOTALES])
    with pytest.raises(FormatoInesperado, match="encabezado"):
        p.leer_vab(excel(hojas))


def test_gasto_no_guarda_las_sumas(excel):
    nominal = [*p.GASTO_NOMINAL, *sorted(p.SUMAS)]
    hojas = {}
    for h, (medida, _) in p.HOJAS_GASTO.items():
        nombres = nominal if medida == "NOMINAL" else list(p.GASTO_REAL)
        hojas[h] = [["Variables", *nombres], ["2020.I", *[1000.0] * len(nombres)]]
    codigos = {(c.medida, c.codigo) for c in p.leer_gasto(excel(hojas))}
    assert len(codigos) == 7 + 6
    assert ("NOMINAL", "VARIACION_EXISTENCIAS") in codigos
    assert ("REAL_2018", "VARIACION_EXISTENCIAS") not in codigos


def test_hojas_con_distintos_trimestres(excel):
    hojas = {
        h: [["Industrias", *p.PETROLERO], ["2020.I", 1.0, 2.0, 3.0, 6.0]]
        for h in p.HOJAS_PETROLERO
    }
    assert len(p.leer_petrolero(excel(hojas))) == 16
    hojas["Of_Cad_ajus_pet"].append(["2020.II", 1.0, 2.0, 3.0, 6.0])
    with pytest.raises(FormatoInesperado, match="trimestres de las otras"):
        p.leer_petrolero(excel(hojas))
