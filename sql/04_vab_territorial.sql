-- Valor agregado bruto por cantón (BCE, cuentas regionales, dólares corrientes).
-- Perfil: docs/fuentes/bce_cuentas_regionales.md.

CREATE TABLE IF NOT EXISTS staging_produccion.vab_territorial (
    origen               TEXT NOT NULL CHECK (origen IN ('BOLETIN', 'RAMAS')),
    periodo              DATE NOT NULL,         -- 31 de diciembre
    nivel                TEXT NOT NULL CHECK (nivel IN ('PROVINCIA', 'CANTON')),
    codigo_reportado     TEXT NOT NULL,         -- código tal como viene en el archivo
    nombre_reportado     TEXT NOT NULL,
    codigo_inec          TEXT NOT NULL,         -- código vigente, resuelto por provincia y nombre
    rama                 TEXT NOT NULL,         -- TOTAL o el código de dim_industria (01-14)
    etiqueta_rama        TEXT NOT NULL,
    estado_cifra         TEXT NOT NULL CHECK (estado_cifra IN ('PROVISIONAL', 'SIN_MARCA')),
    valor_musd           NUMERIC(24, 10) NOT NULL,
    fecha_publicacion    DATE NOT NULL,
    source_file          TEXT NOT NULL,
    fecha_carga          TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_actualizacion  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (origen, periodo, nivel, codigo_inec, rama)
);

COMMENT ON COLUMN produccion.dim_industria.clasificacion IS 'Lista a la que pertenece: CN_TRIMESTRAL_20 (cuentas trimestrales), CN_ANUAL_33 (serie anual desde 1965) o CN_CANTONAL_14 (cuentas por cantón).';
COMMENT ON COLUMN produccion.dim_industria.codigo IS 'Código dentro de la lista. En CN_ANUAL_33 y CN_CANTONAL_14 es el del BCE; en CN_TRIMESTRAL_20 el BCE no publica código y es el orden de la columna.';
COMMENT ON COLUMN produccion.dim_industria.grupo IS 'Grupo del BCE en el boletín trimestral: RAMAS_PRIMARIAS, ENERGIA_E_INDUSTRIA, CONSTRUCCION o SERVICIOS. SIN_GRUPO_OFICIAL en las demás listas.';

INSERT INTO produccion.dim_industria (clasificacion, codigo, industria, grupo) VALUES
('CN_CANTONAL_14', '01', 'Agricultura, ganadería, silvicultura y pesca', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '02', 'Explotación de minas y canteras', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '03', 'Manufactura', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '04', 'Suministro de electricidad y de agua', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '05', 'Construcción', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '06', 'Comercio', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '07', 'Transporte, información y comunicaciones', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '08', 'Alojamiento y servicios de comida', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '09', 'Actividades financieras', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '10', 'Actividades profesionales e inmobiliarias', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '11', 'Administración pública', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '12', 'Enseñanza', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '13', 'Salud', 'SIN_GRUPO_OFICIAL'),
('CN_CANTONAL_14', '14', 'Otros servicios', 'SIN_GRUPO_OFICIAL')
ON CONFLICT (clasificacion, codigo) DO NOTHING;

CREATE TABLE IF NOT EXISTS produccion.puente_industria_ciiu (
    industria_id  INT NOT NULL REFERENCES produccion.dim_industria,
    actividad_id  INT NOT NULL REFERENCES ref.dim_actividad,
    completa      BOOLEAN NOT NULL,
    PRIMARY KEY (industria_id, actividad_id)
);
COMMENT ON TABLE produccion.puente_industria_ciiu IS 'Correspondencia oficial del BCE entre sus industrias y la CIIU 4.0. Hoy: las 14 ramas cantonales, por sección. Sirve para cruzar con las empresas por actividad.';
COMMENT ON COLUMN produccion.puente_industria_ciiu.industria_id IS 'Industria (dim_industria).';
COMMENT ON COLUMN produccion.puente_industria_ciiu.actividad_id IS 'Código CIIU en ref.dim_actividad.';
COMMENT ON COLUMN produccion.puente_industria_ciiu.completa IS 'true si todo el código CIIU cae en esta industria; false si se reparte entre varias (no repartir cifras).';

