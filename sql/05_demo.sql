-- =====================================================================
--  PROYECTO INTEGRADOR - EQUIPO 2 · Sistema de Gestión Universitaria
--  Script de DEMOSTRACIÓN FUNCIONAL
--  Requiere 01_ddl.sql y 02_dml.sql recién cargados.
--
--  Ejecutar con la opción --force para que el cliente continúe tras
--  los errores ESPERADOS de la parte 2 (pruebas de integridad):
--     mysql -u root --force -vvv < sql/05_demo.sql
-- =====================================================================
USE gestion_universitaria;

-- =====================================================================
--  PARTE 1. FLUJO PRINCIPAL (criterios de demostración)
-- =====================================================================

-- 1.1 Crear un periodo nuevo
INSERT INTO periodo (clave, descripcion, fecha_inicio, fecha_fin, estatus)
VALUES ('2027-1', 'Enero-Junio 2027', '2027-01-11', '2027-06-04', 'PLANEADO');
SET @id_periodo = LAST_INSERT_ID();

-- 1.2 Crear un grupo: asignar asignatura (Bases de Datos) y profesor
--     Cupo intencionalmente pequeño (6) para demostrar la regla de cupo.
INSERT INTO grupo (clave_grupo, id_asignatura, id_periodo, id_profesor,
                   cupo_maximo, aula, horario)
VALUES ('A',
        (SELECT id_asignatura FROM asignatura WHERE clave = 'BDD301'),
        @id_periodo,
        (SELECT id_profesor FROM profesor WHERE num_empleado = 'D01005'),
        6, 'LAB-2', 'LU-MI 09:00-11:00');
SET @id_grupo = LAST_INSERT_ID();

SELECT g.id_grupo, a.clave, a.nombre AS asignatura, p.clave AS periodo,
       g.clave_grupo, CONCAT_WS(' ', pr.nombre, pr.apellido_paterno) AS profesor,
       g.cupo_maximo, g.estatus
  FROM grupo g
  JOIN asignatura a ON a.id_asignatura = g.id_asignatura
  JOIN periodo    p ON p.id_periodo    = g.id_periodo
  JOIN profesor  pr ON pr.id_profesor  = g.id_profesor
 WHERE g.id_grupo = @id_grupo;

-- 1.3 Inscribir varios estudiantes (procedimiento sp_inscribir)
CALL sp_inscribir('A25000001', @id_grupo);
CALL sp_inscribir('A25000002', @id_grupo);
CALL sp_inscribir('A26000003', @id_grupo);
CALL sp_inscribir('A26000004', @id_grupo);
CALL sp_inscribir('A25000005', @id_grupo);
CALL sp_inscribir('A26000007', @id_grupo);

-- 1.4 Lista del grupo (vista vw_lista_grupo)
SELECT matricula, estudiante, estatus_inscripcion, calificacion_final
  FROM vw_lista_grupo
 WHERE id_grupo = @id_grupo
 ORDER BY estudiante;

-- 1.5 Registrar calificaciones finales (procedimiento + trigger que
--     fecha la calificación y cambia el estatus a CURSADA)
CALL sp_registrar_calificacion('A25000001', @id_grupo, 9.5);
CALL sp_registrar_calificacion('A25000002', @id_grupo, 8.0);
CALL sp_registrar_calificacion('A26000003', @id_grupo, 6.5);
CALL sp_registrar_calificacion('A26000004', @id_grupo, 7.0);
CALL sp_registrar_calificacion('A25000005', @id_grupo, 5.0);
CALL sp_registrar_calificacion('A26000007', @id_grupo, 10.0);

-- 1.6 Lista con calificaciones (acta final)
SELECT i.id_inscripcion, e.matricula,
       CONCAT_WS(' ', e.apellido_paterno, e.apellido_materno, e.nombre) AS estudiante,
       i.estatus, i.calificacion_final, i.fecha_calificacion,
       IF(i.calificacion_final >= 7, 'APROBADO', 'REPROBADO') AS resultado
  FROM inscripcion i
  JOIN estudiante e ON e.id_estudiante = i.id_estudiante
 WHERE i.id_grupo = @id_grupo
 ORDER BY e.apellido_paterno;

