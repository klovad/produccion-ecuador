"""BCE: valor agregado por cantón (perfil: docs/fuentes/bce_cuentas_regionales.md)."""

import re
from datetime import date

from nucleo_ecuador.carga import upsert_via_temp

from produccion_ecuador.fuentes.vab_cantonal import parser
from produccion_ecuador.nucleo import geografia
from produccion_ecuador.nucleo.cuentas import FuenteArchivosBCE

BOLETIN = "BOLETIN"


class VabCantonal(FuenteArchivosBCE):
    nombre = "vab_cantonal"
    descripcion = "BCE valor agregado por cantón: total desde 2007, 14 ramas desde 2018"
    pagina = "cuadros-de-resultados-cuentas-nacionales-anuales-regionales/"
    patrones = {
        BOLETIN: r"Boletin_retropolacion_regionales_2007_(\d{4})p?(?:_val)?\.xlsx",
    }

    def elegir(self, nombres):
        """El boletín más reciente y un archivo de ramas por año: el definitivo (d) si ya
        existe; si no, el provisional (p)."""
        nombres = list(nombres)
        out = super().elegir(nombres)
        ramas = {}
        for n in nombres:
            if m := re.fullmatch(r"corrientes_(\d{4})(?:_cant_)?([dp])\.xlsx", n):
                ramas.setdefault(m[1], {})[m[2]] = n
        for anio, opciones in sorted(ramas.items()):
            out[f"RAMAS_{anio}"] = opciones.get("d") or opciones["p"]
        return out

    def guardar(self, conn, a, source_file):
        es_boletin = a.tipo_reporte == BOLETIN
        leer = parser.leer_boletin if es_boletin else parser.leer_ramas
        valores = leer(a.destino)
        alias = geografia.alias_cantones(conn)
        filas = [
            (BOLETIN if es_boletin else "RAMAS", v.periodo.fin, v.nivel, v.codigo, v.nombre,
             v.codigo if v.nivel == "PROVINCIA" else geografia.resolver(alias, v.codigo, v.nombre),
             v.rama, v.etiqueta_rama,
             "PROVISIONAL" if v.periodo.provisional else "SIN_MARCA",
             v.valor, a.fecha_corte, source_file)
            for v in valores
        ]  # fmt: skip
        enviadas, cambiadas = upsert_via_temp(
            conn, "staging_produccion", "vab_territorial",
            ["origen", "periodo", "nivel", "codigo_reportado", "nombre_reportado", "codigo_inec",
             "rama", "etiqueta_rama", "estado_cifra", "valor_musd", "fecha_publicacion", "source_file"],
            ["origen", "periodo", "nivel", "codigo_inec", "rama"],
            ["valor_musd", "estado_cifra", "etiqueta_rama", "codigo_reportado"],
            filas,
        )  # fmt: skip
        ultimo: date = max(v.periodo.fin for v in valores)
        return enviadas, cambiadas, ultimo
