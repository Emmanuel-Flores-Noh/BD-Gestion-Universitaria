# 8. Índices y optimización

> **En palabras simples:** un **índice** funciona como el índice alfabético de un libro. Sin él, para encontrar un tema hay que hojear el libro completo; con él, se va directo a la página.
>
> En una base de datos, un índice permite encontrar filas sin revisar la tabla entera. A cambio ocupa espacio y hace un poco más lento guardar datos, así que solo se crean los necesarios.

## 8.1 Inventario de índices

### Índices automáticos

MySQL crea un índice por cada PK, cada `UNIQUE` y cada FK. Estos ya ayudan a buscar:

- **PK** de cada tabla (`PRIMARY`): identificar cada fila.
- **Claves reales únicas:** `uq_carrera_clave`, `uq_asignatura_clave`, `uq_periodo_clave`, `uq_profesor_empleado`, `uq_estudiante_matricula`, entre otras. Impiden duplicados (RN-14) y permiten buscar por clave al instante.
- **`uq_grupo_oferta`** (asignatura, periodo, clave_grupo): evita grupos repetidos (RN-03).
- **`uq_inscripcion`** (estudiante, grupo): evita inscripciones dobles (RN-04) y sirve para buscar las materias de un alumno (consultas 6 y 7).
- **`fk_plan_asignatura`**: para saber en qué carreras está una materia.

### Índices creados por el equipo

| Índice | Columnas | Para qué sirve |
|---|---|---|
| `idx_estudiante_carrera_nombre` | carrera, apellidos, nombre | **Consulta 1:** alumnos de una carrera ya ordenados por apellido |
| `idx_profesor_apellidos` | apellidos, nombre | Listados de profesores en orden alfabético |
| `idx_grupo_profesor_periodo` | profesor, periodo | **Consultas 4 y 9:** grupos de un profesor en un semestre |
| `idx_grupo_periodo_asignatura` | periodo, asignatura | **Consultas 5, 6 y 10:** grupos de un semestre |
| `idx_inscripcion_grupo_calif` | grupo, estatus, calificación | **Consultas 3, 5, 8 y 10** y el conteo del cupo (índice cubriente) |

Cuando un índice empieza por la misma columna que una FK, MySQL lo reutiliza para la FK y no crea otro.

### Cómo se decidieron

1. **Primero la columna que se filtra, luego la que se ordena.** Para "alumnos de la carrera X ordenados por apellido", el índice empieza por carrera y sigue con apellidos: los alumnos salen ya ordenados.

2. **El orden de las columnas importa.** Un índice (profesor, semestre) sirve para buscar por profesor, pero no para buscar solo por semestre, igual que una guía telefónica ordenada por apellido no ayuda a buscar por nombre de pila. Por eso hay otro índice que empieza por semestre.

3. **Índice cubriente:** contiene todos los datos que necesita el reporte, así que se responde leyendo solo el índice, sin abrir la tabla.

4. **No crear índices de más:** no se indexan columnas con pocos valores distintos (como `estatus`) ni las que nunca se usan para buscar u ordenar.

## 8.2 Cómo leer EXPLAIN

> **En palabras simples:** `EXPLAIN` le pregunta a MySQL **cómo piensa buscar** los datos antes de hacerlo. Sirve para saber si usará un índice (rápido) o revisará toda la tabla (lento).

| Columna | Qué dice |
|---|---|
| `type` | Cómo busca, de mejor a peor: `const` (una fila exacta), `eq_ref`, `ref`, `range`, `index` y **`ALL`** (revisa toda la tabla) |
| `key` | Qué índice usa (`NULL` = ninguno) |
| `key_len` | Cuánto del índice aprovecha |
| `rows` | Cuántas filas calcula que tendrá que revisar (menos es mejor) |
| `Extra` | `Using index` = respondió solo con el índice ✔ · `Using filesort` = tuvo que ordenar aparte ⚠ |

## 8.3 Evidencia EXPLAIN: antes y después

Para ver el "antes" se le pidió a MySQL que ignorara el índice (`IGNORE INDEX`); el "después" es el funcionamiento normal.

Datos de prueba: 12 estudiantes, 8 grupos y 39 inscripciones. Resultados de `sql/04_indices_explain.sql` en MariaDB 13.1.2.

