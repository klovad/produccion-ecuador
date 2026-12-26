-- Oferta y utilización: qué produce y qué compra cada industria (BCE, 2018 en adelante).
-- Perfil: docs/fuentes/bce_oferta_utilizacion.md.

CREATE TABLE IF NOT EXISTS staging_produccion.oferta_utilizacion (
    periodo              DATE NOT NULL,         -- 31 de diciembre
    codigo_flujo         TEXT NOT NULL,
    codigo_producto      TEXT NOT NULL,
    origen               TEXT NOT NULL CHECK (origen IN ('NACIONAL', 'IMPORTADO')),
    industria            TEXT NOT NULL,         -- nombre publicado; vacío si el flujo no es de una industria
    producto             TEXT NOT NULL,
    estado_cifra         TEXT NOT NULL CHECK (estado_cifra IN ('PROVISIONAL', 'SIN_MARCA')),
    valor_musd           NUMERIC(24, 10) NOT NULL,  -- 0 solo si una revisión eliminó la cifra
    fecha_publicacion    DATE NOT NULL,
    source_file          TEXT NOT NULL,
    fecha_carga          TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_actualizacion  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (periodo, codigo_flujo, codigo_producto, origen)
);

COMMENT ON COLUMN produccion.dim_industria.clasificacion IS 'Lista a la que pertenece: CN_TRIMESTRAL_20 (cuentas trimestrales), CN_ANUAL_33 (serie anual desde 1965), CN_CANTONAL_14 (cuentas por cantón) o CN_TOU_76 (oferta y utilización).';
COMMENT ON COLUMN produccion.dim_industria.codigo IS 'Código dentro de la lista. Es el del BCE, salvo en CN_TRIMESTRAL_20: ahí el BCE no publica código y es el orden de la columna.';

INSERT INTO produccion.dim_industria (clasificacion, codigo, industria, grupo) VALUES
('CN_TOU_76', '01', 'Cultivo de cereales (excepto arroz), legumbres y semillas oleaginosas', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '02', 'Cultivo de arroz', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '03', 'Cultivo de hortalizas y melones, raíces y tubérculos', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '04', 'Cultivo de caña de azúcar', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '05', 'Cultivos de frutas, y otros tipos de cultivos n.c.p.', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '06', 'Cultivo de otras plantas no perennes y propagación de plantas', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '07', 'Cultivo de frutos oleaginosos', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '08', 'Cultivo de plantas con las que se preparan bebidas', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '09', 'Actividades de apoyo a la agricultura, poscosecha y tratamiento de semillas para propagación', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '10', 'Ganadería', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '11', 'Silvicultura y extracción de madera', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '12', 'Pesca y acuicultura', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '13', 'Servicios Petroleros', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '14', 'Extracción de petróleo crudo y gas natural', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '15', 'Extracción de minerales metálicos', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '16', 'Explotación de otras minas y canteras, y actividades de apoyo', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '17', 'Elaboración y conservación de carne', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '18', 'Preparación y conservación de pescado y otros productos acuaticos elaborados', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '19', 'Procesamiento y conservación de camarón', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '20', 'Elaboración de aceites y grasas de origen vegetal y animal', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '21', 'Elaboración de productos lácteos', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '22', 'Elaboración de productos de la panadería y pastelería', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '23', 'Elaboración de productos de molinería', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '24', 'Elaboración y refinación de azúcar', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '25', 'Elaboración de cacao, chocolate y productos de confitería', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '26', 'Elaboración de fideos y de otros productos farináceos', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '27', 'Elaboración de café', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '28', 'Elaboración de alimentos preparados para animales', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '29', 'Elaboración de otros productos alimenticios diversos', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '30', 'Elaboración bebidas no alcohólicas (jugos)', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '31', 'Elaboración bebidas no alcohólicas (excepto jugos)', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '32', 'Elaboración bebidas alcohólicas', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '33', 'Elaboración de productos de tabaco', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '34', 'Fabricación de hilos, hilados; tejidos y confecciones', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '35', 'Fabricación de prendas de vestir', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '36', 'Fabricación de cuero, productos de cuero y calzado', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '37', 'Producción de madera y de productos de madera', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '38', 'Fabricación de papel y productos de papel', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '39', 'Impresión y reproducción de grabaciones', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '40', 'Fabricación de productos refinados de petróleo y de otros', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '41', 'Fabricación de sustancias químicas básicas, abonos y plásticos primarios, caucho sintético y artificial', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '42', 'Fabricación de otros productos químicos', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '43', 'Fabricación de productos farmacéuticos y medicamentos', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '44', 'Fabricación de productos de caucho', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '45', 'Fabricación de productos de plástico', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '46', 'Fabricación de vidrio, productos refractarios y de cerámica', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '47', 'Fabricación de cemento, artículos de hormigón y piedra', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '48', 'Fabricación de metales comunes', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '49', 'Fabricación de productos derivados del metal, excepto maquinaria y equipo', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '50', 'Fabricación de productos de informática, electrónica y óptica', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '51', 'Fabricación de equipo eléctrico', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '52', 'Fabricación de maquinaria y equipo n.c.p.', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '53', 'Fabricación de vehículos y equipos de transporte', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '54', 'Fabricación de muebles', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '55', 'Industrias manufactureras n.c.p.', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '56', 'Suministro de electricidad, gas, vapor y aire acondicionado', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '57', 'Distribución de agua; alcantarillado, gestión de desechos y actividades de saneamiento', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '58', 'Construcción', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '59', 'Comercio al por mayor y al por menor; reparación de vehículos automotores y motocicletas', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '60', 'Transporte y almacenamiento', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '61', 'Actividades postales y de mensajería', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '62', 'Actividades de alojamiento', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '63', 'Servicio de alimento y bebida', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '64', 'Información y comunicación', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '65', 'Actividades de servicios financieros, excepto las de seguros y fondos de pensiones', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '66', 'Seguros, reaseguros y fondos de pensiones, excepto los planes de seguridad social de afiliación obligatoria', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '67', 'Actividades auxiliares de las actividades de servicios financieros', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '68', 'Actividades inmobiliarias', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '69', 'Actividades profesionales, científicas, técnicas y administrativas', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '70', 'Administración pública y defensa; planes de seguridad social de afiliación obligatoria', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '71', 'Servicios de enseñanza privada', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '72', 'Servicios de enseñanza pública (no de mercado)', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '73', 'Actividades de atención de la salud humana y de asistencia social privada', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '74', 'Actividades de atención de la salud humana y de asistencia social no de mercado', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '75', 'Servicios de asociaciones, personales; esparcimiento; culturales y deportivos', 'SIN_GRUPO_OFICIAL'),
('CN_TOU_76', '76', 'Actividades de los hogares como empleadores de personal doméstico', 'SIN_GRUPO_OFICIAL')
ON CONFLICT (clasificacion, codigo) DO NOTHING;

