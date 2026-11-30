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