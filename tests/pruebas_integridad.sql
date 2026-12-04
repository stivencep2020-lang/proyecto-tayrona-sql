
-- ============================================
-- PROYECTO FINAL - PARQUE TAYRONA
-- PRUEBAS DE INTEGRIDAD
-- MariaDB 10.4
-- ============================================

USE tayrona_reservas;

-- PRUEBA 1: VERIFICAR SOBREVENTA
-- Debe devolver un error.

CALL sp_crear_reserva(
    'TEST-SOBREVENTA-001',
    1,
    1,
    9999
);

-- PRUEBA 2: VERIFICAR CIERRE
-- El sector 1 tiene cierre el 2027-02-01.
-- Esta consulta comprueba el cierre registrado.

SELECT
    s.nombre AS sector,
    c.fecha_inicio,
    c.fecha_fin,
    c.motivo
FROM cierre c
INNER JOIN cierre_sector cs
    ON cs.id_cierre = c.id_cierre
INNER JOIN sector s
    ON s.id_sector = cs.id_sector
WHERE cs.id_sector = 1;

-- PRUEBA 3: VERIFICAR ESTADO CANCELADO
-- La reserva cancelada no debe ocupar cupo.

SELECT
    r.codigo,
    e.nombre AS estado,
    e.ocupa_cupo
FROM reserva r
INNER JOIN estado_reserva e
    ON e.id_estado = r.id_estado
WHERE r.codigo = 'TAY-PRUEBA-001';

-- PRUEBA 4: VERIFICAR INGRESOS
-- No debe existir una reserva con mas ingresos
-- que la cantidad de cupos reservados.

SELECT
    r.codigo,
    r.cantidad AS cupos_reservados,
    COALESCE(SUM(i.cantidad),0)
        AS ingresos_efectivos
FROM reserva r
LEFT JOIN ingreso i
    ON i.id_reserva = r.id_reserva
GROUP BY
    r.id_reserva,
    r.codigo,
    r.cantidad
HAVING ingresos_efectivos > cupos_reservados;

-- PRUEBA 5: VERIFICAR CAPACIDAD
-- No deben aparecer sectores sobrevendidos.

SELECT *
FROM vista_ocupacion
WHERE cupos_reservados > capacidad_autorizada;

-- PRUEBA 6: VERIFICAR CLAVES FORANEAS
-- No deben existir reservas sin cupo diario.

SELECT r.id_reserva
FROM reserva r
LEFT JOIN cupo_diario cd
    ON cd.id_cupo = r.id_cupo
WHERE cd.id_cupo IS NULL;


-- =========================================
-- PRUEBA: BLOQUEO DE RESERVAS POR CIERRE
-- =========================================
-- Resultado obtenido: APROBADA
-- MySQL devolvio el error:
-- #1644 - No se permiten reservas durante cierres
--
-- Se verifico que la reserva rechazada
-- no fue insertada en la base de datos.
--
-- Consulta de verificacion:

SELECT COUNT(*) AS reservas_indebidas
FROM reserva
WHERE codigo = 'TEST-CIERRE-001';

-- Resultado esperado y obtenido: 0
