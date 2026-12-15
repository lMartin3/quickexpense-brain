# Herramientas

## Compilar el documento

```sh
herramientas/compilar.sh
```

Genera `latex/build/main.pdf` a partir de `documentacion/` (o el PDF del entregable, ver más abajo).

| Opción | Efecto |
| --- | --- |
| `--con-pendientes` | Incluye también los puntos sin respuesta, con la leyenda "Pendiente" |
| `--solo-latex` | Regenera `latex/generado/` sin compilar |
| `--limpiar` | Borra `latex/build/` |
| `--entregable NOMBRE` | Compila un entregable parcial con el perfil `herramientas/entregables/NOMBRE.conf` (si no existe, lista los disponibles) |
| `--puntos SPEC` | Incluye solo los puntos indicados, por ejemplo `"1-5.2,10,11"` (pisa el valor del perfil) |
| `--casos LISTA` | Incluye solo los casos de uso indicados, por ejemplo `"CU-003-001,CU-005-001"` (pisa el valor del perfil) |

Requiere `pandoc`, `xelatex` y `latexmk` (en Arch: `pandoc-cli` y los paquetes `texlive-*` instalados).

### Entregables parciales

Un entregable parcial compila solo una parte de los puntos y de los casos de uso, sin tocar la compilación completa. Se define con un perfil en `herramientas/entregables/NOMBRE.conf` (un archivo de bash con tres variables):

```sh
PUNTOS="1-5.2,10,11"             # puntos a incluir
CASOS="CU-003-001,CU-005-001"    # casos de uso a incluir
SALIDA="entregable-parcial"      # nombre del PDF: latex/build/entregable-parcial.pdf
```

```sh
herramientas/compilar.sh --entregable parcial-cu-core
```

- **`PUNTOS`:** lista separada por comas de puntos sueltos (`10`) o rangos (`1-5.2`). Un punto entra si está dentro de algún elemento, comparando número a número: `10` incluye todos los `10.x` y `1-5.2` incluye de 1.1 a 5.2 (y sus subpuntos), pero no 5.3. Los capítulos sin ningún punto incluido no aparecen. La ficha, la descripción del documento, la carátula y el resumen ejecutivo siempre se incluyen. Sin `PUNTOS` se incluye todo.
- **`CASOS`:** lista de ids de casos de uso separada por comas. Solo se agregan debajo de 10.5.2 los archivos `CU-*.md` cuyo `id` esté en la lista, y se filtran las marcas descritas abajo en cualquier punto.
- `--puntos` y `--casos` pisan lo que defina el perfil. Sin `SALIDA`, el PDF es `latex/build/main.pdf`.

**Marcas de casos de uso en los `.md`.** Son comentarios HTML, así que Obsidian no los muestra y no afectan la compilación completa (las marcas en línea se quitan siempre de la salida):

- **Región:** `<!-- cu: CU-005-002 CU-005-003 -->` abre una región y `<!-- /cu -->` la cierra. Pueden anidarse.
- **En línea:** `<!-- cu: CU-005-002 -->` dentro de una fila de tabla (en cualquier celda), de un ítem de lista o de un párrafo descarta esa fila, ese ítem o ese párrafo. Si una lista o una tabla se queda sin elementos, también se descarta.
- En ambos casos el contenido **se conserva si alguno de los ids está seleccionado**. Sin `CASOS` no se filtra nada.

Ejemplos reales: `10.6.1 Diagramas de robustez.md` y `10.7.1 Diagramas de secuencia.md`.

## Cómo funciona

1. De cada `.md` de `documentacion/` se toma **solo la sección `## Respuesta`**. El título del punto sale del frontmatter (`punto` y `titulo`).
2. Los puntos con `estado: pendiente` o sin respuesta se omiten, salvo con `--con-pendientes`. La ficha de seguimiento y la descripción del documento siempre se incluyen.
3. Los archivos que empiezan con `_` (guías, relevamientos) no se compilan.
   - **Casos de uso:** cada uno es un archivo `10 - Solución Tecnológica/casos-de-uso/CU-*.md`. Los que no están pendientes se agregan debajo de 10.5.2 (Especificaciones de casos de uso), ordenados por ID, con el título armado desde `id` y `nombre` del frontmatter. Aparecen en el índice general (nivel 4).
   - Las subcarpetas (por ejemplo, `10 - Solución Tecnológica/_descartados/`) no se compilan.
4. La carátula se arma con la tabla de `00 - Preliminares/Carátula.md`.
5. La conversión de Markdown a LaTeX la hace pandoc con los filtros de `herramientas/latex/`:
   - `respuesta.lua`: extrae la respuesta;
   - `caratula.lua`: arma la carátula.
