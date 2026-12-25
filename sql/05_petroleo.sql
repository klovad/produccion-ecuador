-- Petróleo: volúmenes y precios mensuales desde 2007 (BCE, cifras del sector petrolero).
-- Perfil: docs/fuentes/bce_petroleo.md.

CREATE TABLE IF NOT EXISTS staging_produccion.petroleo (
    periodo              DATE NOT NULL,         -- último día del mes
    codigo_serie         TEXT NOT NULL,
    valor                NUMERIC(24, 10) NOT NULL,
    fecha_publicacion    DATE NOT NULL,
    source_file          TEXT NOT NULL,
    fecha_carga          TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_actualizacion  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (periodo, codigo_serie)
);

CREATE TABLE IF NOT EXISTS produccion.dim_serie_petroleo (
    serie_petroleo_id  SERIAL PRIMARY KEY,
    codigo             TEXT NOT NULL UNIQUE,
    bloque             TEXT NOT NULL,
    serie              TEXT NOT NULL,
    codigo_padre       TEXT REFERENCES produccion.dim_serie_petroleo (codigo),
    unidad             TEXT NOT NULL CHECK (unidad IN ('MILES_BARRILES', 'USD_BARRIL')),
    nota               TEXT NOT NULL,
    UNIQUE (bloque, serie)
);
COMMENT ON TABLE produccion.dim_serie_petroleo IS 'Series del cuadro petrolero del BCE: volúmenes (producción, refinación, transporte, comercio, consumo) y precios.';
COMMENT ON COLUMN produccion.dim_serie_petroleo.serie_petroleo_id IS 'Llave sustituta.';
COMMENT ON COLUMN produccion.dim_serie_petroleo.codigo IS 'Código propio de este repositorio.';
COMMENT ON COLUMN produccion.dim_serie_petroleo.bloque IS 'Sección del cuadro: PRODUCCION, EXPORTACION_CRUDO, CONSUMO_DERIVADOS, PRECIO_INTERNACIONAL, etc.';
COMMENT ON COLUMN produccion.dim_serie_petroleo.serie IS 'Empresa, refinería, oleoducto o producto. Única dentro del bloque.';
COMMENT ON COLUMN produccion.dim_serie_petroleo.codigo_padre IS 'Serie a la que se suma. NULL en los totales, en los precios y en las series que el BCE no suma a ningún total.';
COMMENT ON COLUMN produccion.dim_serie_petroleo.unidad IS 'MILES_BARRILES (volumen del mes) o USD_BARRIL (precio).';
COMMENT ON COLUMN produccion.dim_serie_petroleo.nota IS 'Vigencia y contenido, según las notas del BCE. Vacío si no hay nada que aclarar.';

