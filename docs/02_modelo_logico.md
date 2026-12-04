# Modelo lógico de la base de datos

## 1. Descripción general

La base de datos `tayrona_reservas` permite gestionar las reservas de visitantes al Parque Tayrona, controlando los sectores disponibles, las capacidades autorizadas, las tarifas, los ingresos y los cierres temporales.

El modelo utiliza una estructura relacional con claves primarias y foráneas para garantizar la integridad referencial.

## 2. Tablas del modelo lógico

| Tabla | Clave primaria | Descripción |
| --- | --- | --- |
| sector | id_sector | Sectores del parque |
| fuente_capacidad | id_fuente | Fuentes de autorización de capacidad |
| capacidad_sector | id_capacidad | Capacidad autorizada por sector y vigencia |
| cupo_diario | id_cupo | Cupos disponibles por fecha |
| categoria_tarifa | Por verificar | Categorías de tarifas |
| tarifa | id_tarifa | Tarifas y periodos de vigencia |
| estado_reserva | id_estado | Estados de las reservas |
| reserva | id_reserva | Reservas realizadas |
| ingreso | Por verificar | Registro de ingresos |
| pago | Por verificar | Pagos asociados al sistema |
| cierre | id_cierre | Periodos de cierre |
| cierre_sector | Por verificar | Asociación entre cierres y sectores |

## 3. Relaciones principales

- `capacidad_sector.id_sector` → `sector.id_sector`
- `cupo_diario.id_sector` → `sector.id_sector`
- `cupo_diario.id_capacidad` → `capacidad_sector.id_capacidad`
- `reserva.id_cupo` → `cupo_diario.id_cupo`
- `reserva.id_estado` → `estado_reserva.id_estado`
- `reserva.id_tarifa` → `tarifa.id_tarifa`
- `cierre_sector.id_cierre` → `cierre.id_cierre`
- `cierre_sector.id_sector` → `sector.id_sector`

## 4. Reglas de integridad

El sistema implementa las siguientes reglas:

1. No permitir reservas superiores a la capacidad disponible.
2. Impedir reservas durante los cierres de sectores.
3. Validar la vigencia de las tarifas.
4. Verificar que la capacidad diaria corresponda a una autorización válida.
5. Controlar los estados de reserva que ocupan cupos.
6. Garantizar la integridad referencial mediante claves foráneas.

## 5. Normalización

El diseño separa las entidades principales y utiliza tablas de relación para representar asociaciones entre ellas. Esta organización busca reducir la redundancia y facilitar la actualización y consulta de la información.
