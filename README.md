# Producción del Ecuador: datos abiertos

Reúne en Postgres los datos públicos de lo que produce el país, según el Banco Central del
Ecuador (BCE): el PIB, cuánto aporta cada industria, cómo se mueve la actividad mes a mes y
cuánto petróleo se produce y exporta.

Es parte del proyecto [Datos económicos del Ecuador](https://github.com/klovad/economia-ecuador-docs),
que explica cómo se conecta con los demás temas.

## Qué contiene

| Tema | Qué hay | Desde |
|---|---|---|
| PIB trimestral | Total, por gasto, por 20 industrias, petrolero y no petrolero | 2000 |
| PIB anual | Total, por gasto y por 33 industrias | 1965 |
| PIB anual por producción y por ingreso | Producción, remuneraciones, excedente, ingreso mixto | 2018 |
| Actividad mensual (IMAEc) | Índice total, 6 ramas, petrolero y no petrolero | 2018 |
| Valor agregado por cantón | Total de cada cantón | 2007 |
| Valor agregado por cantón y rama | 14 ramas de actividad | 2018 |
| Petróleo mensual | Producción, refinación, transporte, exportación y consumo, en barriles | 2007 |
| Precios del petróleo | Crudos Oriente y Napo, derivados, WTI y Brent | 2007 |
| Oferta y utilización | Qué produce y qué compra cada industria: 230 productos, 76 industrias | 2018 |
| Productos ↔ CPC y CIIU | A qué producto e industria del BCE corresponde cada código CPC 2.0 | – |

Lo que falta está en la [hoja de ruta](docs/roadmap.md).

## Cómo funciona

1. **Descarga** el Excel oficial más reciente y lo guarda sin cambios en `data/raw/`.
2. **Lee** los cuadros de forma estricta: si cambia un encabezado o falta una cifra, se
   detiene; no adivina.
3. **Revisa** con reglas de calidad: que las industrias sumen el valor agregado y que el PIB
   dé lo mismo por todos sus enfoques. Un error grave impide publicar.
4. **Publica** las tablas y vistas para consultar.

## Cómo usarlo

**Antes de empezar** necesitas [uv](https://docs.astral.sh/uv/) y la base compartida ya
creada, con las dimensiones comunes (`ref`). Los pasos y el orden están en la
[guía general](https://github.com/klovad/economia-ecuador-docs#3-cómo-ponerlo-en-marcha).

```powershell
# 1. Instalar
uv sync

# 2. Configurar: copia el ejemplo y pon en .env la contraseña de tu base
copy .env.example .env

# 3. Crear las tablas
uv run produccion-ecuador migrate

# 4. Ver las fuentes disponibles
uv run produccion-ecuador fuentes

# 5. Descargar y cargar todo, o solo una fuente
uv run produccion-ecuador actualizar
uv run produccion-ecuador actualizar --fuentes imaec
```

`actualizar` se puede repetir: solo carga lo nuevo.

**Primera consulta:** el PIB de los últimos trimestres y su crecimiento.

```sql
SELECT fecha, nominal_musd, var_interanual_pct, var_trimestral_pct
FROM produccion.vw_pib_trimestre WHERE codigo = 'PIB' ORDER BY fecha DESC LIMIT 8;
```

**Petróleo:** producción por día (miles de barriles) y precio de exportación.

```sql
SELECT fecha, max(promedio_diario) FILTER (WHERE codigo = 'PROD_TOTAL') AS produccion_diaria,
       max(valor) FILTER (WHERE codigo = 'PRECIO_EXPO_TOTAL') AS precio_usd,
       max(valor) FILTER (WHERE codigo = 'PRECIO_WTI') AS wti_usd
FROM produccion.vw_petroleo_mes GROUP BY fecha ORDER BY fecha DESC LIMIT 12;
```

## Antes de sumar o comparar

- **Nominal o real.** El nominal está en dólares de cada año. El real quita el efecto de los
  precios (base 2018) y sirve para medir crecimiento.
- **Las series reales no se suman.** Las industrias reales no dan el PIB real: es propio del
  método encadenado que usa el BCE.
- **Bruto o ajustado.** El ajustado quita el efecto de la época del año. Las variaciones que
  difunde el BCE salen de esa serie, y las de las vistas también.
- **Cuatro listas de industrias.** La trimestral (20), la anual (33), la cantonal (14) y la de
  oferta y utilización (76) no son comparables entre sí.
- **Oferta y utilización: elige una de las dos.** Suman lo mismo; juntas cuentan doble.
- **Quién le compra a quién es una estimación.** `vw_relacion_industrias_anio` no es una cifra
  del BCE; el método está en [su perfil](docs/fuentes/bce_oferta_utilizacion.md).
- **Cantones: no compares 2017 con 2018.** Ahí cambia la forma de cálculo del BCE y muchos
  cantones saltan. La columna `tramo` de `vw_vab_canton_anio` separa los dos periodos.
- **Cantones: solo hay valores nominales.** El BCE no publica la serie real.
- **Petróleo: elige la serie antes de sumar.** La tabla tiene totales, partes y precios. En
  `vw_petroleo_mes`, `codigo_padre` indica a qué total pertenece cada parte.
- **Petróleo: compara promedios diarios.** Los meses no tienen los mismos días; la vista ya
  trae `promedio_diario`.
- **Las cifras cambian.** El BCE revisa toda la serie en cada boletín; aquí queda el último
  valor publicado.

## Esquemas en la base

| Esquema | Para qué sirve |
|---|---|
| `produccion` | **Datos para consultar** |
| `ref` | Dimensiones compartidas: fechas, territorio, actividades, países |
| `staging_produccion` | Interno: datos limpios antes de publicar |
| `meta_produccion` | Interno: registro de cargas y resultados de calidad |

## Documentación

| Si quieres… | Lee |
|---|---|
| entender las tablas y cómo se relacionan | [`docs/architecture.md`](docs/architecture.md) |
| conocer cada archivo y sus particularidades | [`docs/fuentes/`](docs/fuentes/) |
| ver las reglas de calidad | [`docs/calidad_datos.md`](docs/calidad_datos.md) |
| saber por qué se hizo así | [`docs/decisiones.md`](docs/decisiones.md) |
| ver lo hecho y lo que falta | [`docs/roadmap.md`](docs/roadmap.md) |

## Probar cambios

```powershell
uv run ruff check .
uv run ruff format --check .
uv run pytest    # no necesita base ni internet
```
