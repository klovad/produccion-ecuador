"""Utilidades de las fuentes de este repositorio.

Lo común a todos los repositorios viene del paquete `nucleo_ecuador`; aquí queda lo propio:
la lectura de los cuadros de cuentas nacionales del BCE y la fuente que los carga.
"""

from nucleo_ecuador import descarga
from nucleo_ecuador.meta import Meta

from produccion_ecuador.config.settings import DOMINIO

meta = Meta(DOMINIO)

__all__ = ["descarga", "meta"]
