"""BCE: tabla de oferta y utilización (perfil: docs/fuentes/bce_oferta_utilizacion.md)."""

from nucleo_ecuador.carga import upsert_via_temp

from produccion_ecuador.fuentes.oferta_utilizacion import parser
from produccion_ecuador.nucleo.cuentas import FuenteArchivosBCE


class OfertaUtilizacion(FuenteArchivosBCE):
    nombre = "oferta_utilizacion"
    descripcion = "BCE oferta y utilización: 230 productos × 76 industrias, desde 2018"
    pagina = "tabla-de-oferta-y-utilizacion-tou/"
    patrones = {"TOU": r"mcn_tou_2018_(\d{4})p?\.xlsx"}

    def guardar(self, conn, a, source_file):
        celdas = parser.leer(a.destino)
        filas = {
            (c.periodo.fin, c.flujo, c.codigo_producto, c.origen): (
                c.industria, c.producto,
                "PROVISIONAL" if c.periodo.provisional else "SIN_MARCA", c.valor)
            for c in celdas
        }  # fmt: skip
        # El lector solo trae lo distinto de cero: una cifra que la revisión del BCE dejó en
        # cero se marca con 0 y el refresco la quita del hecho.
        previas = conn.execute(
            "SELECT periodo, codigo_flujo, codigo_producto, origen, industria, producto,"
            " estado_cifra FROM staging_produccion.oferta_utilizacion"
        )
        for *llave, industria, producto, estado in previas.fetchall():
            filas.setdefault(tuple(llave), (industria, producto, estado, 0))
        enviadas, cambiadas = upsert_via_temp(
            conn, "staging_produccion", "oferta_utilizacion",
            ["periodo", "codigo_flujo", "codigo_producto", "origen", "industria", "producto",
             "estado_cifra", "valor_musd", "fecha_publicacion", "source_file"],
            ["periodo", "codigo_flujo", "codigo_producto", "origen"],
            ["valor_musd", "estado_cifra", "industria", "producto"],
            ((*k, *v, a.fecha_corte, source_file) for k, v in filas.items()),
        )  # fmt: skip
        return enviadas, cambiadas, max(c.periodo.fin for c in celdas)
