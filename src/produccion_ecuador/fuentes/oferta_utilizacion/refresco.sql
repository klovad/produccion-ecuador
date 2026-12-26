-- staging_produccion.oferta_utilizacion → produccion.fact_oferta_utilizacion_anio.

DELETE FROM produccion.fact_oferta_utilizacion_anio x
USING staging_produccion.oferta_utilizacion s, ref.dim_fecha d, produccion.dim_producto p, produccion.dim_flujo f
WHERE s.valor_musd = 0 AND d.fecha = s.periodo AND p.codigo = s.codigo_producto AND f.codigo = s.codigo_flujo
  AND x.fecha_id = d.fecha_id AND x.producto_id = p.producto_id AND x.origen = s.origen AND x.flujo_id = f.flujo_id;

INSERT INTO produccion.fact_oferta_utilizacion_anio AS x
    (fecha_id, producto_id, origen, flujo_id, estado_cifra, valor_musd, fecha_publicacion, source_file)
SELECT d.fecha_id, p.producto_id, s.origen, f.flujo_id, s.estado_cifra, s.valor_musd, s.fecha_publicacion, s.source_file
FROM staging_produccion.oferta_utilizacion s
JOIN ref.dim_fecha d ON d.fecha = s.periodo
JOIN produccion.dim_producto p ON p.codigo = s.codigo_producto
JOIN produccion.dim_flujo f ON f.codigo = s.codigo_flujo
WHERE s.valor_musd <> 0
ON CONFLICT (fecha_id, producto_id, origen, flujo_id) DO UPDATE
SET valor_musd = EXCLUDED.valor_musd, estado_cifra = EXCLUDED.estado_cifra,
    fecha_publicacion = EXCLUDED.fecha_publicacion, source_file = EXCLUDED.source_file, fecha_carga = now()
WHERE (x.valor_musd, x.estado_cifra) IS DISTINCT FROM (EXCLUDED.valor_musd, EXCLUDED.estado_cifra);

-- Sin estadísticas, tras la primera carga las reglas de calidad tardan segundos en vez de
-- centésimas.
ANALYZE staging_produccion.oferta_utilizacion, produccion.fact_oferta_utilizacion_anio;
