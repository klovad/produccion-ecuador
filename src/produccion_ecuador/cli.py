"""Línea de comandos: `uv run produccion-ecuador <etapa>` (etapas en nucleo_ecuador.cli)."""

import sys

from nucleo_ecuador.cli import crear_main

from produccion_ecuador.config.settings import DOMINIO
from produccion_ecuador.fuentes import FUENTES

main = crear_main(DOMINIO, FUENTES)

if __name__ == "__main__":
    sys.exit(main())