INSERT INTO produccion.puente_industria_ciiu (industria_id, actividad_id, completa)
SELECT i.industria_id, a.actividad_id, true
FROM (VALUES ('01', 'A'), ('02', 'B'), ('03', 'C'), ('04', 'D'), ('04', 'E'), ('05', 'F'), ('06', 'G'),
             ('07', 'H'), ('07', 'J'), ('08', 'I'), ('09', 'K'), ('10', 'L'), ('10', 'M'), ('10', 'N'),
             ('11', 'O'), ('12', 'P'), ('13', 'Q'), ('14', 'R'), ('14', 'S'), ('14', 'T'), ('14', 'U')) AS v (codigo, seccion)
JOIN produccion.dim_industria i ON i.clasificacion = 'CN_CANTONAL_14' AND i.codigo = v.codigo
JOIN ref.dim_actividad a ON a.ciiu_codigo = v.seccion
ON CONFLICT DO NOTHING;

CREATE TABLE IF NOT EXISTS produccion.fact_vab_canton_anio (
    fecha_id           INT NOT NULL REFERENCES ref.dim_fecha,
    canton_id          INT NOT NULL REFERENCES ref.dim_canton,
    estado_cifra       TEXT NOT NULL CHECK (estado_cifra IN ('PROVISIONAL', 'SIN_MARCA')),
    valor_musd         NUMERIC(24, 10) NOT NULL,
    fecha_publicacion  DATE NOT NULL,
    source_file        TEXT NOT NULL,
    fecha_carga        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (fecha_id, canton_id)
);
COMMENT ON TABLE produccion.fact_vab_canton_anio IS 'Valor agregado bruto total por año y cantón, en dólares corrientes, desde 2007. CUIDADO: entre 2017 y 2018 la serie de muchos cantones salta (2007-2017 es la retropolación del BCE); no leer ese cambio como crecimiento.';

CREATE TABLE IF NOT EXISTS produccion.fact_vab_canton_rama_anio (
    fecha_id           INT NOT NULL REFERENCES ref.dim_fecha,
    canton_id          INT NOT NULL REFERENCES ref.dim_canton,
    industria_id       INT NOT NULL REFERENCES produccion.dim_industria,
    estado_cifra       TEXT NOT NULL CHECK (estado_cifra IN ('PROVISIONAL', 'SIN_MARCA')),
    valor_musd         NUMERIC(24, 10) NOT NULL,
    fecha_publicacion  DATE NOT NULL,
    source_file        TEXT NOT NULL,
    fecha_carga        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (fecha_id, canton_id, industria_id)
);
COMMENT ON TABLE produccion.fact_vab_canton_rama_anio IS 'Valor agregado bruto por año, cantón y rama (14 ramas), en dólares corrientes, desde 2018. Las ramas suman el total del cantón en fact_vab_canton_anio.';
COMMENT ON COLUMN produccion.fact_vab_canton_rama_anio.industria_id IS 'Rama: dim_industria con clasificacion CN_CANTONAL_14.';

DO $$
DECLARE t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY['fact_vab_canton_anio', 'fact_vab_canton_rama_anio'] LOOP
        EXECUTE format('COMMENT ON COLUMN produccion.%I.fecha_id IS %L', t, '31 de diciembre del año (AAAAMMDD), en ref.dim_fecha.');
        EXECUTE format('COMMENT ON COLUMN produccion.%I.canton_id IS %L', t, 'Cantón vigente en ref.dim_canton. Los años anteriores a un cambio de provincia (Santa Elena, Santo Domingo, La Concordia) quedan en el cantón de hoy.');
        EXECUTE format('COMMENT ON COLUMN produccion.%I.estado_cifra IS %L', t, 'PROVISIONAL si el BCE marca el año con (p); SIN_MARCA en los demás.');
        EXECUTE format('COMMENT ON COLUMN produccion.%I.valor_musd IS %L', t, 'Valor en millones de USD corrientes. El BCE no publica la serie real por cantón.');
        EXECUTE format('COMMENT ON COLUMN produccion.%I.fecha_publicacion IS %L', t, 'Last-Modified del archivo en el servidor del BCE.');
        EXECUTE format('COMMENT ON COLUMN produccion.%I.source_file IS %L', t, 'Archivo de origen en data/raw/.');
    END LOOP;
