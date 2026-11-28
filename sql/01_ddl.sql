-- =====================================================
-- Equipo 2 · Sistema de Gestión Universitaria
-- 01_ddl.sql: crea la base de datos y sus objetos
-- =====================================================

DROP DATABASE IF EXISTS gestion_universitaria;
CREATE DATABASE gestion_universitaria
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gestion_universitaria;

-- ---------------- TABLAS ----------------

CREATE TABLE carrera (
  id_carrera         INT UNSIGNED AUTO_INCREMENT,
  clave              VARCHAR(10)  NOT NULL,
  nombre             VARCHAR(120) NOT NULL,
  nivel              ENUM('LICENCIATURA','INGENIERIA','POSGRADO') NOT NULL DEFAULT 'LICENCIATURA',
  duracion_semestres TINYINT UNSIGNED NOT NULL,
  creditos_totales   SMALLINT UNSIGNED NOT NULL,
  estatus            ENUM('VIGENTE','LIQUIDADA') NOT NULL DEFAULT 'VIGENTE',
  fecha_creacion     DATE NOT NULL,
  CONSTRAINT pk_carrera          PRIMARY KEY (id_carrera),
  CONSTRAINT uq_carrera_clave    UNIQUE (clave),
  CONSTRAINT uq_carrera_nombre   UNIQUE (nombre),
  CONSTRAINT ck_carrera_duracion CHECK (duracion_semestres BETWEEN 6 AND 14),
  CONSTRAINT ck_carrera_creditos CHECK (creditos_totales > 0)
);

CREATE TABLE asignatura (
  id_asignatura  INT UNSIGNED AUTO_INCREMENT,
  clave          VARCHAR(10)  NOT NULL,
  nombre         VARCHAR(120) NOT NULL,
  creditos       TINYINT UNSIGNED NOT NULL,
  horas_teoria   TINYINT UNSIGNED NOT NULL DEFAULT 0,
  horas_practica TINYINT UNSIGNED NOT NULL DEFAULT 0,
  estatus        ENUM('ACTIVA','INACTIVA') NOT NULL DEFAULT 'ACTIVA',
  CONSTRAINT pk_asignatura          PRIMARY KEY (id_asignatura),
  CONSTRAINT uq_asignatura_clave    UNIQUE (clave),
  CONSTRAINT ck_asignatura_creditos CHECK (creditos BETWEEN 1 AND 20),
  CONSTRAINT ck_asignatura_horas    CHECK (horas_teoria + horas_practica > 0)
);

-- N:M carrera - asignatura
CREATE TABLE plan_estudio (
  id_carrera    INT UNSIGNED NOT NULL,
  id_asignatura INT UNSIGNED NOT NULL,
  semestre      TINYINT UNSIGNED NOT NULL,
  caracter      ENUM('OBLIGATORIA','OPTATIVA') NOT NULL DEFAULT 'OBLIGATORIA',
  CONSTRAINT pk_plan_estudio    PRIMARY KEY (id_carrera, id_asignatura),
  CONSTRAINT fk_plan_carrera    FOREIGN KEY (id_carrera) REFERENCES carrera (id_carrera)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_plan_asignatura FOREIGN KEY (id_asignatura) REFERENCES asignatura (id_asignatura)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_plan_semestre   CHECK (semestre BETWEEN 1 AND 14)
);

CREATE TABLE periodo (
  id_periodo   INT UNSIGNED AUTO_INCREMENT,
  clave        CHAR(6)     NOT NULL,   -- '2026-2'
  descripcion  VARCHAR(60) NOT NULL,
  fecha_inicio DATE NOT NULL,
  fecha_fin    DATE NOT NULL,
  estatus      ENUM('PLANEADO','EN_CURSO','CERRADO') NOT NULL DEFAULT 'PLANEADO',
  CONSTRAINT pk_periodo        PRIMARY KEY (id_periodo),
  CONSTRAINT uq_periodo_clave  UNIQUE (clave),
  CONSTRAINT ck_periodo_fechas CHECK (fecha_fin > fecha_inicio),
  CONSTRAINT ck_periodo_clave  CHECK (clave REGEXP '^[0-9]{4}-[12]$')
);

