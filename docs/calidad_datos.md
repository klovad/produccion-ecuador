# Reglas de calidad

Cada regla es una consulta en `meta_produccion.regla_calidad` que devuelve las filas que
fallan. `ERROR` revierte la carga de la fuente; `WARN` solo deja registro.

| Código | Qué revisa | Nivel |
|---|---|---|
| `CN_D1` | Toda industria está en el catálogo y conserva su nombre | ERROR |
| `CN_D2` | Todo concepto está en el catálogo | ERROR |
| `CN_F1` | Toda fila interna llega a su tabla de consumo | ERROR |
| `CN_I1` | Las industrias suman el VAB (nominal, ±0,001 millones) | ERROR |
| `CN_I2` | El PIB cuadra por producción, gasto, ingreso y petrolero / no petrolero (nominal, ±0,001) | ERROR |
| `CN_C1` | Los archivos del boletín trimestral traen las mismas cifras comunes | ERROR |
| `CN_C2` | Los dos archivos anuales traen las mismas cifras comunes | WARN |
| `CN_C3` | Los cuatro trimestres suman el año | WARN |
| `CN_M1` | No faltan trimestres ni años | WARN |
| `IMA_D1` | Toda serie del IMAEc está en el catálogo y conserva su nombre | ERROR |
| `IMA_F1` | Toda fila interna llega a su tabla de consumo | ERROR |
| `IMA_V1` | El índice es positivo | ERROR |
| `IMA_M1` | No faltan meses | WARN |
| `IMA_C1` | El promedio trimestral del IMAEc es el índice del PIB real | WARN |

`CN_C2`, `CN_C3` e `IMA_C1` comparan archivos que el BCE publica en fechas distintas. Entre
una publicación y la otra pueden diferir sin que haya un error, por eso no bloquean.

Hoy no falla ninguna. Además, el 2026-12-25 se comparó la base con los Excel: las cifras por
industria son iguales, y las tasas de las vistas coinciden con las que publica el BCE.