-- Correlacionador oficial del BCE (correlacionador_industrias.xlsx): división CIIU ↔ industria,
-- por producción principal. La industria 09 no aparece en él.
COMMENT ON TABLE produccion.puente_industria_ciiu IS 'Correspondencia oficial del BCE entre sus industrias y la CIIU 4.0: las 14 ramas cantonales por sección y las 76 industrias de oferta y utilización por división. Sirve para cruzar con las empresas por actividad.';
INSERT INTO produccion.puente_industria_ciiu (industria_id, actividad_id, completa)
SELECT i.industria_id, a.actividad_id, count(*) OVER (PARTITION BY v.division) = 1
FROM (VALUES
    ('A01', '01'), ('A01', '02'), ('A01', '03'), ('A01', '04'), ('A01', '05'), ('A01', '06'),
    ('A01', '07'), ('A01', '08'), ('A01', '10'), ('A02', '11'), ('A03', '12'), ('B06', '14'),
    ('B07', '15'), ('B08', '16'), ('B09', '13'), ('C10', '17'), ('C10', '18'), ('C10', '19'),
    ('C10', '20'), ('C10', '21'), ('C10', '22'), ('C10', '23'), ('C10', '24'), ('C10', '25'),
    ('C10', '26'), ('C10', '27'), ('C10', '28'), ('C10', '29'), ('C10', '30'), ('C11', '31'),
    ('C11', '32'), ('C12', '33'), ('C13', '34'), ('C14', '35'), ('C15', '36'), ('C16', '37'),
    ('C17', '38'), ('C18', '39'), ('C19', '40'), ('C20', '41'), ('C20', '42'), ('C21', '43'),
    ('C22', '44'), ('C22', '45'), ('C23', '46'), ('C23', '47'), ('C24', '48'), ('C25', '49'),
    ('C26', '50'), ('C27', '51'), ('C28', '52'), ('C29', '53'), ('C30', '53'), ('C31', '54'),
    ('C32', '55'), ('D35', '56'), ('E36', '57'), ('E37', '57'), ('E38', '57'), ('E39', '57'),
    ('F41', '58'), ('F42', '58'), ('F43', '58'), ('G45', '59'), ('G46', '59'), ('G47', '59'),
    ('H49', '60'), ('H50', '60'), ('H51', '60'), ('H52', '60'), ('H53', '61'), ('I55', '62'),
    ('I56', '63'), ('J58', '64'), ('J59', '64'), ('J60', '64'), ('J61', '64'), ('J62', '64'),
    ('J63', '64'), ('K64', '65'), ('K65', '66'), ('K66', '67'), ('L68', '68'), ('M69', '69'),
    ('M70', '69'), ('M71', '69'), ('M72', '69'), ('M73', '69'), ('M74', '69'), ('M75', '69'),
    ('N77', '69'), ('N78', '69'), ('N79', '69'), ('N80', '69'), ('N81', '69'), ('N82', '69'),
    ('O84', '70'), ('P85', '71'), ('P85', '72'), ('Q86', '73'), ('Q86', '74'), ('Q87', '73'),
    ('Q87', '74'), ('Q88', '73'), ('Q88', '74'), ('R90', '75'), ('R91', '75'), ('R92', '75'),
    ('R93', '75'), ('S94', '75'), ('S96', '75'), ('T97', '76'), ('U99', '75')
) AS v (division, codigo)
JOIN produccion.dim_industria i ON i.clasificacion = 'CN_TOU_76' AND i.codigo = v.codigo
JOIN ref.dim_actividad a ON a.ciiu_codigo = v.division
ON CONFLICT DO NOTHING;

