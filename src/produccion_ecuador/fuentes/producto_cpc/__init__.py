"""BCE: correlacionador de productos (perfil: docs/fuentes/bce_oferta_utilizacion.md)."""

from nucleo_ecuador.carga import upsert_via_temp

from produccion_ecuador.fuentes.producto_cpc import parser
from produccion_ecuador.nucleo.cuentas import FuenteArchivosBCE


class ProductoCPC(FuenteArchivosBCE):
    nombre = "producto_cpc"
    descripcion = "BCE correlacionador: CPC 2.0 ↔ producto, industria y CIIU"
    pagina = "documentos-metodologicos-cuentas-nacionales-anuales/"
    patrones = {"CORRELACIONADOR": "correlacionador_productos.xlsx"}

    def elegir(self, nombres):
        # Un solo archivo, sin año en el nombre.
        return {t: n for t, n in self.patrones.items() if n in nombres}

    def guardar(self, conn, a, source_file):
        filas = parser.leer(a.destino)
        # El archivo es la lista completa: lo que ya no trae se quita.
        borradas = conn.execute(
            "DELETE FROM staging_produccion.producto_cpc"
            " WHERE (cpc_codigo, codigo_industria, codigo_producto) NOT IN"
            " (SELECT * FROM unnest(%s::text[], %s::text[], %s::text[]))",
            ([c.cpc for c in filas], [c.codigo_industria for c in filas],
             [c.codigo_producto for c in filas]),
        ).rowcount  # fmt: skip
        enviadas, cambiadas = upsert_via_temp(
            conn, "staging_produccion", "producto_cpc",
            ["cpc_codigo", "codigo_industria", "codigo_producto", "cpc_nombre",
             "ciiu_codigo", "industria", "producto", "fecha_publicacion", "source_file"],
            ["cpc_codigo", "codigo_industria", "codigo_producto"],
            ["cpc_nombre", "ciiu_codigo", "industria", "producto"],
            ((c.cpc, c.codigo_industria, c.codigo_producto, c.cpc_nombre, c.ciiu,
              c.industria, c.producto, a.fecha_corte, source_file) for c in filas),
        )  # fmt: skip
        return enviadas, cambiadas + borradas, a.fecha_corte
