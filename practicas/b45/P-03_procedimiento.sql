USE ibaimove;
DROP PROCEDURE IF EXISTS sp_sumar_saldo;

DELIMITER $$
CREATE PROCEDURE sp_sumar_saldo(
	IN p_id_cliente INT,
	IN p_importe	DECIMAL(6,2) 
)
BEGIN
	IF p_importe <= 0 THEN
		SIGNAL SQLSTATE '45000' 
		SET MESSAGE_TEXT = 'El importe tiene que ser mayor que 0';
	END IF;

	UPDATE clientes
	SET saldo = saldo + p_importe
	WHERE id_cliente = p_id_cliente;
END $$
DELIMITER ;

SELECT id_cliente, saldo  FROM clientes
WHERE id_cliente = 1;
CALL sp_sumar_saldo(1, -5);
SELECT id_cliente, saldo  FROM clientes
WHERE id_cliente = 1;