CREATE TABLE IF NOT EXISTS produccion.dim_producto (
    producto_id  SERIAL PRIMARY KEY,
    codigo       TEXT NOT NULL UNIQUE,
    producto     TEXT NOT NULL,
    tipo         TEXT NOT NULL CHECK (tipo IN ('PRODUCTO', 'AJUSTE'))
);
COMMENT ON TABLE produccion.dim_producto IS 'Los 230 productos de la tabla de oferta y utilización del BCE y sus dos partidas de ajuste.';
COMMENT ON COLUMN produccion.dim_producto.producto_id IS 'Llave sustituta.';
COMMENT ON COLUMN produccion.dim_producto.codigo IS 'Código del BCE (CPE), de 001 a 230. Las dos partidas de ajuste no tienen código en la fuente y llevan uno propio.';
COMMENT ON COLUMN produccion.dim_producto.producto IS 'Nombre tal como lo publica el BCE.';
COMMENT ON COLUMN produccion.dim_producto.tipo IS 'PRODUCTO, o AJUSTE: el ajuste CIF/FOB y las compras directas en el exterior y de no residentes.';
INSERT INTO produccion.dim_producto (codigo, producto, tipo) VALUES
('001', 'Arroz', 'PRODUCTO'),
('002', 'Avena', 'PRODUCTO'),
('003', 'Cebada', 'PRODUCTO'),
('004', 'Maíz duro', 'PRODUCTO'),
('005', 'Maíz suave', 'PRODUCTO'),
('006', 'Quinua', 'PRODUCTO'),
('007', 'Trigo', 'PRODUCTO'),
('008', 'Otros cereales', 'PRODUCTO'),
('009', 'Cebolla de rama y otros vegetales aliáceos', 'PRODUCTO'),
('010', 'Coliflores y brócoli', 'PRODUCTO'),
('011', 'Fréjol', 'PRODUCTO'),
('012', 'Legumbres de vaina verde', 'PRODUCTO'),
('013', 'Tomates de mesa (riñón)', 'PRODUCTO'),
('014', 'Otras Hortalizas frescas n.c.p.', 'PRODUCTO'),
('015', 'Otros tipos de cultivos n.c.p.', 'PRODUCTO'),
('016', 'Banano y plátano', 'PRODUCTO'),
('017', 'Frutas cítricas', 'PRODUCTO'),
('018', 'Frutas tropicales y subtropicales', 'PRODUCTO'),
('019', 'Otras frutas n.c.p. y nueces', 'PRODUCTO'),
('020', 'Cultivo de palmas de aceite (palma africana)', 'PRODUCTO'),
('021', 'Cultivo de semillas oleaginosas', 'PRODUCTO'),
('022', 'Otros cultivos de frutos oleaginosos', 'PRODUCTO'),
('023', 'Papas', 'PRODUCTO'),
('024', 'Yuca', 'PRODUCTO'),
('025', 'Otras Raíces y tubérculos comestibles ricos en almidón o inulina n.c.p.', 'PRODUCTO'),
('026', 'Cacao en grano', 'PRODUCTO'),
('027', 'Café en grano', 'PRODUCTO'),
('028', 'Otras plantas aromáticas, estimulantes y especias n.c.p.', 'PRODUCTO'),
('029', 'Fréjol seco', 'PRODUCTO'),
('030', 'Vegetales leguminosos secos', 'PRODUCTO'),
('031', 'Cosechas de azúcar', 'PRODUCTO'),
('032', 'Claveles', 'PRODUCTO'),
('033', 'Craspedia y capullos de flores de Craspedia', 'PRODUCTO'),
('034', 'Flores de crisantemos y capullos de flores de crisantemos', 'PRODUCTO'),
('035', 'Girasoles y capullos de flores de Girasoles', 'PRODUCTO'),
('036', 'Gypsophila y capullos de flores de Gypsophila', 'PRODUCTO'),
('037', 'Rosas', 'PRODUCTO'),
('038', 'semillas de flores', 'PRODUCTO'),
('039', 'Otras plantas de fibras, plantas vivas, tabaco no procesado y caucho natural.', 'PRODUCTO'),
('040', 'Productos del forraje, semillas de remolacha y semillas de plantas forrajeras', 'PRODUCTO'),
('041', 'Propagación de plantas', 'PRODUCTO'),
('042', 'Otras Flores', 'PRODUCTO'),
('043', 'Animales Bovinos Vivos', 'PRODUCTO'),
('044', 'Caballos y otros equinos', 'PRODUCTO'),
('045', 'Caprinos (cabras) y Ovinos (ovejas)', 'PRODUCTO'),
('046', 'Porcinos/cerdos', 'PRODUCTO'),
('047', 'Pollos y gallinas', 'PRODUCTO'),
('048', 'Otras aves y animales vivos n.c.p.', 'PRODUCTO'),
('049', 'Leche cruda', 'PRODUCTO'),
('050', 'Huevos de gallina o de otras aves, con cáscara, frescos, conservados o cocidos', 'PRODUCTO'),
('051', 'Otros productos animales n.c.p.', 'PRODUCTO'),
('052', 'Madera sin elaborar', 'PRODUCTO'),
('053', 'Productos forestales no madereros', 'PRODUCTO'),
('054', 'Atunes vivos, frescos o refrigerados', 'PRODUCTO'),
('055', 'Peces vivos, frescos o refrigerados (excepto atún)', 'PRODUCTO'),
('056', 'Camarón fresco o refrigerado', 'PRODUCTO'),
('057', 'Crustáceos (excluye camarón), sin congelar; ostras; otros moluscos e invertebrados acuáticos, vivos, frescos o refrigerados; Otras plantas y animales acuáticos', 'PRODUCTO'),
('058', 'Petróleo crudo', 'PRODUCTO'),
('059', 'Gas natural', 'PRODUCTO'),
('060', 'Minerales metálicos', 'PRODUCTO'),
('061', 'Piedra, arena y arcilla', 'PRODUCTO'),
('062', 'Otros minerales', 'PRODUCTO'),
('063', 'Energía eléctrica, gas de ciudad, vapor y agua caliente', 'PRODUCTO'),
('064', 'Servicios de distribución de electricidad y gas', 'PRODUCTO'),
('065', 'Agua', 'PRODUCTO'),
('066', 'Servicios de alcantarillado, distribución y comercialización de agua', 'PRODUCTO'),
('067', 'Carne de ganado bovino', 'PRODUCTO'),
('068', 'Carne de ganado porcino', 'PRODUCTO'),
('069', 'Carne de otras aves de corral', 'PRODUCTO'),
('070', 'Carne de otro tipo de animales n.c.p.', 'PRODUCTO'),
('071', 'Carne de pollo', 'PRODUCTO'),
('072', 'Despojos comestibles de mamíferos y aves de corral', 'PRODUCTO'),
('073', 'Embutidos, conservas y preparados de carne', 'PRODUCTO'),
('074', 'Otros productos cárnicos n.c.p.', 'PRODUCTO'),
('075', 'Pescado congelado, seco o salado; filetes de pescado', 'PRODUCTO'),
('076', 'Camarón elaborado', 'PRODUCTO'),
('077', 'Harina de pescado (excepto de consumo humano)', 'PRODUCTO'),
('078', 'Preparados y conservas de pescado y de otras especies acúaticas, y otros productos de especies acuáticas elaboradas (incluye servicios de procesamiento de pescado)', 'PRODUCTO'),
('079', 'Otros productos de especies acuáticas no aptos para el consumo humano', 'PRODUCTO'),
('080', 'Coliflores y brócoli congelados', 'PRODUCTO'),
('081', 'Preparaciones y conservas de verduras, legumbres y patatas (excepto coliflores y brócoli congelados)', 'PRODUCTO'),
('082', 'Frutas y nueces preparados y conservados', 'PRODUCTO'),
('083', 'Aceites vegetales, crudo', 'PRODUCTO'),
('084', 'Aceites vegetales, refinado', 'PRODUCTO'),
('085', 'Grasas y aceites animales', 'PRODUCTO'),
('086', 'Margarina y grasas vegetales', 'PRODUCTO'),
('087', 'Otros productos de aceites y grasas de origen vegetal y animal', 'PRODUCTO'),
('088', 'Leche elaborada', 'PRODUCTO'),
('089', 'Productos derivados de la leche', 'PRODUCTO'),
('090', 'Arroz pilado, blanqueado y pulido', 'PRODUCTO'),
('091', 'Harina de trigo', 'PRODUCTO'),
('092', 'Otras harinas vegetales, sémolas y otros productos', 'PRODUCTO'),
('093', 'Almidones y sus productos; azúcares y jarabes de azúcar n.c.p.', 'PRODUCTO'),
('094', 'Productos elaborados en la alimentación de animales', 'PRODUCTO'),
('095', 'Productos de panadería', 'PRODUCTO'),
('096', 'Azúcar', 'PRODUCTO'),
('097', 'Cacao elaborado sin edulcorantes', 'PRODUCTO'),
('098', 'Chocolate y bombones (incluye polvo de cacao con edulcorante)', 'PRODUCTO'),
('099', 'Productos de confitería', 'PRODUCTO'),
('100', 'Macarrones, fideos, alcuzcuz y productos farináceos análogos', 'PRODUCTO'),
('101', 'Café tostado, molido, soluble y otros n.c.p.', 'PRODUCTO'),
('102', 'Otros productos alimenticios n.c.p.', 'PRODUCTO'),
('103', 'Alcohol etílico y bebidas alcohólicas', 'PRODUCTO'),
('104', 'Licores de malta y malta', 'PRODUCTO'),
('105', 'Bebidas no alcohólicas; aguas minerales embotelladas', 'PRODUCTO'),
('106', 'Productos del tabaco', 'PRODUCTO'),
('107', 'Hilos e hilados de fibras textiles', 'PRODUCTO'),
('108', 'Tejidos y telas de fibras textiles', 'PRODUCTO'),
('109', 'Confecciones con materiales textiles (excepto prendas de vestir)', 'PRODUCTO'),
('110', 'Tejidos de punto o ganchillo; prendas de vestir', 'PRODUCTO'),
('111', 'Cuero y productos de cuero (excepto calzado)', 'PRODUCTO'),
('112', 'Calzado de cualquier material y sus partes', 'PRODUCTO'),
('113', 'Madera aserrada, cortada o descortezada; y otras elaboraciones', 'PRODUCTO'),
('114', 'Tableros, paneles y hojas de madera', 'PRODUCTO'),
('115', 'Obras de carpintería para edificios y construcción', 'PRODUCTO'),
('116', 'Cajas, cajones y otros productos de madera, corcho y trensables', 'PRODUCTO'),
('117', 'Pasta de papel', 'PRODUCTO'),
('118', 'Papel y cartón', 'PRODUCTO'),
('119', 'Cajas de cartón y otros productos de papel y cartón', 'PRODUCTO'),
('120', 'Productos editoriales imprentas y otros productos n.c.p.', 'PRODUCTO'),
('121', 'Otros productos y subproductos de petróleo; coque y alquitrán', 'PRODUCTO'),
('122', 'Gasolina para motor, incluso gasolina de aviación', 'PRODUCTO'),
('123', 'Naftas y aceites destilados ligeros o livianos', 'PRODUCTO'),
('124', 'Diesel', 'PRODUCTO'),
('125', 'Fuel Oil', 'PRODUCTO'),
('126', 'Otros combustibles y aceites lubricantes de petróleo', 'PRODUCTO'),
('127', 'Gases de hidrocarburos', 'PRODUCTO'),
('128', 'Productos químicos básicos', 'PRODUCTO'),
('129', 'Fertilizantes y pesticidas', 'PRODUCTO'),
('130', 'Plásticos primarios y caucho sintético y artificial', 'PRODUCTO'),
('131', 'Pinturas y barnices y productos conexos; colores para la pintura artística; tinta', 'PRODUCTO'),
('132', 'Productos farmacéuticos', 'PRODUCTO'),
('133', 'Jabón y detergentes', 'PRODUCTO'),
('134', 'Preparados para limpiar y pulir', 'PRODUCTO'),
('135', 'Perfumes y preparados de tocador', 'PRODUCTO'),
('136', 'Productos químicos n.c.p.', 'PRODUCTO'),
('137', 'Fibras textiles manufacturadas', 'PRODUCTO'),
('138', 'Tiras y tubos de caucho', 'PRODUCTO'),
('139', 'Otros productos de caucho', 'PRODUCTO'),
('140', 'Productos de plástico', 'PRODUCTO'),
('141', 'Vidrio y productos de vidrio', 'PRODUCTO'),
('142', 'Artículos de cerámica no estructurales', 'PRODUCTO'),
('143', 'Productos refractarios, productos de arcilla no refractarios estructurales', 'PRODUCTO'),
('144', 'Artículos de hormigón, cemento y yeso; cal y yeso', 'PRODUCTO'),
('145', 'Cemento y clinker de cemento', 'PRODUCTO'),
('146', 'Piedras y otros productos de minerales no metálicos', 'PRODUCTO'),
('147', 'Muebles', 'PRODUCTO'),
('148', 'Otros productos manufacturados diversos', 'PRODUCTO'),
('149', 'Construcciones prefabricadas', 'PRODUCTO'),
('150', 'Productos básicos de hierro y acero', 'PRODUCTO'),
('151', 'Productos de hierro o acero', 'PRODUCTO'),
('152', 'Metales preciosos, comunes y metales revestidos con metales preciosos', 'PRODUCTO'),
('153', 'Productos de otros metales', 'PRODUCTO'),
('154', 'Productos metálicos estructurales, tanques, reservorios y contenedores, generadores de vapor, y sus partes', 'PRODUCTO'),
('155', 'Productos domésticos de metal', 'PRODUCTO'),
('156', 'Otros productos metálicos elaborados n.c.p.', 'PRODUCTO'),
('157', 'Maquinaria para usos generales', 'PRODUCTO'),
('158', 'Maquinaria para usos especiales (excepto electrodomésticos y sus partes)', 'PRODUCTO'),
('159', 'Electrodomésticos y sus partes', 'PRODUCTO'),
('160', 'Maquinaria de oficina, contabilidad y equipo informático', 'PRODUCTO'),
('161', 'Maquinaria y aparatos eléctricos', 'PRODUCTO'),
('162', 'Equipo y aparatos de radio, de televisión y de comunicación', 'PRODUCTO'),
('163', 'Aparatos médicos, instrumentos de precisión y ópticos, relojes de pared y de mano', 'PRODUCTO'),
('164', 'Vehículos automotores, partes y accesorios', 'PRODUCTO'),
('165', 'Otro equipo y material de transporte n.c.p. (incluye servicios de mantenimiento y reparación)', 'PRODUCTO'),
('166', 'Construcción de edificios no residenciales', 'PRODUCTO'),
('167', 'Construcción de edificios residenciales', 'PRODUCTO'),
('168', 'Construcción de obras de ingeniería civil', 'PRODUCTO'),
('169', 'Servicios de preparación del terreno de construcción', 'PRODUCTO'),
('170', 'Servicios de instalación, acabado y finalización de edificios', 'PRODUCTO'),
('171', 'Servicios comerciales', 'PRODUCTO'),
('172', 'Servicios de alojamiento', 'PRODUCTO'),
('173', 'Servicios de suministro de comida y bebida', 'PRODUCTO'),
('174', 'Servicios de transporte de pasajeros por carretera', 'PRODUCTO'),
('175', 'Servicios de transporte de carga por carretera', 'PRODUCTO'),
('176', 'Servicios de transporte por ferrocarril y vía acuática (incluye pasajeros y carga)', 'PRODUCTO'),
('177', 'Servicios de transporte de pasajeros por via aérea', 'PRODUCTO'),
('178', 'Servicios de transporte de carga por via aérea', 'PRODUCTO'),
('179', 'Servicios de transporte por tubería', 'PRODUCTO'),
('180', 'Servicios de alquiler de vehículos de transporte', 'PRODUCTO'),
('181', 'Servicios auxiliares para el transporte', 'PRODUCTO'),
('182', 'Servicios de almacenamiento', 'PRODUCTO'),
('183', 'Servicios postales y de mensajería', 'PRODUCTO'),
('184', 'Servicios de intermediación financiera, con excepción de servicios bancarios de inversión, servicios de seguros y servicios de pensiones', 'PRODUCTO'),
('185', 'Servicios del banco central', 'PRODUCTO'),
('186', 'SIFMI (Servicio de Intermediación Financiera Medido Indirectamente)', 'PRODUCTO'),
('187', 'Servicios de holding e inversión bancaria', 'PRODUCTO'),
('188', 'Otros servicios de seguros', 'PRODUCTO'),
('189', 'Servicios de planes de pensiones', 'PRODUCTO'),
('190', 'Servicios de seguros de vida', 'PRODUCTO'),
('191', 'Servicios de reaseguros', 'PRODUCTO'),
('192', 'Servicios auxiliares de intermediación financiera distintos de los servicios de seguros y de pensiones', 'PRODUCTO'),
('193', 'Servicios auxiliares de seguros y de pensiones', 'PRODUCTO'),
('194', 'Alquiler imputado de vivienda', 'PRODUCTO'),
('195', 'Alquiler de vivienda', 'PRODUCTO'),
('196', 'Otros servicios inmobiliarios', 'PRODUCTO'),
('197', 'Servicios de leasing y concesión de licencias', 'PRODUCTO'),
('198', 'Servicios de veterinaria', 'PRODUCTO'),
('199', 'Otros servicios profesionales y técnicos', 'PRODUCTO'),
('200', 'Servicios jurídicos y contables', 'PRODUCTO'),
('201', 'Servicios de consultoria administrativa y gestión', 'PRODUCTO'),
('202', 'Servicios de arquitectura, ingenieria y análogos', 'PRODUCTO'),
('203', 'Servicios de publicidad y provisión de espacio o tiempo publicitario', 'PRODUCTO'),
('204', 'Actividades de telecomunicaciones', 'PRODUCTO'),
('205', 'Servicios de telecomunicaciones móviles', 'PRODUCTO'),
('206', 'Servicios de telefonía fija', 'PRODUCTO'),
('207', 'Servicios de telecomunicaciones en internet', 'PRODUCTO'),
('208', 'Servicios de publicación de información en línea, servicios de agencias de prensa', 'PRODUCTO'),
('209', 'Servicios de bibliotecas y archivos', 'PRODUCTO'),
('210', 'Servicios de la tecnología de la información', 'PRODUCTO'),
('211', 'Servicios de transmisión, programación y distribución de programas', 'PRODUCTO'),
('212', 'Servicios de investigación y seguridad', 'PRODUCTO'),
('213', 'Servicios relacionados con las agencias de viajes y operadores de viaje', 'PRODUCTO'),
('214', 'Otros servicios auxiliares', 'PRODUCTO'),
('215', 'Servicios Petroleros', 'PRODUCTO'),
('216', 'Servicios de soporte a la agricultura, la caza, la silvicultura, la pesca, la minería y los servicios públicos', 'PRODUCTO'),
('217', 'Servicios de mantenimiento, reparación e instalación (excepto la construcción)', 'PRODUCTO'),
('218', 'Servicios de manufactura en insumos físicos que son propiedad de otros', 'PRODUCTO'),
('219', 'Otros servicios de manufactura, editorial, servicios de imprenta y reproducción y servicios de recuperación de materiales', 'PRODUCTO'),
('220', 'Servicios administrativos del gobierno y servicios públicos administrativos para la comunidad en general', 'PRODUCTO'),
('221', 'Servicios administrativos para el régimen de seguridad social de afiliación obligatoria', 'PRODUCTO'),
('222', 'Servicios de educación preprimaria (Inicial) y primaria', 'PRODUCTO'),
('223', 'Servicios de educación secundaria', 'PRODUCTO'),
('224', 'Servicios de educación post-secundaria no terciaria y servicios de educación superior', 'PRODUCTO'),
('225', 'Otros servicios de enseñanza, capacitación y servicios de apoyo educativo', 'PRODUCTO'),
('226', 'Servicios de salud humana y servicios sociales', 'PRODUCTO'),
('227', 'Desperdicios y gestión de desechos, servicios de reciclado, y actividades de saneamiento', 'PRODUCTO'),
('228', 'Servicios de asociaciones y actividades de servicios personales, otros servicios', 'PRODUCTO'),
('229', 'Servicios de esparcimiento, culturales y deportivos', 'PRODUCTO'),
('230', 'Servicios domésticos', 'PRODUCTO'),
('AJUSTE_CIF_FOB', 'Ajuste CIF/FOB', 'AJUSTE'),
('COMPRAS_DIRECTAS', 'Compras Directas', 'AJUSTE')
ON CONFLICT (codigo) DO NOTHING;