> Con tan pocos datos, la diferencia de tiempo no se nota. Lo importante es **cuántas filas revisa**: con miles de alumnos, el "antes" crece con toda la tabla y el "después" solo con lo que se busca.

### Caso 1 · Consulta 1: estudiantes de una carrera ordenados por apellido

| | Antes | Después |
|---|---|---|
| `type` | `ALL` | `ref` |
| `key` | ninguno | `idx_estudiante_carrera_nombre` |
| `rows` | 12 | 7 |
| `Extra` | Using where; **Using filesort** | Using where |

**Antes** revisaba a los 12 alumnos y luego los ordenaba. **Después** va directo a los 7 de esa carrera, que ya salen ordenados: desaparece el `filesort`.

### Caso 2 · Consulta 4: grupos de un profesor en un semestre

| | Antes | Después |
|---|---|---|
| `type` | `ref` | `ref` |
| `key` | `idx_grupo_periodo_asignatura` | `idx_grupo_profesor_periodo` |
| `key_len` | 4 | 8 |
| `rows` | 4 | 3 |

**Antes** solo podía filtrar por semestre (4 grupos) y luego revisar cuál era del profesor. **Después** usa las dos columnas del índice (`key_len = 8`, profesor y semestre) y llega directo a sus 3 grupos.

### Caso 3 · Consulta 10: reporte de aprobación (índice cubriente)

| | Antes | Después |
|---|---|---|
| `type` | `ALL` | `ref` |
| `key` | ninguno | `idx_inscripcion_grupo_calif` |
| `rows` | 39 | 7 |
| `Extra` | Using where | Using where; **Using index** |

**Antes** revisaba las 39 inscripciones. **Después** lee solo las 7 del grupo, y `Using index` indica que el estado y la calificación salen del propio índice, sin abrir la tabla.

### Caso 4 · Grupos que se ofrecen en un semestre

| | Antes | Después |
|---|---|---|
| `type` | `index` | `ref` |
| `key` | `uq_grupo_oferta` | `idx_grupo_periodo_asignatura` |
| `rows` | 8 | 4 |

**Antes** recorría el índice completo de grupos (todos los semestres). **Después** va directo a los 4 grupos del semestre. Mientras más semestres haya en el historial, mayor es la diferencia.

### Caso 5 · Búsqueda por matrícula

`type = const` y `rows = 1` con `uq_estudiante_matricula`: encuentra al alumno al instante.

La misma restricción que impide matrículas repetidas también acelera la búsqueda.

### Caso 6 · Consulta 6: alumnos sin inscripción

| Tabla | Cómo la lee | Detalle |
|---|---|---|
| periodo | `const` con `uq_periodo_clave` | Encuentra el semestre por su clave |
| estudiante | `index` (12 filas) | Recorre a todos los alumnos |
| inscripcion | `ref` con `uq_inscripcion` | **Not exists:** deja de buscar en cuanto encuentra una inscripción |
| grupo | `eq_ref` por PK | Revisa el semestre de cada inscripción |

`Not exists` indica que, en cuanto MySQL encuentra una inscripción del alumno en el semestre, deja de buscar, porque ya sabe que ese alumno no va en el resultado.

## 8.4 Recomendaciones

### Ya aplicadas en las consultas

1. **No aplicar funciones a la columna que se busca.** Se escribe `p.clave = '2026-2'` y no `YEAR(p.fecha_inicio) = 2026`, porque la función impide usar el índice.

2. **En un LEFT JOIN, los filtros van en el `ON`** (consultas 5 y 6). Si se ponen en el `WHERE`, se pierden los grupos con 0 inscritos.

3. **Filtrar con `WHERE` antes de agrupar** y dejar `HAVING` solo para condiciones sobre totales (consulta 9).

4. **Pedir solo las columnas necesarias**, sin `SELECT *`.

5. **Contar con `COUNT(i.id_inscripcion)`** para que los grupos vacíos den 0.

6. **Calcular** aprobados, inscritos y promedios en vez de guardarlos.

### Si los datos crecen mucho

- Medir tiempos reales con `EXPLAIN ANALYZE`.
- Dividir la tabla `inscripcion` por semestre (particionar).
- Guardar ya calculados los reportes de semestres cerrados.
- Borrar los índices que nunca se usan.
- Ejecutar `ANALYZE TABLE` después de cargas grandes, para que MySQL tenga estadísticas actualizadas.