INSERT INTO produccion.dim_serie_petroleo (codigo, bloque, serie, codigo_padre, unidad, nota) VALUES
('PROD_TOTAL', 'PRODUCCION', 'Total nacional', NULL, 'MILES_BARRILES', ''),
('PROD_PUBLICAS', 'PRODUCCION', 'Empresas públicas', 'PROD_TOTAL', 'MILES_BARRILES', ''),
('PROD_EP_PETROECUADOR', 'PRODUCCION', 'EP Petroecuador', 'PROD_PUBLICAS', 'MILES_BARRILES', 'Desde 2021 incluye lo que operaba Petroamazonas EP, por la fusión de ambas.'),
('PROD_PETROAMAZONAS', 'PRODUCCION', 'Petroamazonas EP', 'PROD_PUBLICAS', 'MILES_BARRILES', 'Hasta 2020-12; se fusionó con EP Petroecuador.'),
('PROD_RIO_NAPO', 'PRODUCCION', 'Operadora Río Napo (Sacha)', 'PROD_PUBLICAS', 'MILES_BARRILES', 'De 2009-11 a 2016-07; después el campo Sacha pasó a Petroamazonas EP.'),
('PROD_AMAZONIA_VIVA', 'PRODUCCION', 'Crudo recuperado Amazonía Viva', 'PROD_PUBLICAS', 'MILES_BARRILES', 'Crudo recuperado de piscinas, sumideros y remediación ambiental.'),
('PROD_PRIVADAS', 'PRODUCCION', 'Compañías privadas', 'PROD_TOTAL', 'MILES_BARRILES', ''),
('FISC_TOTAL', 'PRODUCCION_FISCALIZADA', 'Total nacional', NULL, 'MILES_BARRILES', ''),
('FISC_PUBLICAS', 'PRODUCCION_FISCALIZADA', 'Empresas públicas', 'FISC_TOTAL', 'MILES_BARRILES', ''),
('FISC_PETROPRODUCCION', 'PRODUCCION_FISCALIZADA', 'Petroproducción', 'FISC_PUBLICAS', 'MILES_BARRILES', 'Hasta 2009-12.'),
('FISC_EP_LAGO_AGRIO', 'PRODUCCION_FISCALIZADA', 'EP Petroecuador: Lago Agrio, bloque 57 y Shushufindi', 'FISC_PUBLICAS', 'MILES_BARRILES', 'Operado por Petroamazonas EP entre 2013-01-02 y 2021-01-06.'),
('FISC_EP_INDILLANA', 'PRODUCCION_FISCALIZADA', 'EP Petroecuador: bloques 15, 21, 49 y estación Amazonas', 'FISC_PUBLICAS', 'MILES_BARRILES', 'Antes operado por Petroamazonas EP.'),
('FISC_EP_BLOQUE_1', 'PRODUCCION_FISCALIZADA', 'EP Petroecuador: bloque 1 Pacoa', 'FISC_PUBLICAS', 'MILES_BARRILES', 'Operado por Petroamazonas EP entre 2013-01-02 y 2021-01-06.'),
('FISC_BLOQUE_27', 'PRODUCCION_FISCALIZADA', 'Bloque 27 (ex City)', 'FISC_PUBLICAS', 'MILES_BARRILES', 'Solo de 2008-08 a 2008-12.'),
('FISC_RIO_NAPO', 'PRODUCCION_FISCALIZADA', 'Operadora Río Napo', 'FISC_PUBLICAS', 'MILES_BARRILES', 'De 2010-01 a 2016-07.'),
('FISC_PETROAMAZONAS_B60', 'PRODUCCION_FISCALIZADA', 'Petroamazonas EP: bloque 60', 'FISC_PUBLICAS', 'MILES_BARRILES', 'De 2016-08 a 2019-07.'),
('FISC_CONSUMO_SHUSHUFINDI', 'PRODUCCION_FISCALIZADA', 'Consumo de crudo refinería Shushufindi', 'FISC_PUBLICAS', 'MILES_BARRILES', ''),
('FISC_CONSUMO_LAGO_AGRIO', 'PRODUCCION_FISCALIZADA', 'Consumo de crudo planta destiladora Lago Agrio', 'FISC_PUBLICAS', 'MILES_BARRILES', 'Puede ser negativo en los meses de paro o reinicio de la planta, según el BCE.'),
('FISC_PRIVADAS', 'PRODUCCION_FISCALIZADA', 'Compañías privadas', 'FISC_TOTAL', 'MILES_BARRILES', ''),
('EXPO_TOTAL', 'EXPORTACION_CRUDO', 'Total nacional', NULL, 'MILES_BARRILES', ''),
('EXPO_PUBLICAS', 'EXPORTACION_CRUDO', 'Empresas públicas', 'EXPO_TOTAL', 'MILES_BARRILES', ''),
('EXPO_ORIENTE', 'EXPORTACION_CRUDO', 'Crudo Oriente', 'EXPO_PUBLICAS', 'MILES_BARRILES', 'Más de 20 grados API. Se transporta por el SOTE.'),
('EXPO_NAPO', 'EXPORTACION_CRUDO', 'Crudo Napo', 'EXPO_PUBLICAS', 'MILES_BARRILES', 'Menos de 20 grados API. Se transporta por el OCP.'),
('EXPO_PRIVADAS', 'EXPORTACION_CRUDO', 'Compañías privadas', 'EXPO_TOTAL', 'MILES_BARRILES', ''),
('EXPO_MINISTERIO', 'EXPORTACION_CRUDO', 'Ministerio de Ambiente y Energía', 'EXPO_TOTAL', 'MILES_BARRILES', 'Desde 2011. Antes Secretaría de Hidrocarburos y otros ministerios. Incluye el pago en especie a compañías privadas.'),
('RECIBIDO_TOTAL', 'CRUDO_RECIBIDO', 'Total nacional', NULL, 'MILES_BARRILES', 'Crudo recibido en refinerías y consumido en el oleoducto.'),
('RECIBIDO_ESMERALDAS', 'CRUDO_RECIBIDO', 'Refinería Esmeraldas', 'RECIBIDO_TOTAL', 'MILES_BARRILES', ''),
('RECIBIDO_LIBERTAD', 'CRUDO_RECIBIDO', 'Refinería Libertad', 'RECIBIDO_TOTAL', 'MILES_BARRILES', ''),
('RECIBIDO_SHUSHUFINDI', 'CRUDO_RECIBIDO', 'Refinería Shushufindi', 'RECIBIDO_TOTAL', 'MILES_BARRILES', ''),
('RECIBIDO_OTROS', 'CRUDO_RECIBIDO', 'Otros', 'RECIBIDO_TOTAL', 'MILES_BARRILES', 'Refinería Lago Agrio y consumo de las estaciones del SOTE.'),
('PROCESADO_TOTAL', 'CRUDO_PROCESADO', 'Total nacional', NULL, 'MILES_BARRILES', 'Materia prima procesada en refinerías. No incluye Lago Agrio.'),
('PROCESADO_ESMERALDAS', 'CRUDO_PROCESADO', 'Refinería Esmeraldas', 'PROCESADO_TOTAL', 'MILES_BARRILES', ''),
('PROCESADO_LIBERTAD', 'CRUDO_PROCESADO', 'Refinería Libertad', 'PROCESADO_TOTAL', 'MILES_BARRILES', ''),
('PROCESADO_SHUSHUFINDI', 'CRUDO_PROCESADO', 'Refinería Shushufindi', 'PROCESADO_TOTAL', 'MILES_BARRILES', ''),
('PROCESADO_LAGO_AGRIO', 'CRUDO_PROCESADO', 'Refinería Lago Agrio', NULL, 'MILES_BARRILES', 'Es autoconsumo: el BCE no la suma al total nacional.'),
('TRANSPORTE_TOTAL', 'TRANSPORTE_OLEODUCTO', 'Total nacional', NULL, 'MILES_BARRILES', ''),
('TRANSPORTE_SOTE', 'TRANSPORTE_OLEODUCTO', 'SOTE', 'TRANSPORTE_TOTAL', 'MILES_BARRILES', ''),
('TRANSPORTE_OCP', 'TRANSPORTE_OLEODUCTO', 'OCP', 'TRANSPORTE_TOTAL', 'MILES_BARRILES', 'Administrado por el Estado desde 2024-12-01.'),
('DERIV_PROD_TOTAL', 'PRODUCCION_DERIVADOS', 'Total nacional', NULL, 'MILES_BARRILES', ''),
('DERIV_PROD_SUPER', 'PRODUCCION_DERIVADOS', 'Gasolina súper', 'DERIV_PROD_TOTAL', 'MILES_BARRILES', ''),
('DERIV_PROD_EXTRA', 'PRODUCCION_DERIVADOS', 'Gasolina extra', 'DERIV_PROD_TOTAL', 'MILES_BARRILES', ''),
('DERIV_PROD_ECOPAIS', 'PRODUCCION_DERIVADOS', 'Extra con etanol (Ecopaís)', 'DERIV_PROD_TOTAL', 'MILES_BARRILES', ''),
('DERIV_PROD_ECOPLUS', 'PRODUCCION_DERIVADOS', 'Ecoplus (89 RON)', 'DERIV_PROD_TOTAL', 'MILES_BARRILES', 'De 2022-08 a 2023-09.'),
('DERIV_PROD_DIESEL', 'PRODUCCION_DERIVADOS', 'Diésel', 'DERIV_PROD_TOTAL', 'MILES_BARRILES', ''),
('DERIV_PROD_FUEL_OIL_4', 'PRODUCCION_DERIVADOS', 'Fuel oil # 4', 'DERIV_PROD_TOTAL', 'MILES_BARRILES', ''),
('DERIV_PROD_FUEL_OIL_6', 'PRODUCCION_DERIVADOS', 'Fuel oil # 6', 'DERIV_PROD_TOTAL', 'MILES_BARRILES', ''),
('DERIV_PROD_GLP', 'PRODUCCION_DERIVADOS', 'Gas licuado de petróleo', 'DERIV_PROD_TOTAL', 'MILES_BARRILES', ''),
('DERIV_PROD_FUEL_OIL_6_EXPO', 'PRODUCCION_DERIVADOS', 'Fuel oil # 6 para exportación', 'DERIV_PROD_TOTAL', 'MILES_BARRILES', ''),
('DERIV_PROD_OTROS', 'PRODUCCION_DERIVADOS', 'Otros', 'DERIV_PROD_TOTAL', 'MILES_BARRILES', 'Crudo reducido, residuo, jet fuel, solventes, asfaltos, entre otros.'),
('DERIV_IMPO_TOTAL', 'IMPORTACION_DERIVADOS', 'Total nacional', NULL, 'MILES_BARRILES', ''),
('DERIV_IMPO_NAFTA', 'IMPORTACION_DERIVADOS', 'Nafta de alto octano', 'DERIV_IMPO_TOTAL', 'MILES_BARRILES', 'Incluye gasolina extra y Ecopaís.'),
('DERIV_IMPO_DIESEL', 'IMPORTACION_DERIVADOS', 'Diésel', 'DERIV_IMPO_TOTAL', 'MILES_BARRILES', ''),
('DERIV_IMPO_GLP', 'IMPORTACION_DERIVADOS', 'Gas licuado de petróleo', 'DERIV_IMPO_TOTAL', 'MILES_BARRILES', ''),
('DERIV_IMPO_OTROS', 'IMPORTACION_DERIVADOS', 'Otros', 'DERIV_IMPO_TOTAL', 'MILES_BARRILES', 'Avgas, jet fuel y cutter stock.'),
('DERIV_CONS_TOTAL', 'CONSUMO_DERIVADOS', 'Total nacional', NULL, 'MILES_BARRILES', ''),
('DERIV_CONS_SUPER', 'CONSUMO_DERIVADOS', 'Gasolina súper', 'DERIV_CONS_TOTAL', 'MILES_BARRILES', 'Hasta 2022-10.'),
('DERIV_CONS_EXTRA', 'CONSUMO_DERIVADOS', 'Gasolina extra', 'DERIV_CONS_TOTAL', 'MILES_BARRILES', ''),
('DERIV_CONS_ECOPAIS', 'CONSUMO_DERIVADOS', 'Extra con etanol (Ecopaís)', 'DERIV_CONS_TOTAL', 'MILES_BARRILES', ''),
('DERIV_CONS_ECOPLUS', 'CONSUMO_DERIVADOS', 'Ecoplus (89 RON)', 'DERIV_CONS_TOTAL', 'MILES_BARRILES', 'De 2022-08 a 2023-09.'),
('DERIV_CONS_SUPER_PREMIUM', 'CONSUMO_DERIVADOS', 'Súper premium', 'DERIV_CONS_TOTAL', 'MILES_BARRILES', 'Desde 2022-10.'),
('DERIV_CONS_DIESEL', 'CONSUMO_DERIVADOS', 'Diésel', 'DERIV_CONS_TOTAL', 'MILES_BARRILES', ''),
('DERIV_CONS_FUEL_OIL', 'CONSUMO_DERIVADOS', 'Fuel oil', 'DERIV_CONS_TOTAL', 'MILES_BARRILES', ''),
('DERIV_CONS_GLP', 'CONSUMO_DERIVADOS', 'Gas licuado de petróleo', 'DERIV_CONS_TOTAL', 'MILES_BARRILES', ''),
('DERIV_CONS_OTROS', 'CONSUMO_DERIVADOS', 'Otros', 'DERIV_CONS_TOTAL', 'MILES_BARRILES', 'Asfalto, solventes, jet fuel, residuo, entre otros.'),
('PRECIO_EXPO_TOTAL', 'PRECIO_EXPORTACION', 'Crudo, total', NULL, 'USD_BARRIL', 'Incluye las exportaciones del ministerio; por eso difiere de los crudos Oriente y Napo.'),
('PRECIO_EXPO_PUBLICAS', 'PRECIO_EXPORTACION', 'Crudo, empresas públicas', NULL, 'USD_BARRIL', ''),
('EXPO_ORIENTE_DIRECTA', 'EXPORTACION_CRUDO', 'Crudo Oriente, ventas directas', 'EXPO_ORIENTE', 'MILES_BARRILES', ''),
('EXPO_ORIENTE_REGALIAS', 'EXPORTACION_CRUDO', 'Crudo Oriente, regalías', 'EXPO_ORIENTE', 'MILES_BARRILES', ''),
('EXPO_NAPO_BLOQUE_15', 'EXPORTACION_CRUDO', 'Crudo Napo, bloque 15', 'EXPO_NAPO', 'MILES_BARRILES', 'Hasta 2011-12.'),
('EXPO_NAPO_DIRECTA', 'EXPORTACION_CRUDO', 'Crudo Napo, ventas directas', 'EXPO_NAPO', 'MILES_BARRILES', 'Desde 2012-01.'),
('EXPO_NAPO_REGALIAS', 'EXPORTACION_CRUDO', 'Crudo Napo, regalías', 'EXPO_NAPO', 'MILES_BARRILES', 'Desde 2012-04.'),
('PRECIO_ORIENTE', 'PRECIO_EXPORTACION', 'Crudo Oriente', NULL, 'USD_BARRIL', ''),
('PRECIO_NAPO', 'PRECIO_EXPORTACION', 'Crudo Napo', NULL, 'USD_BARRIL', ''),
('PRECIO_EXPO_PRIVADAS', 'PRECIO_EXPORTACION', 'Crudo, compañías privadas', NULL, 'USD_BARRIL', 'Ingreso entre volumen, según el BCE. Sin fila en los meses sin exportación.'),
('PRECIO_EXPO_MINISTERIO', 'PRECIO_EXPORTACION', 'Crudo, ministerio', NULL, 'USD_BARRIL', 'Calculado por el BCE con los precios que factura EP Petroecuador. Desde 2011.'),
('DERIV_EXPO_TOTAL', 'EXPORTACION_DERIVADOS', 'EP Petroecuador', NULL, 'MILES_BARRILES', 'No incluye a las compañías privadas.'),
('DERIV_EXPO_FUEL_OIL_6', 'EXPORTACION_DERIVADOS', 'EP Petroecuador: fuel oil # 6', 'DERIV_EXPO_TOTAL', 'MILES_BARRILES', ''),
('PRECIO_EXPO_FUEL_OIL_6', 'PRECIO_EXPORTACION', 'Fuel oil # 6', NULL, 'USD_BARRIL', 'Ingreso entre volumen, según el BCE. Sin fila en los meses sin exportación.'),
('DERIV_EXPO_FUEL_OIL_4', 'EXPORTACION_DERIVADOS', 'EP Petroecuador: fuel oil # 4', 'DERIV_EXPO_TOTAL', 'MILES_BARRILES', ''),
('PRECIO_EXPO_FUEL_OIL_4', 'PRECIO_EXPORTACION', 'Fuel oil # 4', NULL, 'USD_BARRIL', 'Ingreso entre volumen, según el BCE. Sin fila en los meses sin exportación.'),
('DERIV_EXPO_GASOLEO', 'EXPORTACION_DERIVADOS', 'EP Petroecuador: gasóleo (VGO)', 'DERIV_EXPO_TOTAL', 'MILES_BARRILES', ''),
('PRECIO_EXPO_GASOLEO', 'PRECIO_EXPORTACION', 'Gasóleo (VGO)', NULL, 'USD_BARRIL', 'Ingreso entre volumen, según el BCE. Sin fila en los meses sin exportación.'),
('DERIV_EXPO_NAFTA', 'EXPORTACION_DERIVADOS', 'EP Petroecuador: nafta de bajo octano', 'DERIV_EXPO_TOTAL', 'MILES_BARRILES', ''),
('PRECIO_EXPO_NAFTA', 'PRECIO_EXPORTACION', 'Nafta de bajo octano', NULL, 'USD_BARRIL', 'Ingreso entre volumen, según el BCE. Sin fila en los meses sin exportación.'),
('DERIV_EXPO_PRIVADAS', 'EXPORTACION_DERIVADOS', 'Compañías privadas', NULL, 'MILES_BARRILES', '2016-06 es negativo en la fuente.'),
('PRECIO_EXPO_DERIV_PRIVADAS', 'PRECIO_EXPORTACION', 'Derivados, compañías privadas', NULL, 'USD_BARRIL', 'Ingreso entre volumen: muy inestable. 2016-06 es negativo en la fuente.'),
('PRECIO_IMPO_NAFTA', 'PRECIO_IMPORTACION', 'Nafta de alto octano', NULL, 'USD_BARRIL', ''),
('PRECIO_VENTA_NAFTA', 'PRECIO_VENTA_INTERNA', 'Nafta de alto octano', NULL, 'USD_BARRIL', ''),
('PRECIO_IMPO_DIESEL', 'PRECIO_IMPORTACION', 'Diésel', NULL, 'USD_BARRIL', ''),
('PRECIO_VENTA_DIESEL', 'PRECIO_VENTA_INTERNA', 'Diésel', NULL, 'USD_BARRIL', ''),
('PRECIO_IMPO_GLP', 'PRECIO_IMPORTACION', 'Gas licuado de petróleo', NULL, 'USD_BARRIL', ''),
('PRECIO_VENTA_GLP', 'PRECIO_VENTA_INTERNA', 'Gas licuado de petróleo', NULL, 'USD_BARRIL', ''),
('PRECIO_WTI', 'PRECIO_INTERNACIONAL', 'WTI', NULL, 'USD_BARRIL', 'Promedio mensual. Fuente: Banco Mundial, según el BCE.'),
('PRECIO_BRENT', 'PRECIO_INTERNACIONAL', 'Brent', NULL, 'USD_BARRIL', 'Promedio mensual. Fuente: Banco Mundial, según el BCE.')
ON CONFLICT (codigo) DO NOTHING;