CREATE TABLE IF NOT EXISTS produccion.dim_flujo (
    flujo_id      SERIAL PRIMARY KEY,
    codigo        TEXT NOT NULL UNIQUE,
    tabla         TEXT NOT NULL CHECK (tabla IN ('OFERTA', 'UTILIZACION')),
    tipo          TEXT NOT NULL,
    flujo         TEXT NOT NULL,
    industria_id  INT REFERENCES produccion.dim_industria
);
COMMENT ON TABLE produccion.dim_flujo IS 'Columnas de la tabla de oferta y utilización: de dónde sale cada producto y en qué se usa.';
COMMENT ON COLUMN produccion.dim_flujo.flujo_id IS 'Llave sustituta.';
COMMENT ON COLUMN produccion.dim_flujo.codigo IS 'Código propio: PROD_nn y CI_nn llevan el código de la industria.';
COMMENT ON COLUMN produccion.dim_flujo.tabla IS 'OFERTA (de dónde sale) o UTILIZACION (en qué se usa).';
COMMENT ON COLUMN produccion.dim_flujo.tipo IS 'OFERTA: PRODUCCION, IMPORTACION, IMPUESTOS_NETOS o MARGENES. UTILIZACION: CONSUMO_INTERMEDIO, CONSUMO_FINAL, INVERSION o EXPORTACION.';
COMMENT ON COLUMN produccion.dim_flujo.flujo IS 'Descripción del flujo.';
COMMENT ON COLUMN produccion.dim_flujo.industria_id IS 'Industria que produce o compra (dim_industria, CN_TOU_76). NULL si el flujo no es de una industria.';
INSERT INTO produccion.dim_flujo (codigo, tabla, tipo, flujo) VALUES
('IMP_BIENES', 'OFERTA', 'IMPORTACION', 'Importación de bienes (CIF)'),
('IMP_SERVICIOS', 'OFERTA', 'IMPORTACION', 'Importación de servicios'),
('IMP_AJUSTE', 'OFERTA', 'IMPORTACION', 'Ajuste CIF/FOB de las importaciones'),
('IMPUESTOS_INDIRECTOS', 'OFERTA', 'IMPUESTOS_NETOS', 'Impuestos indirectos sobre productos'),
('SUBSIDIOS', 'OFERTA', 'IMPUESTOS_NETOS', 'Subsidios sobre productos (negativo)'),
('ARANCELES', 'OFERTA', 'IMPUESTOS_NETOS', 'Derechos arancelarios'),
('IVA', 'OFERTA', 'IMPUESTOS_NETOS', 'Impuesto al valor agregado (IVA)'),
('MARGENES', 'OFERTA', 'MARGENES', 'Márgenes comerciales (suman cero)'),
('CF_AUTOCONSUMO', 'UTILIZACION', 'CONSUMO_FINAL', 'Autoconsumo final de los hogares residentes'),
('CF_HOGARES', 'UTILIZACION', 'CONSUMO_FINAL', 'Consumo final de los hogares residentes'),
('CF_GOB_INDIVIDUAL', 'UTILIZACION', 'CONSUMO_FINAL', 'Consumo individual del gobierno general'),
('CF_GOB_COLECTIVO', 'UTILIZACION', 'CONSUMO_FINAL', 'Consumo colectivo del gobierno general'),
('CF_ISFLSH', 'UTILIZACION', 'CONSUMO_FINAL', 'Consumo final de las instituciones sin fines de lucro que sirven a los hogares'),
('FBKF', 'UTILIZACION', 'INVERSION', 'Formación bruta de capital fijo'),
('EXISTENCIAS', 'UTILIZACION', 'INVERSION', 'Variación de existencias'),
('EXP_BIENES', 'UTILIZACION', 'EXPORTACION', 'Exportación de bienes (FOB)'),
('EXP_SERVICIOS', 'UTILIZACION', 'EXPORTACION', 'Exportación de servicios')
ON CONFLICT (codigo) DO NOTHING;
INSERT INTO produccion.dim_flujo (codigo, tabla, tipo, flujo, industria_id)
SELECT v.prefijo || i.codigo, v.tabla, v.tipo, i.industria, i.industria_id
FROM produccion.dim_industria i
CROSS JOIN (VALUES ('PROD_', 'OFERTA', 'PRODUCCION'), ('CI_', 'UTILIZACION', 'CONSUMO_INTERMEDIO')) AS v (prefijo, tabla, tipo)
WHERE i.clasificacion = 'CN_TOU_76'
ON CONFLICT (codigo) DO NOTHING;

