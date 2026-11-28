#!/usr/bin/env sh
# Ejecuta los scripts en orden y guarda las salidas como evidencia.
# Uso: sh sql/ejecutar_todo.sh [usuario]   (si hay contraseña: export MYSQL_PWD=...)
set -e
cd "$(dirname "$0")/.."
U="${1:-root}"
CLI="$(command -v mariadb || command -v mysql)"
EV=docs/markdown/01_Reporte_Tecnico/evidencias
mkdir -p "$EV"

# stdbuf evita que los errores queden desordenados respecto al resto de la salida
run() {
  if command -v stdbuf >/dev/null; then stdbuf -o0 "$CLI" -u "$U" --table -vvv "$@"
  else "$CLI" -u "$U" --table -vvv "$@"; fi
}

echo "1/5 DDL";       run < sql/01_ddl.sql            > "$EV/01_ddl_salida.txt" 2>&1
echo "2/5 DML";       run < sql/02_dml.sql            > "$EV/02_dml_salida.txt" 2>&1
echo "3/5 Consultas"; run < sql/03_consultas.sql      > "$EV/03_consultas_salida.txt" 2>&1
echo "4/5 EXPLAIN";   run < sql/04_indices_explain.sql > "$EV/04_explain_salida.txt" 2>&1
echo "5/5 Demo";      run --force < sql/05_demo.sql   > "$EV/05_demo_salida.txt" 2>&1
echo "Listo. Evidencias en $EV/"