CREATE TABLE profesor (
  id_profesor        INT UNSIGNED AUTO_INCREMENT,
  num_empleado       VARCHAR(10)  NOT NULL,
  nombre             VARCHAR(60)  NOT NULL,
  apellido_paterno   VARCHAR(60)  NOT NULL,
  apellido_materno   VARCHAR(60),
  rfc                CHAR(13)     NOT NULL,
  correo             VARCHAR(120) NOT NULL,
  grado_academico    ENUM('LICENCIATURA','MAESTRIA','DOCTORADO') NOT NULL,
  tipo_contrato      ENUM('TIEMPO_COMPLETO','MEDIO_TIEMPO','ASIGNATURA') NOT NULL,
  fecha_contratacion DATE NOT NULL,
  estatus            ENUM('ACTIVO','LICENCIA','BAJA') NOT NULL DEFAULT 'ACTIVO',
  CONSTRAINT pk_profesor          PRIMARY KEY (id_profesor),
  CONSTRAINT uq_profesor_empleado UNIQUE (num_empleado),
  CONSTRAINT uq_profesor_rfc      UNIQUE (rfc),
  CONSTRAINT uq_profesor_correo   UNIQUE (correo),
  CONSTRAINT ck_profesor_correo   CHECK (correo LIKE '%_@_%._%')
);

-- Carrera 1:N estudiante
CREATE TABLE estudiante (
  id_estudiante    INT UNSIGNED AUTO_INCREMENT,
  matricula        CHAR(9)      NOT NULL,   -- 'A26000001'
  nombre           VARCHAR(60)  NOT NULL,
  apellido_paterno VARCHAR(60)  NOT NULL,
  apellido_materno VARCHAR(60),
  curp             CHAR(18)     NOT NULL,
  fecha_nacimiento DATE NOT NULL,
  correo           VARCHAR(120) NOT NULL,
  telefono         VARCHAR(15),
  fecha_ingreso    DATE NOT NULL,
  estatus          ENUM('ACTIVO','BAJA_TEMPORAL','BAJA_DEFINITIVA','EGRESADO') NOT NULL DEFAULT 'ACTIVO',
  id_carrera       INT UNSIGNED NOT NULL,
  CONSTRAINT pk_estudiante           PRIMARY KEY (id_estudiante),
  CONSTRAINT uq_estudiante_matricula UNIQUE (matricula),
  CONSTRAINT uq_estudiante_curp      UNIQUE (curp),
  CONSTRAINT uq_estudiante_correo    UNIQUE (correo),
  CONSTRAINT fk_estudiante_carrera   FOREIGN KEY (id_carrera) REFERENCES carrera (id_carrera)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_estudiante_fechas    CHECK (fecha_ingreso > fecha_nacimiento),
  CONSTRAINT ck_estudiante_correo    CHECK (correo LIKE '%_@_%._%')
);

-- Asignatura, periodo y profesor 1:N grupo
CREATE TABLE grupo (
  id_grupo      INT UNSIGNED AUTO_INCREMENT,
  clave_grupo   CHAR(3)      NOT NULL,   -- 'A', 'B'...
  id_asignatura INT UNSIGNED NOT NULL,
  id_periodo    INT UNSIGNED NOT NULL,
  id_profesor   INT UNSIGNED NOT NULL,
  cupo_maximo   TINYINT UNSIGNED NOT NULL DEFAULT 35,
  aula          VARCHAR(10),
  horario       VARCHAR(40),             -- 'LU-MI 07:00-09:00'
  estatus       ENUM('ABIERTO','CERRADO','CANCELADO') NOT NULL DEFAULT 'ABIERTO',
  CONSTRAINT pk_grupo            PRIMARY KEY (id_grupo),
  CONSTRAINT uq_grupo_oferta     UNIQUE (id_asignatura, id_periodo, clave_grupo),
  CONSTRAINT fk_grupo_asignatura FOREIGN KEY (id_asignatura) REFERENCES asignatura (id_asignatura)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_grupo_periodo    FOREIGN KEY (id_periodo) REFERENCES periodo (id_periodo)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_grupo_profesor   FOREIGN KEY (id_profesor) REFERENCES profesor (id_profesor)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_grupo_cupo       CHECK (cupo_maximo BETWEEN 5 AND 60)
);