-- 1.7 Reporte de aprobación del grupo / asignatura en el nuevo periodo
SELECT p.clave AS periodo, a.clave, a.nombre AS asignatura,
       COUNT(i.calificacion_final)                AS evaluados,
       SUM(i.calificacion_final >= 7)             AS aprobados,
       SUM(i.calificacion_final <  7)             AS reprobados,
       ROUND(100 * SUM(i.calificacion_final >= 7)
             / NULLIF(COUNT(i.calificacion_final), 0), 1) AS pct_aprobacion,
       ROUND(AVG(i.calificacion_final), 2)        AS promedio
  FROM periodo p
  JOIN grupo g       ON g.id_periodo    = p.id_periodo
  JOIN asignatura a  ON a.id_asignatura = g.id_asignatura
  JOIN inscripcion i ON i.id_grupo      = g.id_grupo
 WHERE p.id_periodo = @id_periodo
 GROUP BY p.clave, a.clave, a.nombre;

-- 1.8 Carga docente del profesor asignado (vista)
SELECT * FROM vw_carga_docente
 WHERE num_empleado = 'D01005'
 ORDER BY periodo;

-- 1.9 Historial académico (kárdex) de un estudiante: conserva todos
--     los periodos cursados
SELECT periodo, clave_asignatura, asignatura, calificacion_final, resultado
  FROM vw_historial_academico
 WHERE matricula = 'A25000001'
 ORDER BY periodo, clave_asignatura;

-- =====================================================================
--  PARTE 2. PRUEBAS DE INTEGRIDAD (cada sentencia DEBE FALLAR)
-- =====================================================================

-- 2.1 [UNIQUE uq_inscripcion · RN-04] Inscribir dos veces al mismo grupo.
--     Se abre un grupo B de la misma asignatura (válido), se inscribe a
--     un estudiante (válido) y se repite la inscripción.
--     Esperado: ERROR 1062 Duplicate entry ... for key 'uq_inscripcion'
INSERT INTO grupo (clave_grupo, id_asignatura, id_periodo, id_profesor, cupo_maximo)
VALUES ('B', (SELECT id_asignatura FROM asignatura WHERE clave = 'BDD301'),
        @id_periodo, 3, 30);
SET @id_grupo_b = LAST_INSERT_ID();
CALL sp_inscribir('A26000008', @id_grupo_b);       -- válido
INSERT INTO inscripcion (id_estudiante, id_grupo, fecha_inscripcion)
VALUES ((SELECT id_estudiante FROM estudiante WHERE matricula = 'A26000008'),
        @id_grupo_b, CURRENT_DATE);                 -- duplicado: falla

-- 2.2 [FK fk_inscripcion_grupo] Inscribir en un grupo inexistente
--     Esperado: ERROR 1452 Cannot add or update a child row
INSERT INTO inscripcion (id_estudiante, id_grupo, fecha_inscripcion)
VALUES (8, 99999, CURRENT_DATE);

-- 2.3 [RN-05] Calificar una inscripción que no existe
--     Esperado: ERROR 1644 RN-05
CALL sp_registrar_calificacion('A26000008', @id_grupo, 9.0);

-- 2.4 [CHECK ck_inscripcion_calif] Calificación fuera de rango 0-10
--     Esperado: ERROR 4025 (MariaDB) / 3819 (MySQL) Check constraint
UPDATE inscripcion
   SET calificacion_final = 11
 WHERE id_grupo = @id_grupo AND id_estudiante = 1;

-- 2.5 [RN-08 cupo] El grupo tiene cupo 6 y ya hay 6 inscritos
--     Esperado: ERROR 1644 RN-08
CALL sp_inscribir('A25000009', @id_grupo);

-- 2.6 [RN-06] Inscribir a un estudiante en BAJA_TEMPORAL
--     Esperado: ERROR 1644 RN-06
CALL sp_inscribir('A25000006', @id_grupo);

