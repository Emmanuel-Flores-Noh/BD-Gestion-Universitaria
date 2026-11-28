-- =====================================================
-- Equipo 2 · Sistema de Gestión Universitaria
-- 02_dml.sql: datos de prueba (ficticios)
-- =====================================================
USE gestion_universitaria;
SET NAMES utf8mb4;

INSERT INTO carrera (id_carrera, clave, nombre, nivel, duracion_semestres, creditos_totales, estatus, fecha_creacion) VALUES
  (1, 'ISC', 'Ingeniería en Sistemas Computacionales',     'INGENIERIA',   9, 260, 'VIGENTE',   '2005-08-01'),
  (2, 'IIN', 'Ingeniería Industrial',                      'INGENIERIA',   9, 250, 'VIGENTE',   '2003-08-01'),
  (3, 'LAE', 'Licenciatura en Administración de Empresas', 'LICENCIATURA', 8, 230, 'VIGENTE',   '2001-08-01'),
  (4, 'LIN', 'Licenciatura en Informática (plan 1998)',    'LICENCIATURA', 8, 220, 'LIQUIDADA', '1998-08-01');

INSERT INTO asignatura (id_asignatura, clave, nombre, creditos, horas_teoria, horas_practica, estatus) VALUES
  (1, 'MAT101', 'Cálculo Diferencial',            5, 4, 1, 'ACTIVA'),
  (2, 'COM101', 'Comunicación Oral y Escrita',    4, 2, 2, 'ACTIVA'),
  (3, 'ETI101', 'Ética Profesional',              4, 3, 1, 'ACTIVA'),
  (4, 'PRG101', 'Fundamentos de Programación',    5, 2, 4, 'ACTIVA'),
  (5, 'ADM101', 'Fundamentos de Administración',  4, 3, 1, 'ACTIVA'),
  (6, 'BDD301', 'Bases de Datos',                 5, 2, 4, 'ACTIVA'),
  (7, 'INF101', 'Informática Básica (plan 1998)', 4, 2, 2, 'INACTIVA');

-- Las materias comunes (MAT101, COM101, ETI101) están en varias carreras
INSERT INTO plan_estudio (id_carrera, id_asignatura, semestre, caracter) VALUES
  (1, 1, 1, 'OBLIGATORIA'), (1, 2, 1, 'OBLIGATORIA'), (1, 4, 1, 'OBLIGATORIA'),
  (1, 3, 2, 'OBLIGATORIA'), (1, 6, 4, 'OBLIGATORIA'), (1, 5, 5, 'OPTATIVA'),
  (2, 1, 1, 'OBLIGATORIA'), (2, 2, 1, 'OBLIGATORIA'), (2, 4, 2, 'OBLIGATORIA'),
  (2, 3, 2, 'OBLIGATORIA'), (2, 5, 4, 'OBLIGATORIA'),
  (3, 5, 1, 'OBLIGATORIA'), (3, 2, 1, 'OBLIGATORIA'), (3, 1, 1, 'OBLIGATORIA'),
  (3, 3, 2, 'OBLIGATORIA'),
  (4, 7, 1, 'OBLIGATORIA'), (4, 2, 1, 'OBLIGATORIA');

INSERT INTO periodo (id_periodo, clave, descripcion, fecha_inicio, fecha_fin, estatus) VALUES
  (1, '2026-1', 'Enero-Junio 2026',      '2026-01-12', '2026-06-05', 'CERRADO'),
  (2, '2026-2', 'Agosto-Diciembre 2026', '2026-08-10', '2026-12-11', 'EN_CURSO');

INSERT INTO profesor (id_profesor, num_empleado, nombre, apellido_paterno, apellido_materno, rfc, correo, grado_academico, tipo_contrato, fecha_contratacion) VALUES
  (1, 'D01001', 'Jorge',  'Mendoza',  'Castro',  'MECJ811128385', 'jorge.mendoza@docentes.uni.edu.mx',   'MAESTRIA',  'TIEMPO_COMPLETO', '2011-01-01'),
  (2, 'D01002', 'Teresa', 'Pérez',    'Sánchez', 'PEST740215XP2', 'teresa.perez@docentes.uni.edu.mx',    'MAESTRIA',  'ASIGNATURA',      '2012-08-01'),
  (3, 'D01003', 'Arturo', 'Castillo', 'Castro',  'CACA850224VV6', 'arturo.castillo@docentes.uni.edu.mx', 'DOCTORADO', 'TIEMPO_COMPLETO', '2010-08-01'),
  (4, 'D01005', 'Raúl',   'Rojas',    'Medina',  'ROMR810926JDG', 'raul.rojas@docentes.uni.edu.mx',      'MAESTRIA',  'TIEMPO_COMPLETO', '2019-08-01');

