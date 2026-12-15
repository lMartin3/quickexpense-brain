#!/usr/bin/env bash
# Compila el trabajo final a PDF a partir de documentacion/.
#
# Uso:
#   herramientas/compilar.sh                  genera el LaTeX y compila el PDF
#   herramientas/compilar.sh --con-pendientes incluye los puntos sin respuesta (con la leyenda "Pendiente")
#   herramientas/compilar.sh --solo-latex     genera latex/generado/ sin compilar
#   herramientas/compilar.sh --limpiar        borra latex/build/
#   herramientas/compilar.sh --entregable NOMBRE
#                                             compila un entregable parcial con el perfil
#                                             herramientas/entregables/NOMBRE.conf (PUNTOS, CASOS, SALIDA)
#   herramientas/compilar.sh --puntos SPEC    solo los puntos indicados, por ejemplo "1-5.2,10,11"
#   herramientas/compilar.sh --casos LISTA    solo los casos de uso indicados, por ejemplo "CU-003-001,CU-005-001"
#
# Resultado: latex/build/main.pdf (o latex/build/SALIDA.pdf en un entregable parcial)
# Requiere: pandoc, xelatex y latexmk.

set -euo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOC="$RAIZ/documentacion"
LATEX="$RAIZ/latex"
GEN="$LATEX/generado"
BUILD="$LATEX/build"
FILTROS="$RAIZ/herramientas/latex"
ENTREGABLES="$RAIZ/herramientas/entregables"

