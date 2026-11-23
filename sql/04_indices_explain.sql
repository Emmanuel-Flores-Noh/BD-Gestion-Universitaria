-- =====================================================================
--  PROYECTO INTEGRADOR - EQUIPO 2 · Sistema de Gestión Universitaria
--  Índices y optimización: evidencia con EXPLAIN (antes / después)
--  Requiere 01_ddl.sql y 02_dml.sql
-- ---------------------------------------------------------------------
--  Método: cada consulta se ejecuta dos veces con EXPLAIN:
--    (A) "ANTES"  -> con IGNORE INDEX (...) se simula que el índice de
--                    optimización no existe.
--    (B) "DESPUÉS"-> plan normal, el optimizador puede usar el índice.
--  Se usa IGNORE INDEX en lugar de DROP INDEX porque varios índices
--  compuestos también dan soporte a una FK (InnoDB no permite
--  eliminarlos mientras la FK exista).
-- =====================================================================
USE gestion_universitaria;

-- Estadísticas actualizadas para que el optimizador estime bien
ANALYZE TABLE carrera, estudiante, profesor, periodo, asignatura, grupo, inscripcion;

-- ---------------------------------------------------------------------
-- 0. Inventario de índices de la base de datos
-- ---------------------------------------------------------------------
SELECT table_name                         AS tabla,
       index_name                         AS indice,
       GROUP_CONCAT(column_name ORDER BY seq_in_index) AS columnas,
       IF(MAX(non_unique) = 0, 'UNIQUE', 'NO UNIQUE')  AS tipo
  FROM information_schema.statistics
 WHERE table_schema = DATABASE()
 GROUP BY table_name, index_name
 ORDER BY table_name, index_name;

-- =====================================================================
-- CASO 1 · idx_estudiante_carrera_nombre
--          (id_carrera, apellido_paterno, apellido_materno, nombre)
-- Consulta 1b: estudiantes de una carrera ordenados por apellido.
-- =====================================================================
-- (A) ANTES: recorrido completo (type=ALL) + "Using filesort"
EXPLAIN
SELECT e.matricula, e.apellido_paterno, e.apellido_materno, e.nombre
  FROM estudiante e IGNORE INDEX (idx_estudiante_carrera_nombre)
  JOIN carrera c ON c.id_carrera = e.id_carrera
 WHERE c.clave = 'ISC'
 ORDER BY e.apellido_paterno, e.apellido_materno, e.nombre;

-- (B) DESPUÉS: acceso por índice (type=ref) y SIN filesort: las filas
--     ya salen ordenadas por apellidos dentro de la carrera.
EXPLAIN
SELECT e.matricula, e.apellido_paterno, e.apellido_materno, e.nombre
  FROM estudiante e
  JOIN carrera c ON c.id_carrera = e.id_carrera
 WHERE c.clave = 'ISC'
 ORDER BY e.apellido_paterno, e.apellido_materno, e.nombre;

-- =====================================================================
-- CASO 2 · idx_grupo_profesor_periodo (id_profesor, id_periodo)
-- Consulta 4: grupos de un profesor en un periodo.
-- =====================================================================
-- (A) ANTES
EXPLAIN
SELECT a.clave, g.clave_grupo, g.horario
  FROM profesor pr
  JOIN grupo g IGNORE INDEX (idx_grupo_profesor_periodo)
               ON g.id_profesor = pr.id_profesor
  JOIN periodo p    ON p.id_periodo    = g.id_periodo
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
 WHERE pr.num_empleado = 'D01002'
   AND p.clave = '2026-2';

-- (B) DESPUÉS: ref sobre las DOS columnas (key_len = 8, ref = const,const)
EXPLAIN
SELECT a.clave, g.clave_grupo, g.horario
  FROM profesor pr
  JOIN grupo g      ON g.id_profesor   = pr.id_profesor
  JOIN periodo p    ON p.id_periodo    = g.id_periodo
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
 WHERE pr.num_empleado = 'D01002'
   AND p.clave = '2026-2';

