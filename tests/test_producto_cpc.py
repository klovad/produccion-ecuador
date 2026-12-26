import pytest

from produccion_ecuador.fuentes.producto_cpc import ProductoCPC
from produccion_ecuador.fuentes.producto_cpc import parser as p
from produccion_ecuador.nucleo.cuadro import FormatoInesperado

ENCABEZADO = list(p.COLUMNAS.values())
TRIGO = ["A0111", "011120100", "Trigo duro", "01", "Cereales", "007", "Trigo"]
SIFMI = ["0", "0", "0", "65", "Servicios financieros", "186", "SIFMI"]
DESECHO = [None, "399100003", "Desechos de calzadas", "57", "Agua", "227", "Desechos"]


def _libro(excel, *filas):
    return excel({p.HOJA: [[None] * 7, ENCABEZADO, *filas, [None] * 7]})


def test_omite_sifmi_y_filas_repetidas(excel):
    filas = p.leer(_libro(excel, TRIGO, TRIGO, DESECHO, SIFMI))
    assert [(c.cpc, c.ciiu, c.codigo_producto) for c in filas] == [
        ("011120100", "A0111", "007"),
        ("399100003", "", "227"),
    ]


def test_un_cpc_puede_tener_dos_productos(excel):
    otro = [*TRIGO[:5], "008", "Otros cereales"]
    assert len(p.leer(_libro(excel, TRIGO, otro))) == 2


@pytest.mark.parametrize(
    "fila",
    [
        ["A0111", "11120100", *TRIGO[2:]],  # perdió el cero inicial
        ["A01", *TRIGO[1:]],
        [*TRIGO[:6], None],
    ],
)
def test_fila_mal_formada(excel, fila):
    with pytest.raises(FormatoInesperado, match="fila 3"):
        p.leer(_libro(excel, fila))


def test_misma_llave_con_otros_datos(excel):
    with pytest.raises(FormatoInesperado, match="otros datos"):
        p.leer(_libro(excel, TRIGO, ["A0112", *TRIGO[1:]]))


def test_elige_su_archivo():
    nombres = [
        "correlacionador_productos.xlsx",
        "correlacionador_productos_nandinas.xlsx",
    ]
    assert ProductoCPC().elegir(nombres) == {"CORRELACIONADOR": nombres[0]}
