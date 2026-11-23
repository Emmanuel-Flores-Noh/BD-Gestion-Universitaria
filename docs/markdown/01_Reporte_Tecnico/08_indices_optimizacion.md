# 8. Índices y optimización

## 8.1 Inventario de índices

InnoDB crea un índice automáticamente para cada **PK**, cada **UNIQUE** y cada **FK** que no tenga ya un índice que empiece por su columna. Por eso, cuando un índice compuesto empieza con la columna de la FK, ese índice **también sirve a la FK** y no se crea uno duplicado.

| Tabla | Índice | Columnas | Tipo | Origen / propósito |
|---|---|---|---|---|
| carrera | PRIMARY | id_carrera | PK | Identidad |
| carrera | uq_carrera_clave | clave | UNIQUE | RN-14 + búsqueda por clave (consultas 1 y 2) |
| carrera | uq_carrera_nombre | nombre | UNIQUE | Evitar duplicados |
| asignatura | uq_asignatura_clave | clave | UNIQUE | Búsqueda por clave (consulta 3) |
| periodo | uq_periodo_clave | clave | UNIQUE | Búsqueda por clave de periodo (consultas 4, 5, 6 y 9) |
| profesor | uq_profesor_empleado / rfc / correo | — | UNIQUE | RN-14; búsqueda por número de empleado (consulta 4) |
| **profesor** | **idx_profesor_apellidos** | apellido_paterno, apellido_materno, nombre | Secundario | Búsquedas y listados alfabéticos de docentes |
| estudiante | uq_estudiante_matricula / curp / correo | — | UNIQUE | RN-14; búsqueda por matrícula (procedimientos) |
| **estudiante** | **idx_estudiante_carrera_nombre** | id_carrera, apellido_paterno, apellido_materno, nombre | Secundario | **Consulta 1**: filtro por carrera y ORDER BY apellidos. También sirve a la FK `fk_estudiante_carrera`. |
| plan_estudio | PRIMARY | id_carrera, id_asignatura | PK | Consulta 2 (carrera → asignaturas) |
| plan_estudio | fk_plan_asignatura | id_asignatura | FK | Búsqueda inversa (asignatura → carreras) |
| grupo | uq_grupo_oferta | id_asignatura, id_periodo, clave_grupo | UNIQUE | RN-03; consulta 3; sirve a `fk_grupo_asignatura` |
| **grupo** | **idx_grupo_profesor_periodo** | id_profesor, id_periodo | Secundario | **Consultas 4 y 9** (carga docente). Sirve a `fk_grupo_profesor`. |
| **grupo** | **idx_grupo_periodo_asignatura** | id_periodo, id_asignatura | Secundario | **Consultas 5, 6 y 10** (oferta de un periodo). Sirve a `fk_grupo_periodo`. |
| inscripcion | uq_inscripcion | id_estudiante, id_grupo | UNIQUE | RN-04; consultas 6 y 7 (inscripciones de un estudiante); sirve a `fk_inscripcion_estudiante` |
| **inscripcion** | **idx_inscripcion_grupo_calif** | id_grupo, estatus, calificacion_final | Secundario **cubriente** | **Consultas 3, 5, 8 y 10** y conteo de cupo del trigger. Sirve a `fk_inscripcion_grupo`. |

### Criterios de diseño

1. **Columnas de igualdad primero, luego rango u orden.** En `(id_carrera, apellido_paterno, …)` el `WHERE id_carrera = ?` usa la primera columna, y el `ORDER BY apellidos` aprovecha el orden de las siguientes. Así no hace falta ordenar (*filesort*).
2. **Prefijo izquierdo.** `idx_grupo_profesor_periodo (id_profesor, id_periodo)` sirve para "grupos de un profesor" y para "grupos de un profesor en un periodo", pero **no** para "grupos de un periodo". Por eso existe además `idx_grupo_periodo_asignatura`.
3. **Índice cubriente.** `idx_inscripcion_grupo_calif` contiene todas las columnas de `inscripcion` que usan los reportes. En InnoDB cada índice secundario incluye la PK, así que la consulta se responde **sólo con el índice** (`Using index`), sin leer la fila.
4. **No indexar de más.** Cada índice hace más lentos los `INSERT`/`UPDATE` y ocupa espacio. No se indexaron columnas de baja selectividad por sí solas (por ejemplo `estatus`) ni columnas que no aparecen en `WHERE`, `JOIN` u `ORDER BY`.

## 8.2 Cómo leer EXPLAIN

