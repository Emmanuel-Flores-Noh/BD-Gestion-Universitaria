# 4. Documento de normalización (hasta 3FN)

> **En palabras simples:** normalizar es **ordenar la información para que cada dato se guarde una sola vez**.
>
> Si el correo de un profesor aparece en 100 filas y cambia, hay que corregir las 100; si se olvida una, la información queda contradictoria. Al normalizar, ese correo vive en un solo lugar.
>
> Se hace por pasos llamados **formas normales** (1FN, 2FN, 3FN), y cada paso corrige un tipo de problema.

## 4.1 Punto de partida: el acta sin normalizar

Así se ve hoy **una sola fila** de la hoja de cálculo: un grupo completo, con todos sus alumnos metidos en una celda.

| Columna de la hoja | Valor en la fila |
|---|---|
| periodo | 2026-1 |
| fechas_periodo | 12/01/2026 – 05/06/2026 |
| clave_asig · asignatura · créditos | BDD301 · Bases de Datos · 5 |
| carreras_asig | ISC (sem 4) |
| grupo | A |
| profesor | D01005, Raúl Rojas Medina, raul.rojas@…, Maestría |
| alumnos | A25000001 Carlos Salazar (ISC) 9.5; A25000002 Miguel Flores (ISC) 8.0; … |

Problemas:

- **Listas dentro de una celda:** la columna `alumnos` contiene varios alumnos, y `carreras_asig`, varias carreras.
- **Varios datos mezclados en una celda:** `fechas_periodo` junta dos fechas y `profesor` junta cuatro datos.

## 4.2 Primera Forma Normal (1FN)

> **Regla:** cada celda guarda **un solo dato** y no hay listas.

Se separa cada alumno en su propia fila y se divide cada dato mezclado en columnas:

- **INSCRIPCION_1FN** (<u>periodo</u>, fecha_inicio, fecha_fin, <u>clave_asig</u>, asignatura, creditos, <u>grupo</u>, num_empleado, nombre_prof, correo_prof, grado_prof, <u>matricula</u>, nombre_alumno, ap_pat, ap_mat, clave_carrera, nombre_carrera, calificacion)

- **CARRERA_ASIGNATURA_1FN** (<u>clave_carrera</u>, nombre_carrera, <u>clave_asig</u>, asignatura, semestre, caracter)

Ya no hay listas, pero sigue habiendo mucha repetición: los datos del profesor se copian en la fila de cada alumno.

### Dependencias funcionales

> **En palabras simples:** una dependencia funcional "A → B" significa que **si conoces A, conoces B**. Si conoces la matrícula, sabes el nombre del alumno.
>
> Sirven para descubrir qué datos deben ir juntos en la misma tabla.

La clave de la tabla es la combinación **(periodo, clave_asig, grupo, matricula)**.

| Dependencia | Tipo | Qué significa |
|---|---|---|
| **DF1:** periodo → fecha_inicio, fecha_fin | Parcial | Las fechas dependen solo del semestre, no del alumno |
| **DF2:** clave_asig → asignatura, creditos | Parcial | El nombre de la materia depende solo de su clave |
| **DF3:** matricula → nombre_alumno, ap_pat, ap_mat, clave_carrera | Parcial | Los datos del alumno dependen solo de su matrícula |
| **DF4:** clave_carrera → nombre_carrera | Transitiva | El nombre de la carrera se sabe "a través" del alumno |
| **DF5:** (periodo, clave_asig, grupo) → num_empleado | Parcial | El profesor depende del grupo, no del alumno |
| **DF6:** num_empleado → nombre_prof, correo_prof, grado_prof | Transitiva | Los datos del profesor se saben "a través" del grupo |
| **DF7:** (periodo, clave_asig, grupo, matricula) → calificacion | Completa ✔ | La calificación necesita saber el alumno **y** el grupo |
| **DF8:** (clave_carrera, clave_asig) → semestre, caracter | Completa | El semestre depende de la carrera **y** de la materia |

- **Parcial:** el dato depende solo de *una parte* de la clave.
- **Transitiva:** el dato depende de otro dato que no es la clave (una cadena A → B → C).

**Problemas (anomalías) que todavía tiene la tabla:**

- **Al insertar:** no se puede registrar un profesor o una materia si todavía no tiene alumnos.
- **Al actualizar:** si el profesor cambia de correo, hay que modificar las filas de todos sus alumnos.
- **Al eliminar:** si se borra al último alumno de un grupo, se pierde también quién daba ese grupo.

## 4.3 Segunda Forma Normal (2FN)

> **Regla:** 1FN + cada dato depende de **toda** la clave, no de solo una parte.

Cada dependencia parcial se separa en su propia tabla:

