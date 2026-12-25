from produccion_ecuador.cli import main
from produccion_ecuador.fuentes import FUENTES, Fuente


def test_fuentes_lista_sin_error():
    assert main(["fuentes"]) == 0


def test_fuentes_registradas_cumplen_contrato():
    for nombre, cls in FUENTES.items():
        assert issubclass(cls, Fuente)
        assert cls.nombre == nombre
        assert cls.dominio in {"produccion"}
