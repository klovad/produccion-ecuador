# Arquitectura

Igual que el resto del ecosistema: una sola base, SQL puro de `staging` a consumo y una
carpeta de código por fuente.

```
contenido.bce.fin.ec (Excel)
  → descarga directa a data/raw/<fuente>/<Last-Modified>/   (sha256 en meta_produccion.source_files)
  → lector estricto por archivo: valida hojas, encabezados, periodos y números
  → staging_produccion.<tabla>   (COPY + actualización solo de lo que cambió)
  → refresco.sql de la fuente → produccion.fact_*
  → reglas de calidad (ERROR revierte la carga de la fuente)
```

## Código

| Ruta | Contenido |
|---|---|
| `src/produccion_ecuador/fuentes/<nombre>/` | Una carpeta por fuente: qué archivos busca, su lector y su `refresco.sql` |
| `src/produccion_ecuador/nucleo/cuadro.py` | Lectura estricta de los cuadros del BCE |
| `src/produccion_ecuador/nucleo/cuentas.py` | Búsqueda del archivo más reciente y carga, común a las fuentes |
| `src/produccion_ecuador/nucleo/geografia.py` | Cantón del BCE → código INEC, por provincia y nombre |
| `sql/NN_*.sql` | Migraciones; registro en `meta_produccion.schema_migrations` |

Lo común a todos los repositorios viene de [`nucleo-ecuador`](https://github.com/klovad/nucleo-ecuador).

## Fuentes

| Fuente | Archivos | Tablas |
|---|---|---|
| `cuentas_trimestrales` | `vab_…`, `tou_…`, `vab_p_np_…` | `fact_vab_industria_trimestre`, `fact_pib_trimestre` |
| `cuentas_anuales` | `retropolacion_1965_…`, `bam_pib_2018_…` | `fact_vab_industria_anio`, `fact_pib_anio` |
| `imaec` | `IMAEc_…` | `fact_imaec_mes` |
| `vab_cantonal` | `Boletin_retropolacion_regionales_…`, `corrientes_<año>…` | `fact_vab_canton_anio`, `fact_vab_canton_rama_anio` |
| `petroleo` | `SerieCifrasPetroleras.xlsx` | `fact_petroleo_mes` |
| `oferta_utilizacion` | `mcn_tou_2018_…` | `fact_oferta_utilizacion_anio` |
| `producto_cpc` | `correlacionador_productos.xlsx` | `puente_producto_cpc` |

## Modelo (esquema `produccion`)

```
dim_industria ───< fact_vab_industria_trimestre / fact_vab_industria_anio
dim_concepto ────< fact_pib_trimestre / fact_pib_anio
dim_serie_imaec ─< fact_imaec_mes
dim_serie_petroleo ─< fact_petroleo_mes
ref.dim_canton ──< fact_vab_canton_anio / fact_vab_canton_rama_anio >── dim_industria
dim_producto, dim_flujo ─< fact_oferta_utilizacion_anio     (dim_flujo → dim_industria)
dim_producto, dim_industria ─< puente_producto_cpc >── ref.dim_actividad   (CPC 2.0 a 9 dígitos)
dim_industria ───< puente_industria_ciiu >── ref.dim_actividad   (14 ramas ↔ sección; 76 industrias ↔ división)
ref.dim_fecha en todos los hechos (fecha_id = último día del periodo)
```

| Tabla | Una fila es | Filas (2026-12-25) |
|---|---|---|
| `fact_vab_industria_trimestre` | trimestre × industria × medida × ajuste | 8.560 |
| `fact_pib_trimestre` | trimestre × concepto × medida × ajuste | 4.494 |
| `fact_vab_industria_anio` | año × industria × medida | 3.960 |
| `fact_pib_anio` | año × concepto × medida | 1.284 |
| `fact_imaec_mes` | mes × serie × ajuste | 3.180 |
| `fact_vab_canton_anio` | año × cantón | 3.975 |
| `fact_vab_canton_rama_anio` | año × cantón × rama | 21.658 |
| `fact_petroleo_mes` | mes × serie | 21.551 |
| `fact_oferta_utilizacion_anio` | año × producto × origen × flujo | 56.852 |
| `puente_producto_cpc` | código CPC × producto × industria | 19.227 |

- `medida`: `NOMINAL` o `REAL_2018` (encadenada).
- `ajuste`: `BRUTO` o `AJUSTADO` (sin estacionalidad). El IMAEc agrega `CICLO`.
- `estado_cifra` (solo anual): `PROVISIONAL` si el BCE marca el año con `(p)`.

Vistas, con las variaciones ya calculadas: `vw_pib_trimestre`, `vw_vab_industria_trimestre`,
`vw_pib_anio`, `vw_vab_industria_anio` y `vw_imaec_mes`. Por cantón, con su peso en la
provincia y el país: `vw_vab_canton_anio` y `vw_vab_canton_rama_anio`. Petróleo, con
promedio diario: `vw_petroleo_mes`. Industrias: `vw_oferta_utilizacion_anio`,
`vw_industria_insumos_anio` y `vw_relacion_industrias_anio` (esta última es una estimación).

## Cruces con otros dominios

La población es de `hogares`. PIB per cápita:

```sql
SELECT p.anio, p.nominal_musd * 1e6 / h.poblacion AS pib_per_capita_usd
FROM produccion.vw_pib_anio p
JOIN (SELECT f.anio, sum(v.poblacion_n) AS poblacion
      FROM hogares.vw_poblacion_canton_anio v JOIN ref.dim_fecha f USING (fecha_id)
      GROUP BY f.anio) h USING (anio)
WHERE p.codigo = 'PIB' ORDER BY p.anio;
```
