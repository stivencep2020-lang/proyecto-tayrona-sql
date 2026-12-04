
-- ============================================
-- PROYECTO FINAL - PARQUE TAYRONA
-- TRIGGERS DE INTEGRIDAD
-- MariaDB 10.4
-- ============================================

USE tayrona_reservas;

DELIMITER $$

-- TRIGGER 1
-- Impedir ingresos mayores que la reserva.

DROP TRIGGER IF EXISTS trg_validar_ingreso$$

CREATE TRIGGER trg_validar_ingreso
BEFORE INSERT ON ingreso
FOR EACH ROW
BEGIN
    DECLARE v_cantidad INT DEFAULT NULL;
    DECLARE v_ingresados INT DEFAULT 0;
    DECLARE v_fecha DATE;
    DECLARE v_fecha_visita DATE;
    DECLARE v_estado VARCHAR(50);

    SELECT
        r.cantidad,
        cd.fecha,
        e.nombre
    INTO
        v_cantidad,
        v_fecha_visita,
        v_estado
    FROM reserva r
    INNER JOIN cupo_diario cd
        ON cd.id_cupo = r.id_cupo
    INNER JOIN estado_reserva e
        ON e.id_estado = r.id_estado
    WHERE r.id_reserva = NEW.id_reserva;

    IF v_cantidad IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'La reserva no existe';
    END IF;

    IF v_estado <> 'ACTIVA' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'La reserva no esta activa';
    END IF;

    IF NEW.cantidad IS NULL
       OR NEW.cantidad <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cantidad de ingreso invalida';
    END IF;

    SET v_fecha = DATE(NEW.fecha_ingreso);

    IF v_fecha <> v_fecha_visita THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'La fecha no corresponde a la visita';
    END IF;

    SELECT COALESCE(SUM(cantidad), 0)
    INTO v_ingresados
    FROM ingreso
    WHERE id_reserva = NEW.id_reserva;

    IF v_ingresados + NEW.cantidad > v_cantidad THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Ingresos superiores a cupos reservados';
    END IF;
END$$


-- TRIGGER 2
-- Impedir liberar reservas con ingresos.

DROP TRIGGER IF EXISTS trg_validar_estado_reserva$$

CREATE TRIGGER trg_validar_estado_reserva
BEFORE UPDATE ON reserva
FOR EACH ROW
BEGIN
    DECLARE v_ingresados INT DEFAULT 0;
    DECLARE v_ocupa_cupo INT DEFAULT 0;

    SELECT ocupa_cupo
    INTO v_ocupa_cupo
    FROM estado_reserva
    WHERE id_estado = NEW.id_estado;

    SELECT COALESCE(SUM(cantidad), 0)
    INTO v_ingresados
    FROM ingreso
    WHERE id_reserva = OLD.id_reserva;

    IF v_ingresados > 0
       AND v_ocupa_cupo = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'No se pueden liberar cupos utilizados';
    END IF;

    IF NEW.cantidad < v_ingresados THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Cantidad menor que ingresos registrados';
    END IF;
END$$

DELIMITER ;
