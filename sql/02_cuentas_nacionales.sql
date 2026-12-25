-- PIB y valor agregado bruto (VAB) por industria, trimestral y anual (BCE, base 2018).
-- Perfil: docs/fuentes/bce_cuentas_nacionales.md.

CREATE TABLE IF NOT EXISTS staging_produccion.cuenta_nacional (
    origen               TEXT NOT NULL,         -- archivo lógico de donde sale la cifra
    periodicidad         TEXT NOT NULL CHECK (periodicidad IN ('TRIMESTRAL', 'ANUAL')),
    periodo              DATE NOT NULL,         -- último día del periodo
    clasificacion        TEXT NOT NULL,         -- lista de industrias, o CONCEPTO
    codigo               TEXT NOT NULL,
    etiqueta             TEXT NOT NULL,         -- nombre tal como lo publica el BCE
    medida               TEXT NOT NULL CHECK (medida IN ('NOMINAL', 'REAL_2018')),
    ajuste               TEXT NOT NULL CHECK (ajuste IN ('BRUTO', 'AJUSTADO')),
    estado_cifra         TEXT NOT NULL CHECK (estado_cifra IN ('PROVISIONAL', 'SIN_MARCA')),
    valor_musd           NUMERIC(24, 10) NOT NULL,
    fecha_publicacion    DATE NOT NULL,
    source_file          TEXT NOT NULL,
    fecha_carga          TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_actualizacion  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (origen, periodo, clasificacion, codigo, medida, ajuste)
);

CREATE TABLE IF NOT EXISTS produccion.dim_industria (
    industria_id   SERIAL PRIMARY KEY,
    clasificacion  TEXT NOT NULL,
    codigo         TEXT NOT NULL,
    industria      TEXT NOT NULL,
    grupo          TEXT NOT NULL,
    UNIQUE (clasificacion, codigo)
);
COMMENT ON TABLE produccion.dim_industria IS 'Industrias de cada lista que usa el BCE en cuentas nacionales. Las listas no son comparables entre sí: filtrar siempre por clasificacion.';
COMMENT ON COLUMN produccion.dim_industria.industria_id IS 'Llave sustituta.';
COMMENT ON COLUMN produccion.dim_industria.clasificacion IS 'Lista a la que pertenece: CN_TRIMESTRAL_20 (cuentas trimestrales) o CN_ANUAL_33 (serie anual desde 1965).';
COMMENT ON COLUMN produccion.dim_industria.codigo IS 'Código dentro de la lista. En CN_ANUAL_33 es el del BCE; en CN_TRIMESTRAL_20 el BCE no publica código y es el orden de la columna.';
COMMENT ON COLUMN produccion.dim_industria.industria IS 'Nombre tal como lo publica el BCE.';
COMMENT ON COLUMN produccion.dim_industria.grupo IS 'Grupo del BCE en el boletín trimestral: RAMAS_PRIMARIAS, ENERGIA_E_INDUSTRIA, CONSTRUCCION o SERVICIOS. SIN_GRUPO_OFICIAL en la lista anual.';

