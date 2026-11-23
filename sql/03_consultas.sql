-- =====================================================================
--  PROYECTO INTEGRADOR - EQUIPO 2 · Sistema de Gestión Universitaria
--  Las 10 consultas SQL obligatorias (progresión de dificultad)
--  Requiere 01_ddl.sql y 02_dml.sql
-- ---------------------------------------------------------------------
--  Niveles:
--    BÁSICO      (1-3)  : JOIN simples, filtros y ordenamiento
--    INTERMEDIO  (4-6)  : JOIN múltiples, agregación, LEFT JOIN
--    AVANZADO    (7-10) : agregación condicional, HAVING, funciones de
--                         ventana / subconsultas y reportes
--  Los parámetros se manejan con variables de sesión (@...) para poder
--  reutilizar cada consulta cambiando un solo valor.
-- =====================================================================
USE gestion_universitaria;

SET @carrera    = 'ISC';      -- clave de carrera
SET @periodo    = '2026-2';   -- clave de periodo
SET @asignatura = 'COM101';   -- clave de asignatura
SET @grupo      = 'A';        -- clave de grupo
SET @profesor   = 'D01002';   -- número de empleado

-- =====================================================================
-- CONSULTA 1 (BÁSICO) · Listar estudiantes por carrera
-- ---------------------------------------------------------------------
-- INNER JOIN estudiante -> carrera por la FK id_carrera (Carrera 1:N
-- Estudiante). Se ordena por carrera y apellidos; el índice compuesto
-- idx_estudiante_carrera_nombre (id_carrera, apellido_paterno, ...)
-- permite resolver el filtro y el ORDER BY sin "filesort".
-- =====================================================================
-- 1a. Todas las carreras
SELECT c.clave                     AS carrera,
       e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       e.estatus
  FROM estudiante e
  JOIN carrera    c ON c.id_carrera = e.id_carrera
 ORDER BY c.clave, e.apellido_paterno, e.apellido_materno, e.nombre;

-- 1b. Una carrera concreta
SELECT e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       e.fecha_ingreso,
       e.estatus
  FROM estudiante e
  JOIN carrera    c ON c.id_carrera = e.id_carrera
 WHERE c.clave = @carrera
 ORDER BY e.apellido_paterno, e.apellido_materno, e.nombre;

-- =====================================================================
-- CONSULTA 2 (BÁSICO) · Mostrar asignaturas de una carrera
-- ---------------------------------------------------------------------
-- Recorre la relación N:M Carrera-Asignatura a través de la tabla
-- asociativa plan_estudio. Muestra el semestre y el carácter
-- (obligatoria / optativa), atributos propios de la relación.
-- =====================================================================
SELECT pe.semestre,
       a.clave,
       a.nombre                    AS asignatura,
       a.creditos,
       a.horas_teoria + a.horas_practica AS horas_semana,
       pe.caracter
  FROM carrera      c
  JOIN plan_estudio pe ON pe.id_carrera   = c.id_carrera
  JOIN asignatura   a  ON a.id_asignatura = pe.id_asignatura
 WHERE c.clave = @carrera
 ORDER BY pe.semestre, a.clave;

-- =====================================================================
-- CONSULTA 3 (BÁSICO) · Consultar estudiantes inscritos en un grupo
-- ---------------------------------------------------------------------
-- El grupo se identifica por su clave natural (asignatura, periodo,
-- clave de grupo), que es UNIQUE. Se excluyen las bajas.
-- =====================================================================
SELECT e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       c.clave                     AS carrera,
       i.fecha_inscripcion,
       i.estatus
  FROM grupo       g
  JOIN asignatura  a ON a.id_asignatura = g.id_asignatura
  JOIN periodo     p ON p.id_periodo    = g.id_periodo
  JOIN inscripcion i ON i.id_grupo      = g.id_grupo
  JOIN estudiante  e ON e.id_estudiante = i.id_estudiante
  JOIN carrera     c ON c.id_carrera    = e.id_carrera
 WHERE a.clave = @asignatura
   AND p.clave = @periodo
   AND g.clave_grupo = @grupo
   AND i.estatus <> 'BAJA'
 ORDER BY e.apellido_paterno, e.apellido_materno, e.nombre;

-- =====================================================================
-- CONSULTA 4 (INTERMEDIO) · Listar grupos impartidos por un profesor
--                           en un periodo
-- ---------------------------------------------------------------------
-- JOIN de cuatro tablas. El filtro (id_profesor, id_periodo) se apoya
-- en el índice compuesto idx_grupo_profesor_periodo.
-- =====================================================================
SELECT CONCAT_WS(' ', pr.nombre, pr.apellido_paterno, pr.apellido_materno) AS profesor,
       p.clave                     AS periodo,
       a.clave                     AS clave_asignatura,
       a.nombre                    AS asignatura,
       g.clave_grupo,
       g.horario,
       g.aula,
       g.estatus
  FROM profesor   pr
  JOIN grupo      g ON g.id_profesor   = pr.id_profesor
  JOIN periodo    p ON p.id_periodo    = g.id_periodo
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
 WHERE pr.num_empleado = @profesor
   AND p.clave = @periodo
 ORDER BY a.clave, g.clave_grupo;