END $$;

INSERT INTO meta_produccion.regla_calidad (codigo, descripcion, tabla, severidad, consulta) VALUES
('TER_D1', 'Rama cantonal fuera del catálogo, o con otro nombre', 'staging_produccion.vab_territorial', 'ERROR',
 $q$SELECT DISTINCT s.rama, s.etiqueta_rama, d.industria FROM staging_produccion.vab_territorial s
    LEFT JOIN produccion.dim_industria d ON d.clasificacion = 'CN_CANTONAL_14' AND d.codigo = s.rama
    WHERE s.rama <> 'TOTAL' AND d.industria IS DISTINCT FROM s.etiqueta_rama$q$),
('TER_F1', 'Fila cantonal del staging que no llegó a su hecho', 'produccion.fact_vab_canton_anio', 'ERROR',
 $q$SELECT s.origen, s.periodo, s.codigo_inec, s.rama FROM staging_produccion.vab_territorial s
    LEFT JOIN ref.dim_fecha f ON f.fecha = s.periodo LEFT JOIN ref.dim_canton c ON c.codigo_inec = s.codigo_inec
    LEFT JOIN produccion.dim_industria i ON i.clasificacion = 'CN_CANTONAL_14' AND i.codigo = s.rama
    LEFT JOIN produccion.fact_vab_canton_anio t ON s.origen = 'BOLETIN' AND t.fecha_id = f.fecha_id AND t.canton_id = c.canton_id
    LEFT JOIN produccion.fact_vab_canton_rama_anio r ON s.origen = 'RAMAS' AND r.fecha_id = f.fecha_id AND r.canton_id = c.canton_id AND r.industria_id = i.industria_id
    WHERE s.nivel = 'CANTON' AND NOT (s.origen = 'RAMAS' AND s.rama = 'TOTAL') AND t.fecha_id IS NULL AND r.fecha_id IS NULL$q$),
('TER_I1', 'Los cantones no suman su provincia, según el código reportado, ±0,01 musd', 'staging_produccion.vab_territorial', 'ERROR',
 $q$SELECT periodo, left(codigo_reportado, 2) AS provincia, sum(valor_musd) FILTER (WHERE nivel = 'CANTON') AS cantones,
           sum(valor_musd) FILTER (WHERE nivel = 'PROVINCIA') AS provincia_musd
    FROM staging_produccion.vab_territorial WHERE origen = 'BOLETIN' GROUP BY 1, 2
    HAVING abs(coalesce(sum(valor_musd) FILTER (WHERE nivel = 'CANTON'), 0) - coalesce(sum(valor_musd) FILTER (WHERE nivel = 'PROVINCIA'), 0)) > 0.01$q$),
('TER_I2', 'Las 14 ramas no suman el total del cantón en su archivo, ±0,001 musd', 'staging_produccion.vab_territorial', 'ERROR',
 $q$SELECT periodo, codigo_inec, count(*) FILTER (WHERE rama <> 'TOTAL') AS ramas, sum(valor_musd) FILTER (WHERE rama <> 'TOTAL') AS suma,
           max(valor_musd) FILTER (WHERE rama = 'TOTAL') AS total
    FROM staging_produccion.vab_territorial WHERE origen = 'RAMAS' GROUP BY 1, 2
    HAVING count(*) <> 15 OR abs(sum(valor_musd) FILTER (WHERE rama <> 'TOTAL') - max(valor_musd) FILTER (WHERE rama = 'TOTAL')) > 0.001$q$),
