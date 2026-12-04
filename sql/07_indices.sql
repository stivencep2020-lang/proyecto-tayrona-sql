
-- ============================================
-- PROYECTO FINAL - PARQUE TAYRONA
-- INDICES PARA OPTIMIZACION DE CONSULTAS
-- MariaDB 10.4
-- ============================================

USE tayrona_reservas;

-- Consultas de reservas por cupo y estado
CREATE INDEX idx_reserva_cupo_estado
ON reserva (id_cupo, id_estado);

-- Consultas por fecha y sector
CREATE INDEX idx_cupo_fecha_sector
ON cupo_diario (fecha, id_sector);

-- Consultas de ingresos por reserva y fecha
CREATE INDEX idx_ingreso_reserva_fecha
ON ingreso (id_reserva, fecha_ingreso);

-- Consultas de pagos por estado y fecha
CREATE INDEX idx_pago_estado_fecha
ON pago (estado, fecha_pago);

-- Consultas de cierres por intervalo
CREATE INDEX idx_cierre_fechas
ON cierre (fecha_inicio, fecha_fin);

-- Consultas de tarifas por vigencia
CREATE INDEX idx_tarifa_vigencia
ON tarifa (fecha_inicio, fecha_fin);

-- Consultas historicas de capacidad
CREATE INDEX idx_capacidad_sector_vigencia
ON capacidad_sector
(id_sector, fecha_inicio, fecha_fin);

-- ============================================
-- VERIFICAR INDICES
-- ============================================

SHOW INDEX FROM reserva;
SHOW INDEX FROM cupo_diario;
SHOW INDEX FROM ingreso;
SHOW INDEX FROM pago;
SHOW INDEX FROM cierre;
SHOW INDEX FROM tarifa;
SHOW INDEX FROM capacidad_sector;

-- ============================================
-- ANALIZAR PLAN DE EJECUCION
-- ============================================

EXPLAIN
SELECT *
FROM reserva
WHERE id_cupo = 1
AND id_estado = 1;

EXPLAIN
SELECT *
FROM cupo_diario
WHERE fecha = '2027-01-01'
AND id_sector = 1;
