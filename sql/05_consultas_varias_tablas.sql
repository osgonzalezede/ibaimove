USE ibaimove;
-- B-05 - ¿Desde qué barrio salen más viajes?
SELECT 	
	e.barrio,
	COUNT(*) AS salidas
FROM estaciones AS e
JOIN viajes AS v
ON 
	e.id_estacion = 
	v.id_estacion_origen
GROUP BY e.barrio
ORDER BY salidas DESC
LIMIT 1;

-- B-03 - ¿Qué clientes no han hecho nunca ningún viaje?

SELECT c.id_cliente, nombre, apellidos FROM clientes AS c
LEFT JOIN viajes AS v
ON c.id_cliente = v.id_cliente
WHERE v.id_viaje IS NULL;

-- B-04 - Para cada cliente, 
-- número de viajes y gasto total. 
-- Incluye a los clientes sin viajes, con 0.
SELECT 
	c.id_cliente, 
	CONCAT(nombre, ' ', apellidos) AS nombre_apellidos,
	COUNT(v.id_viaje),
	COALESCE(SUM(v.importe), 0) AS total_cliente
FROM clientes c
LEFT JOIN viajes v
	ON c.id_cliente = v.id_cliente
GROUP BY id_cliente, nombre, apellidos
ORDER BY total_cliente DESC;

-- B-07 - ¿Qué viajes han costado más que la media 
-- de todos los viajes?

SELECT AVG(importe) FROM viajes;

SELECT id_viaje, importe
FROM viajes
WHERE importe > (
	SELECT AVG(importe) FROM viajes
);

-- B-01 + B-11

CREATE OR REPLACE VIEW vw_viajes_detalle AS
SELECT
	CONCAT(c.nombre, ' ', c.apellidos) AS cliente,
	ve.codigo AS codigo_vehiculo,
	ve.tipo AS tipo_vehiculo,
	eo.barrio AS barrio_origen,
	ed.barrio AS barrio_destino
FROM viajes AS vi
INNER JOIN clientes AS c
	ON vi.id_cliente = c.id_cliente
INNER JOIN vehiculos AS ve
	ON vi.id_vehiculo = ve.id_vehiculo
INNER JOIN estaciones AS eo
	ON vi.id_estacion_origen = eo.id_estacion
INNER JOIN estaciones AS ed
	ON vi.id_estacion_destino = ed.id_estacion
WHERE vi.fecha_hora_fin IS NOT NULL;

SELECT CONCAT(nombre,' ', apellidos) AS cliente 
	FROM clientes 
	WHERE id_cliente = 1;

SELECT * FROM vw_viajes_detalle
WHERE cliente = 
(
	SELECT CONCAT(nombre,' ', apellidos) 
	FROM clientes 
	WHERE id_cliente = 1
);

-- B-02 - Lista de todos los vehículos con el barrio y 
-- la dirección de la estación en la que están. Tienen
-- que salir también los vehículos que están en uso.
SELECT 
	v.codigo, 
	COALESCE(e.barrio, 'en curso') AS barrio, 
	COALESCE(NULLIF(CONCAT_WS(' ', e.calle, e.numero, e.cp, e.localidad), ''), 'en curso') AS direccion
FROM vehiculos v
LEFT JOIN estaciones e
ON v.id_estacion = e.id_estacion;

-- B-10 - Movimientos de saldo de 
-- un cliente: 
-- sus recargas (en positivo) 
-- y sus viajes (en negativo), en
-- una sola lista ordenada por fecha.

SELECT fecha_hora, importe FROM recargas
WHERE id_cliente = 1
UNION ALL
SELECT fecha_hora_inicio, -importe FROM viajes
WHERE id_cliente = 1 AND fecha_hora_fin IS NOT NULL
ORDER BY fecha_hora

-- B-08 - Ocupación de cada estación: 
-- vehículos aparcados, 
-- capacidad y porcentaje de ocupación.

SELECT 
	e.nombre,
	COUNT(v.id_vehiculo) AS aparcados,
	e.capacidad,
	CONCAT(
		FLOOR(
			(COUNT(v.id_vehiculo) / e.capacidad) * 100),
	'%') AS ocupacion
FROM estaciones e
LEFT JOIN vehiculos v
	ON e.id_estacion = v.id_estacion
GROUP BY e.nombre, e.capacidad
ORDER BY ocupacion desc;

-- B-06 - ¿Qué vehículos tienen alguna incidencia abierta? 
-- Resuélvela con una subconsulta.
SELECT codigo, tipo, estado
FROM vehiculos
WHERE id_vehiculo IN 
(
	SELECT id_vehiculo 
	FROM incidencias 
	WHERE estado <> 'resuelta'
);

-- B-09 - Clasifica a los clientes según su gasto total: 
--	"ocasional" (menos de 5 €), 
-- "habitual" (de 5 a 15 €)
-- y "frecuente" (más de 15 €).

SELECT 
	c.id_cliente, 
	CONCAT(nombre, ' ', apellidos) AS cliente,
	COALESCE(SUM(v.importe), 0) AS gasto,
	CASE
		WHEN COALESCE(SUM(v.importe), 0) < 5 THEN 'ocasional'
		WHEN COALESCE(SUM(v.importe), 0) <= 15 THEN 'habitual'
		ELSE 'frecuente'
	END AS clasificacion	
FROM clientes AS c
LEFT JOIN viajes AS v
	ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente; 

-- B-13 -Marca como averiados todos los vehículos que 
-- tengan una incidencia de tipo avería abierta.
-- Hazlo con un UPDATE con JOIN. 

-- Comprobación inicial
SELECT v.id_vehiculo, i.tipo, i.estado
FROM vehiculos AS v
INNER JOIN incidencias AS i
	ON v.id_vehiculo = i.id_vehiculo
WHERE i.tipo = 'avería' AND i.estado = 'abierta';

-- Con subconsulta  (verificar, ya que falla)
/*
UPDATE vehiculos
	SET estado = 'averiado' 
WHERE id_vehiculo IN (
	SELECT id_vehiculo	
	FROM incidencias
	WHERE tipo = 'avería' AND estado = 'abierta'
);
*/

-- Versión resumida con UPDATE - JOIN
UPDATE vehiculos AS v
INNER JOIN incidencias AS i
		ON v.id_vehiculo = i.id_vehiculo
SET v.estado = 'averiado'
WHERE i.tipo = 'avería' AND i.estado = 'abierta';

-- B-12 - Con una CTE (WITH), calcula el importe medio 
-- de los viajes de cada tarifa 
-- (tipo de vehículo y si es eléctrico) 
-- y saca los viajes que superan la media de su tarifa.

WITH medias AS (
	SELECT 
		ve.tipo, 
		ve.electrico,
		AVG(vi.importe) AS media
	FROM vehiculos ve
	INNER JOIN viajes vi
		ON ve.id_vehiculo = vi.id_vehiculo
	GROUP BY ve.tipo, ve.electrico
)
SELECT 
	vi.id_viaje,
	ve.tipo,
	ve.electrico,
	vi.importe,
	m.media
FROM viajes AS vi
INNER JOIN vehiculos AS ve
	ON vi.id_vehiculo = ve.id_vehiculo
INNER JOIN medias AS m
	ON ve.tipo = m.tipo AND ve.electrico = m.electrico
WHERE vi.importe > m.media;