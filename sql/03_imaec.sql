-- IMAEc: índice mensual de actividad económica coyuntural (BCE, 2018 = 100).
-- Perfil: docs/fuentes/bce_cuentas_nacionales.md.

CREATE TABLE IF NOT EXISTS staging_produccion.imaec (
    periodo              DATE NOT NULL,         -- último día del mes
    codigo_serie         TEXT NOT NULL,
    etiqueta             TEXT NOT NULL,
    ajuste               TEXT NOT NULL CHECK (ajuste IN ('BRUTO', 'AJUSTADO', 'CICLO')),
    indice               NUMERIC(20, 10) NOT NULL,
    fecha_publicacion    DATE NOT NULL,
    source_file          TEXT NOT NULL,
    fecha_carga          TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_actualizacion  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (periodo, codigo_serie, ajuste)
);

CREATE TABLE IF NOT EXISTS produccion.dim_serie_imaec (
    serie_imaec_id  SERIAL PRIMARY KEY,
    codigo          TEXT NOT NULL UNIQUE,
    serie           TEXT NOT NULL,
    corte           TEXT NOT NULL CHECK (corte IN ('TOTAL', 'ACTIVIDAD', 'PETROLERO')),
    nota            TEXT NOT NULL
);
COMMENT ON TABLE produccion.dim_serie_imaec IS 'Series del IMAEc: el total, las 6 ramas de actividad y los impuestos netos, y el corte petrolero / no petrolero.';
COMMENT ON COLUMN produccion.dim_serie_imaec.serie_imaec_id IS 'Llave sustituta.';
COMMENT ON COLUMN produccion.dim_serie_imaec.codigo IS 'Código propio de este repositorio.';
COMMENT ON COLUMN produccion.dim_serie_imaec.serie IS 'Nombre tal como lo publica el BCE.';
COMMENT ON COLUMN produccion.dim_serie_imaec.corte IS 'TOTAL; ACTIVIDAD (ramas e impuestos netos) o PETROLERO (petrolero y no petrolero).';
COMMENT ON COLUMN produccion.dim_serie_imaec.nota IS 'Qué incluye, según el BCE.';

INSERT INTO produccion.dim_serie_imaec (codigo, serie, corte, nota) VALUES
('IMAEC', 'IMAEc', 'TOTAL', 'Su promedio trimestral es el índice del PIB real.'),
('AGRICULTURA_PESCA', 'Agricultura, ganadería, silvicultura y pesca', 'ACTIVIDAD', 'Rama de actividad.'),
('PETROLEO_MINAS', 'Petróleo y minas', 'ACTIVIDAD', 'Incluye la extracción de petróleo crudo y actividades mineras.'),
('MANUFACTURA', 'Manufactura', 'ACTIVIDAD', 'Rama de actividad.'),
('CONSTRUCCION', 'Construcción', 'ACTIVIDAD', 'Rama de actividad.'),
('COMERCIO', 'Comercio', 'ACTIVIDAD', 'Rama de actividad.'),
('SERVICIOS', 'Servicios', 'ACTIVIDAD', 'Rama de actividad.'),
('IMPUESTOS_NETOS', 'Impuestos netos sobre los productos', 'ACTIVIDAD', 'No es una industria.'),
('PETROLERO', 'IMAEc Petrolero', 'PETROLERO', 'Incluye la extracción de petróleo crudo y refinados.'),
('NO_PETROLERO', 'IMAEc no petrolero', 'PETROLERO', 'El resto de la actividad.')
ON CONFLICT (codigo) DO NOTHING;

CREATE TABLE IF NOT EXISTS produccion.fact_imaec_mes (
    fecha_id           INT NOT NULL REFERENCES ref.dim_fecha,
    serie_imaec_id     INT NOT NULL REFERENCES produccion.dim_serie_imaec,
    ajuste             TEXT NOT NULL CHECK (ajuste IN ('BRUTO', 'AJUSTADO', 'CICLO')),
    indice             NUMERIC(20, 10) NOT NULL,
    fecha_publicacion  DATE NOT NULL,
    source_file        TEXT NOT NULL,
    fecha_carga        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (fecha_id, serie_imaec_id, ajuste)
);
COMMENT ON TABLE produccion.fact_imaec_mes IS 'Índice mensual de actividad económica (IMAEc) desde 2018-01, 2018 = 100. Último valor publicado: el BCE revisa toda la serie cada mes. Filtrar siempre ajuste.';
COMMENT ON COLUMN produccion.fact_imaec_mes.fecha_id IS 'Último día del mes (AAAAMMDD), en ref.dim_fecha.';
COMMENT ON COLUMN produccion.fact_imaec_mes.serie_imaec_id IS 'Serie (dim_serie_imaec).';
COMMENT ON COLUMN produccion.fact_imaec_mes.ajuste IS 'BRUTO: datos originales. AJUSTADO: sin estacionalidad; es la serie de las tasas que difunde el BCE. CICLO: componente ciclo que publica el BCE.';
COMMENT ON COLUMN produccion.fact_imaec_mes.indice IS 'Índice de volumen encadenado, 2018 = 100.';
COMMENT ON COLUMN produccion.fact_imaec_mes.fecha_publicacion IS 'Last-Modified del archivo en el servidor del BCE.';
COMMENT ON COLUMN produccion.fact_imaec_mes.source_file IS 'Archivo de origen en data/raw/.';

