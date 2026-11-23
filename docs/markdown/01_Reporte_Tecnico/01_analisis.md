# 1. Documento de análisis

**Proyecto integrador · Equipo 2 · Sistema de Gestión Universitaria**

## 1.1 Planteamiento del problema

Una universidad administra su oferta académica por **periodos escolares** (semestres). En cada periodo abre **grupos** de las **asignaturas** de sus **carreras**, asigna un **profesor** responsable a cada grupo e **inscribe estudiantes**, que al terminar el periodo reciben una **calificación final**.

Hoy esa información vive en hojas de cálculo separadas: una por carrera, otra para la carga docente y otra para las actas de calificaciones. Eso provoca:

- **Duplicación e inconsistencia**: el nombre de un profesor o de una asignatura se escribe en cada acta; si cambia, quedan versiones distintas.
- **Pérdida de historial**: al reutilizar la hoja del semestre anterior se sobrescriben las calificaciones pasadas.
- **Reglas que nadie controla**: estudiantes inscritos dos veces en el mismo grupo, grupos con más alumnos que su cupo, calificaciones fuera de escala o capturadas para alumnos que no estaban inscritos.
- **Reportes manuales y lentos**: la carga docente, las listas y los índices de aprobación se arman a mano.

**Objetivo del sistema:** diseñar e implementar una base de datos relacional en MySQL, normalizada hasta 3FN, que registre carreras, asignaturas, periodos, grupos, profesores, estudiantes, inscripciones y calificaciones. Debe **conservar el historial académico completo**, aplicar las reglas de negocio desde el propio motor y responder las consultas operativas y de análisis.

### Alcance acordado

| Incluido | Fuera de alcance (posibles extensiones) |
|---|---|
| Catálogos de carreras, asignaturas, profesores y estudiantes | Pagos, becas y colegiaturas |
| Plan de estudios (asignaturas de cada carrera, semestre y carácter) | Seriación o prerrequisitos entre asignaturas |
| Periodos escolares y grupos ofertados con cupo, aula y horario | Control fino de horarios y choques de aulas |
| Asignación de **un** profesor responsable por grupo | Coordinación de varios profesores por grupo |
| Inscripción de estudiantes a grupos y calificación **final** | Calificaciones parciales por unidad |
| Historial académico (kárdex) por periodo | Historial de cambios de carrera (el estudiante tiene **una** carrera actual) |
| Reportes: listas, carga docente, promedios y aprobación | Usuarios y permisos de la aplicación |

## 1.2 Actores

| Actor | Descripción | Interacción con la BD |
|---|---|---|
| **Control escolar** (administrador) | Departamento que administra el sistema | Registra estudiantes, carreras, asignaturas y periodos; abre y cierra grupos; inscribe estudiantes |
| **Coordinador de carrera** | Responsable académico de una carrera | Define el plan de estudios, propone la oferta de grupos y asigna profesores |
| **Profesor** | Docente responsable de uno o más grupos | Consulta sus listas y registra la calificación final |
| **Estudiante** | Alumno inscrito en una carrera | Se inscribe en grupos (a través de control escolar) y consulta su kárdex y su promedio |
| **Dirección académica** | Autoridad que toma decisiones | Consulta la carga docente, la demanda de asignaturas y los índices de aprobación |

## 1.3 Requerimientos funcionales

| ID | Requerimiento | Actor principal | Objetos de BD que lo cubren |
|---|---|---|---|
| RF-01 | Registrar, consultar y actualizar **estudiantes** asociados a una carrera vigente | Control escolar | `estudiante`, `trg_estudiante_bi/bu` |
| RF-02 | Registrar **profesores** con su grado académico y tipo de contrato | Control escolar | `profesor` |
| RF-03 | Registrar **carreras** y **asignaturas** | Control escolar | `carrera`, `asignatura` |
| RF-04 | Definir el **plan de estudios** de cada carrera | Coordinador | `plan_estudio` |
| RF-05 | Definir **periodos escolares** con fechas y estatus | Control escolar | `periodo` |
| RF-06 | Ofertar **grupos** de una asignatura en un periodo, con cupo, aula y horario | Coordinador | `grupo` |
| RF-07 | **Asignar un profesor** responsable a cada grupo | Coordinador | `grupo.id_profesor` (NOT NULL) |
| RF-08 | **Inscribir** estudiantes en grupos | Control escolar | `inscripcion`, `sp_inscribir`, `trg_inscripcion_bi` |
| RF-09 | Registrar la **calificación final** de una inscripción | Profesor | `sp_registrar_calificacion`, `trg_inscripcion_bu` |
| RF-10 | Consultar la **lista de un grupo** | Profesor / Control escolar | `vw_lista_grupo`, consulta 3 |
| RF-11 | Consultar la **carga docente** por periodo | Dirección / Coordinador | `vw_carga_docente`, consultas 4 y 9 |
| RF-12 | Consultar **resultados académicos**: kárdex, promedios y aprobación | Estudiante / Dirección | `vw_historial_academico`, consultas 7, 8 y 10 |
| RF-13 | Detectar **estudiantes sin inscripción** en un periodo | Control escolar | consulta 6 |

