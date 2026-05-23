CREATE DATABASE IF NOT EXISTS cletaeats;
USE cletaeats;

-- ========================
-- TABLAS
-- ========================

CREATE TABLE IF NOT EXISTS clientes (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  nombre VARCHAR(100) NOT NULL,
  identificacion VARCHAR(20) UNIQUE NOT NULL,
  correo VARCHAR(100) NOT NULL,
  telefono VARCHAR(20) NOT NULL,
  direccion VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS restaurantes (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  nombre VARCHAR(100) NOT NULL,
  cedulaJuridica VARCHAR(20) UNIQUE NOT NULL,
  direccion VARCHAR(255) NOT NULL,
  tipoComida VARCHAR(100) NOT NULL,
  aprobado TINYINT(1) DEFAULT 0
);

CREATE TABLE IF NOT EXISTS combos (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  restauranteId BIGINT NOT NULL,
  nombre VARCHAR(100) NOT NULL,
  descripcion TEXT,
  precio DOUBLE NOT NULL DEFAULT 0,
  imagenUrl VARCHAR(500) DEFAULT '',
  disponible TINYINT(1) DEFAULT 1,
  FOREIGN KEY (restauranteId) REFERENCES restaurantes(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS repartidores (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  nombre VARCHAR(100) NOT NULL,
  cedula VARCHAR(20) UNIQUE NOT NULL,
  correo VARCHAR(100) NOT NULL,
  direccion VARCHAR(255) NOT NULL,
  telefono VARCHAR(20) NOT NULL,
  numeroTarjeta VARCHAR(20) NOT NULL,
  estado VARCHAR(20) DEFAULT 'disponible',
  amonestaciones INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS pedidos (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  clienteId BIGINT NOT NULL,
  clienteNombre VARCHAR(100) NOT NULL,
  restauranteId BIGINT NOT NULL,
  restauranteNombre VARCHAR(100) NOT NULL,
  repartidorId BIGINT DEFAULT NULL,
  repartidorNombre VARCHAR(100) DEFAULT '',
  estado VARCHAR(50) DEFAULT 'pendiente',
  horaRealizacion VARCHAR(50) NOT NULL,
  horaEntrega VARCHAR(50) DEFAULT '',
  total DOUBLE DEFAULT 0,
  notas TEXT DEFAULT '',
  FOREIGN KEY (clienteId) REFERENCES clientes(id) ON DELETE CASCADE,
  FOREIGN KEY (restauranteId) REFERENCES restaurantes(id) ON DELETE CASCADE,
  FOREIGN KEY (repartidorId) REFERENCES repartidores(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS pedido_combos (
  pedidoId BIGINT NOT NULL,
  comboId BIGINT NOT NULL,
  cantidad INT DEFAULT 1,
  PRIMARY KEY (pedidoId, comboId),
  FOREIGN KEY (pedidoId) REFERENCES pedidos(id) ON DELETE CASCADE,
  FOREIGN KEY (comboId) REFERENCES combos(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS reportes (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  pedidoId BIGINT NOT NULL,
  clienteId BIGINT NOT NULL,
  clienteNombre VARCHAR(100) NOT NULL,
  mensaje TEXT NOT NULL,
  fecha VARCHAR(50) NOT NULL,
  leido TINYINT(1) DEFAULT 0
);

DELIMITER $$

-- ========================
-- CLIENTES
-- ========================
DROP PROCEDURE IF EXISTS sp_get_clientes$$
CREATE PROCEDURE sp_get_clientes(IN p_search VARCHAR(100))
BEGIN
  IF p_search IS NULL OR p_search = '' THEN SELECT * FROM clientes;
  ELSE SELECT * FROM clientes WHERE nombre LIKE CONCAT('%',p_search,'%') OR identificacion LIKE CONCAT('%',p_search,'%') OR correo LIKE CONCAT('%',p_search,'%');
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_get_cliente_by_id$$
CREATE PROCEDURE sp_get_cliente_by_id(IN p_id BIGINT)
BEGIN SELECT * FROM clientes WHERE id = p_id; END$$

DROP PROCEDURE IF EXISTS sp_create_cliente$$
CREATE PROCEDURE sp_create_cliente(IN p_id BIGINT, IN p_nombre VARCHAR(100), IN p_identificacion VARCHAR(20), IN p_correo VARCHAR(100), IN p_telefono VARCHAR(20), IN p_direccion VARCHAR(255))
BEGIN INSERT INTO clientes (id,nombre,identificacion,correo,telefono,direccion) VALUES (p_id,p_nombre,p_identificacion,p_correo,p_telefono,p_direccion); END$$

DROP PROCEDURE IF EXISTS sp_update_cliente$$
CREATE PROCEDURE sp_update_cliente(IN p_id BIGINT, IN p_nombre VARCHAR(100), IN p_identificacion VARCHAR(20), IN p_correo VARCHAR(100), IN p_telefono VARCHAR(20), IN p_direccion VARCHAR(255))
BEGIN UPDATE clientes SET nombre=p_nombre,identificacion=p_identificacion,correo=p_correo,telefono=p_telefono,direccion=p_direccion WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_delete_cliente$$
CREATE PROCEDURE sp_delete_cliente(IN p_id BIGINT)
BEGIN DELETE FROM clientes WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_check_cliente_identificacion$$
CREATE PROCEDURE sp_check_cliente_identificacion(IN p_identificacion VARCHAR(20), IN p_exclude_id BIGINT)
BEGIN SELECT id FROM clientes WHERE identificacion=p_identificacion AND id != COALESCE(p_exclude_id,0); END$$

-- ========================
-- RESTAURANTES
-- ========================
DROP PROCEDURE IF EXISTS sp_get_restaurantes$$
CREATE PROCEDURE sp_get_restaurantes(IN p_search VARCHAR(100), IN p_soloAprobados TINYINT(1))
BEGIN
  IF p_search IS NULL OR p_search = '' THEN
    SELECT * FROM restaurantes WHERE (p_soloAprobados IS NULL OR aprobado = p_soloAprobados);
  ELSE
    SELECT * FROM restaurantes WHERE (p_soloAprobados IS NULL OR aprobado = p_soloAprobados)
      AND (nombre LIKE CONCAT('%',p_search,'%') OR cedulaJuridica LIKE CONCAT('%',p_search,'%') OR tipoComida LIKE CONCAT('%',p_search,'%'));
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_get_restaurante_by_id$$
CREATE PROCEDURE sp_get_restaurante_by_id(IN p_id VARCHAR(36))
BEGIN SELECT * FROM restaurantes WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_create_restaurante$$
CREATE PROCEDURE sp_create_restaurante(IN p_id VARCHAR(36), IN p_nombre VARCHAR(100), IN p_cedulaJuridica VARCHAR(20), IN p_direccion VARCHAR(255), IN p_tipoComida VARCHAR(100), IN p_aprobado TINYINT(1))
BEGIN INSERT INTO restaurantes (id,nombre,cedulaJuridica,direccion,tipoComida,aprobado) VALUES (p_id,p_nombre,p_cedulaJuridica,p_direccion,p_tipoComida,p_aprobado); END$$

DROP PROCEDURE IF EXISTS sp_update_restaurante$$
CREATE PROCEDURE sp_update_restaurante(IN p_id VARCHAR(36), IN p_nombre VARCHAR(100), IN p_cedulaJuridica VARCHAR(20), IN p_direccion VARCHAR(255), IN p_tipoComida VARCHAR(100))
BEGIN UPDATE restaurantes SET nombre=p_nombre,cedulaJuridica=p_cedulaJuridica,direccion=p_direccion,tipoComida=p_tipoComida WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_aprobar_restaurante$$
CREATE PROCEDURE sp_aprobar_restaurante(IN p_id VARCHAR(36))
BEGIN UPDATE restaurantes SET aprobado=1 WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_delete_restaurante$$
CREATE PROCEDURE sp_delete_restaurante(IN p_id VARCHAR(36))
BEGIN DELETE FROM restaurantes WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_check_restaurante_cedula$$
CREATE PROCEDURE sp_check_restaurante_cedula(IN p_cedulaJuridica VARCHAR(20), IN p_exclude_id VARCHAR(36))
BEGIN SELECT id FROM restaurantes WHERE cedulaJuridica=p_cedulaJuridica AND id != COALESCE(p_exclude_id,''); END$$

-- ========================
-- COMBOS
-- ========================
DROP PROCEDURE IF EXISTS sp_get_combos$$
CREATE PROCEDURE sp_get_combos(IN p_restauranteId VARCHAR(36))
BEGIN
  IF p_restauranteId IS NULL OR p_restauranteId = '' THEN SELECT * FROM combos;
  ELSE SELECT * FROM combos WHERE restauranteId = p_restauranteId;
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_get_combo_by_id$$
CREATE PROCEDURE sp_get_combo_by_id(IN p_id VARCHAR(36))
BEGIN SELECT * FROM combos WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_create_combo$$
CREATE PROCEDURE sp_create_combo(IN p_id VARCHAR(36), IN p_restauranteId VARCHAR(36), IN p_nombre VARCHAR(100), IN p_descripcion TEXT, IN p_precio DOUBLE, IN p_imagenUrl VARCHAR(500), IN p_disponible TINYINT(1))
BEGIN INSERT INTO combos (id,restauranteId,nombre,descripcion,precio,imagenUrl,disponible) VALUES (p_id,p_restauranteId,p_nombre,p_descripcion,p_precio,p_imagenUrl,p_disponible); END$$

DROP PROCEDURE IF EXISTS sp_update_combo$$
CREATE PROCEDURE sp_update_combo(IN p_id VARCHAR(36), IN p_nombre VARCHAR(100), IN p_descripcion TEXT, IN p_precio DOUBLE, IN p_imagenUrl VARCHAR(500), IN p_disponible TINYINT(1))
BEGIN UPDATE combos SET nombre=p_nombre,descripcion=p_descripcion,precio=p_precio,imagenUrl=p_imagenUrl,disponible=p_disponible WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_delete_combo$$
CREATE PROCEDURE sp_delete_combo(IN p_id VARCHAR(36))
BEGIN DELETE FROM combos WHERE id=p_id; END$$

-- ========================
-- REPARTIDORES
-- ========================
DROP PROCEDURE IF EXISTS sp_get_repartidores$$
CREATE PROCEDURE sp_get_repartidores(IN p_search VARCHAR(100), IN p_estado VARCHAR(20))
BEGIN
  SELECT * FROM repartidores WHERE (p_estado IS NULL OR p_estado='' OR estado=p_estado)
    AND (p_search IS NULL OR p_search='' OR nombre LIKE CONCAT('%',p_search,'%') OR cedula LIKE CONCAT('%',p_search,'%') OR correo LIKE CONCAT('%',p_search,'%'));
END$$

DROP PROCEDURE IF EXISTS sp_get_repartidor_by_id$$
CREATE PROCEDURE sp_get_repartidor_by_id(IN p_id VARCHAR(36))
BEGIN SELECT * FROM repartidores WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_create_repartidor$$
CREATE PROCEDURE sp_create_repartidor(IN p_id VARCHAR(36), IN p_nombre VARCHAR(100), IN p_cedula VARCHAR(20), IN p_correo VARCHAR(100), IN p_direccion VARCHAR(255), IN p_telefono VARCHAR(20), IN p_numeroTarjeta VARCHAR(20), IN p_estado VARCHAR(20), IN p_amonestaciones INT)
BEGIN INSERT INTO repartidores (id,nombre,cedula,correo,direccion,telefono,numeroTarjeta,estado,amonestaciones) VALUES (p_id,p_nombre,p_cedula,p_correo,p_direccion,p_telefono,p_numeroTarjeta,p_estado,p_amonestaciones); END$$

DROP PROCEDURE IF EXISTS sp_update_repartidor$$
CREATE PROCEDURE sp_update_repartidor(IN p_id VARCHAR(36), IN p_nombre VARCHAR(100), IN p_cedula VARCHAR(20), IN p_correo VARCHAR(100), IN p_direccion VARCHAR(255), IN p_telefono VARCHAR(20), IN p_numeroTarjeta VARCHAR(20), IN p_estado VARCHAR(20), IN p_amonestaciones INT)
BEGIN UPDATE repartidores SET nombre=p_nombre,cedula=p_cedula,correo=p_correo,direccion=p_direccion,telefono=p_telefono,numeroTarjeta=p_numeroTarjeta,estado=p_estado,amonestaciones=p_amonestaciones WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_delete_repartidor$$
CREATE PROCEDURE sp_delete_repartidor(IN p_id VARCHAR(36))
BEGIN DELETE FROM repartidores WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_check_repartidor_cedula$$
CREATE PROCEDURE sp_check_repartidor_cedula(IN p_cedula VARCHAR(20), IN p_exclude_id VARCHAR(36))
BEGIN SELECT id FROM repartidores WHERE cedula=p_cedula AND id != COALESCE(p_exclude_id,''); END$$

-- ========================
-- PEDIDOS
-- ========================
DROP PROCEDURE IF EXISTS sp_get_pedidos$$
CREATE PROCEDURE sp_get_pedidos(IN p_search VARCHAR(100), IN p_estado VARCHAR(50), IN p_clienteId VARCHAR(36), IN p_restauranteId VARCHAR(36), IN p_repartidorId VARCHAR(36))
BEGIN
  SELECT * FROM pedidos
  WHERE (p_estado IS NULL OR p_estado='' OR estado=p_estado)
    AND (p_clienteId IS NULL OR p_clienteId='' OR clienteId=p_clienteId)
    AND (p_restauranteId IS NULL OR p_restauranteId='' OR restauranteId=p_restauranteId)
    AND (p_repartidorId IS NULL OR p_repartidorId='' OR repartidorId=p_repartidorId)
    AND (p_search IS NULL OR p_search='' OR clienteNombre LIKE CONCAT('%',p_search,'%') OR restauranteNombre LIKE CONCAT('%',p_search,'%'));
END$$

DROP PROCEDURE IF EXISTS sp_get_pedido_by_id$$
CREATE PROCEDURE sp_get_pedido_by_id(IN p_id VARCHAR(36))
BEGIN SELECT * FROM pedidos WHERE id=p_id; END$$

DROP PROCEDURE IF EXISTS sp_create_pedido$$
CREATE PROCEDURE sp_create_pedido(IN p_id VARCHAR(36), IN p_clienteId VARCHAR(36), IN p_clienteNombre VARCHAR(100), IN p_restauranteId VARCHAR(36), IN p_restauranteNombre VARCHAR(100), IN p_comboIds TEXT, IN p_comboNombres TEXT, IN p_horaRealizacion VARCHAR(50), IN p_total DOUBLE, IN p_notas TEXT)
BEGIN
  INSERT INTO pedidos (id,clienteId,clienteNombre,restauranteId,restauranteNombre,comboIds,comboNombres,estado,horaRealizacion,total,notas)
  VALUES (p_id,p_clienteId,p_clienteNombre,p_restauranteId,p_restauranteNombre,p_comboIds,p_comboNombres,'pendiente',p_horaRealizacion,p_total,p_notas);
END$$

DROP PROCEDURE IF EXISTS sp_tomar_pedido$$
CREATE PROCEDURE sp_tomar_pedido(IN p_id VARCHAR(36), IN p_repartidorId VARCHAR(36), IN p_repartidorNombre VARCHAR(100))
BEGIN
  UPDATE pedidos SET repartidorId=p_repartidorId, repartidorNombre=p_repartidorNombre, estado='en camino' WHERE id=p_id AND estado='pendiente';
END$$

DROP PROCEDURE IF EXISTS sp_update_estado_pedido$$
CREATE PROCEDURE sp_update_estado_pedido(IN p_id VARCHAR(36), IN p_estado VARCHAR(50), IN p_horaEntrega VARCHAR(50))
BEGIN
  UPDATE pedidos SET estado=p_estado, horaEntrega=p_horaEntrega WHERE id=p_id;
END$$

DROP PROCEDURE IF EXISTS sp_delete_pedido$$
CREATE PROCEDURE sp_delete_pedido(IN p_id VARCHAR(36))
BEGIN DELETE FROM pedidos WHERE id=p_id; END$$

-- ========================
-- REPORTES
-- ========================
DROP PROCEDURE IF EXISTS sp_create_reporte$$
CREATE PROCEDURE sp_create_reporte(IN p_id VARCHAR(36), IN p_pedidoId VARCHAR(36), IN p_clienteId VARCHAR(36), IN p_clienteNombre VARCHAR(100), IN p_mensaje TEXT, IN p_fecha VARCHAR(50))
BEGIN INSERT INTO reportes (id,pedidoId,clienteId,clienteNombre,mensaje,fecha,leido) VALUES (p_id,p_pedidoId,p_clienteId,p_clienteNombre,p_mensaje,p_fecha,0); END$$

DROP PROCEDURE IF EXISTS sp_get_reportes$$
CREATE PROCEDURE sp_get_reportes(IN p_soloNoLeidos TINYINT(1))
BEGIN
  IF p_soloNoLeidos = 1 THEN SELECT * FROM reportes WHERE leido=0 ORDER BY fecha DESC;
  ELSE SELECT * FROM reportes ORDER BY fecha DESC;
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_marcar_reporte_leido$$
CREATE PROCEDURE sp_marcar_reporte_leido(IN p_id VARCHAR(36))
BEGIN UPDATE reportes SET leido=1 WHERE id=p_id; END$$

DELIMITER ;