6. Los títulos de los capítulos y de los subtítulos intermedios (2.1, 6.4, 10.6, 10.6.2, etc.) están definidos en `compilar.sh`. Un subtítulo intermedio se emite solo si el punto no tiene su propio `.md` con respuesta. Los del capítulo 10 siguen `fuentes/consigna-propia.md`.
7. `latex/main.tex` es la plantilla con el formato de la consigna: títulos en Arial Bold 14/13/11, cuerpo en Arial 11 justificado, encabezado con el logo, el proyecto y el autor, y pie "Página N de M". Si Arial no está instalada se usa Liberation Sans, que tiene las mismas métricas (`paru -S ttf-ms-fonts` instala Arial).
8. `latex/generado/` se regenera en cada compilación: no editarlo a mano.
9. **Citas en APA 7:** las fuentes están en el frontmatter de `documentacion/_Referencias.md` y se citan con `[@clave]` en las secciones Respuesta. El contenido se convierte en un solo paso con `pandoc --citeproc` y el estilo `herramientas/latex/apa.csl` (oficial de CSL); la lista de referencias se arma sola en 11.3 con las fuentes citadas. Si una cita no existe en `_Referencias.md`, la compilación falla y la muestra.

## Consejos para escribir en los `.md`

- **Imágenes:** guardarlas en `documentacion/imagenes/` y referenciarlas con `![Descripción](../imagenes/archivo.png)`.
- **Figuras apaisadas:** agregar `{.apaisada}` después de la imagen (`![Descripción](../imagenes/diagramas/x.svg){.apaisada}`) la ubica sola en una página, rotada 90°. Conviene para diagramas mucho más anchos que altos (lo resuelve `herramientas/latex/figuras.lua`).
- **Diagramas:** las fuentes PlantUML están en `documentacion/imagenes/diagramas/*.puml` e incluyen `_estilo.iuml`. Los diagramas de robustez usan Graphviz (`dot`) para organizar los grupos horizontales. Las demás vistas estructurales incluyen `_estilo-ortogonal.iuml` y usan también Graphviz: Smetana no respeta las conexiones ortogonales. Al generar estas vistas, `ajustar_etiquetas_svg.py` (Python 3, biblioteca estándar) reserva espacio para las etiquetas de relaciones y cardinalidades antes de exportar el PDF; conserva los textos y su asociación con cada enlace. Las secuencias mantienen las flechas rectas nativas de PlantUML. El consolidado completo recibe solo la configuración ortogonal, sin ajustes de legibilidad. `herramientas/diagramas.sh` genera el SVG (para Obsidian) y el PDF (para LaTeX); en el `.md` se enlaza el SVG. Para que el texto se lea en A4, cada diagrama no debería pasar de unos 900 px de ancho. La excepción es `clases-consolidado.puml`, que une todas las vistas de clases de 10.7.2 y se genera con `herramientas/clases_consolidado.py` (no editarlo a mano; después, `herramientas/diagramas.sh clases-consolidado`).
- **Ancho de las columnas de una tabla:** se controla con la cantidad de guiones de la línea separadora. Por ejemplo, `| ---------- | ------------------------------ |` da una columna angosta y otra ancha. Obsidian lo ignora al mostrar. Pandoc solo usa esos anchos si alguna línea de la tabla supera los 72 caracteres (si no, alargar la línea separadora manteniendo la proporción) y, además, los reajusta según el contenido. Para que se respete la proporción exacta, agregar `anchos_exactos: true` al frontmatter del punto; los casos de uso ya lo tienen activado.
- **Orden de las figuras:** LaTeX ubica cada figura donde entra, así que el texto puede adelantarse a los diagramas de su sección. Con `figuras_en_orden: true` en el frontmatter del punto, las figuras pendientes se ubican antes del título del punto, antes de cada título interno y al final del punto. No está activado en todo el documento porque deja páginas a medio llenar antes de las figuras apaisadas.

## Plane (gestión de tareas)

`herramientas/plane.py` conecta con el Plane del proyecto (plane.atwire.net) para leer el proyecto y administrar work items. Solo necesita Python 3; si está `pandoc`, las descripciones y comentarios se escriben y se leen en Markdown.

**Configuración:** copiar `herramientas/plane.env.ejemplo` como `herramientas/plane.env` (está en `.gitignore`) y completar el token, el workspace y el proyecto. Probar con `herramientas/plane.py yo`.

| Comando | Efecto |
| --- | --- |
| `proyecto` | Resumen: estados, etiquetas, miembros, ciclos y módulos |
| `items [--abiertos] [--estado X] [--asignado yo] [--etiqueta X] [--buscar texto] ...` | Lista work items |
| `ver QE-12` | Muestra un work item con descripción y comentarios |
| `crear "Título" [--descripcion md] [--estado X] [--prioridad high] [--etiqueta X] [--asignado yo] [--vence AAAA-MM-DD]` | Crea un work item |
| `editar QE-12 [--titulo] [--estado] [--etiqueta] [--quitar-etiqueta] ...` | Modifica un work item |
| `comentar QE-12 "texto"` | Agrega un comentario |
| `borrar QE-12 --confirmar` | Borra un work item |
| `api GET '{proyecto}/work-items/'` | Pedido crudo a la API para lo que no cubren los otros comandos |

- Estados, etiquetas, miembros, ciclos y módulos se indican **por nombre** (no hace falta el UUID).
- `--json` devuelve la respuesta cruda de la API; `--proyecto` cambia el proyecto por defecto.
- En `--descripcion` y en `comentar`, `-` lee de stdin y `@archivo.md` lee un archivo.
- Cada comando tiene su ayuda: `herramientas/plane.py <comando> --help`.