| Columna | Qué indica | Valores, de mejor a peor |
|---|---|---|
| `type` | Método de acceso a la tabla | `const` → `eq_ref` → `ref` → `range` → `index` → **`ALL`** (recorrido completo) |
| `key` | Índice elegido | `NULL` = no usó índice |
| `key_len` | Bytes del índice que se usan | Más bytes = más columnas del índice compuesto aprovechadas |
| `ref` | Con qué se compara el índice | `const` = literal; `tabla.col` = JOIN |
| `rows` | Filas que el optimizador **estima** examinar | Menos es mejor |
| `Extra` | Operaciones adicionales | ✔ `Using index` (cubriente) · ⚠ `Using filesort`, `Using temporary` (ordenar o agrupar en memoria o disco) |

## 8.3 Evidencia EXPLAIN: antes y después

Método: el plan **ANTES** se obtiene con `IGNORE INDEX (...)`, que simula que el índice no existe sin tener que borrarlo (InnoDB no permite borrar un índice que una FK necesita). El plan **DESPUÉS** es el normal. Base de datos: 60 estudiantes, 75 grupos, 597 inscripciones. *Entorno de evidencia: MariaDB 13 (el formato de EXPLAIN es el mismo que en MySQL 8).*

### Caso 1 · Consulta 1: estudiantes de una carrera ordenados por apellido
**ANTES** (sin `idx_estudiante_carrera_nombre`)
```
| table | type  | key              | key_len | ref   | rows | Extra                       |
| c     | const | uq_carrera_clave | 42      | const | 1    | Using index                 |
| e     | ALL   | NULL             | NULL    | NULL  | 60   | Using where; Using filesort |
```
**DESPUÉS**
```
| table | type  | key                           | key_len | ref   | rows | Extra       |
| c     | const | uq_carrera_clave              | 42      | const | 1    | Using index |
| e     | ref   | idx_estudiante_carrera_nombre | 4       | const | 18   | Using where |
```
**Interpretación:** pasa de recorrer **toda** la tabla (`ALL`, 60 filas) y ordenar después (`filesort`) a leer sólo las **18** filas de la carrera, que **ya salen ordenadas** por apellido. El `filesort` desaparece.

### Caso 2 · Consulta 4: grupos de un profesor en un periodo
**ANTES** (sin `idx_grupo_profesor_periodo`)
```
| table | type   | key                  | key_len | ref             | rows | Extra       |
| pr    | const  | uq_profesor_empleado | 42      | const           | 1    | Using index |
| p     | const  | uq_periodo_clave     | 24      | const           | 1    | Using index |
| g     | ALL    | NULL                 | NULL    | NULL            | 75   | Using where |
| a     | eq_ref | PRIMARY              | 4       | g.id_asignatura | 1    |             |
```
**DESPUÉS**
```
| table | type   | key                        | key_len | ref             | rows | Extra       |
| pr    | const  | uq_profesor_empleado       | 42      | const           | 1    | Using index |
| p     | const  | uq_periodo_clave           | 24      | const           | 1    | Using index |
| g     | ref    | idx_grupo_profesor_periodo | 8       | const,const     | 3    |             |
| a     | eq_ref | PRIMARY                    | 4       | g.id_asignatura | 1    |             |
```
**Interpretación:** `key_len = 8` (4 + 4 bytes) indica que se usan **las dos columnas** del índice compuesto. Se examinan **3** grupos en lugar de 75 (−96 %). Las búsquedas por número de empleado y por clave de periodo son `const` gracias a los índices UNIQUE.

### Caso 3 · Consulta 10: reporte de aprobación (índice cubriente)
**ANTES** (sin `idx_inscripcion_grupo_calif`)
```
| table | type   | key     | ref        | rows | Extra                                        |
| i     | ALL    | NULL    | NULL       | 597  | Using where; Using temporary; Using filesort |
| g     | eq_ref | PRIMARY | i.id_grupo | 1    | Using where                                  |
```
**DESPUÉS**
```
| table | type  | key                         | ref        | rows | Extra                    |
| g     | index | PRIMARY                     | NULL       | 75   | Using where              |
| i     | ref   | idx_inscripcion_grupo_calif | g.id_grupo | 7    | Using where; Using index |
```
**Interpretación:** sin el índice se recorren las **597** inscripciones y se agrupan en una **tabla temporal** con ordenamiento. Con el índice, el optimizador **invierte el orden del JOIN**: recorre los grupos ya ordenados por PK (no hace falta `temporary` ni `filesort` para el `GROUP BY`) y por cada grupo lee unas 7 entradas del índice. `Using index` confirma que **no lee la tabla `inscripcion`**: estatus y calificación están en el propio índice.