CREATE TABLE IF NOT EXISTS produccion.fact_oferta_utilizacion_anio (
    fecha_id           INT NOT NULL REFERENCES ref.dim_fecha,
    producto_id        INT NOT NULL REFERENCES produccion.dim_producto,
    origen             TEXT NOT NULL CHECK (origen IN ('NACIONAL', 'IMPORTADO')),
    flujo_id           INT NOT NULL REFERENCES produccion.dim_flujo,
    estado_cifra       TEXT NOT NULL CHECK (estado_cifra IN ('PROVISIONAL', 'SIN_MARCA')),
    valor_musd         NUMERIC(24, 10) NOT NULL CHECK (valor_musd <> 0),
    fecha_publicacion  DATE NOT NULL,
    source_file        TEXT NOT NULL,
    fecha_carga        TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (fecha_id, producto_id, origen, flujo_id)
);
COMMENT ON TABLE produccion.fact_oferta_utilizacion_anio IS 'Tabla de oferta y utilización por año, producto, origen y flujo, en dólares corrientes, desde 2018. Una combinación sin fila vale 0. CUIDADO: la oferta y la utilización de un producto son iguales; filtrar siempre dim_flujo.tabla para no contar dos veces.';
COMMENT ON COLUMN produccion.fact_oferta_utilizacion_anio.fecha_id IS '31 de diciembre del año (AAAAMMDD), en ref.dim_fecha.';
COMMENT ON COLUMN produccion.fact_oferta_utilizacion_anio.producto_id IS 'Producto (dim_producto).';
COMMENT ON COLUMN produccion.fact_oferta_utilizacion_anio.origen IS 'NACIONAL o IMPORTADO: dónde se produjo el bien o servicio.';
COMMENT ON COLUMN produccion.fact_oferta_utilizacion_anio.flujo_id IS 'De dónde sale o en qué se usa (dim_flujo).';
COMMENT ON COLUMN produccion.fact_oferta_utilizacion_anio.estado_cifra IS 'PROVISIONAL si el BCE marca el año con (p); SIN_MARCA en los demás.';
COMMENT ON COLUMN produccion.fact_oferta_utilizacion_anio.valor_musd IS 'Millones de USD corrientes. La producción está a precios básicos y la utilización a precios de comprador (con impuestos y márgenes).';
COMMENT ON COLUMN produccion.fact_oferta_utilizacion_anio.fecha_publicacion IS 'Last-Modified del archivo en el servidor del BCE.';
COMMENT ON COLUMN produccion.fact_oferta_utilizacion_anio.source_file IS 'Archivo de origen en data/raw/.';

