-- =====================================================
-- Equipo 2 · Sistema de Gestión Universitaria
-- 05_demo.sql: demostración funcional
-- Ejecutar con --force: la parte 2 provoca errores a propósito.
-- =====================================================
USE gestion_universitaria;

-- ================ PARTE 1: flujo principal ================

-- 1.1 Crear un periodo
INSERT INTO periodo (clave, descripcion, fecha_inicio, fecha_fin)
VALUES ('2027-1', 'Enero-Junio 2027', '2027-01-11', '2027-06-04');
SET @periodo = LAST_INSERT_ID();

-- 1.2 Crear un grupo de Bases de Datos con el profesor D01005 (cupo 6)
SET @bdd   = (SELECT id_asignatura FROM asignatura WHERE clave = 'BDD301');
SET @rojas = (SELECT id_profesor FROM profesor WHERE num_empleado = 'D01005');

INSERT INTO grupo (clave_grupo, id_asignatura, id_periodo, id_profesor, cupo_maximo, aula, horario)
VALUES ('A', @bdd, @periodo, @rojas, 6, 'LAB-2', 'LU-MI 09:00-11:00');
SET @grupo = LAST_INSERT_ID();

-- 1.3 Inscribir 6 estudiantes
CALL sp_inscribir('A25000001', @grupo);
CALL sp_inscribir('A25000002', @grupo);
CALL sp_inscribir('A26000003', @grupo);
CALL sp_inscribir('A26000004', @grupo);
CALL sp_inscribir('A25000005', @grupo);
CALL sp_inscribir('A26000007', @grupo);

-- 1.4 Lista del grupo
SELECT matricula, estudiante, estatus_inscripcion, calificacion_final
  FROM vw_lista_grupo
 WHERE id_grupo = @grupo
 ORDER BY estudiante;

-- 1.5 Registrar calificaciones (el trigger pone CURSADA y la fecha)
CALL sp_registrar_calificacion('A25000001', @grupo, 9.5);
CALL sp_registrar_calificacion('A25000002', @grupo, 8.0);
CALL sp_registrar_calificacion('A26000003', @grupo, 6.5);
CALL sp_registrar_calificacion('A26000004', @grupo, 7.0);
CALL sp_registrar_calificacion('A25000005', @grupo, 5.0);
CALL sp_registrar_calificacion('A26000007', @grupo, 10.0);

-- 1.6 Acta final
SELECT matricula, estudiante, estatus_inscripcion, calificacion_final,
       IF(calificacion_final >= 7, 'APROBADO', 'REPROBADO') AS resultado
  FROM vw_lista_grupo
 WHERE id_grupo = @grupo
 ORDER BY estudiante;

-- 1.7 Reporte de aprobación
SELECT COUNT(*)                       AS evaluados,
       SUM(calificacion_final >= 7)   AS aprobados,
       SUM(calificacion_final <  7)   AS reprobados,
       ROUND(100 * SUM(calificacion_final >= 7) / COUNT(*), 1) AS pct_aprobacion,
       ROUND(AVG(calificacion_final), 2) AS promedio
  FROM inscripcion
 WHERE id_grupo = @grupo;

-- 1.8 Carga docente del profesor
SELECT * FROM vw_carga_docente WHERE num_empleado = 'D01005';

-- 1.9 Kárdex de un estudiante (historial completo)
SELECT periodo, clave_asignatura, asignatura, calificacion_final, resultado
  FROM vw_historial_academico
 WHERE matricula = 'A25000001'
 ORDER BY periodo;

-- ================ PARTE 2: estas sentencias DEBEN fallar ================

-- Grupo B con lugares, para las pruebas 2.1 y 2.9
INSERT INTO grupo (clave_grupo, id_asignatura, id_periodo, id_profesor)
VALUES ('B', @bdd, @periodo, @rojas);
SET @grupo_b = LAST_INSERT_ID();
CALL sp_inscribir('A26000008', @grupo_b);