### Caso 4 · Oferta de grupos de un periodo
**ANTES** (sin `idx_grupo_periodo_asignatura`)
```
| table | type  | key                 | ref                    | rows | Extra       |
| a     | index | uq_asignatura_clave | NULL                   | 24   | Using index |
| g     | ref   | uq_grupo_oferta     | a.id_asignatura,const  | 1    | Using index |
```
**DESPUÉS**
```
| table | type   | key                          | ref             | rows | Extra       |
| g     | ref    | idx_grupo_periodo_asignatura | const           | 25   | Using index |
| a     | eq_ref | PRIMARY                      | g.id_asignatura | 1    |             |
```
**Interpretación:** sin el índice, el optimizador recorre **todo el catálogo** de asignaturas y busca en cada una si hay grupo en el periodo (24 búsquedas). Con el índice va directo a los grupos del periodo (`ref const`) y obtiene cada asignatura por PK (`eq_ref`). La ventaja crece con el número de periodos: el plan "antes" aumenta con el historial, el "después" no.

> **Observación (caso 4-C del script):** en la consulta 5 completa (`GROUP BY id_grupo`), con sólo 75 grupos, el optimizador **decide no usar** el índice del periodo y recorre la PK, porque así ya obtiene las filas ordenadas para el `GROUP BY`. MySQL tiene un optimizador **basado en costos**: el mismo índice se usa o no según el volumen y la distribución de los datos. Con miles de grupos (muchos periodos de historial) el costo del recorrido completo crece y el plan cambia al índice.

### Caso 5 · Búsqueda por matrícula
```
| table      | type  | key                     | key_len | ref   | rows |
| estudiante | const | uq_estudiante_matricula | 36      | const | 1    |
```
`const`: como mucho una fila. La restricción `UNIQUE` garantiza la integridad **y** además acelera las búsquedas.

### Caso 6 · Consulta 6 (anti-join con LEFT JOIN … IS NULL)
```
| table | type   | key                     | ref             | rows | Extra                                |
| p     | const  | uq_periodo_clave        | const           | 1    | Using index                          |
| e     | index  | uq_estudiante_matricula | NULL            | 60   | Using index                          |
| i     | ref    | uq_inscripcion          | e.id_estudiante | 10   | Using where; Using index; Not exists |
| g     | eq_ref | PRIMARY                 | i.id_grupo      | 1    | Using where                          |
```
`Not exists` indica que el motor reconoce el **anti-join**: deja de buscar inscripciones de un estudiante en cuanto encuentra una del periodo. `uq_inscripcion` (que empieza por `id_estudiante`) se usa como índice de búsqueda.

## 8.4 Recomendaciones de optimización aplicadas y propuestas

**Aplicadas en las consultas (`03_consultas.sql`):**
1. **Filtrar por columnas indexadas sin funciones.** Se compara `p.clave = '2026-2'` y no `YEAR(p.fecha_inicio) = 2026`, porque una función sobre la columna impide usar el índice.
2. **Condiciones del LEFT JOIN dentro del `ON`** (consultas 5 y 6). Si se ponen en el `WHERE`, el LEFT JOIN se convierte en INNER JOIN y se pierden los grupos con 0 inscritos.
3. **`WHERE` antes que `HAVING`** (consulta 9). El periodo se filtra en `WHERE`, que reduce las filas **antes** de agrupar; `HAVING` sólo evalúa el agregado `COUNT(*) > 2`.
4. **Sólo las columnas necesarias** (no `SELECT *` en los reportes). Así los índices cubrientes pueden funcionar.
5. **`COUNT(columna)` frente a `COUNT(*)`.** `COUNT(i.id_inscripcion)` en el LEFT JOIN cuenta 0 para los grupos vacíos.
6. **Datos derivados calculados y no almacenados** (aprobados, inscritos, promedio). No hay que mantenerlos sincronizados y el índice cubriente hace barato calcularlos.

**Propuestas para mayor volumen:**
1. Usar `EXPLAIN ANALYZE` (MySQL 8.0.18+) para comparar tiempos **reales** además de los estimados.
2. **Particionar `inscripcion`** por rango de periodo si el historial crece a millones de filas. Los reportes de un periodo leerían una sola partición.
3. **Tablas resumen** (vistas materializadas por evento o trigger) para el reporte de aprobación de periodos **cerrados**, que ya no cambian.
4. Revisar índices sin uso con `sys.schema_unused_indexes` y eliminar los que sólo cuestan en escritura.
5. Ejecutar `ANALYZE TABLE` después de cargas masivas, para que las estadísticas del optimizador estén al día.
