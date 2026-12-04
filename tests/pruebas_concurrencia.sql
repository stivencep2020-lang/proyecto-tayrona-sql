
-- ==========================================
-- PROYECTO FINAL - PARQUE TAYRONA
-- PRUEBAS DE CONCURRENCIA
-- ==========================================

USE tayrona_reservas;

-- OBJETIVO:
-- Comprobar que dos transacciones simultaneas
-- no puedan modificar el mismo cupo sin
-- respetar el bloqueo de fila.

-- PREPARACION:
-- Utilizar el cupo 15, sector 1,
-- correspondiente al 2027-01-15.
-- Realizar esta prueba sin cierres activos
-- para esa fecha y sector.

-- ==========================================
-- SESION A - VENTANA SQL 1
-- ==========================================

START TRANSACTION;

SELECT
    id_cupo,
    capacidad_autorizada
FROM cupo_diario
WHERE id_cupo = 15
FOR UPDATE;

-- Mantener abierta esta transaccion.
-- NO ejecutar COMMIT todavia.


-- ==========================================
-- SESION B - VENTANA SQL 2
-- ==========================================

-- Ejecutar en una conexion independiente:
--
-- START TRANSACTION;
--
-- SELECT id_cupo, capacidad_autorizada
-- FROM cupo_diario
-- WHERE id_cupo = 15
-- FOR UPDATE;
--
-- La consulta deberia esperar mientras
-- la sesion A mantenga el bloqueo.


-- ==========================================
-- FINALIZAR SESION A
-- ==========================================

-- Ejecutar en la sesion A:
-- COMMIT;


-- ==========================================
-- FINALIZAR SESION B
-- ==========================================

-- Cuando se libere el bloqueo,
-- la consulta de la sesion B podra continuar.
--
-- Ejecutar en la sesion B:
-- COMMIT;


-- ==========================================
-- RESULTADO ESPERADO
-- ==========================================

-- La segunda transaccion espera hasta que
-- la primera libere el bloqueo de fila.
--
-- Esto permite comprobar el mecanismo
-- de bloqueo utilizado para coordinar
-- operaciones concurrentes.
--
-- IMPORTANTE:
-- La prueba requiere dos conexiones
-- independientes y una tabla InnoDB.
-- No demuestra por si sola que se impida
-- la sobreventa entre reservas simultaneas.
