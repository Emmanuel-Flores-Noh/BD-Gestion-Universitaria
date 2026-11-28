# 9. Evidencias de ejecución y demostración funcional

Esta sección muestra que la base de datos **funciona de verdad**: se crea sin errores, se llena con datos de prueba, responde las consultas y rechaza los datos incorrectos.

## 9.1 Entorno y cómo se ejecutó

Se ejecutó el 19/11/2026 en **MariaDB 13.0.2** (compatible con MySQL 8). Está pensada para **MySQL 8.0 o superior**, con soporte de acentos y ñ.

```bash
sh sql/ejecutar_todo.sh root          # crea todo desde cero y genera las evidencias
# o paso a paso:
mysql -u root -p < sql/01_ddl.sql                          # crea tablas y reglas
mysql -u root -p < sql/02_dml.sql                          # carga datos de prueba
mysql -u root -p --table < sql/03_consultas.sql            # 10 consultas
mysql -u root -p --table < sql/04_indices_explain.sql      # pruebas de índices
mysql -u root -p --table --force -vvv < sql/05_demo.sql    # demostración (--force: continúa aunque haya errores, que son intencionales)
```
En MySQL Workbench, para `05_demo.sql` hay que desactivar *Query → Stop Script on Error*, porque la demo provoca errores a propósito para mostrar que las reglas funcionan.

| Archivo de evidencia | Qué muestra |
|---|---|
| [`01_ddl_salida.txt`](evidencias/01_ddl_salida.txt) | Se crearon 8 tablas, 5 índices, 4 triggers, 3 vistas y 2 procedimientos sin errores |
| [`02_dml_salida.txt`](evidencias/02_dml_salida.txt) | Carga de datos y cuántos registros quedaron por tabla |
| [`03_consultas_salida.txt`](evidencias/03_consultas_salida.txt) | Resultado de las 10 consultas obligatorias |
| [`04_explain_salida.txt`](evidencias/04_explain_salida.txt) | Comparación de búsquedas con y sin índices |
| [`05_demo_salida.txt`](evidencias/05_demo_salida.txt) | Demostración completa y pruebas de reglas |

## 9.2 Datos de prueba

| Tabla | Registros | Detalle |
|---|---|---|
| carrera | 5 | 1 cerrada (LIQUIDADA) |
| asignatura | 24 | 1 inactiva |
| plan_estudio | 49 | |
| periodo | 4 | 3 cerrados y 2026-2 en curso |
| profesor | 14 | 1 con licencia |
| estudiante | 60 | 2 con baja temporal |
| grupo | 75 | |
| inscripcion | 597 | calificadas, bajas y en curso |

Todos los datos son **inventados** (nombres, CURP, RFC y correos), pero tienen sentido: cada alumno lleva materias de su carrera, los semestres pasados ya tienen calificaciones y el actual todavía no.

## 9.3 Consultas obligatorias: ejemplos de resultados

Niveles: **Básico** 1–3 · **Intermedio** 4–6 · **Avanzado** 7–10 (todos los resultados están en `03_consultas_salida.txt`).

**Consulta 4 (intermedio): grupos de la profesora D01002 en 2026-2**
```
| profesor             | clave  | asignatura                  | grupo | horario              |
| Teresa Pérez Sánchez | EST201 | Probabilidad y Estadística  | A     | LU-MI 09:00-11:00    |
| Teresa Pérez Sánchez | MAT102 | Cálculo Integral            | A     | MA-JU 11:00-13:00    |
| Teresa Pérez Sánchez | PRG101 | Fundamentos de Programación | A     | MA-JU-VI 11:00-13:00 |
```

**Consulta 6 (intermedio, LEFT JOIN): alumnos que no se inscribieron en 2026-2** (extracto)
```
| matricula | estudiante           | carrera | estatus       |
| A25000023 | Díaz Canché Pablo    | IIN     | BAJA_TEMPORAL |
| A26000015 | Morales Flores Rosa  | ISC     | ACTIVO        |
| A26000040 | Flores Herrera Diego | LAE     | ACTIVO        |
```

**Consulta 9 (avanzado, HAVING): profesores con más de dos grupos en 2026-2** (extracto)
```
| num_empleado | profesor             | grupos | horas_semana | detalle                      |
| D01005       | Raúl Rojas Medina    |      3 |           17 | BDD301-A, PRG201-A, RED301-A |
| D01002       | Teresa Pérez Sánchez |      3 |           16 | EST201-A, MAT102-A, PRG101-A |
```

