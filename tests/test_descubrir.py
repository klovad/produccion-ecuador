from datetime import date

import pytest
from nucleo_ecuador.fuente import Archivo

from produccion_ecuador.fuentes import FUENTES
from produccion_ecuador.nucleo import cuentas

PAGINA = """
<a href="/doc/vab_136_202602.xlsx">a</a> <a href="/doc/vab_137_202603.xlsx">b</a>
<a href="/doc/vab_p_np_137_202603.xlsx">c</a> <a href="/doc/retropolacion_1965_2023.xlsx">d</a>
<a href="/doc/retropolacion_1965_2024p.xlsx">e</a>
"""


def _elegido(fuente, tipo):
    enlaces = cuentas.enlaces_excel(PAGINA)
    return enlaces[FUENTES[fuente]().elegir(enlaces)[tipo]]


@pytest.mark.parametrize(
    "fuente, tipo, archivo",
    [
        ("cuentas_trimestrales", "TRIM_VAB", "vab_137_202603.xlsx"),
        ("cuentas_trimestrales", "TRIM_PETROLERO", "vab_p_np_137_202603.xlsx"),
        ("cuentas_anuales", "ANUAL_RETRO", "retropolacion_1965_2024p.xlsx"),
    ],
)
def test_elige_el_archivo_mas_reciente(fuente, tipo, archivo):
    url = _elegido(fuente, tipo)
    assert url == f"https://contenido.bce.fin.ec/doc/{archivo}"


def test_sin_enlace():
    assert FUENTES["imaec"]().elegir(cuentas.enlaces_excel(PAGINA)) == {}


def test_pagina_de_rechazo_no_se_guarda(tmp_path, monkeypatch):
    destino = tmp_path / "x.xlsx"
    monkeypatch.setattr(
        cuentas.descarga, "bajar", lambda url, d: d.write_text("<p>rechazada</p>")
    )
    with pytest.raises(ValueError, match="no devolvió un Excel"):
        FUENTES["imaec"]().descargar([Archivo("u", "IMAEC", date.today(), destino)])
    assert not destino.exists()