INSERT INTO produccion.dim_industria (clasificacion, codigo, industria, grupo) VALUES
('CN_TRIMESTRAL_20', '01', 'Agricultura ganadería y silvicultura', 'RAMAS_PRIMARIAS'),
('CN_TRIMESTRAL_20', '02', 'Pesca y acuicultura', 'RAMAS_PRIMARIAS'),
('CN_TRIMESTRAL_20', '03', 'Petróleo y minas', 'ENERGIA_E_INDUSTRIA'),
('CN_TRIMESTRAL_20', '04', 'Manufactura de productos alimenticios', 'ENERGIA_E_INDUSTRIA'),
('CN_TRIMESTRAL_20', '05', 'Manufactura de productos no alimenticios', 'ENERGIA_E_INDUSTRIA'),
('CN_TRIMESTRAL_20', '06', 'Refinados de petroleo', 'ENERGIA_E_INDUSTRIA'),
('CN_TRIMESTRAL_20', '07', 'Suministro de electricidad y agua', 'ENERGIA_E_INDUSTRIA'),
('CN_TRIMESTRAL_20', '08', 'Construcción', 'CONSTRUCCION'),
('CN_TRIMESTRAL_20', '09', 'Comercio', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '10', 'Transporte y almacenamiento', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '11', 'Alojamiento y comidas', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '12', 'Información y comunicación', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '13', 'Actividades financieras y de seguros', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '14', 'Actividades inmobiliarias', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '15', 'Actividades profesionales técnicas', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '16', 'Administración pública', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '17', 'Enseñanza', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '18', 'Salud y asistencia social', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '19', 'Arte entretenimiento y otras actividades de servicios', 'SERVICIOS'),
('CN_TRIMESTRAL_20', '20', 'Actividades de los Hogares como empleadores', 'SERVICIOS'),
('CN_ANUAL_33', '01', 'Cultivo de banano, café y cacao', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '02', 'Otros cultivos agrícolas', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '03', 'Cría de ganado, otros animales; productos animales; y actividades de apoyo', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '04', 'Silvicultura, extracción de madera y actividades relacionadas', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '05', 'Pesca y acuicultura', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '06', 'Extracción de petróleo crudo, gas natural y servicios relacionados', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '07', 'Extracción de minerales metálicos y no metálicos; y, actividades de apoyo a las minas y canteras', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '08', 'Procesamiento de productos cárnicos, pescado y otros productos acuáticos elaborados', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '09', 'Elaboración de productos de la molinería, panadería, fideos y de otros productos farináceos', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '10', 'Elaboración y refinación de azúcar', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '11', 'Elaboración de otros productos alimenticios diversos', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '12', 'Elaboración de bebidas', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '13', 'Elaboración de productos de tabaco', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '14', 'Fabricación de productos textiles, prendas de vestir; fabricación de cuero, productos de cuero y calzado', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '15', 'Producción de madera y de productos de madera', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '16', 'Fabricación de papel y productos de papel', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '17', 'Fabricación de productos refinados de petróleo y de otros productos', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '18', 'Fabricación de sustancias y productos químicos, del caucho y plástico', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '19', 'Fabricación de productos metálicos y no metálicos', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '20', 'Fabricación de maquinaria y equipo; y, equipo de transporte', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '21', 'Industrias manufactureras n.c.p.', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '22', 'Generación, captación y distribución de energía eléctrica, agua; y, saneamiento', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '23', 'Construcción', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '24', 'Comercio al por mayor y al por menor; y servicios de reparación de vehículos automotores y motocicletas', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '25', 'Alojamiento y servicios de alimento y bebida', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '26', 'Transporte y almacenamiento', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '27', 'Actividades postales, correo, comunicaciones e información', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '28', 'Servicios financieros y seguros, excepto seguridad social', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '29', 'Actividades inmobiliarias', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '30', 'Actividades profesionales, técnicas y administrativas', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '31', 'Administración pública, defensa; planes de seguridad social obligatoria', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '32', 'Servicios a los hogares', 'SIN_GRUPO_OFICIAL'),
('CN_ANUAL_33', '33', 'Hogares privados con servicio doméstico', 'SIN_GRUPO_OFICIAL')
ON CONFLICT (clasificacion, codigo) DO NOTHING;

CREATE TABLE IF NOT EXISTS produccion.dim_concepto (
    concepto_id  SERIAL PRIMARY KEY,
    codigo       TEXT NOT NULL UNIQUE,
    concepto     TEXT NOT NULL,
    enfoque      TEXT NOT NULL CHECK (enfoque IN ('TOTAL', 'PRODUCCION', 'GASTO', 'INGRESO', 'PETROLERO')),
    signo_pib    SMALLINT NOT NULL CHECK (signo_pib IN (-1, 0, 1)),
    nota         TEXT NOT NULL
);
COMMENT ON TABLE produccion.dim_concepto IS 'Conceptos del PIB: el total y sus componentes por producción, gasto e ingreso.';
COMMENT ON COLUMN produccion.dim_concepto.concepto_id IS 'Llave sustituta.';
COMMENT ON COLUMN produccion.dim_concepto.codigo IS 'Código propio de este repositorio.';
COMMENT ON COLUMN produccion.dim_concepto.concepto IS 'Nombre del concepto.';
COMMENT ON COLUMN produccion.dim_concepto.enfoque IS 'Forma de medir el PIB a la que pertenece. PETROLERO separa el VAB en petrolero y no petrolero.';
COMMENT ON COLUMN produccion.dim_concepto.signo_pib IS 'Signo con que entra al PIB en su enfoque. 0 si es un total o repite otros conceptos: no sumarlo.';
COMMENT ON COLUMN produccion.dim_concepto.nota IS 'Qué incluye o cómo usarlo.';

