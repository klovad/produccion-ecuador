# Perfil: cifras del sector petrolero (BCE)

Muestra del 2026-12-25. Un Excel de descarga directa, `SerieCifrasPetroleras.xlsx`, enlazado en
`contenido.bce.fin.ec/cifras-del-sector-petrolero/`. Siempre se llama igual y trae la serie
completa: 2007-01 a 2026-10 (238 meses). El BCE marca todas las cifras como provisionales.

Una sola hoja, con una fila por serie y una columna por mes. Volúmenes en miles de barriles;
precios en USD por barril.

## Qué se carga

94 series: 75 de volumen y 19 de precios.

| Bloque | Contenido |
|---|---|
| `PRODUCCION`, `PRODUCCION_FISCALIZADA` | Total, empresas públicas y privadas |
| `CRUDO_RECIBIDO`, `CRUDO_PROCESADO` | Por refinería |
| `TRANSPORTE_OLEODUCTO` | SOTE y OCP |
| `EXPORTACION_CRUDO` | Por exportador y tipo de crudo (Oriente, Napo) |
| `PRODUCCION_DERIVADOS`, `IMPORTACION_DERIVADOS`, `CONSUMO_DERIVADOS`, `EXPORTACION_DERIVADOS` | Por producto |
| `PRECIO_EXPORTACION`, `PRECIO_IMPORTACION`, `PRECIO_VENTA_INTERNA`, `PRECIO_INTERNACIONAL` | Crudos, derivados, WTI y Brent |

No se cargan los promedios diarios ni las tasas (los calcula la vista), ni los valores en
dólares: son volumen × precio, y el valor exportado es del dominio `banco_central`.

## Comprobado

- Todas las partes suman su total en los 238 meses.
- El crudo de Amazonía Viva está dentro de las empresas públicas, aunque el cuadro lo muestre
  aparte.
- Siete series de volumen aparecen dos veces, con las mismas cifras (±0,001).
- El precio total de exportación es el promedio ponderado de los tres exportadores.

## Cuidados

- **Etiquetas repetidas.** Hay dos filas "EP Petroecuador" en la producción fiscalizada (se
  distinguen por la nota al pie) y nueve que solo dicen "Precio". Se reconocen por su posición.
- **El 0 en un volumen** también puede significar que la empresa o el producto no existía. La
  vigencia está en `dim_serie_petroleo.nota`.
- **El 0 o `-` en un precio** significa que no hubo exportación: no se carga. En un volumen, `-`
  es 0; la fila repetida lo confirma.
- **Refinería Lago Agrio**: el BCE no la suma al total procesado, porque es autoconsumo.
- **Negativos en la fuente**: consumo de la planta Lago Agrio (cinco meses; el BCE lo atribuye a paros y
  reinicios) y exportación de derivados de compañías privadas en 2016-06, con precio también
  negativo. Se guardan como vienen.
- **Precio de los derivados privados**: es ingreso entre volumen y va de 7 a 346 USD. No sirve
  como precio de mercado.
- **Cambios de empresa**: Petroamazonas EP se fusionó con EP Petroecuador al cerrar 2020. Para
  comparar en el tiempo, usar el total de empresas públicas.
