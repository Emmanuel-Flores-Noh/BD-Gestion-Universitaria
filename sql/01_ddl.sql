-- =====================================================================
--  PROYECTO INTEGRADOR - EQUIPO 2
--  Sistema de Gestión Universitaria
--  Script DDL: creación de la base de datos y todos sus objetos
--  Motor objetivo: MySQL 8.0+ (verificado también en MariaDB 10.6+)
-- =====================================================================
--  Orden de creación (respeta dependencias de FK):
--    1. carrera      2. asignatura   3. plan_estudio (N:M carrera-asignatura)
--    4. periodo      5. profesor     6. estudiante
--    7. grupo        8. inscripcion  (N:M estudiante-grupo + calificación)
--  Después: índices de optimización, triggers (reglas de negocio),
--  vistas y procedimientos almacenados.
-- =====================================================================

DROP DATABASE IF EXISTS gestion_universitaria;
CREATE DATABASE gestion_universitaria
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE gestion_universitaria;

-- ---------------------------------------------------------------------
-- 1. CARRERA
--    Programa académico al que pertenece un estudiante.
--    'estatus' permite conservar carreras liquidadas (historial) sin
--    permitir nuevos ingresos a ellas.
-- ---------------------------------------------------------------------
CREATE TABLE carrera (
  id_carrera        INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  clave             VARCHAR(10)      NOT NULL,
  nombre            VARCHAR(120)     NOT NULL,
  nivel             ENUM('LICENCIATURA','INGENIERIA','POSGRADO')
                                     NOT NULL DEFAULT 'LICENCIATURA',
  duracion_semestres TINYINT UNSIGNED NOT NULL,
  creditos_totales  SMALLINT UNSIGNED NOT NULL,
  estatus           ENUM('VIGENTE','LIQUIDADA') NOT NULL DEFAULT 'VIGENTE',
  fecha_creacion    DATE             NOT NULL,
  CONSTRAINT pk_carrera            PRIMARY KEY (id_carrera),
  CONSTRAINT uq_carrera_clave      UNIQUE (clave),
  CONSTRAINT uq_carrera_nombre     UNIQUE (nombre),
  CONSTRAINT ck_carrera_duracion   CHECK (duracion_semestres BETWEEN 6 AND 14),
  CONSTRAINT ck_carrera_creditos   CHECK (creditos_totales > 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 2. ASIGNATURA
--    Materia del catálogo institucional. Es independiente de la carrera
--    porque una misma asignatura (p. ej. Cálculo) puede pertenecer a
--    varios planes de estudio.
-- ---------------------------------------------------------------------
CREATE TABLE asignatura (
  id_asignatura     INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  clave             VARCHAR(10)      NOT NULL,
  nombre            VARCHAR(120)     NOT NULL,
  creditos          TINYINT UNSIGNED NOT NULL,
  horas_teoria      TINYINT UNSIGNED NOT NULL DEFAULT 0,
  horas_practica    TINYINT UNSIGNED NOT NULL DEFAULT 0,
  estatus           ENUM('ACTIVA','INACTIVA') NOT NULL DEFAULT 'ACTIVA',
  CONSTRAINT pk_asignatura         PRIMARY KEY (id_asignatura),
  CONSTRAINT uq_asignatura_clave   UNIQUE (clave),
  CONSTRAINT ck_asignatura_creditos CHECK (creditos BETWEEN 1 AND 20),
  CONSTRAINT ck_asignatura_horas   CHECK (horas_teoria + horas_practica > 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 3. PLAN_ESTUDIO  (Relación N:M  Carrera <-> Asignatura)
--    Una carrera contiene muchas asignaturas y una asignatura puede
--    pertenecer a varias carreras. Atributos propios de la relación:
--    semestre sugerido y carácter (obligatoria / optativa).
-- ---------------------------------------------------------------------
CREATE TABLE plan_estudio (
  id_carrera        INT UNSIGNED     NOT NULL,
  id_asignatura     INT UNSIGNED     NOT NULL,
  semestre          TINYINT UNSIGNED NOT NULL,
  caracter          ENUM('OBLIGATORIA','OPTATIVA') NOT NULL DEFAULT 'OBLIGATORIA',
  CONSTRAINT pk_plan_estudio       PRIMARY KEY (id_carrera, id_asignatura),
  CONSTRAINT fk_plan_carrera       FOREIGN KEY (id_carrera)
      REFERENCES carrera (id_carrera)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_plan_asignatura    FOREIGN KEY (id_asignatura)
      REFERENCES asignatura (id_asignatura)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_plan_semestre      CHECK (semestre BETWEEN 1 AND 14)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 4. PERIODO
--    Ciclo escolar (semestre). La clave tiene formato AAAA-N.
-- ---------------------------------------------------------------------
CREATE TABLE periodo (
  id_periodo        INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  clave             CHAR(6)          NOT NULL,          -- p. ej. '2026-2'
  descripcion       VARCHAR(60)      NOT NULL,
  fecha_inicio      DATE             NOT NULL,
  fecha_fin         DATE             NOT NULL,
  estatus           ENUM('PLANEADO','EN_CURSO','CERRADO')
                                     NOT NULL DEFAULT 'PLANEADO',
  CONSTRAINT pk_periodo            PRIMARY KEY (id_periodo),
  CONSTRAINT uq_periodo_clave      UNIQUE (clave),
  CONSTRAINT ck_periodo_fechas     CHECK (fecha_fin > fecha_inicio),
  CONSTRAINT ck_periodo_clave      CHECK (clave REGEXP '^[0-9]{4}-[12]$')
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 5. PROFESOR
-- ---------------------------------------------------------------------
CREATE TABLE profesor (
  id_profesor       INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  num_empleado      VARCHAR(10)      NOT NULL,
  nombre            VARCHAR(60)      NOT NULL,
  apellido_paterno  VARCHAR(60)      NOT NULL,
  apellido_materno  VARCHAR(60)      NULL,
  rfc               CHAR(13)         NOT NULL,
  correo            VARCHAR(120)     NOT NULL,
  grado_academico   ENUM('LICENCIATURA','MAESTRIA','DOCTORADO') NOT NULL,
  tipo_contrato     ENUM('TIEMPO_COMPLETO','MEDIO_TIEMPO','ASIGNATURA') NOT NULL,
  fecha_contratacion DATE            NOT NULL,
  estatus           ENUM('ACTIVO','LICENCIA','BAJA') NOT NULL DEFAULT 'ACTIVO',
  CONSTRAINT pk_profesor           PRIMARY KEY (id_profesor),
  CONSTRAINT uq_profesor_empleado  UNIQUE (num_empleado),
  CONSTRAINT uq_profesor_rfc       UNIQUE (rfc),
  CONSTRAINT uq_profesor_correo    UNIQUE (correo),
  CONSTRAINT ck_profesor_correo    CHECK (correo LIKE '%_@_%._%')
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 6. ESTUDIANTE   (Carrera 1:N Estudiante)
--    Alcance acordado: un estudiante cursa UNA carrera a la vez; la FK
--    apunta a su carrera actual. La regla "carrera vigente" se valida con
--    trigger (una CHECK no puede consultar otra tabla).
-- ---------------------------------------------------------------------
CREATE TABLE estudiante (
  id_estudiante     INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  matricula         CHAR(9)          NOT NULL,          -- p. ej. 'A26000001'
  nombre            VARCHAR(60)      NOT NULL,
  apellido_paterno  VARCHAR(60)      NOT NULL,
  apellido_materno  VARCHAR(60)      NULL,
  curp              CHAR(18)         NOT NULL,
  fecha_nacimiento  DATE             NOT NULL,
  correo            VARCHAR(120)     NOT NULL,
  telefono          VARCHAR(15)      NULL,
  fecha_ingreso     DATE             NOT NULL,
  estatus           ENUM('ACTIVO','BAJA_TEMPORAL','BAJA_DEFINITIVA','EGRESADO')
                                     NOT NULL DEFAULT 'ACTIVO',
  id_carrera        INT UNSIGNED     NOT NULL,
  CONSTRAINT pk_estudiante         PRIMARY KEY (id_estudiante),
  CONSTRAINT uq_estudiante_matricula UNIQUE (matricula),
  CONSTRAINT uq_estudiante_curp    UNIQUE (curp),
  CONSTRAINT uq_estudiante_correo  UNIQUE (correo),
  CONSTRAINT fk_estudiante_carrera FOREIGN KEY (id_carrera)
      REFERENCES carrera (id_carrera)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_estudiante_fechas  CHECK (fecha_ingreso > fecha_nacimiento),
  CONSTRAINT ck_estudiante_correo  CHECK (correo LIKE '%_@_%._%')
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 7. GRUPO
--    Oferta concreta de una asignatura en un periodo, con un profesor
--    responsable.  Asignatura 1:N Grupo, Periodo 1:N Grupo,
--    Profesor 1:N Grupo.
--    La clave natural es (asignatura, periodo, clave_grupo): no puede
--    haber dos grupos "A" de la misma materia en el mismo periodo.
-- ---------------------------------------------------------------------
CREATE TABLE grupo (
  id_grupo          INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  clave_grupo       CHAR(3)          NOT NULL,          -- 'A', 'B', '01'...
  id_asignatura     INT UNSIGNED     NOT NULL,
  id_periodo        INT UNSIGNED     NOT NULL,
  id_profesor       INT UNSIGNED     NOT NULL,
  cupo_maximo       TINYINT UNSIGNED NOT NULL DEFAULT 35,
  aula              VARCHAR(10)      NULL,
  horario           VARCHAR(40)      NULL,              -- p. ej. 'LU-MI 07:00-09:00'
  estatus           ENUM('ABIERTO','CERRADO','CANCELADO') NOT NULL DEFAULT 'ABIERTO',
  CONSTRAINT pk_grupo              PRIMARY KEY (id_grupo),
  CONSTRAINT uq_grupo_oferta       UNIQUE (id_asignatura, id_periodo, clave_grupo),
  CONSTRAINT fk_grupo_asignatura   FOREIGN KEY (id_asignatura)
      REFERENCES asignatura (id_asignatura)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_grupo_periodo      FOREIGN KEY (id_periodo)
      REFERENCES periodo (id_periodo)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_grupo_profesor     FOREIGN KEY (id_profesor)
      REFERENCES profesor (id_profesor)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_grupo_cupo         CHECK (cupo_maximo BETWEEN 5 AND 60)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 8. INSCRIPCION   (Relación N:M  Estudiante <-> Grupo)
--    Entidad asociativa que además guarda la calificación final.
--    - UNIQUE (id_estudiante, id_grupo): un estudiante no puede
--      inscribirse dos veces en el mismo grupo.
--    - La calificación es un atributo de la inscripción (dependencia 1:1),
--      por lo que sólo puede existir si existe la inscripción.
--    - ON DELETE RESTRICT en ambas FK: el historial académico no se borra.
-- ---------------------------------------------------------------------
CREATE TABLE inscripcion (
  id_inscripcion    INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  id_estudiante     INT UNSIGNED     NOT NULL,
  id_grupo          INT UNSIGNED     NOT NULL,
  fecha_inscripcion DATE             NOT NULL,
  estatus           ENUM('INSCRITO','BAJA','CURSADA') NOT NULL DEFAULT 'INSCRITO',
  calificacion_final DECIMAL(4,2)    NULL,
  fecha_calificacion DATE            NULL,
  CONSTRAINT pk_inscripcion        PRIMARY KEY (id_inscripcion),
  CONSTRAINT uq_inscripcion        UNIQUE (id_estudiante, id_grupo),
  CONSTRAINT fk_inscripcion_estudiante FOREIGN KEY (id_estudiante)
      REFERENCES estudiante (id_estudiante)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_inscripcion_grupo  FOREIGN KEY (id_grupo)
      REFERENCES grupo (id_grupo)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_inscripcion_calif  CHECK (calificacion_final IS NULL
                                          OR calificacion_final BETWEEN 0 AND 10),
  -- Si hay calificación debe existir su fecha y viceversa
  CONSTRAINT ck_inscripcion_fcalif CHECK ((calificacion_final IS NULL) = (fecha_calificacion IS NULL)),
  -- Una baja no lleva calificación
  CONSTRAINT ck_inscripcion_baja   CHECK (NOT (estatus = 'BAJA' AND calificacion_final IS NOT NULL))
) ENGINE = InnoDB;

-- =====================================================================
--  ÍNDICES SECUNDARIOS DE OPTIMIZACIÓN
--  (InnoDB ya crea índices para PK, UNIQUE y FK; aquí se agregan los que
--   responden a patrones de consulta concretos. Ver documento 08.)
-- =====================================================================

-- Búsqueda / ordenamiento de personas por apellidos (listas de grupo,
-- listados por carrera).
CREATE INDEX idx_estudiante_carrera_nombre
    ON estudiante (id_carrera, apellido_paterno, apellido_materno, nombre);
CREATE INDEX idx_profesor_apellidos
    ON profesor (apellido_paterno, apellido_materno, nombre);

-- Carga docente: grupos de un profesor en un periodo (consultas 4 y 9).
CREATE INDEX idx_grupo_profesor_periodo
    ON grupo (id_profesor, id_periodo);

-- Grupos de un periodo (consulta 6 y 10).
CREATE INDEX idx_grupo_periodo_asignatura
    ON grupo (id_periodo, id_asignatura);

-- Índice cubriente para conteos y reportes de aprobación por grupo
-- (consultas 5, 8 y 10): se resuelven sin leer la fila completa.
CREATE INDEX idx_inscripcion_grupo_calif
    ON inscripcion (id_grupo, estatus, calificacion_final);

-- =====================================================================
--  TRIGGERS: reglas de negocio que no se expresan con PK/FK/CHECK
-- =====================================================================
DELIMITER $$

-- RN-01: un estudiante sólo puede asociarse a una carrera VIGENTE.
CREATE TRIGGER trg_estudiante_bi
BEFORE INSERT ON estudiante
FOR EACH ROW
BEGIN
  IF (SELECT estatus FROM carrera WHERE id_carrera = NEW.id_carrera) <> 'VIGENTE' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-01: la carrera indicada no está vigente.';
  END IF;
END$$

CREATE TRIGGER trg_estudiante_bu
BEFORE UPDATE ON estudiante
FOR EACH ROW
BEGIN
  IF NEW.id_carrera <> OLD.id_carrera
     AND (SELECT estatus FROM carrera WHERE id_carrera = NEW.id_carrera) <> 'VIGENTE' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-01: no se puede cambiar a una carrera no vigente.';
  END IF;
END$$

-- RN-06..RN-09: validaciones al inscribir
CREATE TRIGGER trg_inscripcion_bi
BEFORE INSERT ON inscripcion
FOR EACH ROW
BEGIN
  DECLARE v_estatus_grupo   VARCHAR(10);
  DECLARE v_cupo            INT;
  DECLARE v_inscritos       INT;
  DECLARE v_estatus_alumno  VARCHAR(20);
  DECLARE v_duplicada       INT;

  SELECT estatus, cupo_maximo INTO v_estatus_grupo, v_cupo
    FROM grupo WHERE id_grupo = NEW.id_grupo;

  SELECT estatus INTO v_estatus_alumno
    FROM estudiante WHERE id_estudiante = NEW.id_estudiante;

  -- RN-06: sólo estudiantes activos se inscriben
  IF v_estatus_alumno <> 'ACTIVO' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-06: el estudiante no está ACTIVO.';
  END IF;

  -- RN-07: sólo en grupos abiertos
  IF v_estatus_grupo <> 'ABIERTO' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-07: el grupo no está ABIERTO para inscripción.';
  END IF;

  -- RN-08: no exceder el cupo (no cuentan las bajas)
  SELECT COUNT(*) INTO v_inscritos
    FROM inscripcion
   WHERE id_grupo = NEW.id_grupo AND estatus <> 'BAJA';
  IF v_inscritos >= v_cupo THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-08: el grupo alcanzó su cupo máximo.';
  END IF;

  -- RN-09: no inscribirse a dos grupos DISTINTOS de la misma asignatura
  --        en el mismo periodo. (El mismo grupo dos veces lo impide la
  --        restricción UNIQUE uq_inscripcion, RN-04.)
  SELECT COUNT(*) INTO v_duplicada
    FROM inscripcion i
    JOIN grupo g  ON g.id_grupo = i.id_grupo
    JOIN grupo gn ON gn.id_grupo = NEW.id_grupo
   WHERE i.id_estudiante = NEW.id_estudiante
     AND i.id_grupo <> NEW.id_grupo
     AND i.estatus <> 'BAJA'
     AND g.id_asignatura = gn.id_asignatura
     AND g.id_periodo    = gn.id_periodo;
  IF v_duplicada > 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-09: ya inscrito en otro grupo de esa asignatura en el periodo.';
  END IF;
END$$

-- RN-10: al registrar una calificación se fecha automáticamente y la
--        inscripción pasa a CURSADA.
CREATE TRIGGER trg_inscripcion_bu
BEFORE UPDATE ON inscripcion
FOR EACH ROW
BEGIN
  IF NEW.calificacion_final IS NOT NULL
     AND (OLD.calificacion_final IS NULL OR NEW.calificacion_final <> OLD.calificacion_final) THEN
    IF OLD.estatus = 'BAJA' THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-10: no se califica una inscripción dada de baja.';
    END IF;
    SET NEW.estatus = 'CURSADA';
    IF NEW.fecha_calificacion IS NULL OR NEW.fecha_calificacion = OLD.fecha_calificacion THEN
      SET NEW.fecha_calificacion = CURRENT_DATE;
    END IF;
  END IF;
END$$

DELIMITER ;

-- =====================================================================
--  VISTAS: reportes de uso frecuente
-- =====================================================================

-- Lista de grupo (lista de asistencia / acta)
CREATE OR REPLACE VIEW vw_lista_grupo AS
SELECT g.id_grupo,
       p.clave                      AS periodo,
       a.clave                      AS clave_asignatura,
       a.nombre                     AS asignatura,
       g.clave_grupo,
       CONCAT_WS(' ', pr.nombre, pr.apellido_paterno, pr.apellido_materno) AS profesor,
       e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre)    AS estudiante,
       i.estatus                    AS estatus_inscripcion,
       i.calificacion_final
  FROM grupo g
  JOIN periodo     p  ON p.id_periodo    = g.id_periodo
  JOIN asignatura  a  ON a.id_asignatura = g.id_asignatura
  JOIN profesor    pr ON pr.id_profesor  = g.id_profesor
  JOIN inscripcion i  ON i.id_grupo      = g.id_grupo
  JOIN estudiante  e  ON e.id_estudiante = i.id_estudiante;

-- Carga docente por periodo
CREATE OR REPLACE VIEW vw_carga_docente AS
SELECT pr.id_profesor,
       pr.num_empleado,
       CONCAT_WS(' ', pr.nombre, pr.apellido_paterno, pr.apellido_materno) AS profesor,
       p.clave                         AS periodo,
       COUNT(g.id_grupo)               AS grupos,
       SUM(a.horas_teoria + a.horas_practica) AS horas_semana
  FROM profesor pr
  JOIN grupo      g ON g.id_profesor   = pr.id_profesor AND g.estatus <> 'CANCELADO'
  JOIN periodo    p ON p.id_periodo    = g.id_periodo
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
 GROUP BY pr.id_profesor, pr.num_empleado, profesor, p.clave;

-- Historial académico (kárdex)
CREATE OR REPLACE VIEW vw_historial_academico AS
SELECT e.id_estudiante,
       e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       c.clave                       AS carrera,
       p.clave                       AS periodo,
       a.clave                       AS clave_asignatura,
       a.nombre                      AS asignatura,
       a.creditos,
       i.estatus,
       i.calificacion_final,
       CASE WHEN i.estatus = 'BAJA'             THEN 'BAJA'
            WHEN i.calificacion_final IS NULL THEN 'EN CURSO'
            WHEN i.calificacion_final >= 7      THEN 'APROBADA'
            ELSE 'REPROBADA' END     AS resultado
  FROM estudiante  e
  JOIN carrera     c ON c.id_carrera    = e.id_carrera
  JOIN inscripcion i ON i.id_estudiante = e.id_estudiante
  JOIN grupo       g ON g.id_grupo      = i.id_grupo
  JOIN periodo     p ON p.id_periodo    = g.id_periodo
  JOIN asignatura  a ON a.id_asignatura = g.id_asignatura;

-- =====================================================================
--  PROCEDIMIENTOS ALMACENADOS: operaciones de la demostración
-- =====================================================================
DELIMITER $$

-- Inscribe a un estudiante (por matrícula) en un grupo.
CREATE PROCEDURE sp_inscribir(IN p_matricula CHAR(9), IN p_id_grupo INT UNSIGNED)
BEGIN
  DECLARE v_id_estudiante INT UNSIGNED;
  SELECT id_estudiante INTO v_id_estudiante
    FROM estudiante WHERE matricula = p_matricula;
  IF v_id_estudiante IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Matrícula inexistente.';
  END IF;
  INSERT INTO inscripcion (id_estudiante, id_grupo, fecha_inscripcion)
  VALUES (v_id_estudiante, p_id_grupo, CURRENT_DATE);
END$$

-- Registra la calificación final de una inscripción existente.
CREATE PROCEDURE sp_registrar_calificacion(IN p_matricula CHAR(9),
                                           IN p_id_grupo INT UNSIGNED,
                                           IN p_calificacion DECIMAL(4,2))
BEGIN
  UPDATE inscripcion i
    JOIN estudiante e ON e.id_estudiante = i.id_estudiante
     SET i.calificacion_final = p_calificacion
   WHERE e.matricula = p_matricula
     AND i.id_grupo  = p_id_grupo;
  -- RN-05: la calificación sólo se registra para una inscripción existente
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'RN-05: no existe inscripción para ese estudiante y grupo.';
  END IF;
END$$

DELIMITER ;