CREATE TABLE IF NOT EXISTS produccion.fact_petroleo_mes (
    fecha_id           INT NOT NULL REFERENCES ref.dim_fecha,
    serie_petroleo_id  INT NOT NULL REFERENCES produccion.dim_serie_petroleo,
    valor              NUMERIC(24, 10) NOT NULL,
    fecha_publicacion  DATE NOT NULL,
    source_file        TEXT NOT NULL,
    fecha_carga        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (fecha_id, serie_petroleo_id)
);
COMMENT ON TABLE produccion.fact_petroleo_mes IS 'Volúmenes y precios del petróleo y sus derivados por mes desde 2007-01. El BCE los publica como provisionales. CUIDADO: mezcla unidades y niveles; filtrar por serie antes de sumar. El valor en dólares de las exportaciones es de banco_central.';
COMMENT ON COLUMN produccion.fact_petroleo_mes.fecha_id IS 'Último día del mes (AAAAMMDD), en ref.dim_fecha.';
COMMENT ON COLUMN produccion.fact_petroleo_mes.serie_petroleo_id IS 'Serie (dim_serie_petroleo); define la unidad.';
COMMENT ON COLUMN produccion.fact_petroleo_mes.valor IS 'Miles de barriles en el mes, o USD por barril, según dim_serie_petroleo.unidad. Un volumen 0 es el que publica el BCE, también cuando la empresa o el producto no existía. Un precio sin exportación no tiene fila.';
COMMENT ON COLUMN produccion.fact_petroleo_mes.fecha_publicacion IS 'Last-Modified del archivo en el servidor del BCE.';
COMMENT ON COLUMN produccion.fact_petroleo_mes.source_file IS 'Archivo de origen en data/raw/.';

