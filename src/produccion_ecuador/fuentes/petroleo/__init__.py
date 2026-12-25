"""BCE: cifras del sector petrolero (perfil: docs/fuentes/bce_petroleo.md)."""

from nucleo_ecuador.carga import upsert_via_temp

from produccion_ecuador.fuentes.petroleo import parser
from produccion_ecuador.nucleo.cuentas import FuenteArchivosBCE

ARCHIVO = "SerieCifrasPetroleras.xlsx"


class Petroleo(FuenteArchivosBCE):
    nombre = "petroleo"
    descripcion = "BCE petróleo: volúmenes y precios mensuales, desde 2007"
    pagina = "cifras-del-sector-petrolero/"
    patrones = {"PETROLEO": ARCHIVO}

    def elegir(self, nombres):
        """El archivo se llama siempre igual y trae toda la serie."""
        return {"PETROLEO": ARCHIVO} if ARCHIVO in nombres else {}

    def guardar(self, conn, a, source_file):
        filas = parser.leer(a.destino)
        enviadas, cambiadas = upsert_via_temp(
            conn, "staging_produccion", "petroleo",
            ["periodo", "codigo_serie", "valor", "fecha_publicacion", "source_file"],
            ["periodo", "codigo_serie"], ["valor"],
            ((*f, a.fecha_corte, source_file) for f in filas),
        )  # fmt: skip
        return enviadas, cambiadas, max(f[0] for f in filas)
