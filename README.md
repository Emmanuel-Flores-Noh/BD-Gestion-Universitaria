# Sistema de Gestión Universitaria: Proyecto Integrador (Equipo 2)

Base de datos relacional en **MySQL 8** para administrar la oferta académica por periodos, la asignación de docentes, la inscripción de estudiantes a grupos y sus calificaciones, **conservando el historial académico**.

## Entregable 1: Reporte técnico

Todos los documentos y diagramas entregables se encuentran en la carpeta out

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
│   ├── diagramas/                     # diagramas Mermaid (.mmd)
│   └── markdown/
│       ├── 01_Reporte_Tecnico/        # reporte técnico (secciones 1-9)
│       │   └── evidencias/            # salidas reales de ejecución
├── out/                               # PDF generados con pdu
└── sql/
    ├── 01_ddl.sql  02_dml.sql  03_consultas.sql
    ├── 04_indices_explain.sql  05_demo.sql
    └── ejecutar_todo.sh
```
