-- =====================================================================
--  CRUD ASP.NET Web Forms + MySQL
--  Base de datos: crudasp        Tabla: usuarios
--
--  Ejecutar este script completo en MySQL Workbench o phpMyAdmin.
--  ATENCION: borra y vuelve a crear la tabla "usuarios" con datos de prueba.
--  Si quieres conservar los registros que ya tienes, usa en su lugar
--  el script "actualizar_bd_existente.sql".
-- =====================================================================

CREATE DATABASE IF NOT EXISTS crudasp;
USE crudasp;

DROP TABLE IF EXISTS usuarios;

CREATE TABLE usuarios (
    idUsuario         INT AUTO_INCREMENT PRIMARY KEY,
    Nombre            VARCHAR(150) NOT NULL,
    Edad              INT NOT NULL,
    Correo            VARCHAR(150) NOT NULL,
    FechaNacimiento   DATE NOT NULL,

    -- Campos de auditoria
    FechaModificacion DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- se actualiza sola en cada UPDATE
    FechaDeInsercion  DATETIME DEFAULT CURRENT_TIMESTAMP,                             -- fecha y hora en que se creo el registro
    Anulado           TINYINT(1) NOT NULL DEFAULT 1,                                  -- 1 = activo, 0 = eliminado (anulado)
    FechaEliminacion  DATETIME NULL,                                                  -- fecha y hora de la eliminacion logica

    UNIQUE KEY index_Correo (Correo)   -- no se permiten correos repetidos
);


-- =====================================================================
--  PROCEDIMIENTOS ALMACENADOS
-- =====================================================================

DROP PROCEDURE IF EXISTS sp_load;
DROP PROCEDURE IF EXISTS sp_read;
DROP PROCEDURE IF EXISTS insert_user;
DROP PROCEDURE IF EXISTS sp_update;
DROP PROCEDURE IF EXISTS sp_delete;

DELIMITER //

-- sp_load: lista los usuarios activos para el GridView del Index
CREATE PROCEDURE sp_load()
BEGIN
    SELECT idUsuario, Nombre, Edad, Correo, FechaNacimiento, FechaDeInsercion
    FROM usuarios
    WHERE Anulado = 1;
END//

-- sp_read: trae un usuario por su id (Read / Update / Delete en CRUD.aspx)
CREATE PROCEDURE sp_read(IN _idUsuario INT)
BEGIN
    SELECT * FROM usuarios WHERE idUsuario = _idUsuario;
END//

-- insert_user: crea un usuario nuevo
CREATE PROCEDURE insert_user(
    IN _nombre varchar(150),
    _correo varchar(150),
    _edad int,
    _fechanacimiento date)
BEGIN
    INSERT INTO usuarios (Nombre, Correo, Edad, FechaNacimiento)
    VALUES (_nombre, _correo, _edad, _fechanacimiento);
END//

-- sp_update: modifica un usuario (FechaModificacion se actualiza sola)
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

-- sp_delete: eliminacion LOGICA, marca el registro como anulado
-- y guarda el segundo exacto en que se elimino
CREATE PROCEDURE sp_delete(IN _idUsuario int)
BEGIN
    UPDATE usuarios SET Anulado = 0, FechaEliminacion = NOW() WHERE idUsuario = _idUsuario;
END//

DELIMITER ;


-- =====================================================================
--  REGISTROS DE PRUEBA (las fechas deben tener datos tipo fecha: 'AAAA-MM-DD')
-- =====================================================================

CALL insert_user("Fulano",    "fulano@correo.com",    25, "2000-02-04");
CALL insert_user("Perencebo", "perencebo@correo.com", 30, "1995-02-07");
CALL insert_user("Claudia",   "claudia@correo.com",   30, "1995-04-02");
CALL insert_user("Mengano",   "mengano@correo.com",   20, "2005-11-23");
CALL insert_user("Elena",     "elena@correo.com",     32, "1993-11-09");

-- Verificar que los registros se insertaron correctamente
SELECT * FROM usuarios;

-- Pruebas opcionales de los procedimientos:
-- CALL sp_load();
-- CALL sp_read(1);
-- CALL sp_update(1, "Fulano Demetrio", "fulano@correo.com", 26, "2000-02-04");
-- CALL sp_delete(2);
