# 8. Índices y optimización

> **En palabras simples:** un **índice** funciona como el índice alfabético de un libro. Sin él, para encontrar un tema hay que hojear el libro completo; con él, se va directo a la página. En una base de datos, un índice permite encontrar filas sin revisar la tabla entera. A cambio, ocupa espacio y hace un poco más lento guardar datos, así que solo se crean los necesarios.

## 8.1 Inventario de índices

MySQL crea algunos índices automáticamente (para cada PK, UNIQUE y FK). Los marcados en **negritas** los creamos nosotros para acelerar consultas concretas. Cuando un índice empieza por la misma columna que una FK, MySQL lo reutiliza para la FK y no crea otro.

| Tabla | Índice | Columnas | Tipo | Para qué sirve |
|---|---|---|---|---|
| carrera | PRIMARY | id_carrera | PK | Identificar cada carrera |
| carrera | uq_carrera_clave | clave | UNIQUE | Que no se repita; buscar por clave (consultas 1 y 2) |
| carrera | uq_carrera_nombre | nombre | UNIQUE | Que no se repita el nombre |
| asignatura | uq_asignatura_clave | clave | UNIQUE | Buscar materia por clave (consulta 3) |
| periodo | uq_periodo_clave | clave | UNIQUE | Buscar semestre por clave (consultas 4, 5, 6 y 9) |
| profesor | uq_profesor_empleado / rfc / correo | — | UNIQUE | Que no se repitan; buscar por número de empleado |
| **profesor** | **idx_profesor_apellidos** | apellidos, nombre | Propio | Listados de profesores en orden alfabético |
| estudiante | uq_estudiante_matricula / curp / correo | — | UNIQUE | Que no se repitan; buscar por matrícula |
| **estudiante** | **idx_estudiante_carrera_nombre** | id_carrera, apellidos, nombre | Propio | **Consulta 1**: alumnos de una carrera ya ordenados por apellido |
| plan_estudio | PRIMARY | id_carrera, id_asignatura | PK | Materias de una carrera (consulta 2) |
| plan_estudio | fk_plan_asignatura | id_asignatura | FK | Carreras que llevan una materia |
| grupo | uq_grupo_oferta | id_asignatura, id_periodo, clave_grupo | UNIQUE | Evitar grupos repetidos (RN-03); consulta 3 |
| **grupo** | **idx_grupo_profesor_periodo** | id_profesor, id_periodo | Propio | **Consultas 4 y 9**: grupos de un profesor en un semestre |
| **grupo** | **idx_grupo_periodo_asignatura** | id_periodo, id_asignatura | Propio | **Consultas 5, 6 y 10**: grupos de un semestre |
| inscripcion | uq_inscripcion | id_estudiante, id_grupo | UNIQUE | Evitar inscripción doble (RN-04); consultas 6 y 7 |
| **inscripcion** | **idx_inscripcion_grupo_calif** | id_grupo, estatus, calificacion_final | Propio (cubriente) | **Consultas 3, 5, 8 y 10** y conteo del cupo |

**Cómo se decidieron:**
1. **Primero la columna que se filtra, luego la que se ordena.** Para "alumnos de la carrera X ordenados por apellido", el índice empieza por carrera y sigue con apellidos: los alumnos salen ya ordenados.
2. **El orden de las columnas importa.** Un índice (profesor, semestre) sirve para buscar por profesor, pero no para buscar solo por semestre, igual que una guía telefónica ordenada por apellido no ayuda a buscar por nombre de pila. Por eso hay otro índice que empieza por semestre.
3. **Índice cubriente:** contiene todos los datos que necesita el reporte, así que se responde leyendo solo el índice, sin abrir la tabla.
4. **No crear índices de más:** no se indexan columnas con pocos valores distintos (como `estatus`) ni las que nunca se usan para buscar u ordenar.

## 8.2 Cómo leer EXPLAIN

> **En palabras simples:** `EXPLAIN` le pregunta a MySQL **cómo piensa buscar** los datos antes de hacerlo. Sirve para saber si usará un índice (rápido) o revisará toda la tabla (lento).

| Columna | Qué dice |
|---|---|
| `type` | Cómo busca, de mejor a peor: `const` (una fila exacta) → `eq_ref` → `ref` → `range` → `index` → **`ALL`** (revisa toda la tabla) |
| `key` | Qué índice usa (`NULL` = ninguno) |
| `key_len` | Cuánto del índice aprovecha |
| `rows` | Cuántas filas calcula que tendrá que revisar (menos es mejor) |
| `Extra` | ✔ `Using index` = respondió solo con el índice · ⚠ `Using filesort` / `Using temporary` = tuvo que ordenar o agrupar aparte (más lento) |

