# 10. Presentación final y defensa individual

## 10.1 Guion de la presentación (≈ 15 min)

| # | Diapositiva | Contenido | Apoyo |
|---|---|---|---|
| 1 | Portada | Equipo 2 · integrantes | — |
| 2 | Problema | Hojas de cálculo separadas → datos repetidos y pérdida del historial | §1.1 |
| 3 | Actores y requerimientos | Quién usa el sistema y qué debe hacer (RF-01…RF-13) | §1.2–1.3 |
| 4 | Reglas de negocio | RN-01…RN-14 y cómo se hace cumplir cada una | §1.4 |
| 5 | Modelo ER | 6 relaciones: 4 de uno a muchos y 2 de muchos a muchos | §2 |
| 6 | Tablas intermedias | `plan_estudio` e `inscripcion` | §2.2 |
| 7 | Modelo relacional | Tablas, llaves y reglas | §3 |
| 8 | Normalización | De la hoja de cálculo a 3FN, paso a paso | §4 |
| 9 | **Demo (1)** | Crear semestre y grupo, inscribir, calificar y sacar el reporte | `05_demo.sql` p. 1 |
| 10 | **Demo (2)** | Intentar romper las reglas y ver cómo se rechaza | `05_demo.sql` p. 2–3 |
| 11 | Consultas | Una básica (1), una intermedia (6) y una avanzada (9 o 10) | `03_consultas.sql` |
| 12 | Optimización | Antes y después de los índices (casos 1, 2 y 3) | §8 |
| 13 | Conclusiones | Logros, limitaciones y mejoras futuras | — |
| 14 | Preguntas | — | §10.3 |

**Preparación:** antes de la sesión, ejecutar `01_ddl.sql` y `02_dml.sql` para tener la base limpia. En vivo, correr `05_demo.sql` por partes (Ctrl+Shift+Enter en Workbench) y explicar cada resultado. Para mostrar que las consultas sirven para cualquier caso, cambiar los valores de `@periodo` o `@profesor`.

## 10.2 Reparto de la defensa individual

Cada integrante debe conocer todo el proyecto, pero presenta una parte:

| Integrante | Presenta | Debe poder explicar a fondo |
|---|---|---|
| 1 | Problema, actores y reglas | Por qué existe cada tabla y cada relación |
| 2 | Modelo ER y relacional | Cardinalidades, tablas intermedias, llaves, qué pasa al borrar |
| 3 | Normalización | Dependencias, problemas que se evitan, por qué cumple 3FN |
| 4 | Demo y consultas | Qué hace cada JOIN, LEFT vs INNER JOIN, WHERE vs HAVING |
| 5 | Índices y EXPLAIN | Por qué existe cada índice y cómo leer EXPLAIN |

## 10.3 Respuestas a las preguntas sugeridas

**¿Por qué se creó esta entidad?**
- *Grupo:* una materia puede abrirse varias veces en el mismo semestre (grupo A, grupo B), cada una con su profesor, cupo y horario.
- *Plan_estudio:* una misma materia (como Cálculo) está en varias carreras, y en cada una puede ir en un semestre distinto.
- *Periodo:* permite distinguir el Cálculo de 2025-1 del de 2026-1 y así conservar el historial.

**¿Qué regla de negocio representa esta relación?**
- Profesor → Grupo: "cada grupo tiene un profesor responsable".
- Estudiante ↔ Grupo: "la inscripción une al alumno con el grupo" y guarda su calificación.
- Carrera → Estudiante: "cada estudiante pertenece a una carrera vigente".

**¿Por qué la cardinalidad es 1:N o N:M?**
Se pregunta en los dos sentidos. ¿Un grupo puede tener varios profesores responsables? No. ¿Un profesor puede tener varios grupos? Sí. Entonces es **uno a muchos (1:N)**. ¿Un alumno puede estar en varios grupos? Sí. ¿Un grupo puede tener varios alumnos? Sí. Entonces es **muchos a muchos (N:M)**.

**¿Cómo se resolvió una relación N:M?**
Con una tabla intermedia, `inscripcion`, que guarda el alumno y el grupo. Así, "muchos a muchos" se convierte en dos relaciones de "uno a muchos". Además, ahí se guardan los datos que dependen de los dos (fecha, estado y calificación), y la pareja alumno-grupo no se puede repetir.

