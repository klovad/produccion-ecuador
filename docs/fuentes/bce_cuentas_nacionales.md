# Perfil: cuentas nacionales, IMAEc y petróleo (BCE)

Muestra descargada el 2026-12-25 de `contenido.bce.fin.ec`. Son Excel de descarga directa: no
hace falta navegador. Cada archivo trae la serie completa, así que basta el más reciente.

| Archivo | Contenido | Periodo | Unidad |
|---|---|---|---|
| `vab_137_202603.xlsx` | VAB por 20 industrias, otros elementos y PIB | 2000.I–2026.III | miles de USD |
| `tou_137_202603.xlsx` | PIB por gasto (consumo, inversión, existencias, comercio exterior) | 2000.I–2026.III | miles de USD |
| `vab_4g_…`, `vab_p_np_…` | Lo mismo en 4 grupos, y petrolero / no petrolero | 2000.I–2026.III | miles de USD |
| `IMAEc_202610.xlsx` | Índice mensual de actividad: 6 ramas, impuestos netos y total | 2018-01–2026-10 | índice 2018 = 100 |
| `retropolacion_1965_2024p.xlsx` | PIB anual por gasto y por 33 industrias, nominal y real | 1965–2024 (p) | millones de USD |
| `bam_pib_2018_2024p.xlsx` | PIB por gasto (separa las ISFLSH) y por ingreso | 2018–2024 (p) | millones de USD |
| `mcn_tou_2018_2024p.xlsx` | Oferta y utilización: 239 productos × 76 industrias, nacional e importado | 2018–2024 (p) | miles de USD |
| `Boletin_retropolacion_regionales_…` | VAB total por provincia y cantón | 2007–2024 (p) | millones de USD |
| `cantonales/corrientes_<año>.xlsx` | VAB por cantón y 14 ramas; producción y consumo intermedio | un año por archivo, 2018–2024 (p) | miles de USD |
| `correlacionador_industrias.xlsx` | División CIIU ↔ industria de cuentas nacionales (CIE) | — | — |
| `SerieCifrasPetroleras.xlsx` | Producción, refinación, transporte, consumo, exportación y precios | 2007-01–2026-10 | miles de barriles, USD |

## Comprobado

- Suma de las 20 industrias = VAB, y VAB + otros elementos = PIB, en los 107 trimestres (nominal).
- PIB por gasto = PIB por producción en los 107 trimestres.
- La suma de los 4 trimestres da el PIB anual en todos los años de 2000 a 2024.
- El promedio trimestral del IMAEc es el índice del PIB real, sin diferencia desde 2018.
- Cantones = provincia en los 18 años; las 14 ramas = total del cantón en 2024.
- Petróleo: nacional = públicas + privadas + Amazonía Viva, con hasta 2,8 mil barriles de diferencia.

## Cuidados

- **Las series reales encadenadas no se suman**: las industrias no dan el VAB. Es propio del método.
- **"Petrolero" no es una industria**: no equivale a "Petróleo y minas" (2 551 frente a 3 045
  millones en 2026.III). Se guarda con su propio nombre.
- **Hay varias listas de industrias** (76, 33, 20, 14 y 6) y el BCE no publica un puente entre todas.
- **El correlacionador no siempre es uno a uno**: 10 divisiones CIIU caen en más de una industria y
  10 industrias en más de una división. La industria `09` de la TOU no aparece en él. Faltan las
  divisiones B05, C33, S95 y T98.
- **Códigos de cantón antiguos**: 0808, 0915, 0917, 0926 y 1706 no están en `ref.dim_canton`. Son
  cantones que hoy tienen código 23xx y 24xx. El 0 en esos años significa "no aplica".
- `bam_pib`, hoja de ingreso: junto a las notas al pie quedaron cifras sueltas de una versión
  anterior (2021 y 2022). No se leen.
- En petróleo, el 0 puede ser "la empresa o el producto no existía".

## No disponible

- **VAB por cantón y rama, 2007–2017**: el enlace de la página del BCE da 404 (2026-12-25). El
  total por cantón de esos años sí está en el boletín regional.
- **Matriz insumo-producto simétrica con base 2018**: no se encontró enlace en las páginas de
  cuentas temáticas ni de base 2007. Puede existir en otra página.