('TER_C1', 'El total del cantón difiere entre el boletín y el archivo por ramas, ±0,001 musd', 'staging_produccion.vab_territorial', 'WARN',
 $q$SELECT periodo, codigo_inec, b.valor_musd AS boletin, r.valor_musd AS ramas
    FROM (SELECT * FROM staging_produccion.vab_territorial WHERE origen = 'BOLETIN' AND nivel = 'CANTON') b
    FULL JOIN (SELECT * FROM staging_produccion.vab_territorial WHERE origen = 'RAMAS' AND rama = 'TOTAL') r USING (periodo, codigo_inec)
    WHERE periodo >= (SELECT min(periodo) FROM staging_produccion.vab_territorial WHERE origen = 'RAMAS')
      AND abs(b.valor_musd - r.valor_musd) > 0.001 IS NOT FALSE$q$),
('TER_C2', 'La suma de cantones difiere del VAB nacional, ±0,1 musd. WARN: se publican en archivos distintos', 'produccion.fact_vab_canton_anio', 'WARN',
 $q$SELECT fecha_id, t.suma, n.valor_musd FROM (SELECT fecha_id, sum(valor_musd) AS suma FROM produccion.fact_vab_canton_anio GROUP BY 1) t
    JOIN produccion.fact_pib_anio n USING (fecha_id) JOIN produccion.dim_concepto c USING (concepto_id)
    WHERE c.codigo = 'VAB' AND n.medida = 'NOMINAL' AND abs(t.suma - n.valor_musd) > 0.1$q$),
('TER_M1', 'Año con un número de cantones distinto del anterior', 'produccion.fact_vab_canton_anio', 'WARN',
 $q$SELECT * FROM (SELECT fecha_id, count(*) AS cantones, lag(count(*)) OVER (ORDER BY fecha_id) AS anterior
                   FROM produccion.fact_vab_canton_anio GROUP BY 1) x WHERE cantones < anterior$q$)
ON CONFLICT (codigo) DO NOTHING;

CREATE OR REPLACE VIEW produccion.vw_vab_canton_anio AS
SELECT f.anio, c.codigo_inec, c.canton, p.provincia, x.estado_cifra,
       CASE WHEN f.anio < 2018 THEN 'RETROPOLADO' ELSE 'BASE_2018' END AS tramo,
       x.valor_musd AS vab_musd,
       round(100 * x.valor_musd / sum(x.valor_musd) OVER (PARTITION BY f.anio, p.provincia_id), 2) AS pct_provincia,
       round(100 * x.valor_musd / sum(x.valor_musd) OVER (PARTITION BY f.anio), 2) AS pct_nacional
FROM produccion.fact_vab_canton_anio x
JOIN ref.dim_fecha f USING (fecha_id) JOIN ref.dim_canton c USING (canton_id) JOIN ref.dim_provincia p USING (provincia_id);
COMMENT ON VIEW produccion.vw_vab_canton_anio IS 'Valor agregado por cantón y año (millones de USD corrientes) y su peso en la provincia y en el país. Comparar solo años del mismo tramo: entre 2017 (RETROPOLADO) y 2018 (BASE_2018) la serie salta. La provincia es la de hoy.';

CREATE OR REPLACE VIEW produccion.vw_vab_canton_rama_anio AS
SELECT f.anio, c.codigo_inec, c.canton, p.provincia, i.codigo AS codigo_rama, i.industria AS rama, x.estado_cifra,
       x.valor_musd AS vab_musd,
       round(100 * x.valor_musd / nullif(sum(x.valor_musd) OVER (PARTITION BY f.anio, x.canton_id), 0), 2) AS pct_canton
FROM produccion.fact_vab_canton_rama_anio x
JOIN ref.dim_fecha f USING (fecha_id) JOIN ref.dim_canton c USING (canton_id) JOIN ref.dim_provincia p USING (provincia_id)
JOIN produccion.dim_industria i USING (industria_id);
COMMENT ON VIEW produccion.vw_vab_canton_rama_anio IS 'Valor agregado por cantón, rama y año desde 2018 (millones de USD corrientes) y peso de la rama en el cantón.';