-- 2.7 [RN-01] Registrar un estudiante en una carrera LIQUIDADA
--     Esperado: ERROR 1644 RN-01
INSERT INTO estudiante (matricula, nombre, apellido_paterno, curp,
                        fecha_nacimiento, correo, fecha_ingreso, id_carrera)
VALUES ('A27000999', 'Prueba', 'Liquidada', 'PRLX080101HYNXXX01',
        '2008-01-01', 'a27000999@alumnos.uni.edu.mx', '2027-01-11',
        (SELECT id_carrera FROM carrera WHERE clave = 'LIN'));

-- 2.8 [UNIQUE uq_grupo_oferta] Segundo grupo 'A' de la misma asignatura
--     en el mismo periodo. Esperado: ERROR 1062
INSERT INTO grupo (clave_grupo, id_asignatura, id_periodo, id_profesor)
VALUES ('A', (SELECT id_asignatura FROM asignatura WHERE clave = 'BDD301'),
        @id_periodo, 3);

-- 2.9 [RN-09] Inscribirse en otro grupo (B) de la MISMA asignatura en el
--     mismo periodo (A25000001 ya está en el grupo A).
--     Esperado: ERROR 1644 RN-09
CALL sp_inscribir('A25000001', @id_grupo_b);

-- 2.10 [CHECK ck_periodo_fechas] Periodo que termina antes de empezar
--      Esperado: ERROR 4025 / 3819
INSERT INTO periodo (clave, descripcion, fecha_inicio, fecha_fin)
VALUES ('2027-2', 'Periodo inválido', '2027-12-01', '2027-08-01');

-- 2.11 [ON DELETE RESTRICT] Borrar un estudiante con historial académico
--      Esperado: ERROR 1451 Cannot delete or update a parent row
DELETE FROM estudiante WHERE matricula = 'A25000001';

-- 2.12 [ON DELETE RESTRICT] Borrar un profesor que tiene grupos
--      Esperado: ERROR 1451
DELETE FROM profesor WHERE num_empleado = 'D01005';

-- =====================================================================
--  PARTE 3. ACCIONES REFERENCIALES QUE SÍ PROCEDEN
-- =====================================================================

-- 3.1 [ON DELETE CASCADE] Al eliminar una carrera SIN estudiantes, su
--     plan de estudios se elimina en cascada.
INSERT INTO carrera (clave, nombre, nivel, duracion_semestres, creditos_totales, fecha_creacion)
VALUES ('TMP', 'Carrera temporal de prueba', 'LICENCIATURA', 8, 200, CURRENT_DATE);
SET @id_tmp = LAST_INSERT_ID();
INSERT INTO plan_estudio (id_carrera, id_asignatura, semestre)
VALUES (@id_tmp, 1, 1), (@id_tmp, 5, 1), (@id_tmp, 6, 2);

SELECT 'antes de borrar' AS momento, COUNT(*) AS filas_plan
  FROM plan_estudio WHERE id_carrera = @id_tmp;
DELETE FROM carrera WHERE id_carrera = @id_tmp;
SELECT 'después de borrar' AS momento, COUNT(*) AS filas_plan
  FROM plan_estudio WHERE id_carrera = @id_tmp;

-- 3.2 [ON UPDATE CASCADE] Cambiar la PK de un grupo propaga el cambio a
--     sus inscripciones (no quedan huérfanas).
SELECT 'antes' AS momento, id_grupo, COUNT(*) AS inscripciones
  FROM inscripcion WHERE id_grupo = @id_grupo GROUP BY id_grupo;
UPDATE grupo SET id_grupo = 9000 WHERE id_grupo = @id_grupo;
SET @id_grupo = 9000;
SELECT 'después' AS momento, id_grupo, COUNT(*) AS inscripciones
  FROM inscripcion WHERE id_grupo = @id_grupo GROUP BY id_grupo;

-- 3.3 Cierre del grupo demostrado: después del cierre ya no se admiten
--     inscripciones (RN-07). Esperado en la segunda sentencia: ERROR 1644
UPDATE grupo SET estatus = 'CERRADO' WHERE id_grupo = @id_grupo;
CALL sp_inscribir('A26000008', @id_grupo);
