-- staging_produccion.vab_territorial → hechos por cantón. Las provincias no se publican: son
-- la suma de sus cantones (TER_I1 lo comprueba).

INSERT INTO produccion.fact_vab_canton_anio AS f
    (fecha_id, canton_id, estado_cifra, valor_musd, fecha_publicacion, source_file)
SELECT d.fecha_id, c.canton_id, s.estado_cifra, s.valor_musd, s.fecha_publicacion, s.source_file
FROM staging_produccion.vab_territorial s
JOIN ref.dim_fecha d ON d.fecha = s.periodo
JOIN ref.dim_canton c ON c.codigo_inec = s.codigo_inec
WHERE s.origen = 'BOLETIN' AND s.nivel = 'CANTON'
ON CONFLICT (fecha_id, canton_id) DO UPDATE
SET valor_musd = EXCLUDED.valor_musd, estado_cifra = EXCLUDED.estado_cifra,
    fecha_publicacion = EXCLUDED.fecha_publicacion, source_file = EXCLUDED.source_file, fecha_carga = now()
WHERE (f.valor_musd, f.estado_cifra) IS DISTINCT FROM (EXCLUDED.valor_musd, EXCLUDED.estado_cifra);

INSERT INTO produccion.fact_vab_canton_rama_anio AS f
    (fecha_id, canton_id, industria_id, estado_cifra, valor_musd, fecha_publicacion, source_file)
SELECT d.fecha_id, c.canton_id, i.industria_id, s.estado_cifra, s.valor_musd, s.fecha_publicacion, s.source_file
FROM staging_produccion.vab_territorial s
JOIN ref.dim_fecha d ON d.fecha = s.periodo
JOIN ref.dim_canton c ON c.codigo_inec = s.codigo_inec
JOIN produccion.dim_industria i ON i.clasificacion = 'CN_CANTONAL_14' AND i.codigo = s.rama
WHERE s.origen = 'RAMAS'
ON CONFLICT (fecha_id, canton_id, industria_id) DO UPDATE
SET valor_musd = EXCLUDED.valor_musd, estado_cifra = EXCLUDED.estado_cifra,
    fecha_publicacion = EXCLUDED.fecha_publicacion, source_file = EXCLUDED.source_file, fecha_carga = now()
WHERE (f.valor_musd, f.estado_cifra) IS DISTINCT FROM (EXCLUDED.valor_musd, EXCLUDED.estado_cifra);

-- Sin estadísticas, tras la primera carga las reglas de calidad tardan segundos en vez de
-- centésimas.
ANALYZE staging_produccion.vab_territorial, produccion.fact_vab_canton_anio, produccion.fact_vab_canton_rama_anio;