### Requerimientos no funcionales

- **RNF-01 Integridad:** las reglas se aplican en el motor con PK, FK, UNIQUE, CHECK y triggers, no sólo en la aplicación.
- **RNF-02 Historial:** ninguna operación borra inscripciones ni calificaciones; las FK que protegen el historial usan `ON DELETE RESTRICT`.
- **RNF-03 Rendimiento:** las consultas frecuentes se apoyan en índices; esto se comprueba con `EXPLAIN`.
- **RNF-04 Portabilidad:** MySQL 8.0+ con InnoDB y `utf8mb4` (acentos y ñ). Los scripts también se validaron en MariaDB.

## 1.4 Reglas de negocio

| ID | Regla | Cómo se garantiza |
|---|---|---|
| **RN-01** | Cada estudiante está asociado a **una carrera vigente** (alcance acordado: una carrera actual por estudiante) | `estudiante.id_carrera NOT NULL` + FK + triggers `trg_estudiante_bi/bu` que rechazan carreras `LIQUIDADA` |
| **RN-02** | Una asignatura puede ofertarse en **varios grupos y periodos** | FK `grupo.id_asignatura` sin restricción de unicidad sobre la asignatura sola |
| **RN-03** | Cada grupo corresponde a **una asignatura y un periodo** y tiene **un profesor responsable** | `id_asignatura`, `id_periodo` e `id_profesor` son NOT NULL con FK; `UNIQUE (id_asignatura, id_periodo, clave_grupo)` |
| **RN-04** | Un estudiante **no puede inscribirse dos veces en el mismo grupo** | `UNIQUE uq_inscripcion (id_estudiante, id_grupo)` |
| **RN-05** | La calificación **sólo se registra para una inscripción existente** | La calificación es una columna de `inscripcion` (no puede existir sin ella); `sp_registrar_calificacion` lanza un error si no hay inscripción |
| **RN-06** | Sólo se inscriben estudiantes con estatus **ACTIVO** | Trigger `trg_inscripcion_bi` |
| **RN-07** | Sólo se inscribe en grupos con estatus **ABIERTO** | Trigger `trg_inscripcion_bi` |
| **RN-08** | Un grupo no puede exceder su **cupo máximo** (las bajas no cuentan) | Trigger `trg_inscripcion_bi`; `CHECK cupo_maximo BETWEEN 5 AND 60` |
| **RN-09** | Un estudiante no puede estar en **dos grupos de la misma asignatura en el mismo periodo** | Trigger `trg_inscripcion_bi` |
| **RN-10** | Al registrar la calificación, la inscripción pasa a **CURSADA** y se fecha; una **BAJA** no se califica | Trigger `trg_inscripcion_bu`; `CHECK ck_inscripcion_baja` y `ck_inscripcion_fcalif` |
| **RN-11** | La escala es de **0 a 10** y la calificación mínima aprobatoria es **7.0** | `CHECK ck_inscripcion_calif`; las consultas y vistas usan `>= 7` |
| **RN-12** | El **historial académico no se elimina** | `ON DELETE RESTRICT` en `inscripcion → estudiante` y `inscripcion → grupo`, y en `grupo → periodo/asignatura/profesor` |
| **RN-13** | Un periodo termina después de iniciar y su clave sigue el formato `AAAA-1`/`AAAA-2` | `CHECK ck_periodo_fechas`, `CHECK ck_periodo_clave` |
| **RN-14** | Los identificadores institucionales y personales son únicos: matrícula, CURP, correo, número de empleado y RFC | Restricciones `UNIQUE` |

## 1.5 Supuestos y decisiones de modelado

1. **Claves sustitutas** (`INT UNSIGNED AUTO_INCREMENT`) como PK de las entidades fuertes. Las claves naturales (matrícula, clave de asignatura, etc.) se conservan como `UNIQUE`. Las claves naturales pueden cambiar (por ejemplo, la reestructuración de claves de materias); con la PK sustituta las FK no se ven afectadas, y una PK entera ocupa menos en los índices.
2. **La calificación final es un atributo de `inscripcion`** y no una entidad aparte. Cada inscripción tiene como máximo **una** calificación final (relación 1:1), y la calificación depende por completo de la inscripción. Una tabla `calificacion` separada sólo se justificaría con calificaciones parciales (varias por inscripción), que quedaron fuera del alcance.
3. **El estatus "aprobado" no se almacena**: se calcula con `calificacion_final >= 7`. Guardarlo crearía una dependencia transitiva y el riesgo de inconsistencia (ver documento de normalización).
4. **El número de inscritos no se almacena** en `grupo`: se obtiene con `COUNT(*)`. Así se evita una redundancia que habría que mantener sincronizada.
5. **Estados (ENUM)** para carrera, asignatura, periodo, profesor, estudiante, grupo e inscripción. Gracias a ellos los registros se **desactivan** en lugar de borrarse, y el historial se conserva.
6. **Asignatura independiente de la carrera**: la relación entre ambas es N:M (`plan_estudio`) porque materias como Cálculo o Comunicación pertenecen a varias carreras.