INSERT INTO produccion.dim_concepto (codigo, concepto, enfoque, signo_pib, nota) VALUES
('PIB', 'Producto interno bruto', 'TOTAL', 0, 'Total de la economía.'),
('VAB', 'Valor agregado bruto', 'TOTAL', 0, 'Suma de las industrias. VAB + otros elementos = PIB.'),
('OTROS_ELEMENTOS_PIB', 'Otros elementos del PIB', 'TOTAL', 0, 'Impuestos netos sobre productos: otros indirectos, derechos arancelarios e IVA, menos subsidios.'),
('PRODUCCION', 'Producción', 'PRODUCCION', 1, 'Solo anual, desde 2018. Producción - consumo intermedio = VAB.'),
('CONSUMO_INTERMEDIO', 'Consumo intermedio', 'PRODUCCION', -1, 'Solo anual, desde 2018.'),
('CONSUMO_HOGARES_ISFLSH', 'Consumo final de hogares e ISFLSH', 'GASTO', 1, 'Incluye las instituciones sin fines de lucro que sirven a los hogares (ISFLSH).'),
('CONSUMO_HOGARES', 'Consumo final de hogares', 'GASTO', 0, 'Sin ISFLSH. Solo anual, desde 2018. Ya está dentro de CONSUMO_HOGARES_ISFLSH.'),
('CONSUMO_ISFLSH', 'Consumo final de las ISFLSH', 'GASTO', 0, 'Solo anual, desde 2018. Ya está dentro de CONSUMO_HOGARES_ISFLSH.'),
('CONSUMO_GOBIERNO', 'Consumo final del gobierno general', 'GASTO', 1, 'Gasto de consumo, no incluye inversión pública.'),
('FORMACION_BRUTA_CAPITAL', 'Formación bruta de capital', 'GASTO', 0, 'Solo anual. FBKF + variación de existencias.'),
('FBKF', 'Formación bruta de capital fijo', 'GASTO', 1, 'Inversión pública y privada.'),
('VARIACION_EXISTENCIAS', 'Variación de existencias', 'GASTO', 1, 'La serie trimestral real no se publica.'),
('EXPORTACIONES', 'Exportaciones de bienes y servicios', 'GASTO', 1, 'FOB.'),
('IMPORTACIONES', 'Importaciones de bienes y servicios', 'GASTO', -1, 'FOB. Valor positivo; resta en el PIB.'),
('REMUNERACIONES', 'Remuneraciones', 'INGRESO', 1, 'Solo anual y nominal, desde 2018.'),
('OTROS_IMPUESTOS_PRODUCCION', 'Otros impuestos sobre la producción', 'INGRESO', 1, 'Solo anual y nominal, desde 2018.'),
('EXCEDENTE_EXPLOTACION', 'Excedente bruto de explotación', 'INGRESO', 1, 'Solo anual y nominal, desde 2018.'),
('INGRESO_MIXTO', 'Ingreso mixto', 'INGRESO', 1, 'Trabajo por cuenta propia. Solo anual y nominal, desde 2018.'),
('VAB_PETROLERO', 'VAB petrolero', 'PETROLERO', 1, 'Solo trimestral. Definición del BCE; no es la industria Petróleo y minas.'),
('VAB_NO_PETROLERO', 'VAB no petrolero', 'PETROLERO', 1, 'Solo trimestral. Petrolero + no petrolero = VAB.')
ON CONFLICT (codigo) DO NOTHING;

