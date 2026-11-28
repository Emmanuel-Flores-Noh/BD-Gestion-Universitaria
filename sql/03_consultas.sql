-- =====================================================
-- Equipo 2 · Sistema de Gestión Universitaria
-- 03_consultas.sql: las 10 consultas obligatorias
-- =====================================================
USE gestion_universitaria;

-- Parámetros: se pueden cambiar estos datos para probar otras consultas
SET @carrera    = 'ISC';
SET @periodo    = '2026-2';
SET @asignatura = 'COM101';
SET @grupo      = 'A';
SET @profesor   = 'D01002';

-- 1. Estudiantes por carrera
SELECT c.clave AS carrera,
       e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       e.estatus
  FROM estudiante e
  JOIN carrera c ON c.id_carrera = e.id_carrera
 WHERE c.clave = @carrera
 ORDER BY e.apellido_paterno, e.apellido_materno, e.nombre;

-- 2. Asignaturas de una carrera (pasa por plan_estudio, la tabla N:M)
SELECT pe.semestre,
       a.clave,
       a.nombre AS asignatura,
       a.creditos,
       pe.caracter
  FROM plan_estudio pe
  JOIN carrera    c ON c.id_carrera    = pe.id_carrera
  JOIN asignatura a ON a.id_asignatura = pe.id_asignatura
 WHERE c.clave = @carrera
 ORDER BY pe.semestre, a.clave;

-- 3. Estudiantes inscritos en un grupo
SELECT e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       i.estatus
  FROM inscripcion i
  JOIN estudiante e ON e.id_estudiante = i.id_estudiante
  JOIN grupo      g ON g.id_grupo      = i.id_grupo
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
  JOIN periodo    p ON p.id_periodo    = g.id_periodo
 WHERE a.clave = @asignatura
   AND p.clave = @periodo
   AND g.clave_grupo = @grupo
   AND i.estatus <> 'BAJA'
 ORDER BY estudiante;

-- 4. Grupos de un profesor en un periodo
SELECT CONCAT_WS(' ', pr.nombre, pr.apellido_paterno, pr.apellido_materno) AS profesor,
       a.clave,
       a.nombre AS asignatura,
       g.clave_grupo AS grupo,
       g.horario
  FROM grupo g
  JOIN profesor   pr ON pr.id_profesor  = g.id_profesor
  JOIN periodo    p  ON p.id_periodo    = g.id_periodo
  JOIN asignatura a  ON a.id_asignatura = g.id_asignatura
 WHERE pr.num_empleado = @profesor
   AND p.clave = @periodo
 ORDER BY a.clave;

-- 5. Inscritos por grupo
--    LEFT JOIN para incluir grupos con 0 inscritos; el filtro de bajas va en el ON
SELECT a.clave,
       g.clave_grupo AS grupo,
       g.cupo_maximo,
       COUNT(i.id_inscripcion) AS inscritos
  FROM grupo g
  JOIN periodo    p ON p.id_periodo    = g.id_periodo
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
  LEFT JOIN inscripcion i ON i.id_grupo = g.id_grupo AND i.estatus <> 'BAJA'
 WHERE p.clave = @periodo
 GROUP BY g.id_grupo, a.clave, g.clave_grupo, g.cupo_maximo
 ORDER BY inscritos DESC;

-- 6. Estudiantes sin inscripción en el periodo (LEFT JOIN + IS NULL)
SELECT e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       e.estatus
  FROM estudiante e
  JOIN periodo p ON p.clave = @periodo
  LEFT JOIN (inscripcion i JOIN grupo g ON g.id_grupo = i.id_grupo)
         ON i.id_estudiante = e.id_estudiante
        AND g.id_periodo    = p.id_periodo
 WHERE i.id_inscripcion IS NULL
 ORDER BY estudiante;

-- 7. Promedio por estudiante (solo materias calificadas)
SELECT e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       COUNT(i.calificacion_final)         AS materias,
       ROUND(AVG(i.calificacion_final), 2) AS promedio
  FROM estudiante e
  JOIN inscripcion i ON i.id_estudiante = e.id_estudiante
 WHERE i.calificacion_final IS NOT NULL
 GROUP BY e.id_estudiante, e.matricula, estudiante
 ORDER BY promedio DESC;

-- 8. Asignaturas con más inscritos (todos los periodos)
SELECT a.clave,
       a.nombre AS asignatura,
       COUNT(*) AS inscritos,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS posicion
  FROM asignatura a
  JOIN grupo       g ON g.id_asignatura = a.id_asignatura
  JOIN inscripcion i ON i.id_grupo      = g.id_grupo
 WHERE i.estatus <> 'BAJA'
 GROUP BY a.id_asignatura, a.clave, a.nombre
 ORDER BY posicion;

-- 9. Profesores con más de dos grupos en el periodo (HAVING)
SELECT pr.num_empleado,
       CONCAT_WS(' ', pr.nombre, pr.apellido_paterno) AS profesor,
       COUNT(*) AS grupos
  FROM grupo g
  JOIN profesor pr ON pr.id_profesor = g.id_profesor
  JOIN periodo  p  ON p.id_periodo   = g.id_periodo
 WHERE p.clave = @periodo
 GROUP BY pr.id_profesor, pr.num_empleado, profesor
HAVING COUNT(*) > 2;

-- 10. Reporte de aprobación por asignatura y periodo (aprueba con 7)
SELECT p.clave AS periodo,
       a.clave,
       a.nombre AS asignatura,
       COUNT(*)                       AS evaluados,
       SUM(i.calificacion_final >= 7) AS aprobados,
       SUM(i.calificacion_final <  7) AS reprobados,
       ROUND(100 * SUM(i.calificacion_final >= 7) / COUNT(*), 1) AS pct_aprobacion,
       ROUND(AVG(i.calificacion_final), 2) AS promedio
  FROM inscripcion i
  JOIN grupo      g ON g.id_grupo      = i.id_grupo
  JOIN periodo    p ON p.id_periodo    = g.id_periodo
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
 WHERE i.calificacion_final IS NOT NULL
 GROUP BY p.clave, a.clave, a.nombre
 ORDER BY p.clave, a.clave;
