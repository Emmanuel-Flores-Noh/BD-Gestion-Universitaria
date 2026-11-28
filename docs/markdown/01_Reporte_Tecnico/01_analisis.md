# 1. Documento de análisis

**Proyecto integrador · Equipo 2 · Sistema de Gestión Universitaria**

## 1.1 Planteamiento del problema

Cada semestre (**periodo**), la universidad abre **grupos** de las **asignaturas** de sus **carreras**. A cada grupo le asigna un **profesor**, inscribe **estudiantes** y, al final, cada estudiante recibe una **calificación final**.

Hoy todo esto se lleva en varias hojas de cálculo separadas, y eso causa problemas:

- **Datos repetidos y contradictorios**: el nombre de un profesor se escribe en cada acta; si cambia, quedan versiones distintas.
- **Se pierde el historial**: al reutilizar la hoja del semestre pasado se borran las calificaciones anteriores.
- **Nadie vigila las reglas**: hay alumnos inscritos dos veces, grupos con más alumnos de los permitidos o calificaciones imposibles (como 11).
- **Reportes a mano**: listas, carga de profesores y porcentajes de aprobación se calculan manualmente.

**Objetivo:** crear una base de datos en MySQL que guarde toda esta información **en un solo lugar, sin repetir datos**, que **no pierda el historial** y que **impida automáticamente** registrar datos que rompan las reglas.

### Alcance acordado

| Lo que sí cubre | Lo que no cubre (posibles mejoras futuras) |
|---|---|
| Carreras, asignaturas, profesores y estudiantes | Pagos, becas y colegiaturas |
| Plan de estudios (qué materias lleva cada carrera y en qué semestre) | Materias que requieren haber aprobado otra antes |
| Semestres y grupos con cupo, aula y horario | Detectar choques de horario o de aulas |
| **Un** profesor responsable por grupo | Varios profesores en un mismo grupo |
| Inscripción y calificación **final** | Calificaciones parciales |
| Historial académico (kárdex) | Historial de cambios de carrera |
| Listas, carga docente, promedios y aprobación | Usuarios y contraseñas del sistema |

## 1.2 Actores

Personas o áreas que usan el sistema:

| Actor | Qué hace |
|---|---|
| **Control escolar** | Da de alta estudiantes, carreras, materias y semestres; abre y cierra grupos; inscribe alumnos |
| **Coordinador de carrera** | Arma el plan de estudios, decide qué grupos se abren y qué profesor da cada uno |
| **Profesor** | Consulta la lista de sus grupos y captura las calificaciones |
| **Estudiante** | Se inscribe (a través de control escolar) y consulta su kárdex |
| **Dirección académica** | Revisa cuántos grupos da cada profesor, qué materias tienen más demanda y cuántos aprueban |

## 1.3 Requerimientos funcionales

Lo que el sistema debe poder hacer, y la parte de la base de datos que lo resuelve:

| ID | El sistema debe… | Dónde se resuelve |
|---|---|---|
| RF-01 | Registrar estudiantes en una carrera vigente | `estudiante`, `trg_estudiante_bi/bu` |
| RF-02 | Registrar profesores (grado y tipo de contrato) | `profesor` |
| RF-03 | Registrar carreras y asignaturas | `carrera`, `asignatura` |
| RF-04 | Definir el plan de estudios | `plan_estudio` |
| RF-05 | Definir semestres con fechas y estado | `periodo` |
| RF-06 | Abrir grupos con cupo, aula y horario | `grupo` |
| RF-07 | Asignar un profesor a cada grupo | `grupo.id_profesor` (obligatorio) |
| RF-08 | Inscribir estudiantes en grupos | `inscripcion`, `sp_inscribir`, `trg_inscripcion_bi` |
| RF-09 | Registrar la calificación final | `sp_registrar_calificacion`, `trg_inscripcion_bu` |
| RF-10 | Mostrar la lista de un grupo | `vw_lista_grupo`, consulta 3 |
| RF-11 | Mostrar la carga de cada profesor | `vw_carga_docente`, consultas 4 y 9 |
| RF-12 | Mostrar kárdex, promedios y aprobación | `vw_historial_academico`, consultas 7, 8 y 10 |
| RF-13 | Detectar alumnos que no se inscribieron en un semestre | consulta 6 |

