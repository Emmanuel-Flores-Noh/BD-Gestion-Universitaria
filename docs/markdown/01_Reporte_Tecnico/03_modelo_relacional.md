# 3. Modelo relacional

## 3.1 Esquema en notación textual

PK <u>subrayada</u> · FK con `→ tabla` · UK = única

- **CARRERA** (<u>id_carrera</u>, clave UK, nombre UK, nivel, duracion_semestres, creditos_totales, estatus, fecha_creacion)
- **ASIGNATURA** (<u>id_asignatura</u>, clave UK, nombre, creditos, horas_teoria, horas_practica, estatus)
- **PLAN_ESTUDIO** (<u>id_carrera</u> → CARRERA, <u>id_asignatura</u> → ASIGNATURA, semestre, caracter)
- **PERIODO** (<u>id_periodo</u>, clave UK, descripcion, fecha_inicio, fecha_fin, estatus)
- **PROFESOR** (<u>id_profesor</u>, num_empleado UK, nombre, apellido_paterno, apellido_materno, rfc UK, correo UK, grado_academico, tipo_contrato, fecha_contratacion, estatus)
- **ESTUDIANTE** (<u>id_estudiante</u>, matricula UK, nombre, apellido_paterno, apellido_materno, curp UK, fecha_nacimiento, correo UK, telefono, fecha_ingreso, estatus, id_carrera → CARRERA)
- **GRUPO** (<u>id_grupo</u>, clave_grupo, id_asignatura → ASIGNATURA, id_periodo → PERIODO, id_profesor → PROFESOR, cupo_maximo, aula, horario, estatus)  · UK (id_asignatura, id_periodo, clave_grupo)
- **INSCRIPCION** (<u>id_inscripcion</u>, id_estudiante → ESTUDIANTE, id_grupo → GRUPO, fecha_inscripcion, estatus, calificacion_final, fecha_calificacion)  · UK (id_estudiante, id_grupo)

## 3.2 Diagrama de dependencias entre tablas

![dependencia entre tablas](Dependencias_Tablas.mmd)

(La flecha va de la tabla referenciada, o padre, a la tabla que contiene la FK, o hija. Este también es el orden de creación y de carga.)
