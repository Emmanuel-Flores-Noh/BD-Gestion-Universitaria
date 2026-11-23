# Instrucciones
## 1. Objetivo general
El proyecto integrador articula el análisis de requerimientos, el modelado conceptual y lógico, la normalización, la implementación en MySQL y la consulta y optimización de datos. Cada equipo resolverá un escenario diferente, pero todos se evaluarán con las mismas especificaciones y la misma rúbrica.
Objetivo general: diseñar e implementar una base de datos relacional consistente, normalizada y funcional que responda a una problemática definida, justificando las decisiones de modelado y demostrando su operación en MySQL.
## 2. Organización
•	La solución debe ser original y congruente con el escenario.
•	Las entidades sugeridas son orientativas: no constituyen un modelo completo ni impiden proponer entidades adicionales justificadas.
## 3. Entregable 1. Reporte tecnico
1.	Documento de análisis: problema, actores, requerimientos funcionales y reglas de negocio.
2.	Diagrama Entidad-Relación con entidades, atributos relevantes, relaciones y cardinalidades.
3.	Modelo relacional con tablas, atributos, PK, FK y restricciones.
4.	Documento de normalización hasta 3FN con justificaciones.
5.	Script DDL completo para crear la base de datos y sus objetos.
6.	Script DML para cargar datos de prueba coherentes.
7.	Archivo con las 10 consultas SQL obligatorias y comentarios.
8.	Documento de índices y optimización, incluyendo evidencia de EXPLAIN.
9.	Evidencias de ejecución y demostración funcional.
10.	Presentación final y defensa individual.
## 4. Entregable 2. Presentacion
•	Presentación del problema 
•	Modelo ER 
•	Modelo relacional y normalización 
•	Demostración en MySQL 
•	Consultas y optimización 
•	Preguntas 

## 5. Entregable 3. Scripts para creación de consultas
 

## 6. Preguntas sugeridas 
•	¿Por qué se creó esta entidad?
•	¿Qué regla de negocio representa esta relación?
•	¿Por qué la cardinalidad es 1:N o N:M?
•	¿Cómo se resolvió una relación N:M?
•	¿Cuál es la PK y por qué?
•	¿Qué anomalía se evita con la normalización?
•	¿Por qué el modelo cumple 3FN?
•	¿Qué garantiza esta FK o restricción?
•	¿Qué ocurre al eliminar un registro relacionado?
•	¿Por qué se creó este índice?
•	¿Qué hace el JOIN de esta consulta?
•	¿Cómo podría optimizarse?

# Caso de analisis

Equipo 2. Sistema de gestión universitaria
Contexto
Una universidad requiere administrar su oferta académica por periodos, la asignación de docentes y la inscripción de estudiantes a grupos.
Descripción formal
Construir una base de datos que represente carreras, asignaturas, periodos, grupos, profesores, inscripciones y calificaciones, conservando el historial académico.
Requerimientos funcionales
•	Registrar estudiantes, profesores, carreras y asignaturas.
•	Definir periodos escolares y grupos ofertados.
•	Asignar profesor a cada grupo.
•	Inscribir estudiantes y registrar su calificación final.
•	Consultar carga docente, listas y resultados académicos.
Requerimientos de datos y entidades sugeridas
Estudiante, Profesor, Carrera, Asignatura, Periodo, Grupo, Inscripción (con calificación o entidad Calificación justificada).
El equipo debe definir atributos, dominios, claves, estados, fechas y datos históricos pertinentes; esta lista no es el modelo final.
Reglas de negocio
•	Cada estudiante está asociado a una carrera vigente, según el alcance acordado.
•	Una asignatura puede ofertarse en varios grupos y periodos.
•	Cada grupo corresponde a una asignatura y un periodo y tiene un profesor responsable.
•	La inscripción resuelve la relación N:M entre estudiante y grupo.
•	Un estudiante no puede inscribirse dos veces en el mismo grupo; la calificación solo se registra para una inscripción existente.
Relaciones y cardinalidades mínimas sugeridas
•	Carrera 1:N Estudiante
•	Asignatura 1:N Grupo
•	Periodo 1:N Grupo
•	Profesor 1:N Grupo
•	Estudiante N:M Grupo (Inscripción)
Además de estas relaciones, el modelo final deberá cumplir el mínimo común de 3 relaciones 1:N y 2 relaciones N:M, y contener al menos 6 relaciones en total. Si una cardinalidad sugerida requiere precisión temporal o participación opcional, el equipo debe explicitarla.
Consultas SQL obligatorias (progresión)
1. Listar estudiantes por carrera.
2. Mostrar asignaturas de una carrera.
3. Consultar estudiantes inscritos en un grupo.
4. Listar grupos impartidos por un profesor en un periodo.
5. Contar inscritos por grupo.
6. Encontrar estudiantes sin inscripción en el periodo (LEFT JOIN).
7. Calcular promedio por estudiante.
8. Identificar asignaturas con mayor número de inscritos.
9. Encontrar profesores que imparten más de dos grupos (HAVING).
10. Reporte de aprobación por asignatura y periodo.
Criterios de demostración
Crear periodo y grupo; asignar asignatura y profesor; inscribir varios estudiantes; registrar calificaciones y generar lista y reporte de aprobación.
La demostración debe usar datos ficticios, mostrar integridad de las relaciones y ejecutar al menos una consulta de cada nivel de dificultad

