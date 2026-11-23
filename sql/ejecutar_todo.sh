#!/usr/bin/env sh
# ---------------------------------------------------------------------
# Ejecuta todos los scripts en orden y regenera las evidencias.
# Uso:  sh sql/ejecutar_todo.sh [usuario]      (por defecto: root)
# Requiere el cliente "mysql" (o "mariadb") en el PATH. Si el usuario tiene
# contraseña, expórtela antes:  export MYSQL_PWD=******
# ---------------------------------------------------------------------
set -e
cd "$(dirname "$0")/.."
U="${1:-root}"
CLI="$(command -v mysql || command -v mariadb)"
EV=docs/entregable1/evidencias
mkdir -p "$EV"

echo "1/5 DDL";       "$CLI" -u "$U" --table -vvv          < sql/01_ddl.sql            > "$EV/01_ddl_salida.txt"     2>&1
echo "2/5 DML";       "$CLI" -u "$U" --table -vvv          < sql/02_dml.sql            > "$EV/02_dml_salida.txt"     2>&1
echo "3/5 Consultas"; "$CLI" -u "$U" --table -vvv          < sql/03_consultas.sql      > "$EV/03_consultas_salida.txt" 2>&1
echo "4/5 EXPLAIN";   "$CLI" -u "$U" --table -vvv          < sql/04_indices_explain.sql > "$EV/04_explain_salida.txt" 2>&1
echo "5/5 Demo";      "$CLI" -u "$U" --table -vvv -n --force < sql/05_demo.sql          > "$EV/05_demo_salida.txt"    2>&1
echo "Listo. Evidencias en $EV/"