CREATE TABLE IF NOT EXISTS produccion.fact_vab_industria_trimestre (
    fecha_id           INT NOT NULL REFERENCES ref.dim_fecha,
    industria_id       INT NOT NULL REFERENCES produccion.dim_industria,
    medida             TEXT NOT NULL CHECK (medida IN ('NOMINAL', 'REAL_2018')),
    ajuste             TEXT NOT NULL CHECK (ajuste IN ('BRUTO', 'AJUSTADO')),
    valor_musd         NUMERIC(24, 10) NOT NULL,
    fecha_publicacion  DATE NOT NULL,
    source_file        TEXT NOT NULL,
    fecha_carga        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (fecha_id, industria_id, medida, ajuste)
);
COMMENT ON TABLE produccion.fact_vab_industria_trimestre IS 'Valor agregado bruto por trimestre e industria (20 industrias), desde 2000. Último valor publicado: el BCE revisa toda la serie en cada boletín. Filtrar siempre medida y ajuste.';

CREATE TABLE IF NOT EXISTS produccion.fact_pib_trimestre (
    fecha_id           INT NOT NULL REFERENCES ref.dim_fecha,
    concepto_id        INT NOT NULL REFERENCES produccion.dim_concepto,
    medida             TEXT NOT NULL CHECK (medida IN ('NOMINAL', 'REAL_2018')),
    ajuste             TEXT NOT NULL CHECK (ajuste IN ('BRUTO', 'AJUSTADO')),
    valor_musd         NUMERIC(24, 10) NOT NULL,
    fecha_publicacion  DATE NOT NULL,
    source_file        TEXT NOT NULL,
    fecha_carga        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (fecha_id, concepto_id, medida, ajuste)
);
COMMENT ON TABLE produccion.fact_pib_trimestre IS 'PIB por trimestre y sus componentes por gasto, y VAB petrolero y no petrolero, desde 2000. Último valor publicado. Filtrar siempre medida y ajuste.';

CREATE TABLE IF NOT EXISTS produccion.fact_vab_industria_anio (
    fecha_id           INT NOT NULL REFERENCES ref.dim_fecha,
    industria_id       INT NOT NULL REFERENCES produccion.dim_industria,
    medida             TEXT NOT NULL CHECK (medida IN ('NOMINAL', 'REAL_2018')),
    estado_cifra       TEXT NOT NULL CHECK (estado_cifra IN ('PROVISIONAL', 'SIN_MARCA')),
    valor_musd         NUMERIC(24, 10) NOT NULL,
    fecha_publicacion  DATE NOT NULL,
    source_file        TEXT NOT NULL,
    fecha_carga        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (fecha_id, industria_id, medida)
);
COMMENT ON TABLE produccion.fact_vab_industria_anio IS 'Valor agregado bruto por año e industria (33 industrias), desde 1965. Los años anteriores a 2018 son la retropolación del BCE a la base actual.';

CREATE TABLE IF NOT EXISTS produccion.fact_pib_anio (
    fecha_id           INT NOT NULL REFERENCES ref.dim_fecha,
    concepto_id        INT NOT NULL REFERENCES produccion.dim_concepto,
    medida             TEXT NOT NULL CHECK (medida IN ('NOMINAL', 'REAL_2018')),
    estado_cifra       TEXT NOT NULL CHECK (estado_cifra IN ('PROVISIONAL', 'SIN_MARCA')),
    valor_musd         NUMERIC(24, 10) NOT NULL,
    fecha_publicacion  DATE NOT NULL,
    source_file        TEXT NOT NULL,
    fecha_carga        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (fecha_id, concepto_id, medida)
);
COMMENT ON TABLE produccion.fact_pib_anio IS 'PIB por año y sus componentes: total y gasto desde 1965; producción e ingreso desde 2018.';

