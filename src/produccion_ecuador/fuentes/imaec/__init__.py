"""BCE: IMAEc, índice mensual de actividad (perfil: docs/fuentes/bce_cuentas_nacionales.md)."""

from nucleo_ecuador.carga import upsert_via_temp

from produccion_ecuador.fuentes.imaec import parser
from produccion_ecuador.nucleo.cuentas import FuenteArchivosBCE


class Imaec(FuenteArchivosBCE):
    nombre = "imaec"
    descripcion = "BCE actividad económica mensual (IMAEc, 2018 = 100), desde 2018"
    pagina = "imaec-cuadros-de-resultados/"
    patrones = {"IMAEC": r"IMAEc_(\d{6})\.xlsx"}

    def guardar(self, conn, a, source_file):
        filas = parser.leer(a.destino)
        enviadas, cambiadas = upsert_via_temp(
            conn, "staging_produccion", "imaec",
            ["periodo", "codigo_serie", "etiqueta", "ajuste", "indice", "fecha_publicacion", "source_file"],
            ["periodo", "codigo_serie", "ajuste"], ["indice", "etiqueta"],
            ((*f, a.fecha_corte, source_file) for f in filas),
        )  # fmt: skip
        return enviadas, cambiadas, max(f[0] for f in filas)
