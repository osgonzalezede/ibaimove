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