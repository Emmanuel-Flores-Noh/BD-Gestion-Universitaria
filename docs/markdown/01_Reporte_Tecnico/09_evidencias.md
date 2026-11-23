# 9. Evidencias de ejecución y demostración funcional

## 9.1 Entorno y procedimiento

| Elemento | Valor |
|---|---|
| Motor de la evidencia | MariaDB 13.0.2 (compatible con la sintaxis de MySQL 8 que se usa: InnoDB, CHECK, triggers, CTE, funciones de ventana) |
| Motor objetivo | MySQL 8.0 o superior |
| Juego de caracteres | utf8mb4 / utf8mb4_unicode_ci |
| Fecha de ejecución | 19/11/2026 |

Ejecución completa (recrea la BD y regenera todas las evidencias):
```bash
sh sql/ejecutar_todo.sh root
```
o manualmente, en orden:
```bash
mysql -u root -p < sql/01_ddl.sql
mysql -u root -p < sql/02_dml.sql
mysql -u root -p --table < sql/03_consultas.sql
mysql -u root -p --table < sql/04_indices_explain.sql
mysql -u root -p --table --force -vvv < sql/05_demo.sql   # --force: continúa tras los errores esperados
```
En MySQL Workbench: abrir cada script y ejecutarlo con ⚡ (*Execute*). Para `05_demo.sql`, desactivar *"Stop script execution on errors"* en *Query → Stop Script on Error*.

| Archivo de evidencia | Contenido |
|---|---|
| [`01_ddl_salida.txt`](evidencias/01_ddl_salida.txt) | Creación de la BD, 8 tablas, 5 índices, 4 triggers, 3 vistas y 2 procedimientos, sin errores |
| [`02_dml_salida.txt`](evidencias/02_dml_salida.txt) | Carga de datos y conteo final por tabla |
| [`03_consultas_salida.txt`](evidencias/03_consultas_salida.txt) | Resultado de las 10 consultas obligatorias |
| [`04_explain_salida.txt`](evidencias/04_explain_salida.txt) | Planes de ejecución antes y después |
| [`05_demo_salida.txt`](evidencias/05_demo_salida.txt) | Demostración funcional y pruebas de integridad |

## 9.2 Carga de datos de prueba

```
+--------------+-----------+
| tabla        | registros |
+--------------+-----------+
| carrera      |         5 |   4 vigentes + 1 LIQUIDADA
| asignatura   |        24 |   1 INACTIVA (plan 1998)
| plan_estudio |        49 |
| periodo      |         4 |   3 CERRADOS + 1 EN_CURSO (2026-2)
| profesor     |        14 |   1 con LICENCIA
| estudiante   |        60 |   2 en BAJA_TEMPORAL
| grupo        |        75 |
| inscripcion  |       597 |   calificadas, bajas y en curso
+--------------+-----------+
```
Los datos son **ficticios** (nombres, CURP, RFC y correos generados). Son coherentes: cada estudiante cursa asignaturas del plan de su carrera según su semestre; los periodos cerrados tienen calificaciones y alguna baja; el periodo en curso tiene inscripciones sin calificar.

## 9.3 Consultas obligatorias: muestra de resultados

Niveles: **Básico** 1–3 · **Intermedio** 4–6 · **Avanzado** 7–10. La salida completa está en `evidencias/03_consultas_salida.txt`.

**Consulta 4 (intermedio): grupos del profesor D01002 en 2026-2**
```
| profesor             | periodo | clave_asignatura | asignatura                  | clave_grupo | horario              |
| Teresa Pérez Sánchez | 2026-2  | EST201           | Probabilidad y Estadística  | A           | LU-MI 09:00-11:00    |
| Teresa Pérez Sánchez | 2026-2  | MAT102           | Cálculo Integral            | A           | MA-JU 11:00-13:00    |
| Teresa Pérez Sánchez | 2026-2  | PRG101           | Fundamentos de Programación | A           | MA-JU-VI 11:00-13:00 |
```

