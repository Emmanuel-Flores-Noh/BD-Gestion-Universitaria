# 9. Evidencias de ejecución

Esta sección muestra los **resultados reales** de ejecutar los cinco scripts SQL, en orden, sobre una base de datos vacía.

- **Motor:** MariaDB 13.1.2 (compatible con MySQL 8).
- **Fecha:** 27/11/2026.
- **Comando:** `sh sql/ejecutar_todo.sh`, que ejecuta los scripts y guarda cada salida completa en `evidencias/`.

| Script | Log completo | Resultado |
|---|---|---|
| `01_ddl.sql` | `01_ddl_salida.txt` | 24 sentencias, sin errores ni advertencias |
| `02_dml.sql` | `02_dml_salida.txt` | 93 registros cargados, sin errores |
| `03_consultas.sql` | `03_consultas_salida.txt` | 10 consultas, sin errores |
| `04_indices_explain.sql` | `04_explain_salida.txt` | 10 planes EXPLAIN, sin errores |
| `05_demo.sql` | `05_demo_salida.txt` | Flujo completo + 13 errores **esperados** |

## 9.1 Creación de la base de datos (`01_ddl.sql`)

Se crearon la base de datos, 8 tablas, 5 índices, 4 triggers, 3 vistas y 2 procedimientos.

#### Extracto del log (primera línea de cada sentencia y su resultado)

```text
DROP DATABASE IF EXISTS gestion_universitaria   Query OK, 11 rows affected
CREATE DATABASE gestion_universitaria           Query OK, 1 row affected
CREATE TABLE carrera                            Query OK, 0 rows affected
CREATE TABLE asignatura                         Query OK, 0 rows affected
CREATE TABLE plan_estudio                       Query OK, 0 rows affected
CREATE TABLE periodo                            Query OK, 0 rows affected
CREATE TABLE profesor                           Query OK, 0 rows affected
CREATE TABLE estudiante                         Query OK, 0 rows affected
CREATE TABLE grupo                              Query OK, 0 rows affected
CREATE TABLE inscripcion                        Query OK, 0 rows affected
CREATE INDEX (x5)                               Query OK, 0 rows affected
CREATE TRIGGER trg_estudiante_bi                Query OK, 0 rows affected
CREATE TRIGGER trg_estudiante_bu                Query OK, 0 rows affected
CREATE TRIGGER trg_inscripcion_bi               Query OK, 0 rows affected
CREATE TRIGGER trg_inscripcion_bu               Query OK, 0 rows affected
CREATE VIEW vw_lista_grupo                      Query OK, 0 rows affected
CREATE VIEW vw_carga_docente                    Query OK, 0 rows affected
CREATE VIEW vw_historial_academico              Query OK, 0 rows affected
CREATE PROCEDURE sp_inscribir                   Query OK, 0 rows affected
CREATE PROCEDURE sp_registrar_calificacion      Query OK, 0 rows affected
```

## 9.2 Carga de datos (`02_dml.sql`)

Resumen que imprime el script al terminar:

| Tabla | Registros |
|---|---|
| carrera | 4 |
| asignatura | 7 |
| plan_estudio | 17 |
| periodo | 2 |
| profesor | 4 |
| estudiante | 12 |
| grupo | 8 |
| inscripcion | 39 |

#### Extracto del log (resultado de cada `INSERT` y `UPDATE`)

```text
INSERT INTO carrera ...       Query OK, 4 rows affected
INSERT INTO asignatura ...    Query OK, 7 rows affected
INSERT INTO plan_estudio ...  Query OK, 17 rows affected
INSERT INTO periodo ...       Query OK, 2 rows affected
INSERT INTO profesor ...      Query OK, 4 rows affected
INSERT INTO estudiante ...    Query OK, 12 rows affected
INSERT INTO grupo ...         Query OK, 8 rows affected
INSERT INTO inscripcion ...   Query OK, 22 rows affected   (2026-1)
INSERT INTO inscripcion ...   Query OK, 17 rows affected   (2026-2)
UPDATE grupo ...              Query OK, 4 rows affected    (cierra 2026-1)
UPDATE estudiante ...         Query OK, 1 row affected     (baja temporal)
```

