"""Fuente de cuentas nacionales: varios archivos → staging_produccion.cuenta_nacional.

La usan las cuentas trimestrales y las anuales; cada una declara su página, sus archivos y
su lector.
"""

from __future__ import annotations

import html
import logging
import re
from collections.abc import Callable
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


def enlace_mas_reciente(pagina: str, patron: str) -> str | None:
    """URL del enlace cuyo nombre de archivo cumple `patron`, con el mayor número en su
    primer grupo (periodo o año)."""
    enlaces = {html.unescape(h) for h in re.findall(r'href="([^"]+)"', pagina)}
    hallados = [
        (int(m[1]), h)
        for h in enlaces
        if (m := re.fullmatch(patron, h.rsplit("/", 1)[-1]))
    ]
    return urljoin(PORTAL, max(hallados)[1]) if hallados else None


class FuenteArchivosBCE(Fuente):
    """Descarga el archivo más reciente de cada tipo que enlaza una página del BCE."""

    dominio = "produccion"
    pagina: str
    patrones: dict[str, str]  # tipo de reporte → nombre del archivo (regex)

    @property
    def carpeta(self) -> Path:
        return RAW_DIR / self.nombre

    def descubrir(self, en_disco: bool = False) -> list[Archivo]:
        return self._en_disco() if en_disco else self._publicados()

    def _en_disco(self) -> list[Archivo]:
        out = []
        for tipo, patron in self.patrones.items():
            rutas = [
                r
                for r in self.carpeta.glob("????-??-??/*.xlsx")
                if re.fullmatch(patron, r.name)
            ]
            if rutas:
                r = max(rutas, key=lambda x: (x.parent.name, x.name))
                out.append(Archivo("", tipo, date.fromisoformat(r.parent.name), r))
        return out

    def _publicados(self) -> list[Archivo]:
        pagina = descarga.leer_texto(urljoin(PORTAL, self.pagina))
        out = []
        for tipo, patron in self.patrones.items():
            url = enlace_mas_reciente(pagina, patron)
            if url is None:
                raise ValueError(f"{self.nombre}: la página no enlaza {patron}")
            fecha = descarga.last_modified(url)
            destino = self.carpeta / fecha.isoformat() / url.rsplit("/", 1)[-1]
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