INSERT INTO meta_produccion.regla_calidad (codigo, descripcion, tabla, severidad, consulta) VALUES
('IMA_D1', 'Serie del IMAEc fuera del catálogo, o con otro nombre', 'staging_produccion.imaec', 'ERROR',
 $q$SELECT DISTINCT s.codigo_serie, s.etiqueta, d.serie FROM staging_produccion.imaec s
    LEFT JOIN produccion.dim_serie_imaec d ON d.codigo = s.codigo_serie WHERE d.serie IS DISTINCT FROM s.etiqueta$q$),
('IMA_F1', 'Fila del staging del IMAEc que no llegó al hecho', 'produccion.fact_imaec_mes', 'ERROR',
 $q$SELECT s.periodo, s.codigo_serie, s.ajuste FROM staging_produccion.imaec s
    LEFT JOIN ref.dim_fecha f ON f.fecha = s.periodo LEFT JOIN produccion.dim_serie_imaec d ON d.codigo = s.codigo_serie
    LEFT JOIN produccion.fact_imaec_mes x ON x.fecha_id = f.fecha_id AND x.serie_imaec_id = d.serie_imaec_id AND x.ajuste = s.ajuste
    WHERE x.fecha_id IS NULL$q$),
('IMA_V1', 'Índice del IMAEc no positivo', 'produccion.fact_imaec_mes', 'ERROR',
 $q$SELECT fecha_id, serie_imaec_id, ajuste, indice FROM produccion.fact_imaec_mes WHERE indice <= 0$q$),
('IMA_M1', 'Meses faltantes en el IMAEc', 'produccion.fact_imaec_mes', 'WARN',
 $q$SELECT g::date AS mes FROM (SELECT min(periodo) AS a, max(periodo) AS b FROM staging_produccion.imaec) r
    CROSS JOIN LATERAL generate_series(date_trunc('month', r.a), r.b, interval '1 month') g
    WHERE NOT EXISTS (SELECT 1 FROM staging_produccion.imaec s WHERE date_trunc('month', s.periodo) = g)$q$),
('IMA_C1', 'El promedio trimestral del IMAEc difiere del índice del PIB real, ±0,01 puntos. WARN: se publican en fechas distintas', 'produccion.fact_imaec_mes', 'WARN',
 $q$WITH p AS (SELECT f.anio, f.trimestre, x.valor_musd FROM produccion.fact_pib_trimestre x JOIN ref.dim_fecha f USING (fecha_id)
               JOIN produccion.dim_concepto c USING (concepto_id) WHERE c.codigo = 'PIB' AND x.medida = 'REAL_2018' AND x.ajuste = 'BRUTO'),
         i AS (SELECT f.anio, f.trimestre, avg(x.indice) AS imaec FROM produccion.fact_imaec_mes x JOIN ref.dim_fecha f USING (fecha_id)
               JOIN produccion.dim_serie_imaec d USING (serie_imaec_id) WHERE d.codigo = 'IMAEC' AND x.ajuste = 'BRUTO'
               GROUP BY 1, 2 HAVING count(*) = 3)
    SELECT anio, trimestre, i.imaec, 100 * p.valor_musd / b.base AS pib FROM p JOIN i USING (anio, trimestre)
    CROSS JOIN (SELECT avg(valor_musd) AS base FROM p WHERE anio = 2018) b
    WHERE abs(i.imaec - 100 * p.valor_musd / b.base) > 0.01$q$)
ON CONFLICT (codigo) DO NOTHING;

CREATE OR REPLACE VIEW produccion.vw_imaec_mes AS
WITH p AS (
    SELECT f.fecha, f.anio, f.mes, d.codigo, d.serie, d.corte,
           max(x.indice) FILTER (WHERE x.ajuste = 'BRUTO') AS indice,
           max(x.indice) FILTER (WHERE x.ajuste = 'AJUSTADO') AS indice_ajustado,
           max(x.indice) FILTER (WHERE x.ajuste = 'CICLO') AS ciclo
    FROM produccion.fact_imaec_mes x
    JOIN ref.dim_fecha f USING (fecha_id) JOIN produccion.dim_serie_imaec d USING (serie_imaec_id)
    GROUP BY 1, 2, 3, 4, 5, 6)
SELECT p.*, round(100 * (indice_ajustado / nullif(lag(indice_ajustado, 12) OVER w, 0) - 1), 2) AS var_interanual_pct,
       round(100 * (indice_ajustado / nullif(lag(indice_ajustado, 1) OVER w, 0) - 1), 2) AS var_mensual_pct
FROM p WINDOW w AS (PARTITION BY codigo ORDER BY fecha);
COMMENT ON VIEW produccion.vw_imaec_mes IS 'Actividad económica mensual (IMAEc, 2018 = 100): índice original, sin estacionalidad y componente ciclo. Las variaciones salen de la serie sin estacionalidad, igual que las que difunde el BCE.';