INSERT INTO meta_produccion.regla_calidad (codigo, descripcion, tabla, severidad, consulta) VALUES
('OU_D1', 'Producto, flujo o industria fuera del catálogo, o con otro nombre', 'staging_produccion.oferta_utilizacion', 'ERROR',
 $q$SELECT DISTINCT s.codigo_flujo, s.industria, s.codigo_producto, s.producto
    FROM (SELECT DISTINCT codigo_flujo, industria, codigo_producto, producto FROM staging_produccion.oferta_utilizacion) s
    LEFT JOIN produccion.dim_producto p ON p.codigo = s.codigo_producto
    LEFT JOIN produccion.dim_flujo f ON f.codigo = s.codigo_flujo
    WHERE p.producto IS DISTINCT FROM s.producto OR f.codigo IS NULL
       OR s.industria <> CASE WHEN f.industria_id IS NULL THEN '' ELSE f.flujo END$q$),
('OU_F1', 'El hecho de oferta y utilización no tiene las mismas cifras que el staging', 'produccion.fact_oferta_utilizacion_anio', 'ERROR',
 $q$SELECT s.periodo, s.n AS filas_staging, s.suma AS suma_staging, x.n AS filas_hecho, x.suma AS suma_hecho
    FROM (SELECT periodo, count(*) AS n, sum(valor_musd) AS suma FROM staging_produccion.oferta_utilizacion WHERE valor_musd <> 0 GROUP BY 1) s
    FULL JOIN (SELECT f.fecha AS periodo, count(*) AS n, sum(t.valor_musd) AS suma FROM produccion.fact_oferta_utilizacion_anio t
               JOIN ref.dim_fecha f USING (fecha_id) GROUP BY 1) x USING (periodo)
    WHERE (s.n, s.suma) IS DISTINCT FROM (x.n, x.suma)$q$),