INSERT INTO estudiante (id_estudiante, matricula, nombre, apellido_paterno, apellido_materno, curp, fecha_nacimiento, correo, telefono, fecha_ingreso, id_carrera) VALUES
  (1,  'A25000001', 'Carlos',   'Salazar', 'Romero',    'SARC070421HYNBGW08', '2007-04-21', 'a25000001@alumnos.uni.edu.mx', '9992080737', '2025-08-11', 1),
  (2,  'A25000002', 'Miguel',   'Flores',  'Gómez',     'FLGM060514HYNHLTA6', '2006-05-14', 'a25000002@alumnos.uni.edu.mx', '9998616425', '2025-08-11', 1),
  (3,  'A26000003', 'Sofía',    'Mendoza', 'Guzmán',    'MEGS070804MYNDTNA8', '2007-08-04', 'a26000003@alumnos.uni.edu.mx', '9998841330', '2026-01-12', 1),
  (4,  'A26000004', 'Juan',     'García',  'Ortiz',     'GAOJ080618HYNZJZA9', '2008-06-18', 'a26000004@alumnos.uni.edu.mx', '9999831948', '2026-01-12', 1),
  (5,  'A25000005', 'Elena',    'Ramírez', 'Rodríguez', 'RARE060214MYNNLZ04', '2006-02-14', 'a25000005@alumnos.uni.edu.mx', '9992105218', '2025-08-11', 1),
  (6,  'A25000006', 'Juan',     'Torres',  'González',  'TOGJ070728HYNMFFA5', '2007-07-28', 'a25000006@alumnos.uni.edu.mx', '9994600130', '2025-08-11', 1),
  (7,  'A26000007', 'Iván',     'Canché',  'Martínez',  'CAMI070620HYNLRMA0', '2007-06-20', 'a26000007@alumnos.uni.edu.mx', '9993976158', '2026-01-12', 2),
  (8,  'A26000008', 'Raúl',     'García',  'Gutiérrez', 'GAGR060610HYNNJX01', '2006-06-10', 'a26000008@alumnos.uni.edu.mx', '9991465908', '2026-01-12', 2),
  (9,  'A25000009', 'Patricia', 'Sánchez', 'Martínez',  'SAMP070912MYNSRR06', '2007-09-12', 'a25000009@alumnos.uni.edu.mx', '9999406925', '2025-08-11', 1),
  (10, 'A25000010', 'Miguel',   'Gómez',   'Fernández', 'GOFM071123HYNBLXA6', '2007-11-23', 'a25000010@alumnos.uni.edu.mx', '9998864230', '2025-08-11', 3),
  (11, 'A26000011', 'Andrea',   'Ramírez', 'Navarro',   'RANA080318MYNBKV03', '2008-03-18', 'a26000011@alumnos.uni.edu.mx', '9990845850', '2026-08-10', 2),
  (12, 'A26000012', 'Rosa',     'Morales', 'Flores',    'MOFR070518MYNVSP08', '2007-05-18', 'a26000012@alumnos.uni.edu.mx', '9994526309', '2026-01-12', 3);

-- Grupos 1-4: 2026-1 · Grupos 5-8: 2026-2 (la profesora D01002 tiene 3 grupos)
INSERT INTO grupo (id_grupo, clave_grupo, id_asignatura, id_periodo, id_profesor, cupo_maximo, aula, horario) VALUES
  (1, 'A', 1, 1, 1, 35, 'E-309', 'LU-MI-VI 07:00-09:00'),
  (2, 'A', 2, 1, 2, 35, 'A-202', 'MA-JU 09:00-11:00'),
  (3, 'A', 4, 1, 4, 35, 'LAB-1', 'LU-MI 11:00-13:00'),
  (4, 'A', 5, 1, 3, 35, 'C-209', 'MA-JU 07:00-09:00'),
  (5, 'A', 3, 2, 3, 35, 'B-101', 'LU-MI 07:00-09:00'),
  (6, 'A', 2, 2, 2, 35, 'A-202', 'LU-MI 09:00-11:00'),
  (7, 'A', 1, 2, 2, 35, 'E-309', 'MA-JU 11:00-13:00'),
  (8, 'A', 4, 2, 2, 35, 'LAB-1', 'MA-JU-VI 09:00-11:00');

