# Sistema de Gestión Universitaria: Proyecto Integrador (Equipo 2)

Base de datos relacional en **MySQL 8** para administrar la oferta académica por periodos, la asignación de docentes, la inscripción de estudiantes a grupos y sus calificaciones, **conservando el historial académico**.

## Entregable 1: Reporte técnico

| # | Elemento solicitado | Archivo |
|---|---|---|
| 1 | Documento de análisis: problema, actores, requerimientos funcionales y reglas de negocio | [docs/entregable1/01_analisis.md](docs/entregable1/01_analisis.md) |
| 2 | Diagrama Entidad-Relación con entidades, atributos, relaciones y cardinalidades | [docs/entregable1/02_diagrama_er.md](docs/entregable1/02_diagrama_er.md) |
| 3 | Modelo relacional con tablas, atributos, PK, FK y restricciones | [docs/entregable1/03_modelo_relacional.md](docs/entregable1/03_modelo_relacional.md) |
| 4 | Documento de normalización hasta 3FN con justificaciones | [docs/entregable1/04_normalizacion.md](docs/entregable1/04_normalizacion.md) |
| 5 | Script DDL completo (tablas, índices, triggers, vistas, procedimientos) | [sql/01_ddl.sql](sql/01_ddl.sql) |
| 6 | Script DML con datos de prueba coherentes | [sql/02_dml.sql](sql/02_dml.sql) |
| 7 | Las 10 consultas SQL obligatorias, comentadas | [sql/03_consultas.sql](sql/03_consultas.sql) |
| 8 | Documento de índices y optimización con evidencia EXPLAIN | [docs/entregable1/08_indices_optimizacion.md](docs/entregable1/08_indices_optimizacion.md) · [sql/04_indices_explain.sql](sql/04_indices_explain.sql) |
| 9 | Evidencias de ejecución y demostración funcional | [docs/entregable1/09_evidencias.md](docs/entregable1/09_evidencias.md) · [sql/05_demo.sql](sql/05_demo.sql) · [evidencias/](docs/entregable1/evidencias/) |
| 10 | Presentación final y defensa individual (guion y banco de respuestas) | [docs/entregable1/10_presentacion_defensa.md](docs/entregable1/10_presentacion_defensa.md) |

## Resumen del modelo

- **8 tablas:** `carrera`, `asignatura`, `plan_estudio`, `periodo`, `profesor`, `estudiante`, `grupo`, `inscripcion`
- **6 relaciones:** 4 de 1:N (Carrera–Estudiante, Asignatura–Grupo, Periodo–Grupo, Profesor–Grupo) y 2 de N:M (Carrera–Asignatura vía `plan_estudio`, Estudiante–Grupo vía `inscripcion`)
- **Integridad:** PK, FK con RESTRICT/CASCADE, UNIQUE, CHECK y 4 triggers para las reglas que involucran otras tablas
- **3 vistas** (lista de grupo, carga docente, kárdex) y **2 procedimientos** (inscribir, registrar calificación)
- Normalizado hasta **3FN** (también cumple FNBC)

## Ejecución rápida

```bash
mysql -u root -p < sql/01_ddl.sql          # crea la BD gestion_universitaria
mysql -u root -p < sql/02_dml.sql          # datos de prueba
mysql -u root -p --table < sql/03_consultas.sql
mysql -u root -p --table < sql/04_indices_explain.sql
mysql -u root -p --table --force -vvv < sql/05_demo.sql   # incluye errores ESPERADOS
```
O todo junto, regenerando las evidencias: `sh sql/ejecutar_todo.sh root`

## Estructura

```
├── README.md
├── docs/
│   ├── extras/Instrucciones.md        # enunciado del proyecto
│   └── entregable1/                   # documentos del reporte técnico
│       └── evidencias/                # salidas reales de ejecución
└── sql/
    ├── 01_ddl.sql  02_dml.sql  03_consultas.sql
    ├── 04_indices_explain.sql  05_demo.sql
    └── ejecutar_todo.sh
```