DO $$
DECLARE t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY['fact_vab_industria_trimestre', 'fact_pib_trimestre', 'fact_vab_industria_anio', 'fact_pib_anio'] LOOP
        EXECUTE format('COMMENT ON COLUMN produccion.%I.fecha_id IS %L', t, 'Último día del periodo (AAAAMMDD), en ref.dim_fecha.');
        EXECUTE format('COMMENT ON COLUMN produccion.%I.medida IS %L', t, 'NOMINAL: dólares corrientes. REAL_2018: niveles de volumen encadenados, 2018 = 100. Los componentes reales NO suman el total: es propio del encadenamiento.');
        EXECUTE format('COMMENT ON COLUMN produccion.%I.valor_musd IS %L', t, 'Valor en millones de USD (corrientes o encadenados de 2018, según medida).');
        EXECUTE format('COMMENT ON COLUMN produccion.%I.fecha_publicacion IS %L', t, 'Last-Modified del archivo en el servidor del BCE.');
        EXECUTE format('COMMENT ON COLUMN produccion.%I.source_file IS %L', t, 'Archivo de origen en data/raw/.');
        IF t LIKE '%\_trimestre' THEN
            EXECUTE format('COMMENT ON COLUMN produccion.%I.ajuste IS %L', t, 'BRUTO: tal como se mide (suma el año). AJUSTADO: sin estacionalidad; es la serie de las tasas que difunde el BCE.');
        ELSE
            EXECUTE format('COMMENT ON COLUMN produccion.%I.estado_cifra IS %L', t, 'PROVISIONAL si el BCE marca el año con (p); SIN_MARCA en los demás.');
        END IF;
        IF t LIKE 'fact\_vab%' THEN
            EXECUTE format('COMMENT ON COLUMN produccion.%I.industria_id IS %L', t, 'Industria (dim_industria).');
        ELSE
            EXECUTE format('COMMENT ON COLUMN produccion.%I.concepto_id IS %L', t, 'Concepto (dim_concepto).');
        END IF;
    END LOOP;
END $$;

INSERT INTO meta_produccion.regla_calidad (codigo, descripcion, tabla, severidad, consulta) VALUES
('CN_D1', 'Industria fuera del catálogo, o con otro nombre', 'staging_produccion.cuenta_nacional', 'ERROR',
 $q$SELECT DISTINCT s.clasificacion, s.codigo, s.etiqueta AS en_fuente, d.industria AS en_catalogo
    FROM staging_produccion.cuenta_nacional s
    LEFT JOIN produccion.dim_industria d ON d.clasificacion = s.clasificacion AND d.codigo = s.codigo
    WHERE s.clasificacion <> 'CONCEPTO' AND d.industria IS DISTINCT FROM s.etiqueta$q$),
('CN_D2', 'Concepto fuera de dim_concepto', 'staging_produccion.cuenta_nacional', 'ERROR',
 $q$SELECT DISTINCT s.origen, s.codigo FROM staging_produccion.cuenta_nacional s
    LEFT JOIN produccion.dim_concepto d ON d.codigo = s.codigo
    WHERE s.clasificacion = 'CONCEPTO' AND d.codigo IS NULL$q$),
('CN_F1', 'Fila del staging que no llegó a su hecho', 'produccion.fact_pib_trimestre', 'ERROR',
 $q$SELECT s.origen, s.periodo, s.clasificacion, s.codigo, s.medida, s.ajuste
    FROM staging_produccion.cuenta_nacional s
    LEFT JOIN ref.dim_fecha f ON f.fecha = s.periodo
    LEFT JOIN produccion.dim_industria i ON i.clasificacion = s.clasificacion AND i.codigo = s.codigo
    LEFT JOIN produccion.dim_concepto c ON s.clasificacion = 'CONCEPTO' AND c.codigo = s.codigo
    WHERE NOT CASE
        WHEN s.periodicidad = 'TRIMESTRAL' AND s.clasificacion = 'CONCEPTO' THEN EXISTS (SELECT 1 FROM produccion.fact_pib_trimestre x
            WHERE x.fecha_id = f.fecha_id AND x.concepto_id = c.concepto_id AND x.medida = s.medida AND x.ajuste = s.ajuste)
        WHEN s.periodicidad = 'TRIMESTRAL' THEN EXISTS (SELECT 1 FROM produccion.fact_vab_industria_trimestre x
            WHERE x.fecha_id = f.fecha_id AND x.industria_id = i.industria_id AND x.medida = s.medida AND x.ajuste = s.ajuste)
        WHEN s.clasificacion = 'CONCEPTO' THEN EXISTS (SELECT 1 FROM produccion.fact_pib_anio x
            WHERE x.fecha_id = f.fecha_id AND x.concepto_id = c.concepto_id AND x.medida = s.medida)
        ELSE EXISTS (SELECT 1 FROM produccion.fact_vab_industria_anio x
            WHERE x.fecha_id = f.fecha_id AND x.industria_id = i.industria_id AND x.medida = s.medida)
    END$q$),
