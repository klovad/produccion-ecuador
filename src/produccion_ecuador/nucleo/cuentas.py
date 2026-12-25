"""Fuente de cuentas nacionales: varios archivos → staging_produccion.cuenta_nacional.

La usan las cuentas trimestrales y las anuales; cada una declara su página, sus archivos y
su lector.
"""

from __future__ import annotations

import html
import logging
import re
from collections.abc import Callable, Iterable
from datetime import date
from pathlib import Path
from urllib.parse import urljoin

import psycopg
from nucleo_ecuador.carga import upsert_via_temp
from nucleo_ecuador.fuente import Archivo, Fuente, ResultadoCarga

from produccion_ecuador.config.settings import RAW_DIR
from produccion_ecuador.nucleo import descarga, meta
from produccion_ecuador.nucleo.cuadro import Cifra

log = logging.getLogger(__name__)

PORTAL = "https://contenido.bce.fin.ec/"


def enlaces_excel(pagina: str) -> dict[str, str]:
    """Nombre de archivo → URL de los Excel que enlaza una página."""
    hrefs = [html.unescape(h) for h in re.findall(r'href="([^"]+)"', pagina)]
    return {
        h.rsplit("/", 1)[-1]: urljoin(PORTAL, h) for h in hrefs if h.endswith(".xlsx")
    }


class FuenteArchivosBCE(Fuente):
    """Descarga el archivo más reciente de cada tipo que enlaza una página del BCE."""

    dominio = "produccion"
    pagina: str
    patrones: dict[str, str]  # tipo de reporte → nombre del archivo (regex)

    @property
    def carpeta(self) -> Path:
        return RAW_DIR / self.nombre

    def elegir(self, nombres: Iterable[str]) -> dict[str, str]:
        """Tipo de reporte → nombre del archivo a cargar: el de mayor número (periodo o
        año) en el primer grupo de su patrón."""
        out = {}
        for tipo, patron in self.patrones.items():
            hallados = [
                (int(m[1]), n) for n in nombres if (m := re.fullmatch(patron, n))
            ]
            if hallados:
                out[tipo] = max(hallados)[1]
        return out

    def descubrir(self, en_disco: bool = False) -> list[Archivo]:
        return self._en_disco() if en_disco else self._publicados()

    def _en_disco(self) -> list[Archivo]:
        # Orden por fecha de publicación: de un mismo nombre queda la última copia.
        rutas = {r.name: r for r in sorted(self.carpeta.glob("????-??-??/*.xlsx"))}
        return [
            Archivo("", tipo, date.fromisoformat(rutas[n].parent.name), rutas[n])
            for tipo, n in self.elegir(rutas).items()
        ]

    def _publicados(self) -> list[Archivo]:
        enlaces = enlaces_excel(descarga.leer_texto(urljoin(PORTAL, self.pagina)))
        elegidos = self.elegir(enlaces)
        if faltan := set(self.patrones) - set(elegidos):
            raise ValueError(f"{self.nombre}: la página no enlaza {sorted(faltan)}")
        out = []
        for tipo, nombre in elegidos.items():
            url = enlaces[nombre]
            fecha = descarga.last_modified(url)
            destino = self.carpeta / fecha.isoformat() / nombre
            out.append(Archivo(url, tipo, fecha, destino))
        return out

    def descargar(self, archivos: list[Archivo]) -> list[Archivo]:
        for a in archivos:
            descarga.bajar(a.url, a.destino)
            # Ante un rechazo, el servidor responde una página HTML con código 200.
            with open(a.destino, "rb") as f:
                es_excel = f.read(2) == b"PK"
            if not es_excel:
                a.destino.unlink()
                raise ValueError(f"{a.url} no devolvió un Excel")
        return archivos

    def guardar(self, conn: psycopg.Connection, a: Archivo, source_file: str) -> tuple[int, int, date]:  # fmt: skip
        """Lee el archivo y lo sube a staging: (filas, cambiadas, último periodo)."""
        raise NotImplementedError

    def cargar(self, conn: psycopg.Connection, archivos: list[Archivo], corrida_id: int,
               reprocesar: bool = False) -> ResultadoCarga:  # fmt: skip
        res = ResultadoCarga()
        cargado = False
        for a in archivos:
            source_file = meta.ruta_relativa(a.destino)
            sha = meta.sha256_archivo(a.destino)
            if not reprocesar and meta.ya_cargado(conn, source_file, sha):
                log.info("%s ya cargado, se omite", source_file)
                continue
            filas, cambiadas, ultimo = self.guardar(conn, a, source_file)
            meta.registrar_archivo(conn, source_file, sha, self.nombre, a.tipo_reporte,
                                   ultimo, filas, corrida_id)  # fmt: skip
            res.filas += filas
            res.cambiadas += cambiadas
            cargado = True
        if cargado or reprocesar:
            self.refrescar(conn)
        return res


class FuenteCuentas(FuenteArchivosBCE):
    periodicidad: str
    lectores: dict[str, Callable[[Path], list[Cifra]]]  # tipo de reporte → lector

    def guardar(self, conn, a, source_file):
        cifras = self.lectores[a.tipo_reporte](a.destino)
        filas = (
            (a.tipo_reporte, self.periodicidad, c.periodo.fin, c.clasificacion, c.codigo,
             c.etiqueta, c.medida, c.ajuste,
             "PROVISIONAL" if c.periodo.provisional else "SIN_MARCA",
             c.valor, a.fecha_corte, source_file)
            for c in cifras
        )  # fmt: skip
        enviadas, cambiadas = upsert_via_temp(
            conn, "staging_produccion", "cuenta_nacional",
            ["origen", "periodicidad", "periodo", "clasificacion", "codigo", "etiqueta",
             "medida", "ajuste", "estado_cifra", "valor_musd", "fecha_publicacion", "source_file"],
            ["origen", "periodo", "clasificacion", "codigo", "medida", "ajuste"],
            ["valor_musd", "etiqueta", "estado_cifra"],
            filas,
        )  # fmt: skip
        return enviadas, cambiadas, max(c.periodo.fin for c in cifras)
