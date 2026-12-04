# Sistema de Reservas — Parque Nacional Natural Tayrona

## Descripción del proyecto

Sistema de gestión de reservas mediante una base de datos relacional, desarrollado como proyecto académico de la asignatura de Bases de Datos del programa de Ingeniería de Sistemas de la Universidad del Magdalena.

El sistema tiene como objetivo gestionar las reservas de visitantes, controlar la capacidad autorizada de los sectores del parque y garantizar la integridad y consistencia de la información.

## Tecnologías utilizadas

- MariaDB 10.4
- SQL
- phpMyAdmin
- Visual Studio Code
- Git
- GitHub

## Funcionalidades principales

- Gestión de sectores del parque.
- Administración de capacidades autorizadas.
- Control de cupos diarios.
- Gestión de reservas, pagos e ingresos.
- Administración de tarifas y periodos de vigencia.
- Control de cierres temporales.
- Prevención de sobreventa de cupos.
- Validación de reglas de negocio.
- Control transaccional y mecanismos de concurrencia.
- Optimización de consultas mediante índices.

## Implementación técnica

El proyecto incorpora los siguientes elementos de bases de datos relacionales:

- Claves primarias y foráneas.
- Restricciones de integridad.
- Vistas SQL.
- Procedimientos almacenados.
- Triggers.
- Funciones almacenadas.
- Transacciones ACID.
- Bloqueos mediante SELECT FOR UPDATE.
- Manejo de excepciones mediante SIGNAL y ROLLBACK.
- Índices simples y compuestos.

## Estructura del repositorio

| Directorio | Descripción |
| --- | --- |
| docs/ | Requisitos, modelo lógico y memoria técnica. |
| sql/ | Scripts de creación e implementación de la base de datos. |
| tests/ | Scripts de pruebas de integridad y concurrencia. |
| evidencias/ | Capturas de las pruebas realizadas. |

## Instalación

Importar los scripts SQL en MariaDB siguiendo el orden establecido:

1. 01_crear_base_datos.sql
2. 02_insertar_datos.sql
3. 03_vistas.sql
4. 04_procedimientos.sql
5. 05_triggers.sql
6. 06_funciones.sql
7. 07_indices.sql

## Pruebas y validaciones

Se incluyen pruebas orientadas a verificar:

- Prevención de sobreventa.
- Restricción de reservas durante cierres temporales.
- Integridad transaccional.
- Control de concurrencia.
- Optimización de consultas.

Las evidencias de las pruebas realizadas se encuentran en el directorio evidencias/.

## Contexto académico

- Universidad del Magdalena.
- Programa: Ingeniería de Sistemas.
- Asignatura: Bases de Datos.
- Proyecto académico con datos simulados.

Este proyecto tiene fines educativos y no constituye un sistema oficial del Parque Nacional Natural Tayrona.
