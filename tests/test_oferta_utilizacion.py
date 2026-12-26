from decimal import Decimal

import pytest

from produccion_ecuador.fuentes.oferta_utilizacion import OfertaUtilizacion
from produccion_ecuador.fuentes.oferta_utilizacion import parser as p
from produccion_ecuador.nucleo.cuadro import FormatoInesperado

COLUMNAS = {"Of": 92, "Dm": 101}


def _hoja(tipo, productos, total="Total CPE"):
    """`productos`: {(código, nombre): {componente: {columna: valor}}}. Calcula los totales."""
    t, ancho = p.TABLAS[tipo], COLUMNAS[tipo]
    codigos, nombres = [None] * ancho, [None] * ancho
    nombres[t.producto : t.producto + 3] = ["CPE", "CPE Descripción", "Componente"]
    for n, c in enumerate(t.industrias, 1):
        codigos[c], nombres[c] = f"{n:02d}", f"Industria {n}"
    for c, (nombre, _) in t.flujos.items():
        nombres[c] = nombre
    filas = [codigos, nombres]
    suma = [0] * ancho

    def fila(codigo, nombre, componente, valores):
        f = [0] * ancho
        f[t.producto : t.producto + 3] = [codigo, nombre, componente]
        for c, v in valores.items():
            f[c] = v
        f[t.total] = sum(valores.values())
        return f

    for (codigo, nombre), partes in productos.items():
        filas.append(fila(codigo, nombre, "Total", {}))
        for componente in ("1", "2"):
            f = fila(codigo, nombre, componente, partes.get(componente, {}))
            filas.append(f)
            for c in (*t.industrias, *t.flujos):
                suma[c] += f[c]
    for nombre, componente in ((total, "Total"), ("Nacional", "1"), ("Importado", "2")):
        f = list(suma)
        f[t.producto : t.producto + 3] = [None, nombre, componente]
        filas.append(f)
    return filas


ARROZ = ("001", "Arroz")
OFERTA = {ARROZ: {"1": {9: 5000, 90: 500}, "2": {1: 100}}}
UTILIZACION = {ARROZ: {"1": {10: 2000, 88: 3500}, "2": {95: 100}}}


def test_lee_celdas_distintas_de_cero_en_millones(excel):
    ruta = excel(
        {"Of_C23": _hoja("Of", OFERTA, total="Total_CPE"), "Dm_C23": _hoja("Dm", UTILIZACION),
         "Of_N-1_Q24P23p": [["no se lee"]]}
    )  # fmt: skip
    celdas = {(c.flujo, c.origen): (c.valor, c.industria) for c in p.leer(ruta)}
    assert celdas == {
        ("PROD_02", "NACIONAL"): (Decimal(5), "Industria 2"),
        ("MARGENES", "NACIONAL"): (Decimal("0.5"), ""),
        ("IMP_BIENES", "IMPORTADO"): (Decimal("0.1"), ""),
        ("CI_02", "NACIONAL"): (Decimal(2), "Industria 2"),
        ("CF_HOGARES", "NACIONAL"): (Decimal("3.5"), ""),
        ("EXISTENCIAS", "IMPORTADO"): (Decimal("0.1"), ""),
    }


def test_anio_provisional_y_partida_de_ajuste(excel):
    partida = {(None, "Compras Directas"): {"2": {2: 10}}}
    uso = {(None, "Compras Directas"): {"2": {88: 10}}}
    celdas = p.leer(
        excel({"Of_C24p": _hoja("Of", partida), "Dm_C24p": _hoja("Dm", uso)})
    )
    assert {c.codigo_producto for c in celdas} == {"COMPRAS_DIRECTAS"}
    assert all(c.periodo.provisional and c.periodo.fin.year == 2024 for c in celdas)


def test_fila_que_no_suma_su_total(excel):
    oferta = _hoja("Of", OFERTA)
    oferta[3][91] += 1
    with pytest.raises(FormatoInesperado, match="no suma su total"):
        p.leer(excel({"Of_C23": oferta, "Dm_C23": _hoja("Dm", UTILIZACION)}))


def test_columna_que_no_suma_su_total(excel):
    oferta = _hoja("Of", OFERTA)
    oferta[-3][9] += 1
    with pytest.raises(FormatoInesperado, match="la columna 9 no suma"):
        p.leer(excel({"Of_C23": oferta, "Dm_C23": _hoja("Dm", UTILIZACION)}))


def test_columna_renombrada(excel):
    oferta = _hoja("Of", OFERTA)
    oferta[1][88] = "Otro impuesto"
    with pytest.raises(FormatoInesperado, match="Otro impuesto"):
        p.leer(excel({"Of_C23": oferta, "Dm_C23": _hoja("Dm", UTILIZACION)}))


def test_falta_la_hoja_de_utilizacion(excel):
    with pytest.raises(FormatoInesperado, match="hojas"):
        p.leer(excel({"Of_C23": _hoja("Of", OFERTA)}))


def test_elige_el_archivo_mas_reciente():
    nombres = [f"mcn_tou_2018_{x}.xlsx" for x in ("2022", "2023p", "2024p")]
    assert OfertaUtilizacion().elegir(nombres) == {"TOU": "mcn_tou_2018_2024p.xlsx"}