-- N:M estudiante - grupo, con la calificación final
CREATE TABLE inscripcion (
  id_inscripcion     INT UNSIGNED AUTO_INCREMENT,
  id_estudiante      INT UNSIGNED NOT NULL,
  id_grupo           INT UNSIGNED NOT NULL,
  fecha_inscripcion  DATE NOT NULL,
  estatus            ENUM('INSCRITO','BAJA','CURSADA') NOT NULL DEFAULT 'INSCRITO',
  calificacion_final DECIMAL(4,2),
  fecha_calificacion DATE,
  CONSTRAINT pk_inscripcion            PRIMARY KEY (id_inscripcion),
  CONSTRAINT uq_inscripcion            UNIQUE (id_estudiante, id_grupo),
  CONSTRAINT fk_inscripcion_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiante (id_estudiante)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_inscripcion_grupo      FOREIGN KEY (id_grupo) REFERENCES grupo (id_grupo)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_inscripcion_calif      CHECK (calificacion_final BETWEEN 0 AND 10),
  CONSTRAINT ck_inscripcion_fcalif     CHECK ((calificacion_final IS NULL) = (fecha_calificacion IS NULL)),
  CONSTRAINT ck_inscripcion_baja       CHECK (NOT (estatus = 'BAJA' AND calificacion_final IS NOT NULL))
);

-- ---------------- ÍNDICES ----------------

CREATE INDEX idx_estudiante_carrera_nombre ON estudiante (id_carrera, apellido_paterno, apellido_materno, nombre);
CREATE INDEX idx_profesor_apellidos        ON profesor (apellido_paterno, apellido_materno, nombre);
CREATE INDEX idx_grupo_profesor_periodo    ON grupo (id_profesor, id_periodo);
CREATE INDEX idx_grupo_periodo_asignatura  ON grupo (id_periodo, id_asignatura);
CREATE INDEX idx_inscripcion_grupo_calif   ON inscripcion (id_grupo, estatus, calificacion_final);

-- ---------------- TRIGGERS ----------------
DELIMITER $$

-- RN-01: solo carreras vigentes
CREATE TRIGGER trg_estudiante_bi BEFORE INSERT ON estudiante
FOR EACH ROW
BEGIN
  IF (SELECT estatus FROM carrera WHERE id_carrera = NEW.id_carrera) <> 'VIGENTE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-01: la carrera indicada no está vigente.';
  END IF;
END$$

CREATE TRIGGER trg_estudiante_bu BEFORE UPDATE ON estudiante
FOR EACH ROW
BEGIN
  IF NEW.id_carrera <> OLD.id_carrera
     AND (SELECT estatus FROM carrera WHERE id_carrera = NEW.id_carrera) <> 'VIGENTE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-01: no se puede cambiar a una carrera no vigente.';
  END IF;
END$$

-- RN-06 a RN-09: validaciones al inscribir
CREATE TRIGGER trg_inscripcion_bi BEFORE INSERT ON inscripcion
FOR EACH ROW
BEGIN
  DECLARE v_alumno VARCHAR(20);
  DECLARE v_grupo  VARCHAR(10);
  DECLARE v_cupo   INT;

  SELECT estatus INTO v_alumno FROM estudiante WHERE id_estudiante = NEW.id_estudiante;
  SELECT estatus, cupo_maximo INTO v_grupo, v_cupo FROM grupo WHERE id_grupo = NEW.id_grupo;

  IF v_alumno <> 'ACTIVO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-06: el estudiante no está ACTIVO.';
  END IF;

  IF v_grupo <> 'ABIERTO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-07: el grupo no está ABIERTO para inscripción.';
  END IF;

  IF (SELECT COUNT(*) FROM inscripcion
       WHERE id_grupo = NEW.id_grupo AND estatus <> 'BAJA') >= v_cupo THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-08: el grupo alcanzó su cupo máximo.';
  END IF;

  IF EXISTS (SELECT 1
               FROM inscripcion i
               JOIN grupo g  ON g.id_grupo  = i.id_grupo
               JOIN grupo gn ON gn.id_grupo = NEW.id_grupo
              WHERE i.id_estudiante = NEW.id_estudiante
                AND i.id_grupo <> NEW.id_grupo
                AND i.estatus  <> 'BAJA'
                AND g.id_asignatura = gn.id_asignatura
                AND g.id_periodo    = gn.id_periodo) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-09: ya inscrito en otro grupo de esa asignatura en el periodo.';
  END IF;
