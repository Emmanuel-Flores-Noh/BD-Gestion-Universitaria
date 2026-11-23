# 10. Presentación final y defensa individual

## 10.1 Guion de la presentación (≈ 15 min)

| # | Diapositiva | Contenido | Material de apoyo |
|---|---|---|---|
| 1 | Portada | Equipo 2 · Sistema de Gestión Universitaria · integrantes | — |
| 2 | Problema | Hojas de cálculo separadas → duplicación, pérdida de historial, reglas sin control | `01_analisis.md` §1.1 |
| 3 | Actores y requerimientos | 5 actores, RF-01…RF-13 | §1.2–1.3 |
| 4 | Reglas de negocio | RN-01…RN-14 y **dónde** se garantiza cada una | §1.4 |
| 5 | Modelo ER | Diagrama, 6 relaciones (4 de 1:N y 2 de N:M), cardinalidades | `02_diagrama_er.md` |
| 6 | Resolución de las N:M | `plan_estudio` e `inscripcion` con sus atributos | §2.2 |
| 7 | Modelo relacional | Tablas, PK, FK, UNIQUE, CHECK, acciones referenciales | `03_modelo_relacional.md` |
| 8 | Normalización | Sábana → 1FN → 2FN → 3FN; atributos derivados que no se guardan | `04_normalizacion.md` |
| 9 | **Demo en vivo (1)** | Crear periodo y grupo, inscribir, calificar, lista y reporte de aprobación | `05_demo.sql` parte 1 |
| 10 | **Demo en vivo (2)** | Integridad: duplicado, cupo, FK, CHECK, RESTRICT, CASCADE | `05_demo.sql` partes 2–3 |
| 11 | Consultas | Una consulta por nivel: básica (1), intermedia (6, LEFT JOIN) y avanzada (9 HAVING o 10) | `03_consultas.sql` |
| 12 | Optimización | EXPLAIN antes y después: casos 1, 2 y 3 | `08_indices_optimizacion.md` |
| 13 | Conclusiones | Logros, limitaciones y extensiones (seriación, parciales, historial de carrera) | — |
| 14 | Preguntas | — | Banco de respuestas §10.3 |

### Preparación de la demo
1. Antes de la sesión: `mysql -u root -p < sql/01_ddl.sql` y luego `< sql/02_dml.sql`, para dejar la BD limpia.
2. En vivo, ejecutar `05_demo.sql` **bloque por bloque** (Workbench: seleccionar el bloque y pulsar Ctrl+Shift+Enter) y explicar cada resultado o error.
3. Tener abierto `03_consultas.sql` y cambiar `@periodo` / `@profesor` para mostrar que las consultas son paramétricas.

## 10.2 Reparto sugerido para la defensa individual

Cada integrante domina **todo** el modelo, pero expone una parte:

| Integrante | Expone | Debe poder responder a fondo |
|---|---|---|
| 1 | Problema, actores, requerimientos, reglas | Por qué existe cada entidad; qué regla representa cada relación |
| 2 | ER y modelo relacional | Cardinalidades, resolución de N:M, PK y FK, acciones ON DELETE |
| 3 | Normalización | DF, anomalías, por qué cumple 3FN, atributos derivados |
| 4 | Demo y consultas | Qué hace cada JOIN, LEFT JOIN vs INNER, WHERE vs HAVING |
| 5 | Índices y EXPLAIN | Por qué se creó cada índice, cómo leer EXPLAIN, cómo optimizar |

## 10.3 Banco de respuestas a las preguntas sugeridas

**¿Por qué se creó esta entidad?**
- *Grupo*: es la oferta concreta (asignatura + periodo + profesor + cupo + horario). Sin grupo no se podrían tener dos secciones de la misma materia en el mismo periodo, ni asignar un profesor distinto a cada una.
- *Plan_estudio*: una asignatura pertenece a varias carreras (Cálculo está en ISC, IIN y LAE) y una carrera tiene muchas asignaturas. Es N:M y además tiene atributos propios (semestre y carácter).
- *Periodo*: ubica en el tiempo la oferta y gracias a él se conserva el historial. Sin periodo no se distinguiría el Cálculo de 2025-1 del de 2026-1.

**¿Qué regla de negocio representa esta relación?**
- Profesor 1:N Grupo → "cada grupo tiene un profesor responsable" (FK NOT NULL); un profesor puede tener varios grupos.
- Estudiante N:M Grupo → "la inscripción resuelve la relación"; con la calificación final como atributo.
- Carrera 1:N Estudiante → "cada estudiante pertenece a una carrera vigente" (FK NOT NULL + trigger).

**¿Por qué la cardinalidad es 1:N o N:M?**
Se pregunta en los dos sentidos. ¿Un grupo puede tener varios profesores responsables? No → del lado del grupo es 1. ¿Un profesor puede tener varios grupos? Sí → N. Por eso es 1:N. ¿Un estudiante puede estar en varios grupos? Sí. ¿Un grupo puede tener varios estudiantes? Sí. Por eso es N:M.

