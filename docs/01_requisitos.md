# Requisitos del sistema de reservas - Parque Tayrona

## 1. Objetivo general

Diseñar e implementar una base de datos relacional en MySQL para gestionar las reservas, capacidades autorizadas, tarifas, ingresos y cierres temporales de los diferentes sectores del Parque Tayrona, garantizando la integridad, consistencia y disponibilidad de la información.

## 2. Requisitos funcionales

- **RF01. Gestión de sectores:** registrar y consultar los sectores del parque.
- **RF02. Control de capacidad:** administrar las capacidades autorizadas por sector y periodo de vigencia.
- **RF03. Gestión de cupos diarios:** establecer la cantidad máxima de visitantes permitidos por sector y fecha.
- **RF04. Gestión de reservas:** registrar reservas mediante procedimientos almacenados.
- **RF05. Control de sobreventa:** impedir reservas que superen los cupos disponibles.
- **RF06. Estados de reserva:** gestionar reservas activas y canceladas, considerando cuáles ocupan cupos.
- **RF07. Gestión de tarifas:** registrar tarifas y validar sus periodos de vigencia.
- **RF08. Control de cierres:** impedir reservas en sectores cerrados durante fechas determinadas.
- **RF09. Registro de ingresos:** almacenar los ingresos de visitantes asociados a reservas.
- **RF10. Gestión de pagos:** registrar la información de pagos del sistema.
- **RF11. Consultas y reportes:** obtener información mediante vistas y funciones SQL.
- **RF12. Validación automática:** utilizar triggers y procedimientos almacenados para aplicar reglas de integridad.

## 3. Requisitos no funcionales

- **RNF01. Integridad:** utilizar claves primarias, foráneas y restricciones.
- **RNF02. Consistencia:** emplear transacciones para proteger las operaciones.
- **RNF03. Concurrencia:** controlar las reservas simultáneas mediante bloqueos transaccionales.
- **RNF04. Rendimiento:** implementar índices para optimizar consultas frecuentes.
- **RNF05. Mantenibilidad:** organizar los scripts SQL por funcionalidades.
- **RNF06. Portabilidad:** utilizar MySQL y scripts SQL reproducibles.

## 4. Reglas de negocio

1. Una reserva no puede superar los cupos disponibles.
2. No se permiten reservas durante cierres del sector.
3. Las tarifas deben estar vigentes para la fecha correspondiente.
4. La capacidad diaria debe coincidir con una autorización válida.
5. Las reservas canceladas no ocupan cupos cuando su estado así lo establece.
6. Los ingresos no deben superar los cupos reservados, según las reglas de validación implementadas.
7. Las operaciones de creación de reservas deben mantener la consistencia transaccional.

## 5. Tecnologías utilizadas

- MySQL como sistema gestor de bases de datos.
- phpMyAdmin para administración y ejecución de consultas.
- Visual Studio Code para desarrollo y organización de scripts.
- SQL para consultas, procedimientos, funciones, triggers y transacciones.
