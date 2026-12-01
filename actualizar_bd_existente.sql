-- =====================================================================
--  ACTUALIZAR UNA BASE DE DATOS crudasp QUE YA EXISTE (sin borrar datos)
--
--  Usa este script si ya tenias la tabla "usuarios" creada con la version
--  anterior (sp_listar, sp_obtener, sp_crear, sp_actualizar, sp_eliminar).
--  Agrega los campos de auditoria con ALTER TABLE y reemplaza los
--  procedimientos por los del enunciado.
--  Ejecutalo UNA sola vez (si lo corres de nuevo, los ALTER TABLE fallan
--  porque las columnas ya existen).
-- =====================================================================

USE crudasp;

-- Campos de auditoria
ALTER TABLE usuarios ADD COLUMN FechaModificacion DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;
ALTER TABLE usuarios ADD COLUMN FechaDeInsercion DATETIME DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE usuarios ADD COLUMN Anulado TINYINT(1) NOT NULL DEFAULT 1;   -- 1 = activo, 0 = eliminado
ALTER TABLE usuarios ADD COLUMN FechaEliminacion DATETIME NULL;

-- Procedimientos de la version anterior (ya no se usan)
DROP PROCEDURE IF EXISTS sp_listar;
DROP PROCEDURE IF EXISTS sp_obtener;
DROP PROCEDURE IF EXISTS sp_crear;
DROP PROCEDURE IF EXISTS sp_actualizar;
DROP PROCEDURE IF EXISTS sp_eliminar;

-- Procedimientos del enunciado
DROP PROCEDURE IF EXISTS sp_load;
DROP PROCEDURE IF EXISTS sp_read;
DROP PROCEDURE IF EXISTS insert_user;
DROP PROCEDURE IF EXISTS sp_update;
DROP PROCEDURE IF EXISTS sp_delete;

DELIMITER //

CREATE PROCEDURE sp_load()
BEGIN
    SELECT idUsuario, Nombre, Edad, Correo, FechaNacimiento, FechaDeInsercion
    FROM usuarios
    WHERE Anulado = 1;
END//

CREATE PROCEDURE sp_read(IN _idUsuario INT)
BEGIN
    SELECT * FROM usuarios WHERE idUsuario = _idUsuario;
END//

CREATE PROCEDURE insert_user(
    IN _nombre varchar(150),
    _correo varchar(150),
    _edad int,
    _fechanacimiento date)
BEGIN
    INSERT INTO usuarios (Nombre, Correo, Edad, FechaNacimiento)
    VALUES (_nombre, _correo, _edad, _fechanacimiento);
END//

CREATE PROCEDURE sp_update(
    IN _idUsuario INT,
    _nombre varchar(150),
    _correo varchar(150),
    _edad int,
    _fechanacimiento date)
BEGIN
    UPDATE usuarios
    SET Nombre = _nombre,
        Correo = _correo,
        Edad = _edad,
        FechaNacimiento = _fechanacimiento
    WHERE idUsuario = _idUsuario;
END//

CREATE PROCEDURE sp_delete(IN _idUsuario int)
BEGIN
    UPDATE usuarios SET Anulado = 0, FechaEliminacion = NOW() WHERE idUsuario = _idUsuario;
END//

DELIMITER ;

SELECT * FROM usuarios;
