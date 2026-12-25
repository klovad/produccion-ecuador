-- staging_produccion.petroleo → produccion.fact_petroleo_mes.

INSERT INTO produccion.fact_petroleo_mes AS f
    (fecha_id, serie_petroleo_id, valor, fecha_publicacion, source_file)
SELECT d.fecha_id, i.serie_petroleo_id, s.valor, s.fecha_publicacion, s.source_file
FROM staging_produccion.petroleo s
JOIN ref.dim_fecha d ON d.fecha = s.periodo
JOIN produccion.dim_serie_petroleo i ON i.codigo = s.codigo_serie
ON CONFLICT (fecha_id, serie_petroleo_id) DO UPDATE
SET valor = EXCLUDED.valor, fecha_publicacion = EXCLUDED.fecha_publicacion,
    source_file = EXCLUDED.source_file, fecha_carga = now()
WHERE f.valor IS DISTINCT FROM EXCLUDED.valor;

-- Sin estadísticas, tras la primera carga las reglas de calidad tardan segundos en vez de
-- centésimas.
ANALYZE staging_produccion.petroleo, produccion.fact_petroleo_mes;