INSERT INTO meta_produccion.regla_calidad (codigo, descripcion, tabla, severidad, consulta) VALUES
('PET_D1', 'Serie de petróleo fuera del catálogo, o del catálogo sin datos', 'staging_produccion.petroleo', 'ERROR',
 $q$SELECT s.codigo_serie, d.codigo FROM (SELECT DISTINCT codigo_serie FROM staging_produccion.petroleo) s
    FULL JOIN produccion.dim_serie_petroleo d ON d.codigo = s.codigo_serie
    WHERE (s.codigo_serie IS NULL OR d.codigo IS NULL) AND EXISTS (SELECT 1 FROM staging_produccion.petroleo)$q$),
('PET_F1', 'Fila del staging de petróleo que no llegó al hecho', 'produccion.fact_petroleo_mes', 'ERROR',
 $q$SELECT s.periodo, s.codigo_serie FROM staging_produccion.petroleo s
    LEFT JOIN ref.dim_fecha f ON f.fecha = s.periodo LEFT JOIN produccion.dim_serie_petroleo d ON d.codigo = s.codigo_serie
    LEFT JOIN produccion.fact_petroleo_mes x ON x.fecha_id = f.fecha_id AND x.serie_petroleo_id = d.serie_petroleo_id
    WHERE x.fecha_id IS NULL$q$),
