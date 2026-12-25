"""BCE: cuentas nacionales trimestrales (perfil: docs/fuentes/bce_cuentas_nacionales.md).

Cada boletín son varios Excel (`<cuadro>_<boletín>_<AAAATT>.xlsx`) con la serie completa
desde 2000: basta el más reciente.
"""

from produccion_ecuador.fuentes.cuentas_trimestrales import parser
from produccion_ecuador.nucleo.cuentas import FuenteCuentas


class CuentasTrimestrales(FuenteCuentas):
    nombre = "cuentas_trimestrales"
    descripcion = "BCE PIB trimestral por industria y por gasto, desde 2000"
    periodicidad = "TRIMESTRAL"
    pagina = "boletin-de-cuentas-nacionales-trimestrales/"
    patrones = {
        "TRIM_VAB": r"vab_\d+_(\d{6})\.xlsx",
        "TRIM_GASTO": r"tou_\d+_(\d{6})\.xlsx",
        "TRIM_PETROLERO": r"vab_p_np_\d+_(\d{6})\.xlsx",
    }
    lectores = {
        "TRIM_VAB": parser.leer_vab,
        "TRIM_GASTO": parser.leer_gasto,
        "TRIM_PETROLERO": parser.leer_petrolero,
    }
