-- staging_produccion.imaec → produccion.fact_imaec_mes.

INSERT INTO produccion.fact_imaec_mes AS f
    (fecha_id, serie_imaec_id, ajuste, indice, fecha_publicacion, source_file)
SELECT d.fecha_id, i.serie_imaec_id, s.ajuste, s.indice, s.fecha_publicacion, s.source_file
FROM staging_produccion.imaec s
JOIN ref.dim_fecha d ON d.fecha = s.periodo
JOIN produccion.dim_serie_imaec i ON i.codigo = s.codigo_serie
ON CONFLICT (fecha_id, serie_imaec_id, ajuste) DO UPDATE
SET indice = EXCLUDED.indice, fecha_publicacion = EXCLUDED.fecha_publicacion,
    source_file = EXCLUDED.source_file, fecha_carga = now()
WHERE f.indice IS DISTINCT FROM EXCLUDED.indice;

-- Sin estadísticas, tras la primera carga las reglas de calidad tardan segundos en vez de
-- centésimas.
ANALYZE staging_produccion.imaec, produccion.fact_imaec_mes;
