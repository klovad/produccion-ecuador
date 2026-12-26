-- Correspondencia oficial del BCE entre sus productos y la CPC 2.0.
-- Perfil: docs/fuentes/bce_oferta_utilizacion.md.

CREATE TABLE IF NOT EXISTS staging_produccion.producto_cpc (
    cpc_codigo           TEXT NOT NULL CHECK (cpc_codigo ~ '^\d{9}$'),
    codigo_industria     TEXT NOT NULL,
    codigo_producto      TEXT NOT NULL,
    cpc_nombre           TEXT NOT NULL,
    ciiu_codigo          TEXT NOT NULL,  -- vacío si la fuente no lo trae
    industria            TEXT NOT NULL,
    producto             TEXT NOT NULL,
    fecha_publicacion    DATE NOT NULL,
    source_file          TEXT NOT NULL,
    fecha_carga          TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_actualizacion  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (cpc_codigo, codigo_industria, codigo_producto)
);

CREATE TABLE IF NOT EXISTS produccion.puente_producto_cpc (
    cpc_codigo         TEXT NOT NULL,
    producto_id        INT NOT NULL REFERENCES produccion.dim_producto,
    industria_id       INT NOT NULL REFERENCES produccion.dim_industria,
    cpc_nombre         TEXT NOT NULL,
    actividad_id       INT REFERENCES ref.dim_actividad,
    fecha_publicacion  DATE NOT NULL,
    source_file        TEXT NOT NULL,
    fecha_carga        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (cpc_codigo, producto_id, industria_id)
);
COMMENT ON TABLE produccion.puente_producto_cpc IS 'Correspondencia oficial del BCE: cada producto de la CPC 2.0 (9 dígitos, detalle nacional), con el producto y la industria del BCE y la clase CIIU. CUIDADO: 148 códigos tienen más de una fila; al cruzar solo por código se duplican cifras.';
COMMENT ON COLUMN produccion.puente_producto_cpc.cpc_codigo IS 'Código CPC 2.0 de 9 dígitos: los 5 primeros son internacionales y los 4 últimos, detalle de Ecuador.';
COMMENT ON COLUMN produccion.puente_producto_cpc.producto_id IS 'Producto del BCE (dim_producto).';
COMMENT ON COLUMN produccion.puente_producto_cpc.industria_id IS 'Industria del BCE que lo produce (dim_industria, CN_TOU_76).';
COMMENT ON COLUMN produccion.puente_producto_cpc.cpc_nombre IS 'Nombre del código CPC tal como lo publica el BCE.';
COMMENT ON COLUMN produccion.puente_producto_cpc.actividad_id IS 'Clase CIIU de 4 dígitos (ref.dim_actividad). NULL en los 22 desechos y desperdicios para los que el BCE no la publica.';
COMMENT ON COLUMN produccion.puente_producto_cpc.fecha_publicacion IS 'Last-Modified del archivo en el servidor del BCE.';
COMMENT ON COLUMN produccion.puente_producto_cpc.source_file IS 'Archivo de origen en data/raw/.';
CREATE INDEX IF NOT EXISTS ix_puente_producto_cpc_actividad ON produccion.puente_producto_cpc (actividad_id);

INSERT INTO meta_produccion.regla_calidad (codigo, descripcion, tabla, severidad, consulta) VALUES
('CPC_D1', 'Producto, industria o clase CIIU fuera del catálogo, o con otro nombre', 'staging_produccion.producto_cpc', 'ERROR',
 $q$SELECT s.cpc_codigo, s.codigo_producto, s.producto, s.codigo_industria, s.industria, s.ciiu_codigo
    FROM staging_produccion.producto_cpc s
    LEFT JOIN produccion.dim_producto p ON p.codigo = s.codigo_producto
    LEFT JOIN produccion.dim_industria i ON i.clasificacion = 'CN_TOU_76' AND i.codigo = s.codigo_industria
    LEFT JOIN ref.dim_actividad a ON a.ciiu_codigo = s.ciiu_codigo AND a.nivel = 4
    WHERE p.producto IS DISTINCT FROM s.producto OR i.industria IS DISTINCT FROM s.industria
       OR (s.ciiu_codigo <> '' AND a.actividad_id IS NULL)$q$),
('CPC_F1', 'El puente no tiene las mismas filas que el staging', 'produccion.puente_producto_cpc', 'ERROR',
 $q$WITH s AS (SELECT cpc_codigo, codigo_producto, codigo_industria, ciiu_codigo, cpc_nombre FROM staging_produccion.producto_cpc),
    x AS (SELECT x.cpc_codigo, p.codigo, i.codigo, coalesce(a.ciiu_codigo, ''), x.cpc_nombre
          FROM produccion.puente_producto_cpc x JOIN produccion.dim_producto p USING (producto_id)
          JOIN produccion.dim_industria i USING (industria_id) LEFT JOIN ref.dim_actividad a USING (actividad_id))
    (SELECT 'falta en el puente' AS problema, * FROM (TABLE s EXCEPT TABLE x) f)
    UNION ALL (SELECT 'sobra en el puente', * FROM (TABLE x EXCEPT TABLE s) f)$q$)
ON CONFLICT (codigo) DO NOTHING;