**¿Cómo se resolvió una relación N:M?**
Con una tabla asociativa que contiene las FK de las dos entidades: `inscripcion(id_estudiante → estudiante, id_grupo → grupo)`. La N:M se convierte en dos relaciones 1:N (Estudiante 1:N Inscripción y Grupo 1:N Inscripción). La pareja (id_estudiante, id_grupo) es `UNIQUE`, y los atributos que dependen de ambos (fecha, estatus, calificación) se guardan en esta tabla.

**¿Cuál es la PK y por qué?**
Las PK son sustitutas (`id_*` AUTO_INCREMENT). Son estables (las claves institucionales pueden cambiar), compactas (un INT de 4 bytes en cada índice y FK) y no tienen significado de negocio. Las claves naturales (matrícula, CURP, clave de asignatura) se protegen con `UNIQUE`. En `plan_estudio` la PK es compuesta (id_carrera, id_asignatura) porque es una asociativa pura que nadie referencia.

**¿Qué anomalía se evita con la normalización?**
- Actualización: el correo del profesor está en **una** fila de `profesor`, no repetido en cada alumno.
- Inserción: se puede registrar una asignatura o un profesor sin tener alumnos.
- Eliminación: borrar la inscripción del último alumno no borra el grupo ni el dato de quién lo impartió.

**¿Por qué el modelo cumple 3FN?**
1FN: valores atómicos y sin listas. 2FN: en las claves compuestas, cada atributo depende de toda la clave; por ejemplo, el semestre depende de (carrera, asignatura). 3FN: no hay dependencias transitivas; el nombre de la carrera no está en estudiante ni los datos del profesor en grupo. "Aprobado" no se guarda porque dependería de la calificación, que no es clave.

**¿Qué garantiza esta FK o restricción?**
- `fk_inscripcion_grupo`: no hay inscripciones a grupos inexistentes (error 1452).
- `uq_inscripcion`: un estudiante no se inscribe dos veces al mismo grupo (error 1062).
- `ck_inscripcion_calif`: la calificación está entre 0 y 10.
- `ck_inscripcion_baja`: una baja no tiene calificación.
- `uq_grupo_oferta`: no hay dos grupos "A" de la misma materia en el periodo.

**¿Qué ocurre al eliminar un registro relacionado?**
Depende de la acción definida en la FK:
- `RESTRICT` (estudiante, grupo, profesor, periodo, asignatura): el `DELETE` se **rechaza** si hay hijos (error 1451). Así se protege el historial académico. Para "retirar" un registro se cambia su `estatus` (BAJA, LIQUIDADA, CERRADO).
- `CASCADE` (carrera → plan_estudio): al borrar una carrera sin estudiantes, su plan de estudios se borra con ella, porque no tiene sentido sin la carrera.
- `ON UPDATE CASCADE` (todas): si cambia una PK, las FK hijas se actualizan.

**¿Por qué se creó este índice?**
- `idx_grupo_profesor_periodo (id_profesor, id_periodo)`: para la carga docente (consultas 4 y 9). Con él se leen 3 filas en lugar de 75 (EXPLAIN caso 2).
- `idx_inscripcion_grupo_calif (id_grupo, estatus, calificacion_final)`: es **cubriente**; los conteos y el reporte de aprobación se resuelven sin leer la tabla y desaparecen `Using temporary` y `filesort` (caso 3).
- `idx_estudiante_carrera_nombre`: filtra por carrera y entrega a los alumnos ya ordenados por apellido, sin `filesort` (caso 1).

**¿Qué hace el JOIN de esta consulta?** (ejemplo: consulta 6)
`LEFT JOIN` conserva **todos** los estudiantes aunque no tengan inscripción en el periodo; a los que no tienen coincidencia les pone NULL en las columnas de inscripción, y `WHERE i.id_inscripcion IS NULL` deja sólo a esos (*anti-join*). El filtro del periodo va en el `ON`: si se pusiera en el `WHERE`, eliminaría las filas NULL y el LEFT JOIN funcionaría como INNER JOIN.

**¿Cómo podría optimizarse?**
Revisar el plan con `EXPLAIN` / `EXPLAIN ANALYZE`; no aplicar funciones a columnas indexadas; crear índices compuestos según el patrón WHERE → ORDER BY; usar índices cubrientes; en volúmenes grandes, particionar `inscripcion` por periodo y precalcular los reportes de periodos cerrados.

### Otras preguntas probables

**¿Por qué la calificación no es una entidad aparte?** Porque es 1:1 con la inscripción: cada inscripción tiene como máximo una calificación final. Separarla sólo agregaría un JOIN. Si se manejaran calificaciones **parciales** (varias por inscripción), sí sería una entidad `calificacion(id_inscripcion, unidad, valor)`, y la PK sustituta de `inscripcion` ya está pensada para eso.

**¿Por qué usar triggers?** Un CHECK sólo ve la fila actual. El cupo (contar inscritos), la carrera vigente (leer otra tabla) y el grupo duplicado en el periodo requieren consultar otras tablas.

**¿Cómo se conserva el historial?** Las inscripciones nunca se borran (RESTRICT), los grupos de periodos cerrados quedan en `CERRADO` y un recursamiento es una nueva inscripción en otro periodo. La vista `vw_historial_academico` (kárdex) lo muestra.
