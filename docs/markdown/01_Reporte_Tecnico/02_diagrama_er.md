# 2. Diagrama Entidad-Relación

## 2.1 Diagrama ER conceptual

![ER_conceptual](ER_conceptual.mmd)

## 2.2 Diagrama ER lógico (con N:M resueltas)

Las dos relaciones N:M se resuelven con **entidades asociativas** que tienen atributos propios:

![er logico](ER_Logico.mmd)

## 2.3 Relaciones, cardinalidades y participación

Notación (mín..máx) leída desde cada extremo.

| # | Relación | Tipo | Lado A (mín..máx) | Lado B (mín..máx) | Regla de negocio que representa |
|---|---|---|---|---|---|
| R1 | **Carrera – Estudiante** (pertenece) | **1:N** | Una carrera tiene **0..N** estudiantes | Un estudiante pertenece a **1..1** carrera | RN-01. La participación del estudiante es **total**: no existe estudiante sin carrera. Una carrera nueva o liquidada puede no tener alumnos. |
| R2 | **Carrera – Asignatura** (plan de estudio) | **N:M** | Una carrera incluye **0..N** asignaturas | Una asignatura pertenece a **0..N** carreras | Materias comunes (Cálculo, Comunicación) se comparten entre carreras. Atributos de la relación: `semestre` y `caracter`. |
| R3 | **Asignatura – Grupo** (se oferta en) | **1:N** | Una asignatura se oferta en **0..N** grupos | Un grupo es de **1..1** asignatura | RN-02 y RN-03 |
| R4 | **Periodo – Grupo** (abre) | **1:N** | Un periodo abre **0..N** grupos | Un grupo pertenece a **1..1** periodo | RN-03. Un periodo `PLANEADO` puede no tener grupos aún. |
| R5 | **Profesor – Grupo** (imparte) | **1:N** | Un profesor imparte **0..N** grupos | Un grupo tiene **1..1** profesor responsable | RN-03. Participación **opcional** del profesor: uno con licencia puede no tener grupos en el periodo. |
| R6 | **Estudiante – Grupo** (inscripción) | **N:M** | Un estudiante se inscribe en **0..N** grupos | Un grupo tiene **0..N** inscritos (≤ cupo) | RN-04 a RN-10. Atributos: fecha, estatus y **calificación final**. |

**Cumplimiento del mínimo común:** 4 relaciones 1:N (R1, R3, R4, R5) ≥ 3 ✔ · 2 relaciones N:M (R2, R6) ≥ 2 ✔ · 6 relaciones en total ≥ 6 ✔.

### Precisión temporal

- **R1 Carrera–Estudiante** registra la carrera **actual** del estudiante. El historial de cambios de carrera quedó fuera del alcance acordado. Si se necesitara, R1 se convertiría en N:M con una tabla `estudiante_carrera(id_estudiante, id_carrera, fecha_inicio, fecha_fin)`.
- **R5 Profesor–Grupo** es temporal **por medio del periodo**. El mismo profesor tiene grupos distintos en cada periodo, y como los grupos de periodos cerrados no se borran, la carga docente histórica se conserva.
- **R6 Inscripción** es el **historial académico**: cada fila es un estudiante en un grupo de un periodo concreto. Un recursamiento es una inscripción nueva en un grupo de otro periodo, así que no se pierde la calificación anterior.

## 2.4 Diccionario de entidades

| Entidad | Tipo | ¿Por qué existe? |
|---|---|---|
| **Carrera** | Fuerte | Agrupa a los estudiantes y define el plan de estudios. Su estatus controla RN-01. |
| **Asignatura** | Fuerte | Catálogo único de materias, independiente de la carrera y del periodo. Así se evita repetir sus datos en cada grupo. |
| **Periodo** | Fuerte | Ubica en el tiempo la oferta académica. Gracias a él se conserva el historial (consultas "en el periodo X"). |
| **Profesor** | Fuerte | Docente que se asigna a los grupos. Permite calcular la carga docente. |
| **Estudiante** | Fuerte | Sujeto de la inscripción y del historial académico. |
| **Grupo** | Fuerte (con FK obligatorias) | Es la **oferta concreta**: una asignatura en un periodo con un profesor, un cupo y un horario. Sin esta entidad no se podría tener dos grupos de la misma materia en el mismo periodo. |
| **Plan_estudio** | Asociativa (N:M) | Resuelve Carrera N:M Asignatura y guarda el semestre y el carácter. |
| **Inscripción** | Asociativa (N:M) | Resuelve Estudiante N:M Grupo y guarda la calificación final y el estatus de la inscripción. |
