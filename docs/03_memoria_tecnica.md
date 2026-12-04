# Memoria técnica - Sistema de Reservas Parque Tayrona

## Validación de integridad y control de reservas

Se realizaron pruebas funcionales sobre la base de datos `tayrona_reservas`, verificando el cumplimiento de las restricciones de integridad mediante procedimientos almacenados y consultas SQL.

**Resultados obtenidos:**

- **Control de sobreventa:** el procedimiento `sp_crear_reserva` rechazó una solicitud superior a los cupos disponibles, devolviendo el error `#1644`.
- **Control de cierres:** se registró un cierre temporal para el sector 1 el 15 de enero de 2027. Al intentar crear una reserva para esa fecha, el procedimiento rechazó correctamente la operación.
- **Integridad transaccional:** se comprobó mediante una consulta posterior que la reserva rechazada no fue almacenada.
- **Optimización de consultas:** se verificó mediante `EXPLAIN` la utilización del índice compuesto `idx_reserva_cupo_estado`.

Estas pruebas aportan evidencia del funcionamiento de los mecanismos de control de capacidad, restricciones operativas y consistencia de las reservas.