CON_PENDIENTES=false
COMPILAR=true
PUNTOS="" CASOS="" SALIDA=""
ARG_PUNTOS="" ARG_CASOS=""
valor_de() { [[ $# -ge 2 && -n "$2" ]] || { echo "Falta el valor de $1 (ver --help)" >&2; exit 1; }; }
while (($#)); do
  arg="$1"
  case "$arg" in
    --entregable)
      valor_de "$@"
      perfil="$ENTREGABLES/$2.conf"
      if [[ ! -f "$perfil" ]]; then
        echo "No existe el entregable '$2'. Disponibles:" >&2
        for f in "$ENTREGABLES"/*.conf; do [[ -e "$f" ]] && echo "  $(basename "$f" .conf)" >&2; done
        exit 1
      fi
      # shellcheck disable=SC1090
      source "$perfil"
      shift ;;
    --puntos) valor_de "$@"; ARG_PUNTOS="$2"; shift ;;
    --casos) valor_de "$@"; ARG_CASOS="$2"; shift ;;
    --con-pendientes) CON_PENDIENTES=true ;;
    --solo-latex) COMPILAR=false ;;
    --limpiar) rm -rf "$BUILD"; echo "Borrado $BUILD"; exit 0 ;;
    -h|--help) sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Opción desconocida: $arg (ver --help)" >&2; exit 1 ;;
  esac
  shift
done
# --puntos y --casos pisan lo definido por el perfil
[[ -n "$ARG_PUNTOS" ]] && PUNTOS="$ARG_PUNTOS"
[[ -n "$ARG_CASOS" ]] && CASOS="$ARG_CASOS"
CASOS_SEL="${CASOS//,/ }"

for cmd in pandoc xelatex latexmk; do
  command -v "$cmd" >/dev/null || { echo "Falta '$cmd' en el PATH" >&2; exit 1; }
done

# Títulos de los capítulos y de los subtítulos intermedios, según la consigna
# (capítulo 10: fuentes/consigna-propia.md)
declare -A CAPITULOS=(
  [1]="Descripción General"
  [2]="Análisis estratégico"
  [3]="Análisis FODA"
  [4]="Segmentación"
  [5]="Plan de Acción"
  [6]="Plan de Marketing"
  [7]="Operaciones"
  [8]="Plan Financiero-Económico"
  [9]="Factibilidades"
  [10]="Aspectos Descriptivos de la Solución Tecnológica"
  [11]="Anexos"
)
declare -A INTERMEDIOS=(
  [2.1]="Análisis de Contexto"
  [2.2]="Análisis de la Competencia"
  [6.4]="Producto. Estrategia de Producto"
  [6.5]="Precio. Estrategia de Precio"
  [6.6]="Comunicaciones integradas de marketing"
  [6.7]="Distribución"
  [10.4]="Documento visión (requerimientos)"
  [10.5]="Análisis de requerimientos (hito RRR)"
  [10.6]="Diseño preliminar (hito PDR)"
  [10.6.2]="Arquitectura"
  [10.7]="Diseño crítico (hito CDR)"
  [10.8]="Verificación y validación"
)

# Extrae la sección "Respuesta" de un .md (vacío si el punto no se incluye).
# Formato de salida: latex (preliminares) o markdown intermedio (contenido con citas).
convertir() {
  local archivo="$1" formato="$2"; shift 2
  pandoc "$archivo" -f markdown -t "$formato" \
    --lua-filter="$FILTROS/respuesta.lua" \
    -M incluir_pendientes="$CON_PENDIENTES" \
    ${CASOS_SEL:+-M casos="$CASOS_SEL"} "$@"
}

# --- Filtro de puntos (PUNTOS) --------------------------------------------------------
# Compara componente a componente, con semántica de prefijo: "10" incluye 10.x y "1-5.2"
# incluye de 1.1 a 5.2 (y 5.2.x), pero no 5.3. Sin PUNTOS se incluye todo.
# Devuelve -1, 0 o 1 según el primer argumento (truncado a la cantidad de componentes del
# segundo) sea menor, igual o mayor que el segundo.
comparar_prefijo() {
  local -a p b
  IFS=. read -ra p <<< "$1"
  IFS=. read -ra b <<< "$2"
  local i x y
  for ((i = 0; i < ${#b[@]}; i++)); do
    x=$((10#${p[i]:-0})); y=$((10#${b[i]}))
    ((x < y)) && { echo -1; return; }
    ((x > y)) && { echo 1; return; }
  done
  echo 0
}

punto_incluido() {
  [[ -z "$PUNTOS" ]] && return 0
  local punto="$1" item desde hasta
  local -a items
  IFS=, read -ra items <<< "$PUNTOS"
  for item in "${items[@]}"; do
    item="${item// /}"
    desde="${item%%-*}"; hasta="${item##*-}"
    [[ "$(comparar_prefijo "$punto" "$desde")" -ge 0 && "$(comparar_prefijo "$punto" "$hasta")" -le 0 ]] && return 0
  done
  return 1
}
# Markdown intermedio con pipe/grid tables, que conservan el ancho de las columnas
MD_INTERMEDIO="markdown-simple_tables-multiline_tables"

latex_crudo() { printf '```{=latex}\n%s\n```\n\n' "$1"; }

# --- Casos de uso (10 - Solución Tecnológica/casos-de-uso/CU-*.md) ---------------------
# Cada caso de uso es un .md propio: se compilan debajo de 10.5.2 (Especificaciones de casos de uso).
CASOS_DE_USO="$DOC/10 - Solución Tecnológica/casos-de-uso"

# Valor de un campo del frontmatter (sin comillas)
campo_fm() {
  awk -v k="$2" '/^---[[:space:]]*$/{n++; next} n==1 && $0 ~ "^"k":" {
    sub("^"k":[[:space:]]*", ""); gsub(/^"|"[[:space:]]*$/, ""); print; exit }' "$1"
}

# Archivos de casos de uso que se incluyen (los que no están pendientes), ordenados por ID
casos_incluidos() {
  [[ -d "$CASOS_DE_USO" ]] || return 0
  local f
  while IFS= read -r f; do
    if [[ -n "$CASOS" ]]; then
      local id
      id="$(campo_fm "$f" id)"
      [[ ",${CASOS// /}," == *",$id,"* ]] || continue
    fi
    [[ -n "$(convertir "$f" "$MD_INTERMEDIO")" ]] && echo "$f"
  done < <(find "$CASOS_DE_USO" -maxdepth 1 -type f -name 'CU-*.md' | sort -V)
}

casos_de_uso() {
  local f
  while IFS= read -r f; do
    convertir "$f" "$MD_INTERMEDIO"
    echo
  done < <(casos_incluidos)
}

mkdir -p "$GEN" "$BUILD"

# Referencias bibliográficas: frontmatter de documentacion/_Referencias.md
awk '/^---[[:space:]]*$/{n++; next} n==1' "$DOC/_Referencias.md" > "$BUILD/referencias.yaml"

# --- Carátula -------------------------------------------------------------------
pandoc "$DOC/00 - Preliminares/Carátula.md" -f markdown -t latex \
  --lua-filter="$FILTROS/caratula.lua" > "$GEN/caratula-datos.tex"

# --- Preliminares (siempre se incluyen) -------------------------------------------
{
  for nombre in "Ficha de seguimiento y revisión" "Descripción del documento"; do
    cuerpo="$(convertir "$DOC/00 - Preliminares/$nombre.md" latex -M siempre_incluir=true)"
    [[ -z "$cuerpo" ]] && continue
    echo '\clearpage'
    echo "$cuerpo"
    echo
  done
} > "$GEN/preliminares.tex"

# --- Resumen ejecutivo y capítulos (markdown intermedio) ----------------------------
{
  resumen="$(convertir "$DOC/00 - Preliminares/A. Resumen Ejecutivo.md" "$MD_INTERMEDIO")"
  if [[ -n "$resumen" ]]; then
    latex_crudo '\clearpage'
    echo "$resumen"
    echo
  fi

  while IFS= read -r carpeta; do
    num="$(basename "$carpeta" | sed -E 's/^0*([0-9]+).*/\1/')"
    titulo_cap="${CAPITULOS[$num]:-$(basename "$carpeta" | sed -E 's/^[0-9]+ - //')}"
    capitulo_emitido=false
    declare -A intermedio_emitido=()

    while IFS= read -r archivo; do
      punto="$(basename "$archivo" | grep -oE '^[0-9]+(\.[0-9]+)*')"
      punto_incluido "$punto" || continue
      cuerpo="$(convertir "$archivo" "$MD_INTERMEDIO")"

      # 10.5.2 se completa con los archivos de casos de uso
      extra=""
      [[ "$punto" == "10.5.2" ]] && extra="$(casos_de_uso)"
      if [[ -z "$cuerpo" && -n "$extra" ]]; then
        cuerpo="$(convertir "$archivo" "$MD_INTERMEDIO" -M siempre_incluir=true)"
      fi
      [[ -z "$cuerpo" ]] && continue

      if ! $capitulo_emitido; then
        latex_crudo "\\capitulo{$num $titulo_cap}"
        capitulo_emitido=true
      fi

      # Subtítulos intermedios de los ancestros (2.1, 10.6, 10.6.2...) que no tienen un .md con respuesta
      IFS=. read -ra partes <<< "$punto"
      padre="${partes[0]:-}"
      for ((i = 1; i < ${#partes[@]} - 1; i++)); do
        padre+=".${partes[i]}"
        if [[ -n "${INTERMEDIOS[$padre]:-}" && -z "${intermedio_emitido[$padre]:-}" ]]; then
          if ((i == 1)); then
            latex_crudo "\\subcapitulo{$padre ${INTERMEDIOS[$padre]}}"
          else
            latex_crudo "\\subsubcapitulo{$padre ${INTERMEDIOS[$padre]}}"
          fi
          intermedio_emitido[$padre]=1
        fi
      done
      # Un punto que tiene su propio .md (por ejemplo, 10.6.2 Arquitectura) ya trae su título
      [[ -n "$punto" ]] && intermedio_emitido[$punto]=1

      echo "$cuerpo"
      echo
      if [[ -n "$extra" ]]; then
        echo "$extra"
        echo
      fi
    done < <(find "$carpeta" -maxdepth 1 -type f -name '*.md' ! -name '_*' -printf '%f\n' | sort -V | sed "s|^|$carpeta/|")

    unset intermedio_emitido
  done < <(find "$DOC" -mindepth 1 -maxdepth 1 -type d -name '[0-9][0-9] - *' ! -name '00 - *' | sort -V)
} > "$BUILD/contenido.md"

# Un solo paso de pandoc para todo el contenido: así las citas se resuelven en conjunto
# (desambiguación 2026a/2026b) y la bibliografía sale completa en 11.3 (::: {#refs}).
pandoc "$BUILD/contenido.md" -f markdown -t latex \
  --citeproc --csl="$FILTROS/apa.csl" --lua-filter="$FILTROS/figuras.lua" \
  --metadata-file="$BUILD/referencias.yaml" -M lang=es-AR -M link-citations=true \
  -o "$GEN/contenido.tex" 2> "$BUILD/pandoc.log" || { cat "$BUILD/pandoc.log" >&2; exit 1; }
if grep -q 'Citeproc: citation .* not found' "$BUILD/pandoc.log"; then
  echo "Hay citas sin referencia en documentacion/_Referencias.md:" >&2
  grep -oE 'citation [^ ]+ not found' "$BUILD/pandoc.log" | sort -u >&2
  exit 1
fi

echo "LaTeX generado en $GEN"
$COMPILAR || exit 0

# --- Compilación ---------------------------------------------------------------------
mkdir -p "$BUILD"
cd "$LATEX"
JOB="${SALIDA:-main}"
latexmk -xelatex -interaction=nonstopmode -halt-on-error -jobname="$JOB" -outdir="$BUILD" main.tex >"$BUILD/latexmk.log" 2>&1 || {
  echo "Error al compilar. Detalle en $BUILD/$JOB.log:" >&2
  grep -E -A5 '^!' "$BUILD/$JOB.log" | head -30 >&2 || tail -30 "$BUILD/latexmk.log" >&2
  exit 1
}
echo "PDF generado: $BUILD/$JOB.pdf"