-- =====================================================================
-- CONSULTA 5 (INTERMEDIO) · Contar inscritos por grupo
-- ---------------------------------------------------------------------
-- LEFT JOIN para que también aparezcan grupos con 0 inscritos.
-- La condición "estatus <> 'BAJA'" va en el ON (no en el WHERE) para
-- no convertir el LEFT JOIN en INNER JOIN. Se calcula el cupo
-- disponible. El conteo usa el índice cubriente
-- idx_inscripcion_grupo_calif (id_grupo, estatus, calificacion_final).
-- =====================================================================
SELECT a.clave                     AS clave_asignatura,
       a.nombre                    AS asignatura,
       g.clave_grupo,
       g.cupo_maximo,
       COUNT(i.id_inscripcion)     AS inscritos,
       g.cupo_maximo - COUNT(i.id_inscripcion) AS lugares_disponibles
  FROM grupo       g
  JOIN periodo     p ON p.id_periodo    = g.id_periodo
  JOIN asignatura  a ON a.id_asignatura = g.id_asignatura
  LEFT JOIN inscripcion i ON i.id_grupo = g.id_grupo
                         AND i.estatus <> 'BAJA'
 WHERE p.clave = @periodo
 GROUP BY g.id_grupo, a.clave, a.nombre, g.clave_grupo, g.cupo_maximo
 ORDER BY inscritos DESC, a.clave;

-- =====================================================================
-- CONSULTA 6 (INTERMEDIO) · Estudiantes sin inscripción en el periodo
--                           (LEFT JOIN ... IS NULL, "anti-join")
-- ---------------------------------------------------------------------
-- Se une cada estudiante con sus inscripciones DEL PERIODO; el filtro de
-- periodo va dentro del ON de un JOIN anidado (inscripcion+grupo). Los
-- estudiantes sin coincidencia quedan con columnas NULL y se filtran
-- con IS NULL. Sólo se consideran alumnos que ya habían ingresado.
-- =====================================================================
SELECT e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       c.clave                     AS carrera,
       e.estatus
  FROM estudiante e
  JOIN carrera    c  ON c.id_carrera = e.id_carrera
  JOIN periodo    p  ON p.clave      = @periodo
  LEFT JOIN (inscripcion i
             JOIN grupo g ON g.id_grupo = i.id_grupo)
         ON i.id_estudiante = e.id_estudiante
        AND g.id_periodo    = p.id_periodo
 WHERE i.id_inscripcion IS NULL
   AND e.fecha_ingreso <= p.fecha_fin
 ORDER BY c.clave, e.apellido_paterno;

-- =====================================================================
-- CONSULTA 7 (AVANZADO) · Calcular promedio por estudiante
-- ---------------------------------------------------------------------
-- AVG ignora los NULL, así que sólo promedian materias calificadas.
-- Además del promedio simple se calcula el promedio ponderado por
-- créditos y el número de materias aprobadas / reprobadas mediante
-- agregación condicional (SUM de una expresión booleana).
-- Calificación mínima aprobatoria: 7.0 (regla RN-11).
-- =====================================================================
SELECT e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       c.clave                                   AS carrera,
       COUNT(i.calificacion_final)               AS materias_calificadas,
       SUM(i.calificacion_final >= 7)            AS aprobadas,
       SUM(i.calificacion_final <  7)            AS reprobadas,
       ROUND(AVG(i.calificacion_final), 2)       AS promedio,
       ROUND(SUM(i.calificacion_final * a.creditos)
             / SUM(a.creditos), 2)               AS promedio_ponderado
  FROM estudiante  e
  JOIN carrera     c ON c.id_carrera    = e.id_carrera
  JOIN inscripcion i ON i.id_estudiante = e.id_estudiante
  JOIN grupo       g ON g.id_grupo      = i.id_grupo
  JOIN asignatura  a ON a.id_asignatura = g.id_asignatura
 WHERE i.calificacion_final IS NOT NULL
 GROUP BY e.id_estudiante, e.matricula, estudiante, c.clave
 ORDER BY promedio DESC, e.matricula;

