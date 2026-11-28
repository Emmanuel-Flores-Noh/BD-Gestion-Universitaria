# 3. Modelo relacional

> **En palabras simples:** el modelo relacional convierte el diagrama en **tablas** (como hojas de cálculo). Cada tabla tiene:
>
> - **PK (llave primaria):** el dato que identifica a cada fila sin repetirse, como un número de folio.
> - **FK (llave foránea):** un dato que "apunta" a una fila de otra tabla. Por ejemplo, el estudiante guarda el `id_carrera` de su carrera en vez de copiar todos los datos de la carrera.
> - **UK (única):** un dato que tampoco se puede repetir, como la matrícula o el CURP.

## 3.1 Esquema de tablas

Notación: PK <u>subrayada</u> · FK con `→ tabla` · UK = única.

- **CARRERA** (<u>id_carrera</u>, clave UK, nombre UK, nivel, duracion_semestres, creditos_totales, estatus, fecha_creacion)

- **ASIGNATURA** (<u>id_asignatura</u>, clave UK, nombre, creditos, horas_teoria, horas_practica, estatus)

- **PLAN_ESTUDIO** (<u>id_carrera</u> → CARRERA, <u>id_asignatura</u> → ASIGNATURA, semestre, caracter)

- **PERIODO** (<u>id_periodo</u>, clave UK, descripcion, fecha_inicio, fecha_fin, estatus)

- **PROFESOR** (<u>id_profesor</u>, num_empleado UK, nombre, apellido_paterno, apellido_materno, rfc UK, correo UK, grado_academico, tipo_contrato, fecha_contratacion, estatus)

- **ESTUDIANTE** (<u>id_estudiante</u>, matricula UK, nombre, apellido_paterno, apellido_materno, curp UK, fecha_nacimiento, correo UK, telefono, fecha_ingreso, estatus, id_carrera → CARRERA)

- **GRUPO** (<u>id_grupo</u>, clave_grupo, id_asignatura → ASIGNATURA, id_periodo → PERIODO, id_profesor → PROFESOR, cupo_maximo, aula, horario, estatus)
    - UK (id_asignatura, id_periodo, clave_grupo)

- **INSCRIPCION** (<u>id_inscripcion</u>, id_estudiante → ESTUDIANTE, id_grupo → GRUPO, fecha_inscripcion, estatus, calificacion_final, fecha_calificacion)
    - UK (id_estudiante, id_grupo)

## 3.2 Diagrama de dependencias entre tablas

![dependencia entre tablas](Dependencias_Tablas.mmd)

Las flechas van de la tabla "padre" (la que es referenciada) a la tabla "hija" (la que tiene la FK).

Ese también es el orden en que se crean y se llenan las tablas: primero los padres y luego los hijos.