END$$

-- RN-10: al calificar, la inscripción pasa a CURSADA y se pone la fecha
CREATE TRIGGER trg_inscripcion_bu BEFORE UPDATE ON inscripcion
FOR EACH ROW
BEGIN
  IF NEW.calificacion_final IS NOT NULL
     AND NOT (NEW.calificacion_final <=> OLD.calificacion_final) THEN
    IF OLD.estatus = 'BAJA' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-10: no se califica una inscripción dada de baja.';
    END IF;
    SET NEW.estatus = 'CURSADA';
    SET NEW.fecha_calificacion = CURRENT_DATE;
  END IF;
END$$

DELIMITER ;

-- ---------------- VISTAS ----------------

CREATE OR REPLACE VIEW vw_lista_grupo AS
SELECT g.id_grupo,
       p.clave  AS periodo,
       a.clave  AS clave_asignatura,
       a.nombre AS asignatura,
       g.clave_grupo,
       CONCAT_WS(' ', pr.nombre, pr.apellido_paterno) AS profesor,
       e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       i.estatus AS estatus_inscripcion,
       i.calificacion_final
  FROM grupo g
  JOIN periodo     p  ON p.id_periodo    = g.id_periodo
  JOIN asignatura  a  ON a.id_asignatura = g.id_asignatura
  JOIN profesor    pr ON pr.id_profesor  = g.id_profesor
  JOIN inscripcion i  ON i.id_grupo      = g.id_grupo
  JOIN estudiante  e  ON e.id_estudiante = i.id_estudiante;

CREATE OR REPLACE VIEW vw_carga_docente AS
SELECT pr.num_empleado,
       CONCAT_WS(' ', pr.nombre, pr.apellido_paterno) AS profesor,
       p.clave AS periodo,
       COUNT(*) AS grupos,
       SUM(a.horas_teoria + a.horas_practica) AS horas_semana
  FROM profesor pr
  JOIN grupo      g ON g.id_profesor   = pr.id_profesor
  JOIN periodo    p ON p.id_periodo    = g.id_periodo
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
 WHERE g.estatus <> 'CANCELADO'
 GROUP BY pr.id_profesor, pr.num_empleado, profesor, p.clave;

-- Kárdex
CREATE OR REPLACE VIEW vw_historial_academico AS
SELECT e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       p.clave  AS periodo,
       a.clave  AS clave_asignatura,
       a.nombre AS asignatura,
       i.calificacion_final,
       CASE WHEN i.estatus = 'BAJA'             THEN 'BAJA'
            WHEN i.calificacion_final IS NULL THEN 'EN CURSO'
            WHEN i.calificacion_final >= 7      THEN 'APROBADA'
            ELSE 'REPROBADA' END AS resultado
  FROM estudiante  e
  JOIN inscripcion i ON i.id_estudiante = e.id_estudiante
  JOIN grupo       g ON g.id_grupo      = i.id_grupo
  JOIN periodo     p ON p.id_periodo    = g.id_periodo
  JOIN asignatura  a ON a.id_asignatura = g.id_asignatura;

-- ---------------- PROCEDIMIENTOS ----------------
DELIMITER $$

CREATE PROCEDURE sp_inscribir(IN p_matricula CHAR(9), IN p_id_grupo INT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;
  SELECT id_estudiante INTO v_id FROM estudiante WHERE matricula = p_matricula;
  IF v_id IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Matrícula inexistente.';
  END IF;
  INSERT INTO inscripcion (id_estudiante, id_grupo, fecha_inscripcion)
  VALUES (v_id, p_id_grupo, CURRENT_DATE);
END$$

-- RN-05: solo se califica una inscripción existente
CREATE PROCEDURE sp_registrar_calificacion(IN p_matricula CHAR(9),
                                           IN p_id_grupo INT UNSIGNED,
                                           IN p_calificacion DECIMAL(4,2))
BEGIN
  UPDATE inscripcion i
    JOIN estudiante e ON e.id_estudiante = i.id_estudiante
     SET i.calificacion_final = p_calificacion
   WHERE e.matricula = p_matricula AND i.id_grupo = p_id_grupo;
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-05: no existe inscripción para ese estudiante y grupo.';
  END IF;
END$$

DELIMITER ;
