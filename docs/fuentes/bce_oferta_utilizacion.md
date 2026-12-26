# Perfil: oferta y utilización (BCE)

Muestra del 2026-12-25. Excel de descarga directa, `mcn_tou_2018_2024p.xlsx`, enlazado en
`contenido.bce.fin.ec/tabla-de-oferta-y-utilizacion-tou/`. Trae la serie completa, 2018–2024 (p),
en miles de USD.

Muestra, para cada producto, de dónde sale (qué industria lo produce o si se importa) y en qué se
usa (qué industria lo compra, consumo, inversión o exportación).

| Hojas | Contenido | ¿Se carga? |
|---|---|---|
| `Of_C18` … `Of_C24p` | Oferta a precios corrientes | Sí |
| `Dm_C18` … `Dm_C24p` | Utilización a precios corrientes | Sí |
| `Of_N-1_…`, `Dm_N-1_…` | Lo mismo a precios del año anterior | No |

Cada hoja tiene 230 productos y dos partidas de ajuste (ajuste CIF/FOB y compras directas), con
tres filas por producto: total, nacional e importado; y 76 industrias.

## Comprobado

- En las 14 hojas, cada fila y cada columna suma su total, sin diferencias.
- La oferta de cada producto es igual a su utilización, por separado en lo nacional y lo importado.
- Producción menos consumo intermedio = VAB anual en los siete años.

## Cuidados

- **Precios distintos.** La producción está a precios básicos; las compras, a precios de comprador
  (con impuestos y márgenes). Por producto cuadran porque la oferta incluye ambos.
- **Los impuestos se leen de la hoja de oferta.** En la de utilización solo está lleno el total.
- **Los márgenes suman cero**: lo que se añade a cada bien se resta en "Servicios comerciales".
- **Negativos normales**: subsidios, variación de existencias, márgenes y partidas de ajuste.
- **"Total CPE" cambia de escritura** (`Total_CPE`) en la oferta de 2023 y 2024.
- **Los ceros no se cargan.** Una combinación sin fila vale 0.

## Industria ↔ CIIU

`correlacionador_industrias.xlsx` (página de documentos metodológicos) relaciona las industrias con
las divisiones de la CIIU, por producción principal: 113 pares, en `puente_industria_ciiu`.

- 10 divisiones se reparten entre varias industrias (`completa = false`): agricultura (A01),
  alimentos (C10), bebidas, químicos, plásticos, minerales, enseñanza y salud. No se deben repartir
  cifras de empresas entre ellas.
- La industria `09` (apoyo a la agricultura) no aparece, ni las divisiones B05, C33, S95 y T98.

## Relación entre industrias

El BCE publica qué productos compra cada industria, no a qué industria se los compra.
`vw_relacion_industrias_anio` lo **estima**: reparte cada compra nacional entre las industrias que
producen ese producto, según su parte de la producción. Dos límites:

- Supone que todos los compradores reparten sus compras igual.
- El margen del comercio queda en quien fabrica el bien, así que las ventas de comercio salen
  menores de lo que son.
