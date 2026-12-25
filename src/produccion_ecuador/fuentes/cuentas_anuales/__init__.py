"""BCE: cuentas nacionales anuales (perfil: docs/fuentes/bce_cuentas_nacionales.md)."""

from produccion_ecuador.fuentes.cuentas_anuales import parser
from produccion_ecuador.nucleo.cuentas import FuenteCuentas


class CuentasAnuales(FuenteCuentas):
    nombre = "cuentas_anuales"
    descripcion = "BCE PIB anual por industria, gasto e ingreso, desde 1965"
    periodicidad = "ANUAL"
    pagina = "cuadros-de-resultados-cuentas-nacionales-anuales/"
    patrones = {
        "ANUAL_RETRO": r"retropolacion_1965_(\d{4})p?\.xlsx",
        "ANUAL_CUADROS": r"bam_pib_2018_(\d{4})p?\.xlsx",
    }
    lectores = {
        "ANUAL_RETRO": parser.leer_historica,
        "ANUAL_CUADROS": parser.leer_cuadros,
    }
