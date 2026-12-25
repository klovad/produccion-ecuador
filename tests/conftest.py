from pathlib import Path

import openpyxl
import pytest


@pytest.fixture
def excel(tmp_path):
    """Crea un Excel a partir de {hoja: filas} y devuelve su ruta."""

    def crear(hojas: dict[str, list[list]], nombre: str = "cuadro.xlsx") -> Path:
        libro = openpyxl.Workbook()
        libro.remove(libro.active)
        for titulo, filas in hojas.items():
            hoja = libro.create_sheet(titulo)
            for fila in filas:
                hoja.append(fila)
                # "= PRODUCTO INTERNO BRUTO" es texto, no una fórmula.
                for celda in hoja[hoja.max_row]:
                    if celda.data_type == "f":
                        celda.data_type = "s"
        ruta = tmp_path / nombre
        libro.save(ruta)
        return ruta

    return crear