**Consulta 10 (avanzado): porcentaje de aprobación por materia en 2026-1** (extracto)
```
| clave  | asignatura                  | evaluados | aprobados | pct_aprobacion | promedio |
| MKT201 | Mercadotecnia               |         4 |         2 |           50.0 |     7.35 |
| ETI101 | Ética Profesional           |        19 |        13 |           68.4 |     7.93 |
| PRG101 | Fundamentos de Programación |         8 |         8 |          100.0 |     8.69 |
```

## 9.4 Demostración paso a paso (`05_demo.sql`, parte 1)

Lo que se pidió demostrar: *crear un semestre y un grupo, asignarle materia y profesor, inscribir alumnos, calificarlos y generar la lista y el reporte de aprobación.*

| Paso | Qué se hizo | Resultado |
|---|---|---|
| 1.1 | Crear el semestre **2027-1** | ✔ Creado como PLANEADO |
| 1.2 | Crear el grupo **BDD301-A** con el profesor D01005 y cupo de 6 | ✔ Grupo abierto |
| 1.3 | Inscribir 6 alumnos (`sp_inscribir`) | ✔ 6 inscritos |
| 1.4 | Ver la lista del grupo | ✔ 6 alumnos, aún sin calificación |
| 1.5 | Capturar las 6 calificaciones | ✔ Cada inscripción cambia sola a CURSADA y se registra la fecha |
| 1.6–1.7 | Acta y reporte de aprobación | ✔ Ver abajo |
| 1.8 | Carga del profesor | ✔ Ya aparece el grupo de 2027-1 |
| 1.9 | Kárdex del alumno A25000001 | ✔ Se ve todo su historial, de 2025-1 a 2027-1 |

```
| matricula | estudiante              | calificacion_final | resultado |
| A26000007 | Canché Martínez Iván    |              10.00 | APROBADO  |
| A25000002 | Flores Gómez Miguel     |               8.00 | APROBADO  |
| A26000004 | García Ortiz Juan       |               7.00 | APROBADO  |
| A26000003 | Mendoza Guzmán Sofía    |               6.50 | REPROBADO |
| A25000005 | Ramírez Rodríguez Elena |               5.00 | REPROBADO |
| A25000001 | Salazar Romero Carlos   |               9.50 | APROBADO  |

| periodo | clave  | evaluados | aprobados | reprobados | pct_aprobacion | promedio |
| 2027-1  | BDD301 |         6 |         4 |          2 |           66.7 |     7.67 |
```

## 9.5 Las reglas sí se cumplen (partes 2 y 3)

Se intentaron operaciones incorrectas a propósito. **La base de datos rechazó todas**:

| # | Se intentó… | Quién lo impidió | Error |
|---|---|---|---|
| 2.1 | Inscribir dos veces al mismo alumno en el grupo | `uq_inscripcion` (RN-04) | 1062: dato duplicado |
| 2.2 | Inscribir en un grupo que no existe | FK `fk_inscripcion_grupo` | 1452: referencia inválida |
| 2.3 | Calificar a alguien que no está inscrito | `sp_registrar_calificacion` (RN-05) | 1644 RN-05 |
| 2.4 | Poner calificación de 11 | `ck_inscripcion_calif` (RN-11) | 4025 (en MySQL: 3819) |
| 2.5 | Inscribir a un 7.º alumno con cupo de 6 | Trigger (RN-08) | 1644 RN-08 |
| 2.6 | Inscribir a un alumno dado de baja | Trigger (RN-06) | 1644 RN-06 |
| 2.7 | Registrar a un alumno en una carrera cerrada | Trigger (RN-01) | 1644 RN-01 |
| 2.8 | Crear otro grupo "A" de BDD301 en 2027-1 | `uq_grupo_oferta` (RN-03) | 1062: dato duplicado |
| 2.9 | Inscribirse en BDD301-B estando ya en BDD301-A | Trigger (RN-09) | 1644 RN-09 |
| 2.10 | Crear un semestre que termina antes de empezar | `ck_periodo_fechas` (RN-13) | 4025 |
| 2.11 | Borrar a un alumno que tiene historial | `ON DELETE RESTRICT` (RN-12) | 1451: tiene registros relacionados |
| 2.12 | Borrar a un profesor que tiene grupos | `ON DELETE RESTRICT` | 1451: tiene registros relacionados |
| 3.3 | Inscribir en un grupo ya cerrado | Trigger (RN-07) | 1644 RN-07 |

Y estas operaciones **sí se permiten**, con efectos automáticos:
- **3.1** Al borrar una carrera **sin alumnos**, su plan de estudios se borra con ella (`ON DELETE CASCADE`): de 3 filas a 0.
- **3.2** Al cambiar el número interno de un grupo, sus 6 inscripciones se actualizan solas (`ON UPDATE CASCADE`) y ninguna queda "huérfana".
