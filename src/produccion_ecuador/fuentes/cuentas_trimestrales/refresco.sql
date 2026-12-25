-- staging_produccion.cuenta_nacional (trimestral) → hechos trimestrales. Las cifras que
-- repiten los tres archivos (PIB, otros elementos) salen del de industrias; CN_C1 comprueba
-- que coincidan.

INSERT INTO produccion.fact_vab_industria_trimestre AS f
    (fecha_id, industria_id, medida, ajuste, valor_musd, fecha_publicacion, source_file)
SELECT d.fecha_id, i.industria_id, s.medida, s.ajuste, s.valor_musd, s.fecha_publicacion, s.source_file
FROM staging_produccion.cuenta_nacional s
JOIN ref.dim_fecha d ON d.fecha = s.periodo
JOIN produccion.dim_industria i ON i.clasificacion = s.clasificacion AND i.codigo = s.codigo
WHERE s.periodicidad = 'TRIMESTRAL'
ON CONFLICT (fecha_id, industria_id, medida, ajuste) DO UPDATE
SET valor_musd = EXCLUDED.valor_musd, fecha_publicacion = EXCLUDED.fecha_publicacion,
    source_file = EXCLUDED.source_file, fecha_carga = now()
WHERE f.valor_musd IS DISTINCT FROM EXCLUDED.valor_musd;

INSERT INTO produccion.fact_pib_trimestre AS f
    (fecha_id, concepto_id, medida, ajuste, valor_musd, fecha_publicacion, source_file)
SELECT DISTINCT ON (d.fecha_id, c.concepto_id, s.medida, s.ajuste)
       d.fecha_id, c.concepto_id, s.medida, s.ajuste, s.valor_musd, s.fecha_publicacion, s.source_file
FROM staging_produccion.cuenta_nacional s
JOIN ref.dim_fecha d ON d.fecha = s.periodo
JOIN produccion.dim_concepto c ON c.codigo = s.codigo
WHERE s.periodicidad = 'TRIMESTRAL' AND s.clasificacion = 'CONCEPTO'
ORDER BY d.fecha_id, c.concepto_id, s.medida, s.ajuste,
         array_position(ARRAY['TRIM_VAB', 'TRIM_GASTO', 'TRIM_PETROLERO'], s.origen)
ON CONFLICT (fecha_id, concepto_id, medida, ajuste) DO UPDATE
SET valor_musd = EXCLUDED.valor_musd, fecha_publicacion = EXCLUDED.fecha_publicacion,
    source_file = EXCLUDED.source_file, fecha_carga = now()
WHERE f.valor_musd IS DISTINCT FROM EXCLUDED.valor_musd;

-- Sin estadísticas, tras la primera carga las reglas de calidad tardan segundos en vez de
-- centésimas.
ANALYZE staging_produccion.cuenta_nacional, produccion.fact_vab_industria_trimestre, produccion.fact_pib_trimestre;
