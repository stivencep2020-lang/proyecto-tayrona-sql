
-- ==========================================
-- PROYECTO FINAL - BASES DE DATOS
-- UNIVERSIDAD DEL MAGDALENA
-- PARQUE NACIONAL NATURAL TAYRONA
-- MOTOR: MariaDB 10.4
-- ==========================================

CREATE DATABASE IF NOT EXISTS tayrona_reservas
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE tayrona_reservas;

-- 1. SECTORES DEL PARQUE
CREATE TABLE sector (
    id_sector INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(255),
    activo BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

-- 2. FUENTES DE CAPACIDAD
CREATE TABLE fuente_capacidad (
    id_fuente INT AUTO_INCREMENT PRIMARY KEY,
    referencia VARCHAR(200) NOT NULL,
    fecha_publicacion DATE NOT NULL,
    observaciones VARCHAR(255)
) ENGINE=InnoDB;

-- 3. HISTORIAL DE CAPACIDADES
CREATE TABLE capacidad_sector (
    id_capacidad INT AUTO_INCREMENT PRIMARY KEY,
    id_sector INT NOT NULL,
    id_fuente INT NOT NULL,
    capacidad INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,

    CONSTRAINT chk_capacidad
        CHECK (capacidad >= 0),

    CONSTRAINT chk_vigencia_capacidad
        CHECK (fecha_fin >= fecha_inicio),

    CONSTRAINT fk_capacidad_sector
        FOREIGN KEY (id_sector)
        REFERENCES sector(id_sector),

    CONSTRAINT fk_capacidad_fuente
        FOREIGN KEY (id_fuente)
        REFERENCES fuente_capacidad(id_fuente)
) ENGINE=InnoDB;

-- 4. CUPOS DIARIOS
CREATE TABLE cupo_diario (
    id_cupo INT AUTO_INCREMENT PRIMARY KEY,
    id_sector INT NOT NULL,
    id_capacidad INT NOT NULL,
    fecha DATE NOT NULL,
    capacidad_autorizada INT NOT NULL,

    CONSTRAINT uq_sector_fecha
        UNIQUE (id_sector, fecha),

    CONSTRAINT chk_cupo_positivo
        CHECK (capacidad_autorizada >= 0),

    CONSTRAINT fk_cupo_sector
        FOREIGN KEY (id_sector)
        REFERENCES sector(id_sector),

    CONSTRAINT fk_cupo_capacidad
        FOREIGN KEY (id_capacidad)
        REFERENCES capacidad_sector(id_capacidad)
) ENGINE=InnoDB;

-- 5. ESTADOS DE RESERVA
CREATE TABLE estado_reserva (
    id_estado INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    ocupa_cupo BOOLEAN NOT NULL DEFAULT TRUE,
    descripcion VARCHAR(200)
) ENGINE=InnoDB;

-- 6. CATEGORIAS TARIFARIAS
CREATE TABLE categoria_tarifa (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(255)
) ENGINE=InnoDB;

-- 7. TARIFAS HISTORICAS
CREATE TABLE tarifa (
    id_tarifa INT AUTO_INCREMENT PRIMARY KEY,
    id_categoria INT NOT NULL,
    importe DECIMAL(12,2) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,

    CONSTRAINT chk_importe_tarifa
        CHECK (importe >= 0),

    CONSTRAINT chk_vigencia_tarifa
        CHECK (fecha_fin >= fecha_inicio),

    CONSTRAINT fk_tarifa_categoria
        FOREIGN KEY (id_categoria)
        REFERENCES categoria_tarifa(id_categoria)
) ENGINE=InnoDB;

-- 8. RESERVAS
CREATE TABLE reserva (
    id_reserva INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    id_cupo INT NOT NULL,
    id_estado INT NOT NULL,
    id_tarifa INT NOT NULL,
    cantidad INT NOT NULL,
    fecha_reserva DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_cantidad_reserva
        CHECK (cantidad > 0),

    CONSTRAINT fk_reserva_cupo
        FOREIGN KEY (id_cupo)
        REFERENCES cupo_diario(id_cupo),

    CONSTRAINT fk_reserva_estado
        FOREIGN KEY (id_estado)
        REFERENCES estado_reserva(id_estado),

    CONSTRAINT fk_reserva_tarifa
        FOREIGN KEY (id_tarifa)
        REFERENCES tarifa(id_tarifa)
) ENGINE=InnoDB;

-- 9. CIERRES TEMPORALES
CREATE TABLE cierre (
    id_cierre INT AUTO_INCREMENT PRIMARY KEY,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    motivo VARCHAR(255) NOT NULL,

    CONSTRAINT chk_fechas_cierre
        CHECK (fecha_fin >= fecha_inicio)
) ENGINE=InnoDB;

-- 10. SECTORES AFECTADOS POR CIERRES
CREATE TABLE cierre_sector (
    id_cierre INT NOT NULL,
    id_sector INT NOT NULL,

    PRIMARY KEY (id_cierre, id_sector),

    CONSTRAINT fk_cierre_sector_cierre
        FOREIGN KEY (id_cierre)
        REFERENCES cierre(id_cierre),

    CONSTRAINT fk_cierre_sector_sector
        FOREIGN KEY (id_sector)
        REFERENCES sector(id_sector)
) ENGINE=InnoDB;

-- 11. INGRESOS EFECTIVOS
CREATE TABLE ingreso (
    id_ingreso INT AUTO_INCREMENT PRIMARY KEY,
    id_reserva INT NOT NULL,
    cantidad INT NOT NULL,
    fecha_ingreso DATETIME NOT NULL,

    CONSTRAINT chk_cantidad_ingreso
        CHECK (cantidad > 0),

    CONSTRAINT fk_ingreso_reserva
        FOREIGN KEY (id_reserva)
        REFERENCES reserva(id_reserva)
) ENGINE=InnoDB;

-- 12. PAGOS
CREATE TABLE pago (
    id_pago INT AUTO_INCREMENT PRIMARY KEY,
    id_reserva INT NOT NULL,
    importe DECIMAL(12,2) NOT NULL,
    fecha_pago DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(20) NOT NULL
        DEFAULT 'PENDIENTE',

    CONSTRAINT chk_importe_pago
        CHECK (importe >= 0),

    CONSTRAINT chk_estado_pago
        CHECK (estado IN (
            'PENDIENTE',
            'CONFIRMADO',
            'REEMBOLSADO'
        )),

    CONSTRAINT fk_pago_reserva
        FOREIGN KEY (id_reserva)
        REFERENCES reserva(id_reserva)
) ENGINE=InnoDB;

-- VERIFICAR LAS TABLAS
SHOW TABLES;