('PET_I1', 'Las partes no suman su total, ±0,01 miles de barriles', 'produccion.fact_petroleo_mes', 'ERROR',
 $q$SELECT t.fecha_id, p.codigo, t.valor AS total, h.suma FROM produccion.fact_petroleo_mes t
    JOIN produccion.dim_serie_petroleo p USING (serie_petroleo_id)
    JOIN (SELECT x.fecha_id, d.codigo_padre, sum(x.valor) AS suma FROM produccion.fact_petroleo_mes x
          JOIN produccion.dim_serie_petroleo d USING (serie_petroleo_id) WHERE d.codigo_padre IS NOT NULL GROUP BY 1, 2) h
      ON h.fecha_id = t.fecha_id AND h.codigo_padre = p.codigo
    WHERE abs(t.valor - h.suma) > 0.01$q$),
('PET_C1', 'El precio total de exportación no es el promedio ponderado de sus tres exportadores, ±0,01 USD', 'produccion.fact_petroleo_mes', 'WARN',
 $q$WITH v AS (SELECT x.fecha_id, d.codigo, x.valor FROM produccion.fact_petroleo_mes x JOIN produccion.dim_serie_petroleo d USING (serie_petroleo_id))
    SELECT q.fecha_id, t.valor AS publicado, sum(q.valor * p.valor) / sum(q.valor) AS calculado
    FROM v q JOIN v p ON p.fecha_id = q.fecha_id AND p.codigo = 'PRECIO_' || q.codigo
    JOIN v t ON t.fecha_id = q.fecha_id AND t.codigo = 'PRECIO_EXPO_TOTAL'
    WHERE q.codigo IN ('EXPO_PUBLICAS', 'EXPO_PRIVADAS', 'EXPO_MINISTERIO') AND q.valor > 0
    GROUP BY 1, 2 HAVING abs(t.valor - sum(q.valor * p.valor) / sum(q.valor)) > 0.01$q$),