('CN_I1', 'Suma de industrias distinta del VAB (nominal), ±0,001 musd', 'staging_produccion.cuenta_nacional', 'ERROR',
 $q$SELECT origen, periodo, ajuste, sum(valor_musd) FILTER (WHERE clasificacion <> 'CONCEPTO') AS industrias,
           max(valor_musd) FILTER (WHERE codigo = 'VAB') AS vab
    FROM staging_produccion.cuenta_nacional WHERE medida = 'NOMINAL' AND origen IN ('TRIM_VAB', 'ANUAL_RETRO')
    GROUP BY 1, 2, 3
    HAVING abs(sum(valor_musd) FILTER (WHERE clasificacion <> 'CONCEPTO') - max(valor_musd) FILTER (WHERE codigo = 'VAB')) IS NULL
        OR abs(sum(valor_musd) FILTER (WHERE clasificacion <> 'CONCEPTO') - max(valor_musd) FILTER (WHERE codigo = 'VAB')) > 0.001$q$),
('CN_I2', 'El PIB no cuadra por alguno de sus enfoques (nominal), ±0,001 musd', 'staging_produccion.cuenta_nacional', 'ERROR',
 $q$WITH v AS (
        SELECT s.origen, s.periodo, s.ajuste, max(s.valor_musd) FILTER (WHERE s.codigo = 'PIB') AS pib,
               max(s.valor_musd) FILTER (WHERE s.codigo = 'VAB') AS vab,
               max(s.valor_musd) FILTER (WHERE s.codigo = 'OTROS_ELEMENTOS_PIB') AS otros,
               sum(s.valor_musd * d.signo_pib) FILTER (WHERE d.enfoque = 'GASTO') AS gasto,
               sum(s.valor_musd) FILTER (WHERE s.codigo IN ('CONSUMO_HOGARES', 'CONSUMO_ISFLSH')) AS hogares_bam,
               sum(s.valor_musd * d.signo_pib) FILTER (WHERE d.enfoque = 'PRODUCCION') AS produccion,
               sum(s.valor_musd * d.signo_pib) FILTER (WHERE d.enfoque = 'INGRESO') AS ingreso,
               sum(s.valor_musd) FILTER (WHERE d.enfoque = 'PETROLERO') AS petrolero
        FROM staging_produccion.cuenta_nacional s JOIN produccion.dim_concepto d USING (codigo)
        WHERE s.clasificacion = 'CONCEPTO' AND s.medida = 'NOMINAL' GROUP BY 1, 2, 3)
    SELECT v.*, e.enfoque, e.suma FROM v CROSS JOIN LATERAL (VALUES
        ('VAB + otros elementos', vab + otros), ('gasto', gasto + coalesce(hogares_bam, 0)),
        ('produccion', produccion + otros), ('ingreso', ingreso + otros), ('petrolero', petrolero + otros)) AS e(enfoque, suma)
    WHERE pib IS NULL OR abs(e.suma - pib) > 0.001$q$),
('CN_C1', 'La misma cifra difiere entre dos archivos del mismo boletín trimestral, ±0,001 musd', 'staging_produccion.cuenta_nacional', 'ERROR',
 $q$SELECT periodo, codigo, medida, ajuste, min(valor_musd), max(valor_musd) FROM staging_produccion.cuenta_nacional
    WHERE clasificacion = 'CONCEPTO' AND periodicidad = 'TRIMESTRAL'
    GROUP BY 1, 2, 3, 4 HAVING max(valor_musd) - min(valor_musd) > 0.001$q$),
