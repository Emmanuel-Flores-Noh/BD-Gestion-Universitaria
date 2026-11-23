# 4. Documento de normalización (hasta 3FN)

## 4.1 Punto de partida: la "sábana" de control escolar

El proceso parte del formato que hoy se usa en hojas de cálculo, donde cada renglón es una **acta**: un grupo con sus alumnos y calificaciones.

**ACTA_SIN_NORMALIZAR**

| periodo | fechas_periodo | clave_asig | asignatura | creditos | carreras_asig | grupo | profesor (núm, nombre, correo, grado) | alumnos |
|---|---|---|---|---|---|---|---|---|
| 2026-1 | 12/01/2026–05/06/2026 | BDD301 | Bases de Datos | 5 | ISC (sem 4) | A | D01005, Raúl Rojas Medina, raul.rojas5@…, Maestría | A25000001 Carlos Salazar (ISC, Ing. Sistemas) 9.5; A25000002 Miguel Flores (ISC, Ing. Sistemas) 8.0; … |

Problemas:
- **Grupos repetitivos**: la celda "alumnos" contiene una **lista** de alumnos con sus calificaciones, y "carreras_asig" otra lista.
- **Atributos no atómicos**: `fechas_periodo` junta dos fechas; `profesor` junta cuatro datos; el nombre del alumno junta nombre y apellidos.

## 4.2 Primera Forma Normal (1FN)

> **1FN:** todos los atributos son atómicos, no hay grupos repetitivos y cada fila se identifica con una clave.

Acciones:
1. Se separa cada alumno de la lista en **un renglón por alumno inscrito**.
2. Se descomponen los atributos compuestos: `fecha_inicio`/`fecha_fin`; `nombre`/`apellido_paterno`/`apellido_materno`; los datos del profesor en columnas.
3. La lista multivaluada de carreras de la asignatura sale a su propia relación (será `plan_estudio`).

**INSCRIPCION_1FN** (clave: periodo, clave_asig, grupo, matricula)

* <u>periodo</u> 
* fecha_inicio 
* fecha_fin 
* <u>clave_asig</u> 
* asignatura 
* creditos 
* <u>grupo</u> 
* num_empleado 
* nombre_prof 
* correo_prof 
* grado_prof 
* <u>matricula</u> 
* nombre_alumno 
* ap_pat 
* ap_mat 
* clave_carrera 
* nombre_carrera 
* calificacion

**CARRERA_ASIGNATURA_1FN** (<u>clave_carrera</u>, nombre_carrera, <u>clave_asig</u>, asignatura, semestre, caracter)

Ya está en 1FN, pero tiene mucha **redundancia**: el nombre del profesor se repite en cada alumno del grupo, y el nombre de la carrera en cada inscripción del alumno.

### Dependencias funcionales (DF) identificadas

| # | Dependencia funcional | Tipo respecto a la clave (periodo, clave_asig, grupo, matricula) |
|---|---|---|
| DF1 | periodo → fecha_inicio, fecha_fin | **Parcial** (depende sólo de una parte de la clave) |
| DF2 | clave_asig → asignatura, creditos | **Parcial** |
| DF3 | matricula → nombre_alumno, ap_pat, ap_mat, clave_carrera | **Parcial** |
| DF4 | clave_carrera → nombre_carrera | **Transitiva** (matricula → clave_carrera → nombre_carrera) |
| DF5 | (periodo, clave_asig, grupo) → num_empleado | **Parcial** (no depende del alumno) |
| DF6 | num_empleado → nombre_prof, correo_prof, grado_prof | **Transitiva** (grupo → num_empleado → datos del profesor) |
| DF7 | (periodo, clave_asig, grupo, matricula) → calificacion | **Completa** ✔ |
| DF8 | (clave_carrera, clave_asig) → semestre, caracter | Completa (en CARRERA_ASIGNATURA) |

### Anomalías que presenta la tabla en 1FN

| Anomalía | Ejemplo |
|---|---|
| **Inserción** | No se puede registrar una asignatura nueva, un periodo, un profesor sin grupos ni un grupo sin alumnos, porque la clave exige una matrícula. |
| **Actualización** | Si el profesor cambia de correo, hay que modificar **todas** las filas de todos sus alumnos; si falta una, la BD queda inconsistente. |
| **Eliminación** | Si se borra al único alumno de un grupo, **se pierde que el grupo existió** y quién lo impartió. |

## 4.3 Segunda Forma Normal (2FN)

> **2FN:** está en 1FN y todo atributo no clave depende de **toda** la clave (no hay dependencias parciales).

Se elimina cada dependencia parcial creando una relación cuyo determinante es la parte de la clave de la que depende:

| Nueva relación | Sale de | Clave |
|---|---|---|
| **PERIODO** (periodo, fecha_inicio, fecha_fin) | DF1 | periodo |
| **ASIGNATURA** (clave_asig, asignatura, creditos) | DF2 | clave_asig |
| **ESTUDIANTE** (matricula, nombre, ap_pat, ap_mat, clave_carrera, nombre_carrera) | DF3 | matricula |
| **GRUPO** (periodo, clave_asig, grupo, num_empleado, nombre_prof, correo_prof, grado_prof) | DF5 | (periodo, clave_asig, grupo) |
| **INSCRIPCION** (periodo, clave_asig, grupo, matricula, calificacion) | DF7 | (periodo, clave_asig, grupo, matricula) |
| **PLAN_ESTUDIO** (clave_carrera, clave_asig, semestre, caracter) | DF8 | (clave_carrera, clave_asig) |

En `PLAN_ESTUDIO`, la DF parcial clave_asig → asignatura ya está cubierta por ASIGNATURA, así que el nombre de la asignatura se retira de esa tabla.

