-- Filtro de pandoc: de un .md de documentacion/ deja solo la sección "## Respuesta",
-- precedida por un título armado con el frontmatter (punto + titulo).
--
-- Metadatos que lee (frontmatter del .md o -M en la línea de comandos):
--   punto, titulo, estado    → del frontmatter (estado "omitido": nunca se incluye)
--   incluir_pendientes=true  → incluye los puntos sin respuesta con la leyenda "Pendiente"
--   siempre_incluir=true     → incluye el punto aunque esté pendiente (preliminares)
--   id, nombre               → casos de uso (casos-de-uso/CU-*.md): el título es "id nombre",
--                              va por debajo de 10.5.2 y lleva la etiqueta id en minúsculas
--                              (para referenciarlo con \ref o \pageref)
--   casos                    → lista de ids de casos de uso separados por espacios (entregables parciales).
--                              Si no está vacía, se filtran las marcas `<!-- cu: ID... -->` (ver más abajo)
--
-- Marcas de casos de uso (comentarios HTML, que Obsidian no muestra):
--   <!-- cu: CU-005-002 CU-005-003 -->  abre una región; <!-- /cu --> la cierra. Pueden anidarse.
--   La región se conserva si alguno de sus ids está seleccionado.
--   <!-- cu: CU-005-002 -->  dentro de una fila de tabla, un ítem de lista o un párrafo: se descarta
--   esa fila, ítem o párrafo si ninguno de sus ids está seleccionado.
--   Las marcas en línea siempre se quitan de la salida.

local stringify = pandoc.utils.stringify

local function meta_str(meta, key)
  return meta[key] and stringify(meta[key]) or ""
end

local function meta_bool(meta, key)
  local v = meta[key]
  if v == nil then return false end
  if type(v) == "boolean" then return v end
  return stringify(v) == "true"
end

-- "1.1" → 2 (subsection), "2.1.1" → 3 (subsubsection); "A." o vacío → 1 (section)
local function nivel_de(punto)
  local partes = 0
  for _ in punto:gmatch("%d+") do partes = partes + 1 end
  if partes < 2 then return 1 end
  return math.min(partes, 4)
end

local function es_vacio(bloques)
  for _, b in ipairs(bloques) do
    if not (b.t == "RawBlock" and b.format == "html") then return false end
  end
  return true
end

-- Anchos exactos de columna: al escribir el markdown intermedio, pandoc ajusta las tablas a 72 caracteres
-- y agranda las columnas según su contenido, lo que deforma las proporciones de la fila separadora.
-- Escribirlas con un ancho de 1000 caracteres conserva la proporción exacta hasta el paso a LaTeX.
-- Se aplica a los casos de uso (frontmatter con `id`) y a los puntos con `anchos_exactos: true`;
-- en el resto se mantiene el ajuste al contenido, del que dependen las tablas de los capítulos anteriores.
local function tabla_con_anchos_exactos(tbl)
  if FORMAT ~= "markdown" then return nil end
  -- Si todas las columnas tienen el mismo ancho (p. ej., "| --- | --- |"), se deja que pandoc las ajuste al contenido.
  local primero, distintos = nil, false
  for _, spec in ipairs(tbl.colspecs) do
    local ancho = spec[2] or 0
    if ancho == 0 then return nil end
    primero = primero or ancho
    if math.abs(ancho - primero) > 1e-6 then distintos = true end
  end
  if not distintos then return nil end
  local md = pandoc.write(pandoc.Pandoc({ tbl }), "markdown-simple_tables-multiline_tables-pipe_tables",
    pandoc.WriterOptions({ columns = 1000 }))
  return pandoc.RawBlock("markdown", md)
end

-- --- Filtrado por casos de uso ---------------------------------------------------------------------

-- Ids de una marca "<!-- cu: A B -->" (nil si el texto no es una marca de apertura)
local function ids_de_marca(texto)
  local ids = texto:match("^<!%-%-%s*cu:%s*(.-)%s*%-%->$")
  if not ids then return nil end
  local lista = {}
  for id in ids:gmatch("%S+") do table.insert(lista, id) end
  return lista
end

local function es_cierre(b)
  return b.t == "RawBlock" and b.format == "html" and b.text:match("^<!%-%-%s*/cu%s*%-%->$") ~= nil
end

local function alguno_seleccionado(ids, seleccion)
  for _, id in ipairs(ids) do
    if seleccion[id] then return true end
  end
  return false
