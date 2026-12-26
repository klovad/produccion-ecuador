# Decisiones de diseño (produccion-ecuador)

Las de todo el ecosistema están en
[`decisiones_globales.md`](https://github.com/klovad/economia-ecuador-docs/blob/main/decisiones_globales.md).
Aquí van solo las propias.

| # | Decisión | Por qué |
|---|---|---|
| PR1 | **Una tabla para industrias y otra para el PIB y sus componentes** | Sumar industrias junto con totales duplicaría el PIB |
| PR2 | **Todo en millones de USD** | El BCE publica lo trimestral en miles y lo anual en millones |
| PR3 | **Cada lista de industrias conserva su `clasificacion`** | El BCE no publica un puente entre la de 20 y la de 33 |
| PR4 | **Los 4 grupos del boletín son una columna de `dim_industria`** | En nominal son sumas de industrias; en real no se suman, así que no se ofrecen |
| PR5 | **No se guardan variaciones, índices de precios ni contribuciones** | Las variaciones se calculan en las vistas y los precios son nominal / real. Las contribuciones no se ofrecen por ahora |
| PR6 | **Se guarda solo el último valor publicado** | El BCE revisa toda la serie; el archivo original de cada descarga queda en `data/raw/` |
| PR7 | **El IMAEc tiene su propia dimensión** | Sus columnas mezclan ramas, impuestos y totales: no son solo industrias |
| PR8 | **Las comparaciones entre publicaciones distintas avisan, no bloquean** | El BCE las actualiza en fechas diferentes |
| PR9 | **Las dimensiones se crean junto con su fuente** | No dejar tablas vacías |
| PR10 | **El cantón se resuelve por provincia y nombre, no por código** | De 2018 a 2022 el BCE numera mal cuatro cantones de Napo; por código, sus cifras irían a otro cantón |
| PR11 | **Los cantones que cambiaron de provincia quedan en el cantón de hoy** | Es el mismo territorio; el código antiguo se conserva en `staging_produccion` |
| PR12 | **El salto 2017–2018 se marca con `tramo` y no se corrige** | Empalmar la serie sería inventar cifras |
| PR13 | **De petróleo se guardan volúmenes y precios, no valores en dólares** | El BCE los calcula como volumen × precio, y el valor exportado es del dominio `banco_central` |
| PR14 | **Un precio 0 no se carga** | Significa que ese mes no hubo exportación, no que el precio fuera cero |
| PR15 | **El cuadro de petróleo se lee por posición y nombre de cada fila** | Hay etiquetas repetidas (dos "EP Petroecuador", nueve "Precio"); un cambio del BCE detiene la carga |
| PR16 | **En oferta y utilización no se guardan ceros ni subtotales** | La matriz está casi vacía; los subtotales se usan para comprobar la lectura |
| PR17 | **No se cargan las hojas a precios del año anterior** | Sirven para construir series encadenadas, que el BCE ya publica |
| PR18 | **La relación entre industrias es una vista marcada como estimación** | El BCE no publica a qué industria le compra cada una; se reparte según la producción de cada producto |
| PR19 | **El puente CPC guarda el código de 9 dígitos y la clase CIIU de 4** | La ENESEM trae 9 dígitos en bienes y solo 4 en servicios, donde hace falta la clase CIIU para identificar el producto |