> **En palabras simples:** las palabras que empiezan con `trg_` son *triggers* (revisiones automáticas que se ejecutan solas al guardar un dato), las que empiezan con `sp_` son *procedimientos* (acciones ya programadas, como "inscribir alumno") y las que empiezan con `vw_` son *vistas* (consultas guardadas, como un reporte listo para usarse).

**Requerimientos no funcionales** (cómo debe comportarse el sistema):
- **Integridad:** la propia base de datos rechaza los datos incorrectos; no depende de que alguien los revise.
- **Historial:** no se pueden borrar inscripciones ni calificaciones.
- **Rapidez:** las consultas frecuentes usan índices y se comprueba con `EXPLAIN`.
- **Compatibilidad:** MySQL 8.0 o superior, con soporte de acentos y ñ (también probado en MariaDB).

## 1.4 Reglas de negocio

Las reglas que la universidad exige, y cómo la base de datos las hace cumplir:

| ID | Regla | Cómo se asegura |
|---|---|---|
| **RN-01** | Cada estudiante pertenece a **una carrera vigente** | El campo carrera es obligatorio y un trigger rechaza carreras cerradas (`LIQUIDADA`) |
| **RN-02** | Una materia puede abrirse en **varios grupos y semestres** | Nada impide repetir la materia en distintos grupos |
| **RN-03** | Cada grupo tiene **una materia, un semestre y un profesor** | Los tres campos son obligatorios y no puede haber dos grupos con la misma clave de la misma materia en el mismo semestre |
| **RN-04** | Nadie se inscribe **dos veces al mismo grupo** | Restricción `UNIQUE (id_estudiante, id_grupo)` |
| **RN-05** | Solo se califica a quien **está inscrito** | La calificación se guarda dentro de la inscripción; sin inscripción no hay dónde ponerla |
| **RN-06** | Solo se inscriben estudiantes **activos** | Trigger `trg_inscripcion_bi` |
| **RN-07** | Solo se inscribe en grupos **abiertos** | Trigger `trg_inscripcion_bi` |
| **RN-08** | Un grupo no puede pasar de su **cupo** (las bajas no cuentan) | Trigger + cupo permitido entre 5 y 60 |
| **RN-09** | No se puede estar en **dos grupos de la misma materia** en el mismo semestre | Trigger `trg_inscripcion_bi` |
| **RN-10** | Al calificar, la inscripción pasa a **CURSADA**; una **baja** no se califica | Trigger `trg_inscripcion_bu` y reglas `CHECK` |
| **RN-11** | Calificación de **0 a 10**; se aprueba con **7 o más** | Regla `CHECK ck_inscripcion_calif` |
| **RN-12** | El **historial nunca se borra** | `ON DELETE RESTRICT`: no deja borrar alumnos ni grupos que tengan historial |
| **RN-13** | Un semestre termina después de empezar, con clave tipo `2026-1` | Reglas `CHECK` sobre fechas y formato |
| **RN-14** | Matrícula, CURP, correo, número de empleado y RFC no se repiten | Restricciones `UNIQUE` |

> **En palabras simples:** `CHECK` es una regla del tipo "este valor debe estar entre 0 y 10"; `UNIQUE` significa "este dato no se puede repetir". Si alguien intenta guardar algo que no cumple, la base de datos lo rechaza con un error.

## 1.5 Decisiones de diseño

1. **Cada registro tiene un número interno (`id_*`)** como identificador, además de su clave real (matrícula, clave de materia…). Así, si la universidad cambia sus claves, nada se rompe.
2. **La calificación final se guarda en la inscripción** y no en una tabla aparte, porque cada inscripción tiene una sola calificación final. Una tabla aparte solo haría falta si hubiera calificaciones parciales.
3. **No se guardan datos que se pueden calcular** ("aprobado", número de inscritos, promedio). Se calculan al momento; así nunca quedan desactualizados.
4. **Cada registro tiene un estado** (activo, baja, cerrado…). En lugar de borrar, se cambia el estado y el historial se conserva.
5. **Las materias no pertenecen a una sola carrera**: Cálculo, por ejemplo, está en varias carreras. Por eso existe la tabla `plan_estudio`.