Ahora **INSCRIPCION** sólo guarda la calificación, el único hecho que depende del alumno **y** del grupo a la vez. Las anomalías de inserción desaparecen: un grupo, un profesor o una asignatura ya existen sin alumnos.

Siguen dos **dependencias transitivas** (DF4 en ESTUDIANTE y DF6 en GRUPO).

## 4.4 Tercera Forma Normal (3FN)

> **3FN:** está en 2FN y ningún atributo no clave depende de otro atributo no clave (no hay dependencias transitivas).

| Relación en 2FN | Dependencia transitiva | Descomposición en 3FN |
|---|---|---|
| ESTUDIANTE | matricula → clave_carrera → nombre_carrera | **ESTUDIANTE** (matricula, nombre, ap_pat, ap_mat, clave_carrera FK) + **CARRERA** (clave_carrera, nombre_carrera, …) |
| GRUPO | (periodo, asig, grupo) → num_empleado → nombre_prof, correo, grado | **GRUPO** (periodo, clave_asig, grupo, num_empleado FK) + **PROFESOR** (num_empleado, nombre, correo, grado, …) |

### Esquema final en 3FN

| Relación | Clave candidata natural | PK implementada | Dependencias funcionales (todas desde la clave) |
|---|---|---|---|
| CARRERA | clave · nombre | id_carrera | id_carrera → clave, nombre, nivel, duración, créditos, estatus, fecha |
| ASIGNATURA | clave | id_asignatura | id_asignatura → clave, nombre, créditos, horas, estatus |
| PLAN_ESTUDIO | (carrera, asignatura) | (id_carrera, id_asignatura) | (id_carrera, id_asignatura) → semestre, carácter |
| PERIODO | clave | id_periodo | id_periodo → clave, descripción, fechas, estatus |
| PROFESOR | num_empleado · rfc · correo | id_profesor | id_profesor → todos sus atributos |
| ESTUDIANTE | matrícula · curp · correo | id_estudiante | id_estudiante → todos sus atributos, id_carrera |
| GRUPO | (asignatura, periodo, clave_grupo) | id_grupo | id_grupo → clave_grupo, id_asignatura, id_periodo, id_profesor, cupo, aula, horario, estatus |
| INSCRIPCION | (estudiante, grupo) | id_inscripcion | id_inscripcion → id_estudiante, id_grupo, fecha, estatus, calificación, fecha_calificación |

Las claves naturales se conservan como `UNIQUE`. Las PK sustitutas (`id_*`) **no cambian las dependencias**: cada clave natural sigue determinando toda la fila, y la PK sustituta y la clave natural se determinan mutuamente (1:1).

### ¿Por qué el modelo cumple 3FN?

1. **1FN:** todas las columnas son atómicas (nombre y apellidos separados, fecha de inicio y fin separadas) y no hay listas en una celda. Las relaciones multivaluadas se convirtieron en tablas (`plan_estudio`, `inscripcion`).
2. **2FN:** en las tablas con clave compuesta (`plan_estudio`, y las claves naturales de `grupo` e `inscripcion`), los atributos no clave dependen de **toda** la clave. Por ejemplo, `semestre` depende de la pareja (carrera, asignatura): la misma asignatura puede estar en semestres distintos según la carrera.
3. **3FN:** en cada tabla, los atributos no clave dependen **sólo** de la clave. Los datos de la carrera no están en `estudiante`, ni los del profesor en `grupo`, ni los de la asignatura o el periodo en `inscripcion`. Todo se obtiene por FK con JOIN.
4. Además, todo determinante es una clave candidata, así que el esquema también cumple **FNBC (Boyce-Codd)**.

### Atributos derivados que NO se almacenan (decisiones de 3FN)

| Dato | ¿Por qué no se guarda? | Cómo se obtiene |
|---|---|---|
| `aprobado` (sí/no) | Depende de `calificacion_final`, que no es clave → sería una **dependencia transitiva** (id_inscripcion → calificación → aprobado). Además se podría guardar 9.5 con "reprobado". | `calificacion_final >= 7` en las consultas y en `vw_historial_academico` |
| `inscritos` en grupo | Redundancia que se desincroniza con cada alta o baja | `COUNT(*)` (consulta 5) |
| `promedio` en estudiante | Cambia con cada calificación | `AVG()` (consulta 7) |
| `nombre_completo` | Concatenación de columnas atómicas | `CONCAT_WS()` |
| `horas_semana` del grupo | Depende de la asignatura, no del grupo | `horas_teoria + horas_practica` de `asignatura` |

### Decisión consciente sobre `horario`

`grupo.horario` ("LU-MI 07:00-09:00") se guarda como **un valor atómico de presentación**. En el alcance acordado no se consulta por día ni por hora, así que no viola 1FN en términos de uso. Si se necesitara detectar choques de horario, se normalizaría en `sesion_grupo(id_grupo, dia, hora_inicio, hora_fin, aula)`.

## 4.5 Anomalías que evita el modelo final

| Anomalía | Antes (1FN) | Después (3FN) |
|---|---|---|
| Inserción | No se puede dar de alta un profesor o una asignatura sin alumnos | Cada entidad tiene su propia tabla |
| Actualización | Cambiar el correo de un profesor implica N filas | Se cambia **1** fila en `profesor` |
| Eliminación | Borrar al último alumno borra el grupo | `inscripcion` y `grupo` son independientes; además `ON DELETE RESTRICT` protege el historial |
| Inconsistencia | La misma carrera escrita de dos formas | `carrera.clave` y `carrera.nombre` son `UNIQUE` y se referencian por FK |