('PET_V1', 'Volumen o precio negativo, salvo los casos conocidos: consumo de la planta Lago Agrio y derivados privados de 2016-06', 'produccion.fact_petroleo_mes', 'WARN',
 $q$SELECT x.fecha_id, d.codigo, x.valor FROM produccion.fact_petroleo_mes x JOIN produccion.dim_serie_petroleo d USING (serie_petroleo_id)
    WHERE x.valor < 0 AND d.codigo <> 'FISC_CONSUMO_LAGO_AGRIO'
      AND NOT (x.fecha_id = 20160630 AND d.codigo IN ('DERIV_EXPO_PRIVADAS', 'PRECIO_EXPO_DERIV_PRIVADAS'))$q$),
('PET_M1', 'Meses faltantes en una serie de volumen de petróleo', 'staging_produccion.petroleo', 'WARN',
 $q$SELECT s.codigo_serie, count(*) AS meses, r.meses AS esperados FROM staging_produccion.petroleo s
    JOIN produccion.dim_serie_petroleo d ON d.codigo = s.codigo_serie AND d.unidad = 'MILES_BARRILES'
    CROSS JOIN (SELECT (extract(year FROM age(max(periodo) + 1, date_trunc('month', min(periodo)))) * 12
                        + extract(month FROM age(max(periodo) + 1, date_trunc('month', min(periodo)))))::int AS meses
                FROM staging_produccion.petroleo) r
    GROUP BY 1, r.meses HAVING count(*) <> r.meses$q$)