| Nueva tabla | Se identifica por |
|---|---|
| **PERIODO** (periodo, fecha_inicio, fecha_fin) — sale de DF1 | periodo |
| **ASIGNATURA** (clave_asig, asignatura, creditos) — sale de DF2 | clave_asig |
| **ESTUDIANTE** (matricula, nombre, ap_pat, ap_mat, clave_carrera, nombre_carrera) — sale de DF3 | matricula |
| **GRUPO** (periodo, clave_asig, grupo, num_empleado, nombre_prof, correo_prof, grado_prof) — sale de DF5 | (periodo, clave_asig, grupo) |
| **INSCRIPCION** (periodo, clave_asig, grupo, matricula, calificacion) — sale de DF7 | la clave completa |
| **PLAN_ESTUDIO** (clave_carrera, clave_asig, semestre, caracter) — sale de DF8 | (clave_carrera, clave_asig) |

Ahora ya se puede registrar un profesor o una materia sin alumnos.

Pero todavía quedan dos cadenas: DF4 y DF6.

## 4.4 Tercera Forma Normal (3FN)

> **Regla:** 2FN + ningún dato depende de otro dato que no sea la clave (sin cadenas A → B → C).

| Tabla | Cadena | Solución |
|---|---|---|
| ESTUDIANTE | matrícula → carrera → nombre de la carrera | El estudiante guarda solo la clave de su carrera (FK); los datos de la carrera van a la tabla **CARRERA** |
| GRUPO | grupo → profesor → datos del profesor | El grupo guarda solo el número del profesor (FK); sus datos van a la tabla **PROFESOR** |

### Esquema final

Cada tabla usa como PK un número interno (`id_carrera`, `id_grupo`, …) y conserva su clave real como única:

| Tabla | Clave real (única) | Guarda |
|---|---|---|
| CARRERA | clave · nombre | Datos de la carrera |
| ASIGNATURA | clave | Datos de la materia |
| PLAN_ESTUDIO | (carrera, materia) — es también su PK | Semestre y carácter |
| PERIODO | clave | Fechas y estado |
| PROFESOR | num_empleado · rfc · correo | Datos del profesor |
| ESTUDIANTE | matrícula · curp · correo | Datos del alumno y su carrera |
| GRUPO | (materia, semestre, clave_grupo) | Materia, semestre, profesor, cupo, aula, horario |
| INSCRIPCION | (estudiante, grupo) | Fecha, estado y calificación |

Usar un número interno como PK no cambia nada de lo anterior: cada número corresponde exactamente a una clave real.

### ¿Por qué el modelo cumple 3FN?

1. **1FN:** cada celda tiene un solo dato; las listas se convirtieron en tablas (`plan_estudio`, `inscripcion`).

2. **2FN:** en las tablas con clave de varias columnas, todo depende de la clave completa. Ejemplo: el semestre en que se cursa una materia depende de la carrera **y** de la materia.

3. **3FN:** no hay cadenas; los datos de la carrera, el profesor, la materia y el semestre se obtienen uniendo tablas (JOIN), no copiándolos.

4. Además cumple **FNBC (Boyce-Codd)**, un nivel todavía más estricto: todo lo que determina otro dato es una clave.

### Datos que se calculan en vez de guardarse

| Dato | Por qué no se guarda | Cómo se obtiene |
|---|---|---|
| `aprobado` | Depende de la calificación; si se guardara, podría quedar "9.5 reprobado" por error | `calificacion_final >= 7` |
| `inscritos` | Habría que actualizarlo en cada alta o baja | Se cuentan (`COUNT`) |
| `promedio` | Cambia con cada calificación | Se calcula (`AVG`) |
| `nombre_completo` | Es la unión de nombre y apellidos | `CONCAT_WS()` |
| `horas_semana` | Depende de la materia, no del grupo | Horas de teoría + práctica |

**Sobre `grupo.horario`:** se guarda como un texto ("LU-MI 07:00-09:00") porque solo se muestra y no se busca por día ni por hora.

Si en el futuro se quisieran detectar choques de horario, se separaría en una tabla `sesion_grupo(id_grupo, dia, hora_inicio, hora_fin, aula)`.

## 4.5 Problemas que evita el modelo final

| Problema | Antes | Ahora |
|---|---|---|
| Al insertar | Sin alumnos no se podía registrar un profesor ni una materia | Cada cosa tiene su propia tabla |
| Al actualizar | El correo del profesor estaba en muchas filas | Se cambia en **una** sola fila |
| Al eliminar | Borrar al último alumno borraba el grupo | Las tablas son independientes y el historial está protegido |
| Contradicciones | La misma carrera escrita de dos formas | La carrera existe una sola vez y se referencia |
