
-- ============================================
-- PROYECTO FINAL - PARQUE TAYRONA
-- PROCEDIMIENTOS ALMACENADOS
-- Motor: MariaDB 10.4
-- ============================================

USE tayrona_reservas;

DELIMITER $$

-- ============================================
-- PROCEDIMIENTO 1: CREAR RESERVA
-- ============================================

DROP PROCEDURE IF EXISTS sp_crear_reserva$$

CREATE PROCEDURE sp_crear_reserva(
    IN p_codigo VARCHAR(30),
    IN p_id_cupo INT,
    IN p_id_tarifa INT,
    IN p_cantidad INT
)
BEGIN
    DECLARE v_capacidad INT DEFAULT NULL;
    DECLARE v_ocupados INT DEFAULT 0;
    DECLARE v_sector INT DEFAULT NULL;
    DECLARE v_fecha DATE DEFAULT NULL;
    DECLARE v_cerrado INT DEFAULT 0;
    DECLARE v_tarifa_valida INT DEFAULT 0;
    DECLARE v_capacidad_valida INT DEFAULT 0;
    DECLARE v_estado_activo INT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_codigo IS NULL
       OR TRIM(p_codigo) = ''
       OR p_cantidad IS NULL
       OR p_cantidad <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Codigo o cantidad de reserva invalida';
    END IF;

    START TRANSACTION;

    -- Bloquear el cupo diario para evitar
    -- que dos reservas simultaneas lo excedan.

    SELECT
        cd.capacidad_autorizada,
        cd.id_sector,
        cd.fecha
    INTO
        v_capacidad,
        v_sector,
        v_fecha
    FROM cupo_diario cd
    WHERE cd.id_cupo = p_id_cupo
    FOR UPDATE;

    IF v_sector IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cupo diario inexistente';
    END IF;

    -- Verificar que la capacidad autorizada
    -- corresponde al sector y fecha.

    SELECT COUNT(*)
    INTO v_capacidad_valida
    FROM cupo_diario cd
    INNER JOIN capacidad_sector cs
        ON cs.id_capacidad = cd.id_capacidad
    WHERE cd.id_cupo = p_id_cupo
      AND cs.id_sector = cd.id_sector
      AND cd.fecha BETWEEN
          cs.fecha_inicio AND cs.fecha_fin
      AND cd.capacidad_autorizada = cs.capacidad;

    IF v_capacidad_valida = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Capacidad diaria sin autorizacion valida';
    END IF;

    -- Verificar cierres del sector.

    SELECT COUNT(*)
    INTO v_cerrado
    FROM cierre c
    INNER JOIN cierre_sector cs
        ON cs.id_cierre = c.id_cierre
    WHERE cs.id_sector = v_sector
      AND v_fecha BETWEEN
          c.fecha_inicio AND c.fecha_fin;

    IF v_cerrado > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'No se permiten reservas durante cierres';
    END IF;

    -- Verificar vigencia de la tarifa.

    SELECT COUNT(*)
    INTO v_tarifa_valida
    FROM tarifa t
    WHERE t.id_tarifa = p_id_tarifa
      AND v_fecha BETWEEN
          t.fecha_inicio AND t.fecha_fin;

    IF v_tarifa_valida = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Tarifa inexistente o fuera de vigencia';
    END IF;

    -- Obtener el estado activo.

    SELECT id_estado
    INTO v_estado_activo
    FROM estado_reserva
    WHERE nombre = 'ACTIVA'
    LIMIT 1;

    IF v_estado_activo IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'No existe el estado ACTIVA';
    END IF;

    -- Calcular cupos ocupados.

    SELECT COALESCE(SUM(r.cantidad), 0)
    INTO v_ocupados
    FROM reserva r
    INNER JOIN estado_reserva e
        ON e.id_estado = r.id_estado
    WHERE r.id_cupo = p_id_cupo
      AND e.ocupa_cupo = 1;

    -- Impedir sobreventa.

    IF p_cantidad > v_capacidad - v_ocupados THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'No hay suficientes cupos disponibles';
    END IF;

    -- Registrar reserva.

    INSERT INTO reserva (
        codigo,
        id_cupo,
        id_estado,
        id_tarifa,
        cantidad,
        fecha_reserva
    )
    VALUES (
        p_codigo,
        p_id_cupo,
        v_estado_activo,
        p_id_tarifa,
        p_cantidad,
        NOW()
    );

    COMMIT;

    SELECT
        'Reserva creada correctamente' AS mensaje,
        p_codigo AS codigo_reserva,
        p_cantidad AS cupos_asignados;

END$$

-- ============================================
-- PROCEDIMIENTO 2: CANCELAR RESERVA
-- ============================================

DROP PROCEDURE IF EXISTS sp_cancelar_reserva$$

CREATE PROCEDURE sp_cancelar_reserva(
    IN p_codigo VARCHAR(30)
)
BEGIN
    DECLARE v_id_reserva INT DEFAULT NULL;
    DECLARE v_id_cupo INT DEFAULT NULL;
    DECLARE v_estado_actual VARCHAR(50);
    DECLARE v_ingresos INT DEFAULT 0;
    DECLARE v_pagos INT DEFAULT 0;
    DECLARE v_estado_cancelada INT DEFAULT NULL;
    DECLARE v_bloqueo INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Identificar el cupo asociado.

    SELECT id_cupo
    INTO v_id_cupo
    FROM reserva
    WHERE codigo = p_codigo;

    IF v_id_cupo IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Reserva inexistente';
    END IF;

    -- Mantener el mismo orden de bloqueo
    -- utilizado al crear reservas.

    SELECT id_cupo
    INTO v_bloqueo
    FROM cupo_diario
    WHERE id_cupo = v_id_cupo
    FOR UPDATE;

    SELECT
        r.id_reserva,
        e.nombre
    INTO
        v_id_reserva,
        v_estado_actual
    FROM reserva r
    INNER JOIN estado_reserva e
        ON e.id_estado = r.id_estado
    WHERE r.codigo = p_codigo
    FOR UPDATE;

    IF v_estado_actual <> 'ACTIVA' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'La reserva no esta activa';
    END IF;

    -- No cancelar reservas ya utilizadas.

    SELECT COALESCE(SUM(cantidad), 0)
    INTO v_ingresos
    FROM ingreso
    WHERE id_reserva = v_id_reserva;

    IF v_ingresos > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'La reserva ya registra ingresos';
    END IF;

    -- No cancelar pagos confirmados
    -- sin realizar antes su devolucion.

    SELECT COUNT(*)
    INTO v_pagos
    FROM pago
    WHERE id_reserva = v_id_reserva
      AND estado = 'CONFIRMADO';

    IF v_pagos > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'La reserva tiene pagos confirmados';
    END IF;

    SELECT id_estado
    INTO v_estado_cancelada
    FROM estado_reserva
    WHERE nombre = 'CANCELADA'
    LIMIT 1;

    UPDATE reserva
    SET id_estado = v_estado_cancelada
    WHERE id_reserva = v_id_reserva;

    COMMIT;

    SELECT
        'Reserva cancelada correctamente' AS mensaje,
        p_codigo AS codigo_reserva;

END$$

DELIMITER ;
