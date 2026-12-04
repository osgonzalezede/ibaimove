USE ibaimove;
SELECT id_cliente, saldo, correo FROM clientes WHERE id_cliente IN(1,2);
SELECT * FROM recargas ORDER BY id_recarga DESC LIMIT 2;

START TRANSACTION;
INSERT INTO recargas (id_cliente, fecha_hora, importe, tipo_pago)
VALUES (2, NOW(), 15, 'tarjeta');
UPDATE clientes SET saldo = saldo + 15 
WHERE id_cliente = 2;

SAVEPOINT recarga_ok;

UPDATE clientes 
SET correo = 'leire.arana@gmail.com' 
WHERE id_cliente = 2;

ROLLBACK TO SAVEPOINT recarga_ok;

COMMIT;

SELECT id_cliente, saldo, correo FROM clientes WHERE id_cliente IN(1,2);
SELECT * FROM recargas ORDER BY id_recarga DESC LIMIT 2;
