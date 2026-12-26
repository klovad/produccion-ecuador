from datetime import date
from decimal import Decimal

import pytest

from produccion_ecuador.fuentes.vab_cantonal import VabCantonal
from produccion_ecuador.fuentes.vab_cantonal import parser as p
from produccion_ecuador.nucleo import geografia
from produccion_ecuador.nucleo.cuadro import FormatoInesperado

RAMAS = [f"Rama {i}" for i in range(1, 15)]


def _boletin(cantones):
    return {
        "VAB provincial": [
            ["COD.", "Provincia", 2023, "2024 (p)"],
            ["15", "NAPO", 30.0, 33.0],
            [None, "Total Valor Agregado Bruto", 30.0, 33.0],
        ],
        "VAB cantonal": [
            [*p.LLAVES, 2023, "2024 (p)"],
            *cantones,
            [None, "Total Valor Agregado", None, None, 30.0, 33.0],
            ["(p) provisional"],
        ],
    }


def test_boletin_omite_los_cantones_que_no_existian(excel):
    ruta = excel(
        _boletin([["15", "NAPO", "1501", "Tena", 30.0, 30.0],
                  ["15", "NAPO", "1503", "Archidona", 0, 3.0]])
    )  # fmt: skip
    valores = p.leer_boletin(ruta)
    cantones = [(v.codigo, v.periodo.fin.year) for v in valores if v.nivel == "CANTON"]
    assert cantones == [("1501", 2023), ("1501", 2024), ("1503", 2024)]
    assert {v.periodo.fin.year for v in valores if v.periodo.provisional} == {2024}


def test_boletin_con_canton_repetido(excel):
    fila = ["15", "NAPO", "1501", "Tena", 30.0, 30.0]
    with pytest.raises(FormatoInesperado, match="repetidos"):
        p.leer_boletin(excel(_boletin([fila, fila])))


def _ramas(secciones=p.SECCIONES):
    return {
        "VAB cantonal por secciones CIIU": [
            [None, None, None, None, *secciones],
            [None, None, None, None, *[str(i) for i in range(1, 15)]],
            [*p.LLAVES, *RAMAS, "ECONOMÍA TOTAL", None],
            ["15", "NAPO", "1501", "Tena", *[1000.0] * 13, 0, 13000.0],
            [None, None, "VALOR AGREGADO BRUTO", None, *[1000.0] * 13, 0, 13000.0],
        ]
    }


@pytest.mark.parametrize(
    "nombre, provisional",
    [("corrientes_2022d.xlsx", False), ("corrientes_2024_cant_p.xlsx", True)],
)
def test_ramas_en_millones_y_con_ceros(excel, nombre, provisional):
    valores = p.leer_ramas(excel(_ramas(), nombre))
    assert len(valores) == 15
    assert valores[0].valor == Decimal(1)
    assert (valores[13].rama, valores[13].valor) == ("14", Decimal(0))
    assert (valores[14].rama, valores[14].valor) == ("TOTAL", Decimal(13))
    assert {v.periodo.provisional for v in valores} == {provisional}
    assert valores[0].periodo.fin == date(int(nombre[11:15]), 12, 31)


def test_ramas_con_secciones_en_otro_orden(excel):
    secciones = ["B", "A", *p.SECCIONES[2:]]
    with pytest.raises(FormatoInesperado, match="encabezado"):
        p.leer_ramas(excel(_ramas(secciones), "corrientes_2022d.xlsx"))


def test_elige_el_definitivo_y_si_no_el_provisional():
    elegidos = VabCantonal().elegir(
        ["corrientes_2023p.xlsx", "corrientes_2023_cant_d.xlsx", "corrientes_2024_cant_p.xlsx",
         "Boletin_retropolacion_regionales_2007_2023p.xlsx",
         "Boletin_retropolacion_regionales_2007_2024p_val.xlsx",
         "bam_regionales_2018_2024p_val.xlsx"]
    )  # fmt: skip
    assert elegidos == {
        "BOLETIN": "Boletin_retropolacion_regionales_2007_2024p_val.xlsx",
        "RAMAS_2023": "corrientes_2023_cant_d.xlsx",
        "RAMAS_2024": "corrientes_2024_cant_p.xlsx",
    }


def test_canton_se_resuelve_por_nombre_y_no_por_codigo():
    alias = {("15", "ARCHIDONA"): "1503", ("18", "BANOS"): "1802"}
    assert geografia.resolver(alias, "1502", "Archidona") == "1503"
    assert geografia.resolver(alias, "1802", "Baños") == "1802"
    with pytest.raises(geografia.CantonSinResolver):
        geografia.resolver(alias, "1503", "Cantón nuevo")
