-- Las migraciones 04 y 06 llenan produccion.puente_industria_ciiu leyendo ref.dim_actividad.
-- Si `ref` está creado pero sin cargar, el puente queda vacío y sin error: esta regla lo avisa
-- en la primera carga y la detiene.
INSERT INTO meta_produccion.regla_calidad (codigo, descripcion, tabla, severidad, consulta) VALUES
('REF_P1', 'El puente entre industrias y CIIU no tiene todos sus pares: ref no estaba cargado al instalar', 'produccion.puente_industria_ciiu', 'ERROR',
 $q$SELECT e.clasificacion, e.pares AS esperados, count(p.actividad_id) AS cargados
    FROM (VALUES ('CN_CANTONAL_14', 21), ('CN_TOU_76', 113)) AS e (clasificacion, pares)
    LEFT JOIN produccion.dim_industria i USING (clasificacion)
    LEFT JOIN produccion.puente_industria_ciiu p USING (industria_id)
    GROUP BY 1, 2 HAVING count(p.actividad_id) <> e.pares$q$);