**Consulta 6 (intermedio, LEFT JOIN): estudiantes sin inscripción en 2026-2**
```
| matricula | estudiante             | carrera | estatus       |
| A25000023 | Díaz Canché Pablo      | IIN     | BAJA_TEMPORAL |
| A26000015 | Morales Flores Rosa    | ISC     | ACTIVO        |
| A25000006 | Torres González Juan   | ISC     | BAJA_TEMPORAL |
| A26000040 | Flores Herrera Diego   | LAE     | ACTIVO        |
| A25000052 | Castro Gutiérrez Elena | LCP     | ACTIVO        |
```

**Consulta 8 (avanzado, RANK): asignaturas con más inscritos**
```
| clave  | nombre                        | grupos_ofertados | total_inscritos | posicion |
| COM101 | Comunicación Oral y Escrita   |                6 |              70 |        1 |
| MAT101 | Cálculo Diferencial           |                5 |              67 |        2 |
| ETI101 | Ética Profesional             |                5 |              56 |        3 |
| EST201 | Probabilidad y Estadística    |                4 |              47 |        4 |
| ADM101 | Fundamentos de Administración |                4 |              43 |        5 |
```

**Consulta 9 (avanzado, HAVING): profesores con más de dos grupos en 2026-2**
```
| num_empleado | profesor              | tipo_contrato   | grupos | horas_semana | detalle                      |
| D01005       | Raúl Rojas Medina     | TIEMPO_COMPLETO |      3 |           17 | BDD301-A, PRG201-A, RED301-A |
| D01002       | Teresa Pérez Sánchez  | ASIGNATURA      |      3 |           16 | EST201-A, MAT102-A, PRG101-A |
| D01013       | Héctor González López | TIEMPO_COMPLETO |      3 |           15 | IND201-A, IND301-A, MAT101-A |
| ...          |                       |                 |        |              |                              |
```

**Consulta 10 (avanzado): reporte de aprobación por asignatura y periodo (extracto 2026-1)**
```
| periodo | clave  | asignatura                  | evaluados | aprobados | reprobados | pct_aprobacion | promedio |
| 2026-1  | MKT201 | Mercadotecnia               |         4 |         2 |          2 |           50.0 |     7.35 |
| 2026-1  | ETI101 | Ética Profesional           |        19 |        13 |          6 |           68.4 |     7.93 |
| 2026-1  | MAT101 | Cálculo Diferencial         |        18 |        16 |          2 |           88.9 |     8.49 |
| 2026-1  | PRG101 | Fundamentos de Programación |         8 |         8 |          0 |          100.0 |     8.69 |
```

## 9.4 Demostración funcional (`05_demo.sql`, parte 1)

Criterio solicitado: *crear periodo y grupo; asignar asignatura y profesor; inscribir varios estudiantes; registrar calificaciones y generar lista y reporte de aprobación.*

| Paso | Acción | Resultado |
|---|---|---|
| 1.1 | `INSERT` del periodo **2027-1** (PLANEADO) | ✔ 1 fila |
| 1.2 | `INSERT` del grupo **BDD301-A** con el profesor D01005 y cupo 6 | ✔ id_grupo 76, ABIERTO |
| 1.3 | `CALL sp_inscribir(...)` × 6 estudiantes | ✔ 6 inscripciones INSCRITO |
| 1.4 | Lista del grupo (`vw_lista_grupo`) | ✔ 6 alumnos, calificación NULL |
| 1.5 | `CALL sp_registrar_calificacion(...)` × 6 | ✔ El trigger pone `CURSADA` y la fecha |
| 1.6 | Acta final | ✔ ver tabla abajo |
| 1.7 | Reporte de aprobación | ✔ 6 evaluados, 4 aprobados, 2 reprobados, **66.7 %**, promedio 7.67 |
| 1.8 | Carga docente del profesor (`vw_carga_docente`) | ✔ incluye 2027-1 |
| 1.9 | Kárdex de A25000001 (`vw_historial_academico`) | ✔ historial 2025-1 … 2027-1 conservado |

