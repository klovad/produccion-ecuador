-- staging_produccion.producto_cpc → produccion.puente_producto_cpc.

DELETE FROM produccion.puente_producto_cpc x
USING produccion.dim_producto p, produccion.dim_industria i
WHERE p.producto_id = x.producto_id AND i.industria_id = x.industria_id
  AND NOT EXISTS (SELECT 1 FROM staging_produccion.producto_cpc s
                  WHERE s.cpc_codigo = x.cpc_codigo AND s.codigo_producto = p.codigo AND s.codigo_industria = i.codigo);

INSERT INTO produccion.puente_producto_cpc AS x
    (cpc_codigo, producto_id, industria_id, cpc_nombre, actividad_id, fecha_publicacion, source_file)
SELECT s.cpc_codigo, p.producto_id, i.industria_id, s.cpc_nombre, a.actividad_id, s.fecha_publicacion, s.source_file
FROM staging_produccion.producto_cpc s
JOIN produccion.dim_producto p ON p.codigo = s.codigo_producto
JOIN produccion.dim_industria i ON i.clasificacion = 'CN_TOU_76' AND i.codigo = s.codigo_industria
LEFT JOIN ref.dim_actividad a ON a.ciiu_codigo = s.ciiu_codigo AND a.nivel = 4
ON CONFLICT (cpc_codigo, producto_id, industria_id) DO UPDATE
SET cpc_nombre = EXCLUDED.cpc_nombre, actividad_id = EXCLUDED.actividad_id,
    fecha_publicacion = EXCLUDED.fecha_publicacion, source_file = EXCLUDED.source_file, fecha_carga = now()
WHERE (x.cpc_nombre, x.actividad_id) IS DISTINCT FROM (EXCLUDED.cpc_nombre, EXCLUDED.actividad_id);

ANALYZE staging_produccion.producto_cpc, produccion.puente_producto_cpc;