## 9.3 Consultas obligatorias (`03_consultas.sql`)

Parámetros usados: carrera `ISC`, periodo `2026-2`, grupo `COM101-A` y profesora `D01002`.

### Consulta 1 · Estudiantes de la carrera ISC (básica)

| matricula | estudiante | estatus |
|---|---|---|
| A25000002 | Flores Gómez Miguel | ACTIVO |
| A26000004 | García Ortiz Juan | ACTIVO |
| A26000003 | Mendoza Guzmán Sofía | ACTIVO |
| A25000005 | Ramírez Rodríguez Elena | ACTIVO |
| A25000001 | Salazar Romero Carlos | ACTIVO |
| A25000009 | Sánchez Martínez Patricia | ACTIVO |
| A25000006 | Torres González Juan | BAJA_TEMPORAL |

### Consulta 2 · Asignaturas de ISC (básica)

| semestre | clave | asignatura | creditos | caracter |
|---|---|---|---|---|
| 1 | COM101 | Comunicación Oral y Escrita | 4 | OBLIGATORIA |
| 1 | MAT101 | Cálculo Diferencial | 5 | OBLIGATORIA |
| 1 | PRG101 | Fundamentos de Programación | 5 | OBLIGATORIA |
| 2 | ETI101 | Ética Profesional | 4 | OBLIGATORIA |
| 4 | BDD301 | Bases de Datos | 5 | OBLIGATORIA |
| 5 | ADM101 | Fundamentos de Administración | 4 | OPTATIVA |

### Consulta 3 · Inscritos en COM101-A de 2026-2 (básica)

| matricula | estudiante | estatus |
|---|---|---|
| A25000010 | Gómez Fernández Miguel | INSCRITO |
| A26000011 | Ramírez Navarro Andrea | INSCRITO |
| A25000005 | Ramírez Rodríguez Elena | INSCRITO |
| A25000009 | Sánchez Martínez Patricia | INSCRITO |

### Consulta 4 · Grupos de la profesora D01002 en 2026-2 (intermedia)

Profesora: **Teresa Pérez Sánchez**.

| clave | asignatura | grupo | horario |
|---|---|---|---|
| COM101 | Comunicación Oral y Escrita | A | LU-MI 09:00-11:00 |
| MAT101 | Cálculo Diferencial | A | MA-JU 11:00-13:00 |
| PRG101 | Fundamentos de Programación | A | MA-JU-VI 09:00-11:00 |

### Consulta 5 · Inscritos por grupo en 2026-2 (intermedia)

| clave | grupo | cupo_maximo | inscritos |
|---|---|---|---|
| ETI101 | A | 35 | 5 |
| PRG101 | A | 35 | 4 |
| MAT101 | A | 35 | 4 |
| COM101 | A | 35 | 4 |

### Consulta 6 · Estudiantes sin inscripción en 2026-2 (intermedia, LEFT JOIN)

| matricula | estudiante | estatus |
|---|---|---|
| A26000012 | Morales Flores Rosa | ACTIVO |
| A25000006 | Torres González Juan | BAJA_TEMPORAL |

### Consulta 7 · Promedio por estudiante (avanzada)

| matricula | estudiante | materias | promedio |
|---|---|---|---|
| A25000001 | Salazar Romero Carlos | 3 | 9.00 |
| A25000010 | Gómez Fernández Miguel | 1 | 9.00 |
| A26000004 | García Ortiz Juan | 2 | 9.00 |
| A26000007 | Canché Martínez Iván | 2 | 8.50 |
| A25000009 | Sánchez Martínez Patricia | 2 | 8.25 |
| A25000002 | Flores Gómez Miguel | 3 | 7.67 |
| A25000006 | Torres González Juan | 1 | 7.50 |
| A26000012 | Morales Flores Rosa | 1 | 7.50 |
| A26000008 | García Gutiérrez Raúl | 2 | 6.75 |
| A26000003 | Mendoza Guzmán Sofía | 2 | 6.75 |
| A25000005 | Ramírez Rodríguez Elena | 2 | 6.50 |

### Consulta 8 · Asignaturas con más inscritos (avanzada, RANK)

