-- Filtros que se aplican en el paso final a LaTeX.
--
-- Figuras apaisadas: una imagen con la clase .apaisada, por ejemplo
--   ![Diagrama de componentes](../imagenes/diagramas/componentes.svg){.apaisada}
-- se ubica sola en una página, rotada 90°, para aprovechar el alto de la hoja.
-- Se captura el ancho original antes de que sidewaysfigure abra su minipage,
-- que cambia \textwidth, y se reserva espacio para el epígrafe.

--
-- Figura fija en su lugar: una imagen con la clase .aqui, por ejemplo
--   ![Grilla visión / acción](../imagenes/grilla-vision-accion.svg){.aqui width=60%}
-- se ubica exactamente donde está en el texto ([H] del paquete float), en lugar de flotar. Sirve cuando la figura
-- queda en espera detrás de otra y \FloatBarrier deja media página en blanco para ubicarla.

function Figure(fig)
  local img
  fig.content:walk({ Image = function(i) img = i end })
  if img and img.classes:includes("aqui") then
    fig.attributes["latex-placement"] = "H"
    return fig
  end
  if not (img and img.classes:includes("apaisada")) then return nil end
  local inlines = pandoc.utils.blocks_to_inlines(fig.caption.long)
  local caption = pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "latex"):gsub("%s+$", "")
  return pandoc.RawBlock("latex", table.concat({
    "\\begingroup",
    "\\edef\\diagrammaxheight{\\the\\dimexpr\\textwidth-3\\baselineskip\\relax}",
    "\\begin{sidewaysfigure}",
    "\\centering",
    "\\includegraphics[width=\\textheight,height=\\diagrammaxheight,keepaspectratio]{" .. img.src .. "}",
    "\\caption{" .. caption .. "}",
    "\\end{sidewaysfigure}",
    "\\endgroup",
  }, "\n"))
end

-- Código en tablas y párrafos: \path (paquete url/xurl) permite cortar nombres largos
-- de clases, métodos y rutas sin que desborden la celda o el margen del texto.
local function codigo_cortable(c)
  if c.text:find("[{}]") then return nil end
  return pandoc.RawInline("latex", "\\path{" .. c.text .. "}")
end

function Code(c)
  return codigo_cortable(c)
end
