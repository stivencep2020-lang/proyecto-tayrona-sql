
-- ============================================
-- PROYECTO FINAL - PARQUE TAYRONA
-- FUNCIONES ALMACENADAS
-- MariaDB 10.4
-- ============================================

USE tayrona_reservas;

DELIMITER $$

-- FUNCION 1: CUPOS DISPONIBLES

DROP FUNCTION IF EXISTS fn_cupos_disponibles$$

CREATE FUNCTION fn_cupos_disponibles(
    p_id_cupo INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_disponibles INT DEFAULT NULL;

    SELECT
        GREATEST(
            capacidad_autorizada - cupos_reservados,
            0
        )
    INTO v_disponibles
    FROM vista_ocupacion
    WHERE id_cupo = p_id_cupo;

    RETURN v_disponibles;
END$$


-- FUNCION 2: INGRESOS EFECTIVOS

DROP FUNCTION IF EXISTS fn_ingresos_efectivos$$

CREATE FUNCTION fn_ingresos_efectivos(
    p_id_reserva INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_total INT DEFAULT 0;

    SELECT COALESCE(SUM(cantidad), 0)
    INTO v_total
    FROM ingreso
    WHERE id_reserva = p_id_reserva;

    RETURN v_total;
END$$


-- FUNCION 3: DIFERENCIA DE CUPOS

DROP FUNCTION IF EXISTS fn_diferencia_cupos$$

CREATE FUNCTION fn_diferencia_cupos(
    p_id_cupo INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_diferencia INT DEFAULT NULL;

    SELECT
        cupos_reservados - ingresos_efectivos
    INTO v_diferencia
    FROM vista_ocupacion
    WHERE id_cupo = p_id_cupo;

    RETURN v_diferencia;
END$$

DELIMITER ;