| clave | asignatura | inscritos | posicion |
|---|---|---|---|
| MAT101 | Cálculo Diferencial | 11 | 1 |
| COM101 | Comunicación Oral y Escrita | 10 | 2 |
| PRG101 | Fundamentos de Programación | 8 | 3 |
| ETI101 | Ética Profesional | 5 | 4 |
| ADM101 | Fundamentos de Administración | 4 | 5 |

### Consulta 9 · Profesores con más de dos grupos en 2026-2 (avanzada, HAVING)

| num_empleado | profesor | grupos |
|---|---|---|
| D01002 | Teresa Pérez | 3 |

### Consulta 10 · Aprobación por asignatura en 2026-1 (avanzada)

Solo 2026-1 tiene calificaciones; 2026-2 sigue en curso.

| clave | evaluados | aprobados | reprobados | % aprobación | promedio |
|---|---|---|---|---|---|
| ADM101 | 4 | 3 | 1 | 75.0 | 7.63 |
| COM101 | 6 | 5 | 1 | 83.3 | 8.08 |
| MAT101 | 7 | 6 | 1 | 85.7 | 7.93 |
| PRG101 | 4 | 3 | 1 | 75.0 | 7.75 |

## 9.4 Planes de ejecución (`04_indices_explain.sql`)

Los 10 planes EXPLAIN se analizan en la sección **8.3**. Resumen:

| Caso | Antes (sin índice) | Después (con índice) |
|---|---|---|
| 1 · Consulta 1 | `ALL`, 12 filas + filesort | `ref`, 7 filas, sin filesort |
| 2 · Consulta 4 | `ref`, 4 filas | `ref`, 3 filas (`key_len` 8) |
| 3 · Consulta 10 | `ALL`, 39 filas | `ref`, 7 filas, `Using index` |
| 4 · Grupos de un periodo | `index`, 8 filas | `ref`, 4 filas |
| 5 · Matrícula | — | `const`, 1 fila |
| 6 · Consulta 6 | — | Anti-join con `Not exists` |

## 9.5 Demostración (`05_demo.sql`)

### Parte 1: flujo principal

Se creó el periodo **2027-1** y el grupo **BDD301-A** (profesor D01005, cupo 6), se inscribieron 6 alumnos y se registraron sus calificaciones.

#### Lista del grupo recién inscrito (paso 1.4)

| matricula | estudiante | estatus | calificación |
|---|---|---|---|
| A26000007 | Canché Martínez Iván | INSCRITO | NULL |
| A25000002 | Flores Gómez Miguel | INSCRITO | NULL |
| A26000004 | García Ortiz Juan | INSCRITO | NULL |
| A26000003 | Mendoza Guzmán Sofía | INSCRITO | NULL |
| A25000005 | Ramírez Rodríguez Elena | INSCRITO | NULL |
| A25000001 | Salazar Romero Carlos | INSCRITO | NULL |

#### Acta final (paso 1.6)

El trigger cambió cada inscripción a `CURSADA`.

| matricula | estudiante | estatus | calificación | resultado |
|---|---|---|---|---|
| A26000007 | Canché Martínez Iván | CURSADA | 10.00 | APROBADO |
| A25000002 | Flores Gómez Miguel | CURSADA | 8.00 | APROBADO |
| A26000004 | García Ortiz Juan | CURSADA | 7.00 | APROBADO |
| A26000003 | Mendoza Guzmán Sofía | CURSADA | 6.50 | REPROBADO |
| A25000005 | Ramírez Rodríguez Elena | CURSADA | 5.00 | REPROBADO |
| A25000001 | Salazar Romero Carlos | CURSADA | 9.50 | APROBADO |

#### Reporte de aprobación (paso 1.7)

| evaluados | aprobados | reprobados | % aprobación | promedio |
|---|---|---|---|---|
| 6 | 4 | 2 | 66.7 | 7.67 |

#### Carga docente del profesor D01005 (paso 1.8)

| profesor | periodo | grupos | horas_semana |
|---|---|---|---|
| Raúl Rojas | 2026-1 | 1 | 6 |
| Raúl Rojas | 2027-1 | 1 | 6 |

#### Kárdex de A25000001 (paso 1.9)

Conserva todos los semestres.