ON CONFLICT (codigo) DO NOTHING;

CREATE OR REPLACE VIEW produccion.vw_petroleo_mes AS
WITH v AS (
    SELECT f.fecha, f.anio, f.mes, d.bloque, d.codigo, d.serie, d.codigo_padre, d.unidad, x.valor,
           CASE WHEN d.unidad = 'MILES_BARRILES' THEN x.valor / extract(day FROM f.fecha) END AS promedio_diario
    FROM produccion.fact_petroleo_mes x
    JOIN ref.dim_fecha f USING (fecha_id) JOIN produccion.dim_serie_petroleo d USING (serie_petroleo_id))
SELECT v.*, round(100 * (coalesce(v.promedio_diario, v.valor)
                         / CASE WHEN coalesce(a.promedio_diario, a.valor) > 0 THEN coalesce(a.promedio_diario, a.valor) END - 1), 2) AS var_interanual_pct
FROM v LEFT JOIN v a ON a.codigo = v.codigo AND a.anio = v.anio - 1 AND a.mes = v.mes;
COMMENT ON VIEW produccion.vw_petroleo_mes IS 'Petróleo por mes y serie, con el promedio diario de los volúmenes (miles de barriles por día) y la variación frente al mismo mes del año anterior. En volúmenes la variación usa el promedio diario, como el BCE. Filtrar por codigo o bloque.';