-- 2.1 Inscribir dos veces al mismo grupo -> 1062 (uq_inscripcion)
INSERT INTO inscripcion (id_estudiante, id_grupo, fecha_inscripcion)
VALUES ((SELECT id_estudiante FROM estudiante WHERE matricula = 'A26000008'), @grupo_b, CURRENT_DATE);

-- 2.2 Grupo inexistente -> 1452 (FK)
INSERT INTO inscripcion (id_estudiante, id_grupo, fecha_inscripcion)
VALUES (1, 99999, CURRENT_DATE);

-- 2.3 Calificar a alguien no inscrito -> RN-05
CALL sp_registrar_calificacion('A26000008', @grupo, 9.0);

-- 2.4 Calificación fuera de rango -> CHECK ck_inscripcion_calif
CALL sp_registrar_calificacion('A25000001', @grupo, 11);

-- 2.5 Grupo lleno (cupo 6) -> RN-08
CALL sp_inscribir('A25000009', @grupo);

-- 2.6 Estudiante en BAJA_TEMPORAL -> RN-06
CALL sp_inscribir('A25000006', @grupo);

-- 2.7 Estudiante en carrera LIQUIDADA -> RN-01
INSERT INTO estudiante (matricula, nombre, apellido_paterno, curp, fecha_nacimiento, correo, fecha_ingreso, id_carrera)
VALUES ('A27000999', 'Prueba', 'Liquidada', 'PRLX080101HYNXXX01', '2008-01-01',
        'a27000999@alumnos.uni.edu.mx', '2027-01-11', (SELECT id_carrera FROM carrera WHERE clave = 'LIN'));

-- 2.8 Otro grupo 'A' de la misma materia y periodo -> 1062 (uq_grupo_oferta)
INSERT INTO grupo (clave_grupo, id_asignatura, id_periodo, id_profesor)
VALUES ('A', @bdd, @periodo, @rojas);

-- 2.9 A25000001 ya está en el grupo A; inscribirlo en el B -> RN-09
CALL sp_inscribir('A25000001', @grupo_b);

-- 2.10 Periodo que termina antes de empezar -> CHECK ck_periodo_fechas
INSERT INTO periodo (clave, descripcion, fecha_inicio, fecha_fin)
VALUES ('2027-2', 'Periodo inválido', '2027-12-01', '2027-08-01');

-- 2.11 Borrar estudiante con historial -> 1451 (RESTRICT)
DELETE FROM estudiante WHERE matricula = 'A25000001';

-- 2.12 Borrar profesor con grupos -> 1451 (RESTRICT)
DELETE FROM profesor WHERE num_empleado = 'D01005';

-- ================ PARTE 3: acciones en cascada ================

-- 3.1 ON DELETE CASCADE: al borrar una carrera sin alumnos se borra su plan
INSERT INTO carrera (clave, nombre, duracion_semestres, creditos_totales, fecha_creacion)
VALUES ('TMP', 'Carrera temporal', 8, 200, CURRENT_DATE);
SET @tmp = LAST_INSERT_ID();
INSERT INTO plan_estudio (id_carrera, id_asignatura, semestre) VALUES (@tmp, 1, 1), (@tmp, 2, 1), (@tmp, 3, 2);

SELECT 'antes' AS momento, COUNT(*) AS filas_plan FROM plan_estudio WHERE id_carrera = @tmp;
DELETE FROM carrera WHERE id_carrera = @tmp;
SELECT 'después' AS momento, COUNT(*) AS filas_plan FROM plan_estudio WHERE id_carrera = @tmp;

-- 3.2 ON UPDATE CASCADE: cambiar el id del grupo actualiza sus inscripciones
UPDATE grupo SET id_grupo = 9000 WHERE id_grupo = @grupo;
SELECT id_grupo, COUNT(*) AS inscripciones FROM inscripcion WHERE id_grupo = 9000 GROUP BY id_grupo;

-- 3.3 Grupo cerrado: ya no acepta inscripciones -> RN-07
UPDATE grupo SET estatus = 'CERRADO' WHERE id_grupo = 9000;
CALL sp_inscribir('A26000008', 9000);