('OU_I1', 'La oferta de un producto no es igual a su utilización, ±0,001 musd', 'produccion.fact_oferta_utilizacion_anio', 'ERROR',
 $q$SELECT x.fecha_id, x.producto_id, x.origen, sum(CASE f.tabla WHEN 'OFERTA' THEN x.valor_musd ELSE -x.valor_musd END) AS diferencia
    FROM produccion.fact_oferta_utilizacion_anio x JOIN produccion.dim_flujo f USING (flujo_id) GROUP BY 1, 2, 3
    HAVING abs(sum(CASE f.tabla WHEN 'OFERTA' THEN x.valor_musd ELSE -x.valor_musd END)) > 0.001$q$),
('OU_C1', 'Producción menos consumo intermedio difiere del VAB anual, ±0,1 musd. WARN: se publican en archivos distintos', 'produccion.fact_oferta_utilizacion_anio', 'WARN',
 $q$SELECT fecha_id, t.vab, n.valor_musd FROM (
        SELECT x.fecha_id, sum(CASE f.tipo WHEN 'PRODUCCION' THEN x.valor_musd ELSE -x.valor_musd END) AS vab
        FROM produccion.fact_oferta_utilizacion_anio x JOIN produccion.dim_flujo f USING (flujo_id)
        WHERE f.tipo IN ('PRODUCCION', 'CONSUMO_INTERMEDIO') GROUP BY 1) t
    JOIN produccion.fact_pib_anio n USING (fecha_id) JOIN produccion.dim_concepto c USING (concepto_id)
    WHERE c.codigo = 'VAB' AND n.medida = 'NOMINAL' AND abs(t.vab - n.valor_musd) > 0.1$q$)