-- =====================================================================
-- CONSULTA 8 (AVANZADO) · Asignaturas con mayor número de inscritos
-- ---------------------------------------------------------------------
-- Se agregan las inscripciones (sin bajas) de todos los grupos y
-- periodos de cada asignatura. RANK() (función de ventana) asigna la
-- posición respetando empates; la CTE permite filtrar el "top 5".
-- 8b muestra la alternativa clásica con subconsulta + HAVING para
-- obtener sólo la(s) asignatura(s) con el máximo.
-- =====================================================================
-- 8a. Ranking (MySQL 8+)
WITH inscritos_asignatura AS (
  SELECT a.clave, a.nombre,
         COUNT(DISTINCT g.id_grupo)  AS grupos_ofertados,
         COUNT(i.id_inscripcion)     AS total_inscritos
    FROM asignatura  a
    JOIN grupo       g ON g.id_asignatura = a.id_asignatura
    JOIN inscripcion i ON i.id_grupo      = g.id_grupo
   WHERE i.estatus <> 'BAJA'
   GROUP BY a.id_asignatura, a.clave, a.nombre
)
SELECT *
  FROM (SELECT ia.*, RANK() OVER (ORDER BY total_inscritos DESC) AS posicion
          FROM inscritos_asignatura ia) r
 WHERE posicion <= 5
 ORDER BY posicion, clave;

-- 8b. Sólo la(s) de máximo número de inscritos (subconsulta + HAVING)
SELECT a.clave, a.nombre, COUNT(*) AS total_inscritos
  FROM asignatura  a
  JOIN grupo       g ON g.id_asignatura = a.id_asignatura
  JOIN inscripcion i ON i.id_grupo      = g.id_grupo
 WHERE i.estatus <> 'BAJA'
 GROUP BY a.id_asignatura, a.clave, a.nombre
HAVING COUNT(*) = (SELECT MAX(t.n)
                     FROM (SELECT COUNT(*) AS n
                             FROM inscripcion i2
                             JOIN grupo g2 ON g2.id_grupo = i2.id_grupo
                            WHERE i2.estatus <> 'BAJA'
                            GROUP BY g2.id_asignatura) t);

-- =====================================================================
-- CONSULTA 9 (AVANZADO) · Profesores que imparten más de dos grupos
--                         (HAVING)
-- ---------------------------------------------------------------------
-- WHERE filtra filas ANTES de agrupar (periodo, grupos no cancelados);
-- HAVING filtra GRUPOS de filas DESPUÉS de agregar (COUNT > 2).
-- Se reporta además la carga horaria semanal resultante.
-- =====================================================================
SELECT pr.num_empleado,
       CONCAT_WS(' ', pr.nombre, pr.apellido_paterno, pr.apellido_materno) AS profesor,
       pr.tipo_contrato,
       p.clave                                   AS periodo,
       COUNT(*)                                  AS grupos,
       SUM(a.horas_teoria + a.horas_practica)    AS horas_semana,
       GROUP_CONCAT(CONCAT(a.clave, '-', g.clave_grupo)
                    ORDER BY a.clave SEPARATOR ', ') AS detalle
  FROM profesor   pr
  JOIN grupo      g ON g.id_profesor   = pr.id_profesor
  JOIN periodo    p ON p.id_periodo    = g.id_periodo
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
 WHERE p.clave = @periodo
   AND g.estatus <> 'CANCELADO'
 GROUP BY pr.id_profesor, pr.num_empleado, profesor, pr.tipo_contrato, p.clave
HAVING COUNT(*) > 2
 ORDER BY grupos DESC, horas_semana DESC;

-- =====================================================================
-- CONSULTA 10 (AVANZADO) · Reporte de aprobación por asignatura y periodo
-- ---------------------------------------------------------------------
-- Agregación condicional sobre inscripciones calificadas:
-- aprobados (>= 7), reprobados (< 7), porcentaje de aprobación,
-- promedio, mínima y máxima. NULLIF evita la división entre cero.
-- Sólo cuenta inscripciones con calificación (periodos cerrados o
-- grupos ya evaluados).
-- =====================================================================
SELECT p.clave                                       AS periodo,
       a.clave                                       AS clave_asignatura,
       a.nombre                                      AS asignatura,
       COUNT(DISTINCT g.id_grupo)                    AS grupos,
       COUNT(i.calificacion_final)                   AS evaluados,
       SUM(i.calificacion_final >= 7)                AS aprobados,
       SUM(i.calificacion_final <  7)                AS reprobados,
       ROUND(100 * SUM(i.calificacion_final >= 7)
             / NULLIF(COUNT(i.calificacion_final), 0), 1) AS pct_aprobacion,
       ROUND(AVG(i.calificacion_final), 2)           AS promedio,
       MIN(i.calificacion_final)                     AS minima,
       MAX(i.calificacion_final)                     AS maxima
  FROM periodo     p
  JOIN grupo       g ON g.id_periodo    = p.id_periodo
  JOIN asignatura  a ON a.id_asignatura = g.id_asignatura
  JOIN inscripcion i ON i.id_grupo      = g.id_grupo
 WHERE i.calificacion_final IS NOT NULL
 GROUP BY p.id_periodo, p.clave, a.id_asignatura, a.clave, a.nombre
 ORDER BY p.clave, pct_aprobacion, a.clave;
