<style>
table, tr, pre, blockquote, img, .codehilite { break-inside: avoid; page-break-inside: avoid; }
h2, h3, h4, h2 + p, h3 + p, h4 + p { break-after: avoid; page-break-after: avoid; }
th, td { padding: 5pt 8pt; font-size: 10pt; line-height: 1.4; }
td code, th code { font-size: 8.5pt; }
</style>

# Presentación final y defensa individual

**Proyecto integrador · Equipo 2 · Sistema de Gestión Universitaria**

## 1. Guion de la presentación (≈ 15 min)

Las referencias de la columna "Apoyo" son secciones del reporte técnico (`01_Reporte_Tecnico`).

| Diapositiva | Contenido | Apoyo |
|---|---|---|
| **1.** Portada | Equipo 2 · integrantes | — |
| **2.** Problema | Hojas de cálculo separadas → datos repetidos y pérdida del historial | §1.1 |
| **3.** Actores y requerimientos | Quién usa el sistema y qué debe hacer (RF-01 a RF-13) | §1.2 y §1.3 |
| **4.** Reglas de negocio | RN-01 a RN-14 y cómo se hace cumplir cada una | §1.4 |
| **5.** Modelo ER | 6 relaciones: 4 de uno a muchos y 2 de muchos a muchos | §2 |
| **6.** Tablas intermedias | `plan_estudio` e `inscripcion` | §2.2 |
| **7.** Modelo relacional | Tablas, llaves y reglas | §3 |
| **8.** Normalización | De la hoja de cálculo a 3FN, paso a paso | §4 |
| **9.** Demo (1) | Crear semestre y grupo, inscribir, calificar y sacar el reporte | `05_demo.sql`, parte 1 |
| **10.** Demo (2) | Intentar romper las reglas y ver cómo se rechaza | `05_demo.sql`, partes 2 y 3 |
| **11.** Consultas | Una básica (1), una intermedia (6) y una avanzada (9 o 10) | `03_consultas.sql` |
| **12.** Optimización | Antes y después de los índices (casos 1, 2 y 3) | §8 |
| **13.** Conclusiones | Logros, limitaciones y mejoras futuras | — |
| **14.** Preguntas | — | Banco de respuestas |

### Preparación de la demo

1. Antes de la sesión, ejecutar `01_ddl.sql` y `02_dml.sql` para tener la base limpia.

2. En vivo, correr `05_demo.sql` por partes (seleccionar el bloque y pulsar Ctrl+Shift+Enter en Workbench) y explicar cada resultado.

3. Desactivar antes *Query → Stop Script on Error*, porque la parte 2 provoca errores a propósito.

4. Para mostrar que las consultas sirven para cualquier caso, cambiar los valores de `@periodo` o `@profesor` en `03_consultas.sql`.

## 2. Reparto de la defensa individual

Cada integrante debe conocer todo el proyecto, pero presenta una parte:

| Integrante | Presenta | Debe poder explicar a fondo |
|---|---|---|
| 1 | Problema, actores y reglas | Por qué existe cada tabla y cada relación |
| 2 | Modelo ER y relacional | Cardinalidades, tablas intermedias, llaves y qué pasa al borrar |
| 3 | Normalización | Dependencias, problemas que se evitan y por qué cumple 3FN |
| 4 | Demo y consultas | Qué hace cada JOIN, LEFT vs INNER JOIN, WHERE vs HAVING |
| 5 | Índices y EXPLAIN | Por qué existe cada índice y cómo leer EXPLAIN |