## 8.3 Evidencia EXPLAIN: antes y después

Para ver el "antes", se le pidió a MySQL que ignorara el índice (`IGNORE INDEX`); el "después" es el funcionamiento normal. Datos de prueba: 60 estudiantes, 75 grupos y 597 inscripciones. *Ejecutado en MariaDB 13, que muestra EXPLAIN igual que MySQL 8.*

### Caso 1 · Consulta 1: estudiantes de una carrera ordenados por apellido
```
ANTES  | e | ALL | NULL                          | NULL | NULL  | 60 | Using where; Using filesort |
DESPUÉS| e | ref | idx_estudiante_carrera_nombre | 4    | const | 18 | Using where                 |
```
**Antes** revisaba a los 60 alumnos y luego los ordenaba. **Después** va directo a los 18 de esa carrera, que ya salen ordenados.

### Caso 2 · Consulta 4: grupos de un profesor en un semestre
```
ANTES  | g | ALL | NULL                       | NULL | NULL        | 75 | Using where |
DESPUÉS| g | ref | idx_grupo_profesor_periodo | 8    | const,const | 3  |             |
```
**Antes** revisaba los 75 grupos; **después**, solo los 3 de ese profesor (96 % menos trabajo). `key_len = 8` indica que usa las dos columnas del índice (profesor y semestre).

### Caso 3 · Consulta 10: reporte de aprobación
```
ANTES  | i | ALL   | NULL                        | NULL       | 597 | Using where; Using temporary; Using filesort |
       | g | eq_ref| PRIMARY                     | i.id_grupo | 1   | Using where                                  |
DESPUÉS| g | index | PRIMARY                     | NULL       | 75  | Using where                                  |
       | i | ref   | idx_inscripcion_grupo_calif | g.id_grupo | 7   | Using where; Using index                     |
```
**Antes** revisaba las 597 inscripciones y tenía que agruparlas y ordenarlas aparte. **Después** recorre los grupos y, para cada uno, lee unas 7 entradas del índice, que ya contiene el estado y la calificación (`Using index`), sin abrir la tabla.

### Caso 4 · Grupos que se ofrecen en un semestre
```
ANTES  | a | index  | uq_asignatura_clave          | NULL            | 24 | Using index |
       | g | ref    | uq_grupo_oferta              | a.id_asignatura | 1  | Using index |
DESPUÉS| g | ref    | idx_grupo_periodo_asignatura | const           | 25 | Using index |
       | a | eq_ref | PRIMARY                      | g.id_asignatura | 1  |             |
```
**Antes** recorría todas las materias preguntando "¿tienes grupo en este semestre?". **Después** va directo a los grupos del semestre. La diferencia crece con los años: mientras más historial haya, más lento sería el "antes".

> **Caso 4-C:** en la consulta 5, con solo 75 grupos, MySQL decide no usar este índice porque le sale más barato recorrer todo. MySQL elige el camino que calcula más rápido según la cantidad de datos; con miles de grupos sí usaría el índice.

### Caso 5 · Búsqueda por matrícula
`type = const`: encuentra al alumno al instante con `uq_estudiante_matricula`. La misma restricción que impide matrículas repetidas también acelera la búsqueda.

### Caso 6 · Consulta 6: alumnos sin inscripción
`Not exists` indica que, en cuanto MySQL encuentra una inscripción del alumno en el semestre, deja de buscar, porque ya sabe que ese alumno no va en el resultado.

## 8.4 Recomendaciones

**Ya aplicadas en las consultas (`03_consultas.sql`):**
1. **No aplicar funciones a la columna que se busca.** Se escribe `p.clave = '2026-2'` y no `YEAR(p.fecha_inicio) = 2026`, porque la función impide usar el índice.
2. **En un LEFT JOIN, los filtros van en el `ON`** (consultas 5 y 6). Si se ponen en el `WHERE`, se pierden los grupos con 0 inscritos.
3. **Filtrar con `WHERE` antes de agrupar** y dejar `HAVING` solo para condiciones sobre totales (consulta 9).
4. **Pedir solo las columnas necesarias**, sin `SELECT *`.
5. **Contar con `COUNT(i.id_inscripcion)`** para que los grupos vacíos den 0.
6. **Calcular** aprobados, inscritos y promedios en vez de guardarlos.

**Si los datos crecen mucho:** medir tiempos reales con `EXPLAIN ANALYZE`; dividir la tabla `inscripcion` por semestre (particionar); guardar ya calculados los reportes de semestres cerrados; borrar los índices que nunca se usan; y ejecutar `ANALYZE TABLE` después de cargas grandes para que MySQL tenga estadísticas actualizadas.
