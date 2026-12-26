# Modelo propuesto

Modelo completo del dominio, ya implementado (ver [`architecture.md`](architecture.md)). Esquemas: `produccion` (consumo), `meta_produccion` y
`staging_produccion` (internos). Fecha, cantón y CIIU se leen de `ref`.

## Dimensiones

| Tabla | Qué es |
|---|---|
| `dim_industria` | Industrias de cuatro listas del BCE (20, 33, 14 y 76), con la columna `clasificacion` |
| `dim_producto` | Los 230 productos de la tabla de oferta y utilización |
| `dim_concepto` | PIB, VAB total, consumo, inversión, exportaciones, remuneraciones, etc. |
| `dim_flujo` | Columnas de la oferta y utilización: industria que produce o compra, importación, consumo, etc. |
| `dim_serie_petroleo` | Serie, bloque (producción, refinación…), producto o empresa y unidad |
| `puente_industria_ciiu` | Correlacionador oficial; marca los casos que no son uno a uno |
| `puente_producto_cpc` | Correlacionador oficial de productos: CPC 2.0, producto, industria y clase CIIU |

## Hechos

| Tabla | Una fila es | Desde |
|---|---|---|
| `fact_vab_industria_trimestre` | trimestre × industria × medida × ajuste | 2000 |
| `fact_pib_trimestre` | trimestre × concepto × medida × ajuste | 2000 |
| `fact_vab_industria_anio` | año × industria × medida | 1965 |
| `fact_pib_anio` | año × concepto × medida | 1965 |
| `fact_imaec_mes` | mes × serie × ajuste (`dim_serie_imaec`) | 2018 |
| `fact_vab_canton_anio` | año × cantón (total) | 2007 |
| `fact_vab_canton_rama_anio` | año × cantón × rama | 2018 |
| `fact_oferta_utilizacion_anio` | año × producto × origen × industria o destino | 2018 |
| `fact_petroleo_mes` | mes × serie | 2007 |

`medida` = nominal o real encadenada. `ajuste` = bruto o desestacionalizado. Las cifras
provisionales se marcan con `estado_cifra` donde el BCE lo indica.

## Reglas

- Bloquean la carga: industrias = VAB, PIB igual por todos sus enfoques, ramas = cantón y
  cantones = provincia (solo series nominales). Trimestres = año solo avisa: el BCE publica
  ambas series en fechas distintas.
- No se guardan variaciones, contribuciones, per cápita ni promedios diarios.
- El valor en dólares de las exportaciones petroleras sigue en `banco_central`. Aquí van barriles
  y precios.
- Cada boletín revisa toda la serie. Se guarda el último valor y se conserva el archivo original.

## Orden

1. PIB trimestral y anual, e IMAEc.
2. VAB por cantón.
3. Petróleo.
4. Oferta y utilización y, a partir de ella, las relaciones entre industrias.