Acta final generada:
```
| matricula | estudiante              | estatus | calificacion_final | fecha_calificacion | resultado |
| A26000007 | Canché Martínez Iván    | CURSADA |              10.00 | 2026-11-19         | APROBADO  |
| A25000002 | Flores Gómez Miguel     | CURSADA |               8.00 | 2026-11-19         | APROBADO  |
| A26000004 | García Ortiz Juan       | CURSADA |               7.00 | 2026-11-19         | APROBADO  |
| A26000003 | Mendoza Guzmán Sofía    | CURSADA |               6.50 | 2026-11-19         | REPROBADO |
| A25000005 | Ramírez Rodríguez Elena | CURSADA |               5.00 | 2026-11-19         | REPROBADO |
| A25000001 | Salazar Romero Carlos   | CURSADA |               9.50 | 2026-11-19         | APROBADO  |
```
```
| periodo | clave  | asignatura     | evaluados | aprobados | reprobados | pct_aprobacion | promedio |
| 2027-1  | BDD301 | Bases de Datos |         6 |         4 |          2 |           66.7 |     7.67 |
```

## 9.5 Integridad de las relaciones (`05_demo.sql`, partes 2 y 3)

Todas las operaciones inválidas son **rechazadas por el motor**:

| # | Prueba | Mecanismo | Error obtenido |
|---|---|---|---|
| 2.1 | Inscribir dos veces al mismo grupo | `UNIQUE uq_inscripcion` (RN-04) | `ERROR 1062 Duplicate entry '8-77' for key 'uq_inscripcion'` |
| 2.2 | Inscribir en un grupo inexistente | FK `fk_inscripcion_grupo` | `ERROR 1452 Cannot add or update a child row: a foreign key constraint fails` |
| 2.3 | Calificar una inscripción inexistente | `sp_registrar_calificacion` (RN-05) | `ERROR 1644 RN-05: no existe inscripción para ese estudiante y grupo.` |
| 2.4 | Calificación = 11 | `CHECK ck_inscripcion_calif` (RN-11) | `ERROR 4025 CONSTRAINT ck_inscripcion_calif failed` (MySQL: 3819) |
| 2.5 | Inscribir el 7.º alumno (cupo 6) | Trigger (RN-08) | `ERROR 1644 RN-08: el grupo alcanzó su cupo máximo.` |
| 2.6 | Inscribir a un alumno en BAJA_TEMPORAL | Trigger (RN-06) | `ERROR 1644 RN-06: el estudiante no está ACTIVO.` |
| 2.7 | Registrar a un estudiante en una carrera LIQUIDADA | Trigger (RN-01) | `ERROR 1644 RN-01: la carrera indicada no está vigente.` |
| 2.8 | Segundo grupo "A" de BDD301 en 2027-1 | `UNIQUE uq_grupo_oferta` (RN-03) | `ERROR 1062 Duplicate entry '12-5-A' for key 'uq_grupo_oferta'` |
| 2.9 | Inscribirse en BDD301-B estando en BDD301-A | Trigger (RN-09) | `ERROR 1644 RN-09: ya inscrito en otro grupo de esa asignatura en el periodo.` |
| 2.10 | Periodo con fecha_fin < fecha_inicio | `CHECK ck_periodo_fechas` (RN-13) | `ERROR 4025 CONSTRAINT ck_periodo_fechas failed` |
| 2.11 | `DELETE` de un estudiante con historial | FK `ON DELETE RESTRICT` (RN-12) | `ERROR 1451 Cannot delete or update a parent row` |
| 2.12 | `DELETE` de un profesor con grupos | FK `ON DELETE RESTRICT` | `ERROR 1451 Cannot delete or update a parent row` |
| 3.3 | Inscribir en un grupo ya CERRADO | Trigger (RN-07) | `ERROR 1644 RN-07: el grupo no está ABIERTO para inscripción.` |

Acciones referenciales que **sí** proceden:

| # | Prueba | Resultado |
|---|---|---|
| 3.1 | `DELETE` de una carrera sin estudiantes que tiene 3 asignaturas en su plan | `ON DELETE CASCADE`: filas en plan_estudio **3 → 0** |
| 3.2 | `UPDATE grupo SET id_grupo = 9000` en un grupo con 6 inscripciones | `ON UPDATE CASCADE`: las 6 inscripciones ahora apuntan a 9000; no quedan huérfanas |
