-- =====================================================
-- Equipo 2 · Sistema de Gestión Universitaria
-- 04_indices_explain.sql: EXPLAIN antes y después
-- "Antes" usa IGNORE INDEX para simular que el índice no existe.
-- =====================================================
USE gestion_universitaria;

ANALYZE TABLE carrera, estudiante, profesor, periodo, asignatura, grupo, inscripcion;

-- Índices de la base de datos
SELECT table_name AS tabla,
       index_name AS indice,
       GROUP_CONCAT(column_name ORDER BY seq_in_index) AS columnas
  FROM information_schema.statistics
 WHERE table_schema = DATABASE()
 GROUP BY table_name, index_name
 ORDER BY table_name, index_name;

-- Caso 1: idx_estudiante_carrera_nombre (consulta 1)
EXPLAIN
SELECT e.matricula, e.apellido_paterno, e.nombre
  FROM estudiante e IGNORE INDEX (idx_estudiante_carrera_nombre)
 WHERE e.id_carrera = 1
 ORDER BY e.apellido_paterno, e.apellido_materno, e.nombre;

EXPLAIN
SELECT e.matricula, e.apellido_paterno, e.nombre
  FROM estudiante e
 WHERE e.id_carrera = 1
 ORDER BY e.apellido_paterno, e.apellido_materno, e.nombre;

-- Caso 2: idx_grupo_profesor_periodo (consulta 4)
EXPLAIN
SELECT g.id_grupo, g.horario
  FROM grupo g IGNORE INDEX (idx_grupo_profesor_periodo)
 WHERE g.id_profesor = 2 AND g.id_periodo = 2;

EXPLAIN
SELECT g.id_grupo, g.horario
  FROM grupo g
 WHERE g.id_profesor = 2 AND g.id_periodo = 2;

-- Caso 3: idx_inscripcion_grupo_calif, índice cubriente (consulta 10)
EXPLAIN
SELECT i.id_grupo, COUNT(*) AS evaluados, SUM(i.calificacion_final >= 7) AS aprobados
  FROM inscripcion i IGNORE INDEX (idx_inscripcion_grupo_calif)
 WHERE i.id_grupo = 1 AND i.calificacion_final IS NOT NULL
 GROUP BY i.id_grupo;

EXPLAIN
SELECT i.id_grupo, COUNT(*) AS evaluados, SUM(i.calificacion_final >= 7) AS aprobados
  FROM inscripcion i
 WHERE i.id_grupo = 1 AND i.calificacion_final IS NOT NULL
 GROUP BY i.id_grupo;

-- Caso 4: idx_grupo_periodo_asignatura (grupos de un periodo)
EXPLAIN
SELECT g.id_grupo, g.id_asignatura
  FROM grupo g IGNORE INDEX (idx_grupo_periodo_asignatura)
 WHERE g.id_periodo = 2;

EXPLAIN
SELECT g.id_grupo, g.id_asignatura
  FROM grupo g
 WHERE g.id_periodo = 2;

-- Caso 5: búsqueda por matrícula con el índice UNIQUE
EXPLAIN
SELECT * FROM estudiante WHERE matricula = 'A26000012';

-- Caso 6: anti-join de la consulta 6 (LEFT JOIN ... IS NULL)
EXPLAIN
SELECT e.matricula
  FROM estudiante e
  JOIN periodo p ON p.clave = '2026-2'
  LEFT JOIN (inscripcion i JOIN grupo g ON g.id_grupo = i.id_grupo)
         ON i.id_estudiante = e.id_estudiante
        AND g.id_periodo    = p.id_periodo
 WHERE i.id_inscripcion IS NULL;