| periodo | clave | asignatura | calificación | resultado |
|---|---|---|---|---|
| 2026-1 | PRG101 | Fundamentos de Programación | 10.00 | APROBADA |
| 2026-1 | MAT101 | Cálculo Diferencial | 9.00 | APROBADA |
| 2026-1 | COM101 | Comunicación Oral y Escrita | 8.00 | APROBADA |
| 2026-2 | ETI101 | Ética Profesional | NULL | EN CURSO |
| 2027-1 | BDD301 | Bases de Datos | 9.50 | APROBADA |

### Parte 2: operaciones inválidas

Cada sentencia intenta romper una regla. **Todas fueron rechazadas** por la base de datos:

| # | Se intentó… | Error obtenido |
|---|---|---|
| 2.1 | Inscribir dos veces al mismo alumno en un grupo | 1062 · `uq_inscripcion` |
| 2.2 | Inscribir en un grupo que no existe | 1452 · `fk_inscripcion_grupo` |
| 2.3 | Calificar a alguien que no está inscrito | 1644 · RN-05 |
| 2.4 | Poner calificación de 11 | 4025 · `ck_inscripcion_calif` |
| 2.5 | Inscribir a un 7.º alumno con cupo de 6 | 1644 · RN-08 |
| 2.6 | Inscribir a un alumno con baja temporal | 1644 · RN-06 |
| 2.7 | Registrar a un alumno en una carrera liquidada | 1644 · RN-01 |
| 2.8 | Crear otro grupo "A" de BDD301 en 2027-1 | 1062 · `uq_grupo_oferta` |
| 2.9 | Inscribir en BDD301-B a quien ya está en BDD301-A | 1644 · RN-09 |
| 2.10 | Crear un semestre que termina antes de empezar | 4025 · `ck_periodo_fechas` |
| 2.11 | Borrar a un alumno con historial | 1451 · `fk_inscripcion_estudiante` |
| 2.12 | Borrar a un profesor con grupos | 1451 · `fk_grupo_profesor` |
| 3.3 | Inscribir en un grupo ya cerrado | 1644 · RN-07 |

#### Mensajes exactos del log

```text
2.1   ERROR 1062: Duplicate entry '8-10' for key 'uq_inscripcion'
2.2   ERROR 1452: Cannot add or update a child row: a foreign key
      constraint fails (... CONSTRAINT `fk_inscripcion_grupo` ...)
2.3   ERROR 1644: RN-05: no existe inscripción para ese estudiante y grupo.
2.4   ERROR 4025: CONSTRAINT `ck_inscripcion_calif` failed
      for `inscripcion`
2.5   ERROR 1644: RN-08: el grupo alcanzó su cupo máximo.
2.6   ERROR 1644: RN-06: el estudiante no está ACTIVO.
2.7   ERROR 1644: RN-01: la carrera indicada no está vigente.
2.8   ERROR 1062: Duplicate entry '6-3-A' for key 'uq_grupo_oferta'
2.9   ERROR 1644: RN-09: ya inscrito en otro grupo de esa asignatura en
      el periodo.
2.10  ERROR 4025: CONSTRAINT `ck_periodo_fechas` failed
      for `periodo`
2.11  ERROR 1451: Cannot delete or update a parent row: a foreign key
      constraint fails (... CONSTRAINT `fk_inscripcion_estudiante` ...)
2.12  ERROR 1451: Cannot delete or update a parent row: a foreign key
      constraint fails (... CONSTRAINT `fk_grupo_profesor` ...)
3.3   ERROR 1644: RN-07: el grupo no está ABIERTO para inscripción.
```

En MySQL 8, los errores de `CHECK` aparecen con el código 3819 en lugar de 4025.

### Parte 3: acciones en cascada

**3.1 · `ON DELETE CASCADE`:** al borrar una carrera sin alumnos, su plan de estudios se borró con ella.

| momento | filas en plan_estudio |
|---|---|
| antes | 3 |
| después | 0 |

**3.2 · `ON UPDATE CASCADE`:** al cambiar el número del grupo a 9000, sus 6 inscripciones se actualizaron solas.

| id_grupo | inscripciones |
|---|---|
| 9000 | 6 |