-- 2026-1: inscripciones ya calificadas (incluye una baja)
INSERT INTO inscripcion (id_estudiante, id_grupo, fecha_inscripcion, estatus, calificacion_final, fecha_calificacion) VALUES
  (1, 1, '2026-01-08', 'CURSADA',  9.0, '2026-06-01'),
  (2, 1, '2026-01-08', 'CURSADA',  8.5, '2026-06-01'),
  (3, 1, '2026-01-08', 'CURSADA',  7.0, '2026-06-01'),
  (4, 1, '2026-01-08', 'CURSADA',  9.5, '2026-06-01'),
  (5, 1, '2026-01-08', 'CURSADA',  6.0, '2026-06-01'),
  (6, 1, '2026-01-08', 'CURSADA',  7.5, '2026-06-01'),
  (9, 1, '2026-01-08', 'CURSADA',  8.0, '2026-06-01'),
  (1, 2, '2026-01-08', 'CURSADA',  8.0, '2026-06-01'),
  (2, 2, '2026-01-08', 'CURSADA',  9.0, '2026-06-01'),
  (3, 2, '2026-01-08', 'CURSADA',  6.5, '2026-06-01'),
  (4, 2, '2026-01-08', 'CURSADA',  8.5, '2026-06-01'),
  (7, 2, '2026-01-08', 'CURSADA',  9.0, '2026-06-01'),
  (8, 2, '2026-01-08', 'CURSADA',  7.5, '2026-06-01'),
  (1, 3, '2026-01-08', 'CURSADA', 10.0, '2026-06-01'),
  (2, 3, '2026-01-08', 'CURSADA',  5.5, '2026-06-01'),
  (5, 3, '2026-01-08', 'CURSADA',  7.0, '2026-06-01'),
  (9, 3, '2026-01-08', 'CURSADA',  8.5, '2026-06-01'),
  (6, 3, '2026-01-08', 'BAJA',    NULL, NULL),
  (7, 4, '2026-01-08', 'CURSADA',  8.0, '2026-06-01'),
  (8, 4, '2026-01-08', 'CURSADA',  6.0, '2026-06-01'),
  (10, 4, '2026-01-08', 'CURSADA', 9.0, '2026-06-01'),
  (12, 4, '2026-01-08', 'CURSADA', 7.5, '2026-06-01');

-- 2026-2: inscripciones en curso (A25000002 recursa PRG101)
INSERT INTO inscripcion (id_estudiante, id_grupo, fecha_inscripcion) VALUES
  (1, 5, '2026-08-05'), (2, 5, '2026-08-05'), (3, 5, '2026-08-05'), (4, 5, '2026-08-05'), (5, 5, '2026-08-05'),
  (5, 6, '2026-08-05'), (9, 6, '2026-08-05'), (10, 6, '2026-08-05'), (11, 6, '2026-08-05'),
  (7, 7, '2026-08-05'), (8, 7, '2026-08-05'), (10, 7, '2026-08-05'), (11, 7, '2026-08-05'),
  (2, 8, '2026-08-05'), (3, 8, '2026-08-05'), (7, 8, '2026-08-05'), (8, 8, '2026-08-05');

-- Se cierran los grupos de 2026-1 y se da de baja a un alumno
-- (se hace al final porque los triggers no dejan inscribir en esos casos)
UPDATE grupo SET estatus = 'CERRADO' WHERE id_periodo = 1;
UPDATE estudiante SET estatus = 'BAJA_TEMPORAL' WHERE matricula = 'A25000006';

-- Resumen
SELECT 'carrera' AS tabla, COUNT(*) AS registros FROM carrera
UNION ALL SELECT 'asignatura',   COUNT(*) FROM asignatura
UNION ALL SELECT 'plan_estudio', COUNT(*) FROM plan_estudio
UNION ALL SELECT 'periodo',      COUNT(*) FROM periodo
UNION ALL SELECT 'profesor',     COUNT(*) FROM profesor
UNION ALL SELECT 'estudiante',   COUNT(*) FROM estudiante
UNION ALL SELECT 'grupo',        COUNT(*) FROM grupo
UNION ALL SELECT 'inscripcion',  COUNT(*) FROM inscripcion;