**¿Cuál es la PK y por qué?**
Cada tabla usa un número interno (`id_*`) que nunca cambia y ocupa poco espacio. Las claves reales (matrícula, CURP, clave de materia) también se protegen para que no se repitan, pero no se usan como PK porque la universidad podría cambiarlas. `plan_estudio` usa como PK la pareja (carrera, materia) porque ninguna otra tabla la referencia.

**¿Qué problema se evita con la normalización?**
- Al actualizar: el correo del profesor se cambia en un solo lugar.
- Al insertar: se puede registrar una materia o un profesor aunque todavía no tengan alumnos.
- Al eliminar: si se borra al último alumno, el grupo y su profesor no desaparecen.

**¿Por qué el modelo cumple 3FN?**
Cada celda tiene un solo dato (1FN); cada dato depende de toda la clave (2FN); y ningún dato depende de otro dato que no sea la clave (3FN). Por ejemplo, el nombre de la carrera no se guarda en el estudiante, sino en la tabla de carreras. Tampoco se guarda "aprobado", porque se deduce de la calificación.

**¿Qué garantiza esta FK o restricción?**
- `fk_inscripcion_grupo`: no se puede inscribir a nadie en un grupo que no existe.
- `uq_inscripcion`: nadie se inscribe dos veces al mismo grupo.
- `ck_inscripcion_calif`: la calificación está entre 0 y 10.
- `ck_inscripcion_baja`: un alumno dado de baja no recibe calificación.
- `uq_grupo_oferta`: no hay dos grupos "A" de la misma materia en el mismo semestre.

**¿Qué pasa al eliminar un registro relacionado?**
- Estudiantes, grupos, profesores, semestres y materias con historial **no se pueden borrar** (`RESTRICT`). Para "retirarlos" se cambia su estado (baja, cerrado…).
- Si se borra una carrera sin alumnos, su plan de estudios **se borra con ella** (`CASCADE`), porque sin carrera no tiene sentido.
- Si cambia un número interno, todas las tablas que lo usan **se actualizan solas** (`ON UPDATE CASCADE`).

**¿Por qué se creó este índice?**
- `idx_grupo_profesor_periodo`: para ver los grupos de un profesor; revisa 3 filas en vez de 75.
- `idx_inscripcion_grupo_calif`: el reporte de aprobación se responde leyendo solo el índice, sin ordenar ni agrupar aparte.
- `idx_estudiante_carrera_nombre`: entrega a los alumnos de una carrera ya ordenados por apellido.

**¿Qué hace el JOIN de esta consulta?** (consulta 6)
Un JOIN une tablas. El `LEFT JOIN` conserva a **todos** los estudiantes, aunque no tengan inscripción; a los que no tienen, les pone valores vacíos (NULL). Luego `IS NULL` deja solo a esos: los que no se inscribieron. El filtro del semestre va en el `ON`; si se pusiera en el `WHERE`, eliminaría a esos alumnos y la consulta fallaría.

**¿Cómo podría optimizarse?**
Revisar con `EXPLAIN` cómo busca MySQL; no aplicar funciones a las columnas que se buscan; crear índices pensando en qué se filtra y qué se ordena; y, si los datos crecen mucho, dividir la tabla de inscripciones por semestre y guardar ya calculados los reportes de semestres cerrados.

**Otras preguntas probables**
- *¿Por qué la calificación no es una tabla aparte?* Porque cada inscripción tiene una sola calificación final. Si hubiera calificaciones parciales, sí haría falta una tabla `calificacion`.
- *¿Por qué usar triggers?* Una regla `CHECK` solo puede revisar la fila que se está guardando. Para revisar el cupo o si la carrera está vigente hay que consultar otras tablas, y eso solo lo puede hacer un trigger.
- *¿Cómo se conserva el historial?* Las inscripciones nunca se borran, los grupos viejos quedan como "cerrados" y si un alumno recursa se crea una inscripción nueva. La vista `vw_historial_academico` (kárdex) lo muestra todo.
