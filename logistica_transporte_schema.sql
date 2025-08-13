-- =========================================================
-- Sistema de Gestión de Transporte y Rutas Logísticas (MySQL)
-- Archivo: logistica_transporte_schema.sql
-- Requisitos: MySQL 8+, motor InnoDB, charset utf8mb4
-- Alumno: Cervantes Estefania
-- =========================================================

CREATE DATABASE IF NOT EXISTS logistica_transporte
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;
USE logistica_transporte;

-- ==========================
-- Tabla: centros_distribucion
-- ==========================
CREATE TABLE IF NOT EXISTS centros_distribucion (
  centro_id         INT AUTO_INCREMENT PRIMARY KEY,
  nombre            VARCHAR(120) NOT NULL,
  direccion         VARCHAR(200),
  ciudad            VARCHAR(80),
  estado            VARCHAR(80)
) ENGINE=InnoDB;

-- ==========================
-- Tabla: vehiculos
-- ==========================
CREATE TABLE IF NOT EXISTS vehiculos (
  vehiculo_id       INT AUTO_INCREMENT PRIMARY KEY,
  placa             VARCHAR(20) NOT NULL,
  marca             VARCHAR(60),
  modelo            VARCHAR(60),
  capacidad_toneladas DECIMAL(6,2),
  tipo_combustible  ENUM('DIESEL','GASOLINA','HIBRIDO','ELECTRICO') NOT NULL DEFAULT 'DIESEL',
  activo            TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT uq_vehiculos_placa UNIQUE (placa)
) ENGINE=InnoDB;

-- ==========================
-- Tabla: conductores
-- ==========================
CREATE TABLE IF NOT EXISTS conductores (
  conductor_id      INT AUTO_INCREMENT PRIMARY KEY,
  nombre            VARCHAR(80) NOT NULL,
  apellido          VARCHAR(80) NOT NULL,
  licencia          VARCHAR(40) NOT NULL,
  telefono          VARCHAR(30),
  activo            TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT uq_conductores_lic UNIQUE (licencia)
) ENGINE=InnoDB;

-- ==========================
-- Tabla: rutas
-- ==========================
CREATE TABLE IF NOT EXISTS rutas (
  ruta_id           INT AUTO_INCREMENT PRIMARY KEY,
  centro_id         INT NOT NULL,
  origen            VARCHAR(120) NOT NULL,
  destino           VARCHAR(120) NOT NULL,
  distancia_km      DECIMAL(8,2) NOT NULL,
  descripcion       VARCHAR(255),
  CONSTRAINT fk_rutas_centro FOREIGN KEY (centro_id)
    REFERENCES centros_distribucion(centro_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_rutas_centro ON rutas(centro_id);

-- ==========================
-- Tabla: viajes
-- ==========================
CREATE TABLE IF NOT EXISTS viajes (
  viaje_id          INT AUTO_INCREMENT PRIMARY KEY,
  ruta_id           INT NOT NULL,
  vehiculo_id       INT NOT NULL,
  conductor_id      INT NOT NULL,
  fecha_salida      DATETIME NOT NULL,
  fecha_llegada     DATETIME,
  estado            ENUM('PLANIFICADO','EN_CURSO','COMPLETADO','CANCELADO') NOT NULL DEFAULT 'PLANIFICADO',
  carga_kg          DECIMAL(10,2), -- carga total asignada
  notas             VARCHAR(255),
  CONSTRAINT fk_viajes_ruta FOREIGN KEY (ruta_id)
    REFERENCES rutas(ruta_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_viajes_vehiculo FOREIGN KEY (vehiculo_id)
    REFERENCES vehiculos(vehiculo_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_viajes_conductor FOREIGN KEY (conductor_id)
    REFERENCES conductores(conductor_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_viajes_ruta_fecha ON viajes(ruta_id, fecha_salida);
CREATE INDEX idx_viajes_conductor ON viajes(conductor_id);
CREATE INDEX idx_viajes_vehiculo ON viajes(vehiculo_id);

-- ==========================
-- Tabla: entregas
-- ==========================
CREATE TABLE IF NOT EXISTS entregas (
  entrega_id        INT AUTO_INCREMENT PRIMARY KEY,
  viaje_id          INT NOT NULL,
  cliente           VARCHAR(120) NOT NULL,
  direccion_entrega VARCHAR(200) NOT NULL,
  ciudad            VARCHAR(80),
  estado            VARCHAR(80),
  peso_kg           DECIMAL(10,2),
  estado_entrega    ENUM('PENDIENTE','EN_RUTA','ENTREGADO','FALLIDO','REPROGRAMADO') NOT NULL DEFAULT 'PENDIENTE',
  ventana_inicio    DATETIME,
  ventana_fin       DATETIME,
  CONSTRAINT fk_entregas_viaje FOREIGN KEY (viaje_id)
    REFERENCES viajes(viaje_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_entregas_viaje ON entregas(viaje_id);
CREATE INDEX idx_entregas_estado ON entregas(estado_entrega);

-- ==========================
-- Tabla: costos_viaje
-- ==========================
CREATE TABLE IF NOT EXISTS costos_viaje (
  costo_id          INT AUTO_INCREMENT PRIMARY KEY,
  viaje_id          INT NOT NULL,
  tipo_costo        ENUM('COMBUSTIBLE','PEAJE','MANTENIMIENTO','VIATICOS','OTROS') NOT NULL,
  monto             DECIMAL(12,2) NOT NULL,
  descripcion       VARCHAR(255),
  fecha_registro    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_costos_viaje FOREIGN KEY (viaje_id)
    REFERENCES viajes(viaje_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_costos_viaje ON costos_viaje(viaje_id);

-- ==========================
-- Notas:
-- 1) Métricas como rendimiento de combustible (km/l) pueden calcularse con distancia_km y costo de combustible.
-- 2) Se pueden agregar tablas de peajes detallados o incidencias por viaje en futuras entregas.
-- 3) Ajusta tamaños de VARCHAR/ENUM según lo que pida la cátedra.
-- ==========================
