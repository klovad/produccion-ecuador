"""Registro de fuentes. Agregar una fuente = crear `fuentes/<nombre>/` con una subclase
de `Fuente` y registrarla aquí. El orden de FUENTES es el orden de `actualizar`.

Las fuentes planificadas están en docs/roadmap.md.
"""

from nucleo_ecuador.fuente import Archivo, Fuente

from produccion_ecuador.fuentes.cuentas_anuales import CuentasAnuales
from produccion_ecuador.fuentes.cuentas_trimestrales import CuentasTrimestrales
from produccion_ecuador.fuentes.imaec import Imaec
from produccion_ecuador.fuentes.oferta_utilizacion import OfertaUtilizacion
from produccion_ecuador.fuentes.petroleo import Petroleo
from produccion_ecuador.fuentes.producto_cpc import ProductoCPC
from produccion_ecuador.fuentes.vab_cantonal import VabCantonal

FUENTES: dict[str, type[Fuente]] = {
    CuentasTrimestrales.nombre: CuentasTrimestrales,
    CuentasAnuales.nombre: CuentasAnuales,
    Imaec.nombre: Imaec,
    VabCantonal.nombre: VabCantonal,
    Petroleo.nombre: Petroleo,
    OfertaUtilizacion.nombre: OfertaUtilizacion,
    ProductoCPC.nombre: ProductoCPC,
}

__all__ = ["Archivo", "Fuente", "FUENTES"]