ON CONFLICT (codigo) DO NOTHING;

CREATE OR REPLACE VIEW produccion.vw_oferta_utilizacion_anio AS
SELECT d.anio, f.tabla, f.tipo, f.codigo AS codigo_flujo, f.flujo, p.codigo AS codigo_producto, p.producto, x.origen, x.estado_cifra, x.valor_musd
FROM produccion.fact_oferta_utilizacion_anio x
JOIN ref.dim_fecha d USING (fecha_id) JOIN produccion.dim_flujo f USING (flujo_id) JOIN produccion.dim_producto p USING (producto_id);
COMMENT ON VIEW produccion.vw_oferta_utilizacion_anio IS 'Oferta y utilización por año y producto, con nombres (millones de USD corrientes). Filtrar tabla: OFERTA y UTILIZACION suman lo mismo.';

CREATE OR REPLACE VIEW produccion.vw_industria_insumos_anio AS
SELECT d.anio, i.codigo AS codigo_industria, i.industria,
       coalesce(sum(x.valor_musd) FILTER (WHERE f.tipo = 'PRODUCCION'), 0) AS produccion_musd,
       coalesce(sum(x.valor_musd) FILTER (WHERE f.tipo = 'CONSUMO_INTERMEDIO' AND x.origen = 'NACIONAL'), 0) AS insumos_nacionales_musd,
       coalesce(sum(x.valor_musd) FILTER (WHERE f.tipo = 'CONSUMO_INTERMEDIO' AND x.origen = 'IMPORTADO'), 0) AS insumos_importados_musd,
       sum(CASE f.tipo WHEN 'PRODUCCION' THEN x.valor_musd ELSE -x.valor_musd END) AS vab_musd
FROM produccion.fact_oferta_utilizacion_anio x
JOIN ref.dim_fecha d USING (fecha_id) JOIN produccion.dim_flujo f USING (flujo_id) JOIN produccion.dim_industria i USING (industria_id)
GROUP BY 1, 2, 3;
COMMENT ON VIEW produccion.vw_industria_insumos_anio IS 'Por año e industria (76): producción a precios básicos, insumos nacionales e importados a precios de comprador, y valor agregado. Millones de USD corrientes.';

CREATE OR REPLACE VIEW produccion.vw_relacion_industrias_anio AS
WITH prod AS (
    SELECT x.fecha_id, x.producto_id, f.industria_id, x.valor_musd / sum(x.valor_musd) OVER (PARTITION BY x.fecha_id, x.producto_id) AS parte
    FROM produccion.fact_oferta_utilizacion_anio x JOIN produccion.dim_flujo f USING (flujo_id)
    WHERE f.tipo = 'PRODUCCION'),
compras AS (
    SELECT x.fecha_id, x.producto_id, f.industria_id, x.valor_musd
    FROM produccion.fact_oferta_utilizacion_anio x JOIN produccion.dim_flujo f USING (flujo_id)
    WHERE f.tipo = 'CONSUMO_INTERMEDIO' AND x.origen = 'NACIONAL'),
z AS (
    SELECT c.fecha_id, p.industria_id AS vende_id, c.industria_id AS compra_id, sum(c.valor_musd * p.parte) AS compras_musd
    FROM compras c JOIN prod p USING (fecha_id, producto_id) GROUP BY 1, 2, 3)
SELECT d.anio, v.codigo AS codigo_vende, v.industria AS industria_vende, k.codigo AS codigo_compra, k.industria AS industria_compra,
       round(z.compras_musd, 6) AS compras_musd,
       round(100 * z.compras_musd / sum(z.compras_musd) OVER (PARTITION BY z.fecha_id, z.compra_id), 2) AS pct_compras,
       round(100 * z.compras_musd / sum(z.compras_musd) OVER (PARTITION BY z.fecha_id, z.vende_id), 2) AS pct_ventas
FROM z JOIN ref.dim_fecha d USING (fecha_id)
JOIN produccion.dim_industria v ON v.industria_id = z.vende_id JOIN produccion.dim_industria k ON k.industria_id = z.compra_id;
COMMENT ON VIEW produccion.vw_relacion_industrias_anio IS 'ESTIMACIÓN propia, no cifra del BCE: cuánto compra cada industria a cada otra, en insumos nacionales (millones de USD corrientes). El BCE publica qué productos compra una industria, no a quién; aquí cada compra se reparte entre las industrias que producen ese producto, según su parte de la producción. A precios de comprador: el margen del comercio queda en la industria que fabrica, no en comercio.';