end

-- Ids de las marcas en línea dentro de un elemento (sin distinguir niveles de anidación)
local function ids_en_linea(elem)
  local ids = {}
  elem:walk({ RawInline = function(r)
    if r.format == "html" then
      local l = ids_de_marca(r.text)
      if l then for _, id in ipairs(l) do table.insert(ids, id) end end
    end
  end })
  return ids
end

-- Un elemento se descarta si tiene marcas en línea y ninguna está seleccionada
local function descartar(elem, seleccion)
  local ids = ids_en_linea(elem)
  return #ids > 0 and not alguno_seleccionado(ids, seleccion)
end

local filtrar_bloques

local function filtrar_lista(items, seleccion)
  local nuevos = {}
  for _, item in ipairs(items) do
    local ids, resto = {}, {}
    for _, b in ipairs(item) do
      -- Solo las marcas propias del ítem (párrafos del ítem), no las de listas anidadas.
      -- Si la marca queda sola al comienzo del ítem, pandoc la lee como bloque.
      local marca = (b.t == "RawBlock" and b.format == "html") and ids_de_marca(b.text) or nil
      if marca then
        for _, id in ipairs(marca) do table.insert(ids, id) end
      else
        table.insert(resto, b)
        if b.t == "Para" or b.t == "Plain" then
          for _, id in ipairs(ids_en_linea(b)) do table.insert(ids, id) end
        end
      end
    end
    if #ids == 0 or alguno_seleccionado(ids, seleccion) then
      table.insert(nuevos, filtrar_bloques(resto, seleccion))
    end
  end
  return nuevos
end

local function filtrar_tabla(tbl, seleccion)
  local quedaron, total = 0, 0
  for _, cuerpo in ipairs(tbl.bodies) do
    local filas = {}
    for _, fila in ipairs(cuerpo.body) do
      total = total + 1
      local ids = {}
      for _, celda in ipairs(fila.cells) do
        for _, id in ipairs(ids_en_linea(pandoc.Div(celda.contents))) do table.insert(ids, id) end
      end
      if #ids == 0 or alguno_seleccionado(ids, seleccion) then
        table.insert(filas, fila)
        quedaron = quedaron + 1
      end
    end
    cuerpo.body = filas
  end
  if total > 0 and quedaron == 0 then return nil end
  return tbl
end

-- Filtra una lista de bloques: regiones (apertura/cierre) y marcas en línea
filtrar_bloques = function(bloques, seleccion)
  local salida, pila = {}, {}
  local function activo()
    for _, k in ipairs(pila) do
      if not k then return false end
    end
    return true
  end
  for _, b in ipairs(bloques) do
    local ids = nil
    if b.t == "RawBlock" and b.format == "html" then
      ids = ids_de_marca(b.text)
    end
    if ids then
      table.insert(pila, alguno_seleccionado(ids, seleccion))
    elseif es_cierre(b) then
      table.remove(pila)
    elseif activo() then
      if b.t == "Para" or b.t == "Plain" then
        if not descartar(b, seleccion) then table.insert(salida, b) end
      elseif b.t == "BulletList" or b.t == "OrderedList" then
        b.content = filtrar_lista(b.content, seleccion)
        if #b.content > 0 then table.insert(salida, b) end
      elseif b.t == "Table" then
        local t = filtrar_tabla(b, seleccion)
        if t then table.insert(salida, t) end
      elseif b.t == "Div" then
        b.content = filtrar_bloques(b.content, seleccion)
        table.insert(salida, b)
      else
        table.insert(salida, b)
      end
    end
  end
  return salida
end

-- Quita las marcas en línea de la salida
local function quitar_marcas_en_linea(r)
  if r.format == "html" and ids_de_marca(r.text) then return {} end
end

local function quitar_marcas_en_items(lista)
  for i, item in ipairs(lista.content) do
    local nuevo = {}
    for _, b in ipairs(item) do
      if not (b.t == "RawBlock" and b.format == "html" and ids_de_marca(b.text)) then table.insert(nuevo, b) end
    end
    lista.content[i] = nuevo
  end
  return lista
end

