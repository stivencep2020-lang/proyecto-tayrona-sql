
-- ============================================
-- PROYECTO FINAL - PARQUE TAYRONA
-- FASE 3: VISTAS SQL
-- Motor: MariaDB 10.4
-- ============================================

USE tayrona_reservas;

-- ============================================
-- VISTA 1: OCUPACION RESERVADA Y REAL
-- ============================================

CREATE OR REPLACE VIEW vista_ocupacion AS
SELECT
    cd.id_cupo,
    s.nombre AS sector,
    cd.fecha,
    cd.capacidad_autorizada,

    COALESCE(r.cupos_reservados, 0)
        AS cupos_reservados,

    COALESCE(i.ingresos_efectivos, 0)
        AS ingresos_efectivos

FROM cupo_diario cd

INNER JOIN sector s
    ON s.id_sector = cd.id_sector

LEFT JOIN (
    SELECT
        r.id_cupo,
        SUM(r.cantidad) AS cupos_reservados
    FROM reserva r
    INNER JOIN estado_reserva e
        ON e.id_estado = r.id_estado
    WHERE e.ocupa_cupo = 1
    GROUP BY r.id_cupo
) r ON r.id_cupo = cd.id_cupo

LEFT JOIN (
    SELECT
        r.id_cupo,
        SUM(i.cantidad) AS ingresos_efectivos
    FROM ingreso i
    INNER JOIN reserva r
        ON r.id_reserva = i.id_reserva
    GROUP BY r.id_cupo
) i ON i.id_cupo = cd.id_cupo;


-- ============================================
-- VISTA 2: DISPONIBILIDAD DIARIA
-- ============================================

CREATE OR REPLACE VIEW vista_disponibilidad AS
SELECT
    id_cupo,
    sector,
    fecha,
    capacidad_autorizada,
    cupos_reservados,

    capacidad_autorizada - cupos_reservados
        AS cupos_disponibles,

    CASE
        WHEN cupos_reservados >= capacidad_autorizada
        THEN 'AGOTADO'
        ELSE 'DISPONIBLE'
    END AS estado_cupo

FROM vista_ocupacion;


-- ============================================
-- VISTA 3: RECAUDACION POR CATEGORIA
-- ============================================

CREATE OR REPLACE VIEW vista_recaudacion AS
SELECT
    ct.id_categoria,
    ct.nombre AS categoria,
    DATE(p.fecha_pago) AS fecha,
    COUNT(p.id_pago) AS pagos_confirmados,
    SUM(p.importe) AS total_recaudado

FROM pago p

INNER JOIN reserva r
    ON r.id_reserva = p.id_reserva

INNER JOIN tarifa t
    ON t.id_tarifa = r.id_tarifa

INNER JOIN categoria_tarifa ct
    ON ct.id_categoria = t.id_categoria

WHERE p.estado = 'CONFIRMADO'

GROUP BY
    ct.id_categoria,
    ct.nombre,
    DATE(p.fecha_pago);


-- ============================================
-- VISTA 4: DIFERENCIA ENTRE CUPOS E INGRESOS
-- ============================================

CREATE OR REPLACE VIEW vista_diferencia_cupos AS
SELECT
    sector,
    fecha,
    cupos_reservados,
    ingresos_efectivos,

    cupos_reservados - ingresos_efectivos
        AS diferencia_cupos

FROM vista_ocupacion;


-- ============================================
-- CONSULTAS DE VERIFICACION
-- ============================================

-- Consulta 1: Ocupacion por sector y fecha
SELECT *
FROM vista_ocupacion
ORDER BY fecha, sector
LIMIT 20;

-- Consulta 2: Disponibilidad diaria
SELECT *
FROM vista_disponibilidad
ORDER BY fecha, sector
LIMIT 20;

-- Consulta 3: Recaudacion por categoria
SELECT *
FROM vista_recaudacion
ORDER BY total_recaudado DESC
LIMIT 20;

-- Consulta 4: Diferencia de cupos
SELECT *
FROM vista_diferencia_cupos
ORDER BY diferencia_cupos DESC
LIMIT 20;