('CN_C2', 'La misma cifra anual difiere entre la serie histórica y el cuadro del PIB, ±0,01 musd', 'staging_produccion.cuenta_nacional', 'WARN',
 $q$SELECT periodo, codigo, medida, min(valor_musd), max(valor_musd) FROM staging_produccion.cuenta_nacional
    WHERE clasificacion = 'CONCEPTO' AND periodicidad = 'ANUAL'
    GROUP BY 1, 2, 3 HAVING max(valor_musd) - min(valor_musd) > 0.01$q$),
('CN_C3', 'La suma de los 4 trimestres difiere del año, ±0,01 musd. WARN: el BCE publica ambas series en fechas distintas', 'produccion.fact_pib_trimestre', 'WARN',
 $q$SELECT t.anio, t.codigo, t.medida, t.suma, a.valor_musd FROM (
        SELECT f.anio, x.concepto_id, d.codigo, x.medida, sum(x.valor_musd) AS suma FROM produccion.fact_pib_trimestre x
        JOIN ref.dim_fecha f USING (fecha_id) JOIN produccion.dim_concepto d USING (concepto_id)
        WHERE x.ajuste = 'BRUTO' GROUP BY 1, 2, 3, 4 HAVING count(*) = 4) t
    JOIN (SELECT f.anio, x.* FROM produccion.fact_pib_anio x JOIN ref.dim_fecha f USING (fecha_id)) a USING (anio, concepto_id, medida)
    WHERE abs(t.suma - a.valor_musd) > 0.01$q$),
('CN_M1', 'Periodos faltantes en la serie del PIB', 'produccion.fact_pib_trimestre', 'WARN',
 $q$SELECT 'TRIMESTRAL' AS serie, g::date AS inicio FROM (SELECT min(f.fecha) AS a, max(f.fecha) AS b FROM produccion.fact_pib_trimestre JOIN ref.dim_fecha f USING (fecha_id)) r
    CROSS JOIN LATERAL generate_series(date_trunc('quarter', r.a), r.b, interval '3 months') g
    WHERE NOT EXISTS (SELECT 1 FROM produccion.fact_pib_trimestre x JOIN ref.dim_fecha f USING (fecha_id) WHERE date_trunc('quarter', f.fecha) = g)
    UNION ALL
    SELECT 'ANUAL', make_date(g, 1, 1) FROM (SELECT min(f.anio)::int AS a, max(f.anio)::int AS b FROM produccion.fact_pib_anio JOIN ref.dim_fecha f USING (fecha_id)) r
    CROSS JOIN LATERAL generate_series(r.a, r.b) g
    WHERE NOT EXISTS (SELECT 1 FROM produccion.fact_pib_anio x JOIN ref.dim_fecha f USING (fecha_id) WHERE f.anio = g)$q$)
ON CONFLICT (codigo) DO NOTHING;

CREATE OR REPLACE VIEW produccion.vw_pib_trimestre AS
WITH p AS (
    SELECT f.fecha, f.anio, f.trimestre, c.codigo, c.concepto, c.enfoque,
           max(x.valor_musd) FILTER (WHERE x.medida = 'NOMINAL' AND x.ajuste = 'BRUTO') AS nominal_musd,
           max(x.valor_musd) FILTER (WHERE x.medida = 'REAL_2018' AND x.ajuste = 'BRUTO') AS real_musd,
           max(x.valor_musd) FILTER (WHERE x.medida = 'REAL_2018' AND x.ajuste = 'AJUSTADO') AS real_ajustado_musd
    FROM produccion.fact_pib_trimestre x
    JOIN ref.dim_fecha f USING (fecha_id) JOIN produccion.dim_concepto c USING (concepto_id)
    GROUP BY 1, 2, 3, 4, 5, 6)
SELECT p.*, round(100 * (real_ajustado_musd / nullif(lag(real_ajustado_musd, 4) OVER w, 0) - 1), 2) AS var_interanual_pct,
       round(100 * (real_ajustado_musd / nullif(lag(real_ajustado_musd, 1) OVER w, 0) - 1), 2) AS var_trimestral_pct