-- =====================================================================
-- CASO 3 · idx_inscripcion_grupo_calif (id_grupo, estatus, calificacion_final)
--          ÍNDICE CUBRIENTE
-- Consulta 10: reporte de aprobación. Todas las columnas de inscripcion
-- que usa la consulta están en el índice, por lo que InnoDB no lee la
-- fila de la tabla ("Using index").
-- =====================================================================
-- (A) ANTES
EXPLAIN
SELECT g.id_grupo,
       COUNT(i.calificacion_final)    AS evaluados,
       SUM(i.calificacion_final >= 7) AS aprobados
  FROM grupo g
  JOIN inscripcion i IGNORE INDEX (idx_inscripcion_grupo_calif)
                     ON i.id_grupo = g.id_grupo
 WHERE g.id_periodo = 3
   AND i.calificacion_final IS NOT NULL
 GROUP BY g.id_grupo;

-- (B) DESPUÉS
EXPLAIN
SELECT g.id_grupo,
       COUNT(i.calificacion_final)    AS evaluados,
       SUM(i.calificacion_final >= 7) AS aprobados
  FROM grupo g
  JOIN inscripcion i ON i.id_grupo = g.id_grupo
 WHERE g.id_periodo = 3
   AND i.calificacion_final IS NOT NULL
 GROUP BY g.id_grupo;

-- =====================================================================
-- CASO 4 · idx_grupo_periodo_asignatura (id_periodo, id_asignatura)
-- Oferta de grupos de un periodo (base de las consultas 5, 6 y 10).
-- =====================================================================
-- (A) ANTES: el optimizador debe recorrer TODO el catálogo de
--     asignaturas y, por cada una, buscar sus grupos en el periodo
--     (24 recorridos del índice uq_grupo_oferta).
EXPLAIN
SELECT g.id_grupo, a.clave
  FROM grupo g IGNORE INDEX (idx_grupo_periodo_asignatura)
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
 WHERE g.id_periodo = 4;

-- (B) DESPUÉS: se invierte el orden del JOIN; se leen directamente los
--     grupos del periodo (ref const, "Using index") y luego cada
--     asignatura por PK (eq_ref).
EXPLAIN
SELECT g.id_grupo, a.clave
  FROM grupo g
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
 WHERE g.id_periodo = 4;

-- (C) Observación: en la consulta 5 completa (con GROUP BY id_grupo) y
--     con sólo 75 grupos, el optimizador prefiere recorrer la PK porque
--     ya entrega las filas ordenadas por id_grupo. Es una decisión por
--     COSTO: con miles de grupos cambiaría al índice del periodo.
EXPLAIN
SELECT g.id_grupo, COUNT(i.id_inscripcion) AS inscritos
  FROM grupo g
  LEFT JOIN inscripcion i ON i.id_grupo = g.id_grupo AND i.estatus <> 'BAJA'
 WHERE g.id_periodo = 4
 GROUP BY g.id_grupo;

-- =====================================================================
-- CASO 5 · Índices UNIQUE como índices de búsqueda
-- La búsqueda por matrícula usa uq_estudiante_matricula: type = const
-- (a lo más una fila). El UNIQUE sirve para integridad Y rendimiento.
-- =====================================================================
EXPLAIN
SELECT * FROM estudiante WHERE matricula = 'A26000012';

-- =====================================================================
-- CASO 6 · Anti-join de la consulta 6 (LEFT JOIN ... IS NULL)
-- uq_inscripcion (id_estudiante, id_grupo) permite, por cada estudiante,
-- buscar sus inscripciones por índice (type=ref) en vez de recorrer la
-- tabla inscripcion completa.
-- =====================================================================
EXPLAIN
SELECT e.matricula
  FROM estudiante e
  JOIN periodo p ON p.clave = '2026-2'
  LEFT JOIN (inscripcion i JOIN grupo g ON g.id_grupo = i.id_grupo)
         ON i.id_estudiante = e.id_estudiante
        AND g.id_periodo    = p.id_periodo
 WHERE i.id_inscripcion IS NULL;

-- Alternativa equivalente con NOT EXISTS (el optimizador la convierte
-- en anti-join / semi-join; suele ser igual o más eficiente):
EXPLAIN
SELECT e.matricula
  FROM estudiante e
 WHERE NOT EXISTS (SELECT 1
                     FROM inscripcion i
                     JOIN grupo g ON g.id_grupo = i.id_grupo
                    WHERE i.id_estudiante = e.id_estudiante
                      AND g.id_periodo = (SELECT id_periodo FROM periodo WHERE clave = '2026-2'));
