-- staging_produccion.cuenta_nacional (anual) → hechos anuales. Las cifras que repiten los
-- dos archivos salen de la serie histórica; CN_C2 avisa si difieren.

INSERT INTO produccion.fact_vab_industria_anio AS f
    (fecha_id, industria_id, medida, estado_cifra, valor_musd, fecha_publicacion, source_file)
SELECT d.fecha_id, i.industria_id, s.medida, s.estado_cifra, s.valor_musd, s.fecha_publicacion, s.source_file
FROM staging_produccion.cuenta_nacional s
JOIN ref.dim_fecha d ON d.fecha = s.periodo
JOIN produccion.dim_industria i ON i.clasificacion = s.clasificacion AND i.codigo = s.codigo
WHERE s.periodicidad = 'ANUAL'
ON CONFLICT (fecha_id, industria_id, medida) DO UPDATE
SET valor_musd = EXCLUDED.valor_musd, estado_cifra = EXCLUDED.estado_cifra,
    fecha_publicacion = EXCLUDED.fecha_publicacion, source_file = EXCLUDED.source_file, fecha_carga = now()
WHERE (f.valor_musd, f.estado_cifra) IS DISTINCT FROM (EXCLUDED.valor_musd, EXCLUDED.estado_cifra);

INSERT INTO produccion.fact_pib_anio AS f
    (fecha_id, concepto_id, medida, estado_cifra, valor_musd, fecha_publicacion, source_file)
SELECT DISTINCT ON (d.fecha_id, c.concepto_id, s.medida)
       d.fecha_id, c.concepto_id, s.medida, s.estado_cifra, s.valor_musd, s.fecha_publicacion, s.source_file
FROM staging_produccion.cuenta_nacional s
JOIN ref.dim_fecha d ON d.fecha = s.periodo
JOIN produccion.dim_concepto c ON c.codigo = s.codigo
WHERE s.periodicidad = 'ANUAL' AND s.clasificacion = 'CONCEPTO'
ORDER BY d.fecha_id, c.concepto_id, s.medida, array_position(ARRAY['ANUAL_RETRO', 'ANUAL_CUADROS'], s.origen)
ON CONFLICT (fecha_id, concepto_id, medida) DO UPDATE
SET valor_musd = EXCLUDED.valor_musd, estado_cifra = EXCLUDED.estado_cifra,
    fecha_publicacion = EXCLUDED.fecha_publicacion, source_file = EXCLUDED.source_file, fecha_carga = now()
WHERE (f.valor_musd, f.estado_cifra) IS DISTINCT FROM (EXCLUDED.valor_musd, EXCLUDED.estado_cifra);

-- Sin estadísticas, tras la primera carga las reglas de calidad tardan segundos en vez de
-- centésimas.
ANALYZE staging_produccion.cuenta_nacional, produccion.fact_vab_industria_anio, produccion.fact_pib_anio;