FROM p WINDOW w AS (PARTITION BY codigo ORDER BY fecha);
COMMENT ON VIEW produccion.vw_pib_trimestre IS 'PIB trimestral y sus componentes: nominal, real y real sin estacionalidad (millones de USD). Las variaciones salen de la serie sin estacionalidad, igual que las que difunde el BCE.';

CREATE OR REPLACE VIEW produccion.vw_vab_industria_trimestre AS
WITH p AS (
    SELECT f.fecha, f.anio, f.trimestre, i.codigo, i.industria, i.grupo,
           max(x.valor_musd) FILTER (WHERE x.medida = 'NOMINAL' AND x.ajuste = 'BRUTO') AS nominal_musd,
           max(x.valor_musd) FILTER (WHERE x.medida = 'REAL_2018' AND x.ajuste = 'BRUTO') AS real_musd,
           max(x.valor_musd) FILTER (WHERE x.medida = 'REAL_2018' AND x.ajuste = 'AJUSTADO') AS real_ajustado_musd
    FROM produccion.fact_vab_industria_trimestre x
    JOIN ref.dim_fecha f USING (fecha_id) JOIN produccion.dim_industria i USING (industria_id)
    GROUP BY 1, 2, 3, 4, 5, 6)
SELECT p.*, round(100 * (real_ajustado_musd / nullif(lag(real_ajustado_musd, 4) OVER w, 0) - 1), 2) AS var_interanual_pct,
       round(100 * (real_ajustado_musd / nullif(lag(real_ajustado_musd, 1) OVER w, 0) - 1), 2) AS var_trimestral_pct
FROM p WINDOW w AS (PARTITION BY codigo ORDER BY fecha);
COMMENT ON VIEW produccion.vw_vab_industria_trimestre IS 'Valor agregado trimestral de las 20 industrias: nominal, real y real sin estacionalidad (millones de USD), con sus variaciones.';

CREATE OR REPLACE VIEW produccion.vw_pib_anio AS
WITH p AS (
    SELECT f.fecha, f.anio, c.codigo, c.concepto, c.enfoque, min(x.estado_cifra) AS estado_cifra,
           max(x.valor_musd) FILTER (WHERE x.medida = 'NOMINAL') AS nominal_musd,
           max(x.valor_musd) FILTER (WHERE x.medida = 'REAL_2018') AS real_musd
    FROM produccion.fact_pib_anio x
    JOIN ref.dim_fecha f USING (fecha_id) JOIN produccion.dim_concepto c USING (concepto_id)
    GROUP BY 1, 2, 3, 4, 5)
SELECT p.*, round(100 * (real_musd / nullif(lag(real_musd) OVER (PARTITION BY codigo ORDER BY fecha), 0) - 1), 2) AS var_anual_pct
FROM p;
COMMENT ON VIEW produccion.vw_pib_anio IS 'PIB anual y sus componentes desde 1965: nominal, real (millones de USD) y crecimiento real.';

CREATE OR REPLACE VIEW produccion.vw_vab_industria_anio AS
WITH p AS (
    SELECT f.fecha, f.anio, i.codigo, i.industria, min(x.estado_cifra) AS estado_cifra,
           max(x.valor_musd) FILTER (WHERE x.medida = 'NOMINAL') AS nominal_musd,
           max(x.valor_musd) FILTER (WHERE x.medida = 'REAL_2018') AS real_musd
    FROM produccion.fact_vab_industria_anio x
    JOIN ref.dim_fecha f USING (fecha_id) JOIN produccion.dim_industria i USING (industria_id)
    GROUP BY 1, 2, 3, 4)
SELECT p.*, round(100 * (real_musd / nullif(lag(real_musd) OVER (PARTITION BY codigo ORDER BY fecha), 0) - 1), 2) AS var_anual_pct
FROM p;
COMMENT ON VIEW produccion.vw_vab_industria_anio IS 'Valor agregado anual de las 33 industrias desde 1965: nominal, real (millones de USD) y crecimiento real.';
