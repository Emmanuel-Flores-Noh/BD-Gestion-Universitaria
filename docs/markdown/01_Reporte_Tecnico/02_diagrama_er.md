# 2. Diagrama Entidad-Relación

> **En palabras simples:** un diagrama Entidad-Relación es un "mapa" de la información. Las **entidades** son las cosas que queremos guardar (estudiantes, grupos, profesores…), sus **atributos** son los datos de cada una (nombre, matrícula…) y las **relaciones** dicen cómo se conectan entre sí (un profesor *imparte* grupos).

## 2.1 Diagrama ER conceptual

![ER_conceptual](ER_conceptual.mmd)

## 2.2 Diagrama ER lógico (con N:M resueltas)

Cuando la relación es de "muchos a muchos" (N:M), se agrega una tabla intermedia que las une. Aquí hay dos: `plan_estudio` (carreras ↔ materias) e `inscripcion` (estudiantes ↔ grupos).

![er logico](ER_Logico.mmd)

## 2.3 Relaciones y cardinalidades

> **En palabras simples:** la cardinalidad dice *cuántos* de un lado se conectan con *cuántos* del otro.
> - **1:N (uno a muchos):** una carrera tiene muchos estudiantes, pero cada estudiante está en una sola carrera.
> - **N:M (muchos a muchos):** un estudiante se inscribe en muchos grupos y un grupo tiene muchos estudiantes.
>
> La notación **0..N** significa "de cero a muchos" y **1..1** significa "exactamente uno".

| # | Relación | Tipo | Se lee como | Regla / nota |
|---|---|---|---|---|
| R1 | Carrera – Estudiante | **1:N** | Una carrera tiene 0..N estudiantes; cada estudiante tiene 1..1 carrera | RN-01. No existe estudiante sin carrera |
| R2 | Carrera – Asignatura | **N:M** | Una carrera incluye varias materias; una materia puede estar en varias carreras | Guarda en qué semestre va y si es obligatoria u optativa |
| R3 | Asignatura – Grupo | **1:N** | Una materia se abre en 0..N grupos; cada grupo es de 1..1 materia | RN-02, RN-03 |
| R4 | Periodo – Grupo | **1:N** | Un semestre tiene 0..N grupos; cada grupo es de 1..1 semestre | Un semestre planeado puede no tener grupos aún |
| R5 | Profesor – Grupo | **1:N** | Un profesor da 0..N grupos; cada grupo tiene 1..1 profesor | Un profesor con licencia puede no tener grupos |
| R6 | Estudiante – Grupo | **N:M** | Un estudiante está en varios grupos; un grupo tiene varios estudiantes (hasta su cupo) | Es la **inscripción**: guarda fecha, estado y calificación |

**Cumple el mínimo pedido:** 4 relaciones 1:N (se piden 3) ✔ · 2 relaciones N:M (se piden 2) ✔ · 6 relaciones en total (se piden 6) ✔.

**¿Y el tiempo?**
- **R1:** se guarda solo la carrera *actual* del estudiante; el historial de cambios de carrera quedó fuera del alcance.
- **R5:** como cada grupo pertenece a un semestre y los grupos viejos no se borran, se sabe qué grupos dio cada profesor en cada semestre.
- **R6:** cada inscripción es una línea del historial. Si un alumno recursa una materia, se crea una inscripción nueva y la calificación anterior se conserva.

## 2.4 Diccionario de entidades

| Entidad | Tipo | ¿Por qué existe? |
|---|---|---|
| **Carrera** | Fuerte | Agrupa a los estudiantes y define su plan de estudios |
| **Asignatura** | Fuerte | Lista única de materias, para no repetir sus datos en cada grupo |
| **Periodo** | Fuerte | Indica el semestre; permite distinguir el Cálculo de 2025-1 del de 2026-1 |
| **Profesor** | Fuerte | Persona que imparte los grupos |
| **Estudiante** | Fuerte | Persona que se inscribe y tiene un historial |
| **Grupo** | Fuerte | Una materia concreta en un semestre, con profesor, cupo y horario |
| **Plan_estudio** | Intermedia | Une carreras con materias |
| **Inscripción** | Intermedia | Une estudiantes con grupos y guarda la calificación |

> **En palabras simples:** una entidad **fuerte** existe por sí misma (un profesor existe aunque no dé clases); una entidad **intermedia** (o asociativa) solo existe para unir a otras dos.
