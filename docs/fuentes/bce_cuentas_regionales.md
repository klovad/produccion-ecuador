# Perfil: valor agregado por cantón (BCE, cuentas regionales)

Muestra del 2026-12-25. Excel de descarga directa, en dólares corrientes.

| Archivo | Contenido | Periodo | Unidad |
|---|---|---|---|
| `Boletin_retropolacion_regionales_2007_2024p_val.xlsx` | VAB total por provincia y por cantón | 2007–2024 (p) | millones de USD |
| `corrientes_<año>d.xlsx`, `corrientes_<año>_cant_d.xlsx` | VAB por cantón y 14 ramas; producción y consumo intermedio | un año por archivo, 2018–2023 | miles de USD |
| `corrientes_2024_cant_p.xlsx` | Lo mismo, provisional | 2024 | miles de USD |

La `d` o la `p` del nombre distinguen la versión final de la provisional. Si hay las dos, se
carga la `d`.

## Comprobado

- 221 cantones y 14 ramas en los siete años, sin celdas vacías ni negativas.
- Las ramas suman el total del cantón, los cantones suman su provincia y todos suman el VAB
  nacional (diferencia máxima 0,0003 millones).
- El total por cantón es igual en el boletín y en el archivo por ramas, una vez corregidos los
  códigos de Napo.

## Cuidados

- **Cuatro cantones de Napo tienen el código equivocado** en los archivos por ramas de 2018 a
  2022. Desde 2023 están bien. Por eso el cantón se busca por nombre:

  | Cantón | Código en 2018–2022 | Código INEC |
  |---|---|---|
  | Archidona | 1502 | 1503 |
  | El Chaco | 1503 | 1504 |
  | Quijos | 1504 | 1507 |
  | Carlos Julio Arosemena Tola | 1505 | 1509 |

- **Salto entre 2017 y 2018.** De un año a otro, 32 de los 221 cantones cambian más de 50 %; en
  los demás años son 11 como máximo. Los valores de 2007 a 2017 son una retropolación. Ese
  cambio no es crecimiento.
- **Cantones que cambiaron de provincia.** Vienen dos veces, con su código antiguo y con el
  nuevo, sin años en común: Salinas, Santa Elena y La Libertad (Guayas → Santa Elena), Santo
  Domingo (Pichincha → Santo Domingo de los Tsáchilas) y La Concordia (Esmeraldas → Santo
  Domingo de los Tsáchilas, desde 2012 en esta serie).
- **El 0 tiene dos sentidos.** En el total significa que el cantón no existía (Quinsaloma antes
  de 2010) y se omite. En una rama significa que el cantón no tiene esa actividad y se guarda.
- Sevilla Don Bosco (1413), cantón nuevo, y las zonas 9006 y 9009 no aparecen en la fuente.

## No se carga

- Producción y consumo intermedio por cantón, y el VAB provincial por industria: están en los
  mismos archivos y se pueden agregar después.
- Participaciones y per cápita: se calculan.
- El detalle por ramas de 2007–2017: el enlace de la página del BCE da 404.
