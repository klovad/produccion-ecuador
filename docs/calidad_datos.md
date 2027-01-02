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
| `TER_D1` | Toda rama cantonal está en el catálogo y conserva su nombre | ERROR |
| `TER_F1` | Toda fila interna llega a su tabla de consumo | ERROR |
| `TER_I1` | Los cantones suman su provincia (±0,01 millones) | ERROR |
| `TER_I2` | Las 14 ramas suman el total del cantón (±0,001 millones) | ERROR |
| `TER_C1` | El total del cantón es igual en el boletín y en el archivo por ramas | WARN |
| `TER_C2` | Los cantones suman el VAB nacional | WARN |
| `TER_M1` | No disminuye el número de cantones de un año a otro | WARN |
| `PET_D1` | Las series cargadas son exactamente las del catálogo | ERROR |
| `PET_F1` | Toda fila interna llega a su tabla de consumo | ERROR |
| `PET_I1` | Las partes suman su total (±0,01 miles de barriles) | ERROR |
| `PET_C1` | El precio total de exportación es el promedio ponderado de los exportadores | WARN |
| `PET_V1` | No hay negativos, salvo los dos casos conocidos | WARN |
| `PET_M1` | No faltan meses en los volúmenes | WARN |
| `OU_D1` | Todo producto, flujo e industria está en el catálogo y conserva su nombre | ERROR |
| `OU_F1` | La tabla de consumo tiene las mismas cifras que la interna | ERROR |
| `OU_I1` | La oferta de cada producto es igual a su utilización (±0,001 millones) | ERROR |
| `OU_C1` | Producción menos consumo intermedio es el VAB anual | WARN |
| `CPC_D1` | Todo producto, industria y clase CIIU del correlacionador está en el catálogo, con su nombre | ERROR |
| `CPC_F1` | El puente tiene las mismas filas que la tabla interna | ERROR |
| `IMA_C1` | El promedio trimestral del IMAEc es el índice del PIB real | WARN |
| `REF_P1` | El puente entre industrias y CIIU tiene sus 134 pares | ERROR |

`CN_C2`, `CN_C3`, `IMA_C1`, `TER_C1`, `TER_C2` y `OU_C1` comparan archivos que el BCE publica en fechas distintas. Entre
una publicación y la otra pueden diferir sin que haya un error, por eso no bloquean.

Si falla `REF_P1`, las dimensiones comunes no estaban cargadas al instalar. En una base nueva
se corrige así: cargar `ref`, borrar los esquemas `produccion`, `staging_produccion` y
`meta_produccion`, y correr otra vez `migrate`.

Hoy no falla ninguna. Además, el 2026-12-25 se comparó la base con los Excel: las cifras por
industria, por cantón, de petróleo y de oferta y utilización son iguales, y las tasas de las vistas coinciden con las que publica el BCE.