function Pandoc(doc)
  local meta = doc.meta
  local seleccion, hay_seleccion = {}, false
  for id in meta_str(meta, "casos"):gmatch("%S+") do
    seleccion[id] = true
    hay_seleccion = true
  end
  if hay_seleccion then
    doc.blocks = pandoc.Blocks(filtrar_bloques(doc.blocks, seleccion))
  end
  doc.blocks = doc.blocks:walk({
    RawInline = quitar_marcas_en_linea,
    -- Marca que pandoc leyó como bloque dentro de un ítem de lista
    BulletList = function(l) return quitar_marcas_en_items(l) end,
    OrderedList = function(l) return quitar_marcas_en_items(l) end,
  })
  if meta.id or meta_bool(meta, "anchos_exactos") then
    doc.blocks = doc.blocks:walk({ Table = tabla_con_anchos_exactos })
  end
  local punto = meta_str(meta, "punto")
  local titulo = meta_str(meta, "titulo"):gsub("%.%s*$", "")
  local estado = meta_str(meta, "estado")

  -- Bloques posteriores al encabezado "Respuesta"
  local respuesta, dentro = {}, false
  for _, b in ipairs(doc.blocks) do
    if dentro then
      if not (b.t == "RawBlock" and b.format == "html") then
        table.insert(respuesta, b)
      end
    elseif b.t == "Header" and stringify(b.content) == "Respuesta" then
      dentro = true
    end
  end

  if estado == "omitido" then
    return pandoc.Pandoc({}, meta)
  end

  local pendiente = estado == "pendiente" or es_vacio(respuesta)
  if pendiente and not meta_bool(meta, "siempre_incluir") then
    if meta_bool(meta, "incluir_pendientes") then
      if es_vacio(respuesta) then
        respuesta = { pandoc.Para({ pandoc.Emph({ pandoc.Str("Pendiente.") }) }) }
      end
    else
      return pandoc.Pandoc({}, meta)
    end
  end

  local id_cu = meta_str(meta, "id")
  local etiqueta = ""
  local nivel = nivel_de(punto)
  if id_cu ~= "" then
    punto, titulo = id_cu, meta_str(meta, "nombre")
    etiqueta = id_cu:lower()
    nivel = 4
  end

  -- Los títulos internos de la respuesta quedan por debajo del título del punto
  for i, b in ipairs(respuesta) do
    if b.t == "Header" then
      b.level = math.min(nivel + b.level - 1, 5)
      b.classes:insert("unnumbered")
      -- El índice llega hasta el nivel 4 (puntos como 10.6.2.1 y casos de uso); los títulos internos
      -- de ese nivel o más profundos no se listan
      if b.level >= 4 then b.classes:insert("unlisted") end
      respuesta[i] = b
    end
  end

  -- Figuras en orden (`figuras_en_orden: true`): antes del título del punto (más abajo), de cada título interno y al
  -- final del punto se ubican las figuras pendientes, para que una sección no empiece antes que los diagramas de la
  -- anterior. No se aplica a todo el documento porque deja páginas a medio llenar antes de cada figura apaisada.
  if meta_bool(meta, "figuras_en_orden") then
    local con_barreras = {}
    for _, b in ipairs(respuesta) do
      if b.t == "Header" then table.insert(con_barreras, pandoc.RawBlock("latex", "\\FloatBarrier")) end
      table.insert(con_barreras, b)
    end
    table.insert(con_barreras, pandoc.RawBlock("latex", "\\FloatBarrier"))
    respuesta = con_barreras
  end

  local texto = (punto ~= "" and (punto .. " ") or "") .. titulo
  local encabezado = pandoc.Header(nivel, pandoc.Inlines(texto), pandoc.Attr(etiqueta, { "unnumbered" }))
  table.insert(respuesta, 1, encabezado)
  -- Con figuras en orden, las figuras pendientes del punto anterior se ubican antes del título de este
  if meta_bool(meta, "figuras_en_orden") then
    table.insert(respuesta, 1, pandoc.RawBlock("latex", "\\FloatBarrier"))
  end

  return pandoc.Pandoc(respuesta, meta)
end

-- Las imágenes se buscan por nombre en documentacion/imagenes, documentacion/imagenes/diagramas y documentacion/imagenes/prototipo
-- (ver \graphicspath en main.tex). Los diagramas se enlazan en SVG (Obsidian los muestra) y en el PDF
-- se usa la versión .pdf que genera herramientas/diagramas.sh.
function Image(img)
  img.src = img.src:match("([^/]+)$"):gsub("%.svg$", ".pdf")
  return img
end
