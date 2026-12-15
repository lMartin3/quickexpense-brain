---
id: "CU-002-005"
nombre: "Buscar en el espacio de trabajo"
componente: "002 Movimientos"
core: false
estado: borrador
---

# CU-002-005 Buscar en el espacio de trabajo

## Notas internas

- Búsqueda global, solo en el código hasta la reorganización del 14/12/2026.
- Código (rama `release/0.0.5`):
  - Backend: `SearchController` / `SearchControllerDoc` (`GET /search?q=&limit=`). `GlobalSearchQuery` + `GlobalSearchHandler` (`expense/application/search/GlobalSearch.kt`), `WorkspaceQuery` (`READ_DATA`: incluye Solo lectura). Busca en cuentas, categorías de cuentas, categorías de asientos y gastos recurrentes por nombre o descripción, y en asientos por descripción o nombre de categoría (la misma búsqueda que el parámetro `q` de cada listado). Devuelve por grupo hasta `limit` elementos (1 a 20, por defecto 5) y el total de coincidencias. Orden: nombres ascendentes; asientos del más reciente al más antiguo. Errores (`InvalidPageRequestException`, 400): `q` vacío o de más de 100 caracteres, `limit` fuera de rango.
  - Frontend: `src/components/global-search.tsx` (diálogo de comandos en la barra superior, atajo Ctrl K / ⌘K, espera de 250 ms entre teclas), `src/hooks/useGlobalSearch.ts` (pide `limit=5`). Textos en `messages/es/shell.json` (`search.*`). Solo se muestra si hay un espacio de trabajo activo.
  - Destinos al elegir un resultado: asiento → `/dashboard/journal/edit?id=` (CU-002-004); cuenta → `/dashboard/accounts/edit?id=` (CU-001-001); gasto recurrente → `/dashboard/recurring-expenses/view?id=` (CU-005-001); categorías → su formulario de edición (CU-001-002, CU-001-003). "Ver los N resultados" abre el listado del grupo con `?q=`.
  - El chatbot tiene la misma búsqueda (`ReadAiToolAdapter.searchEverything`): eso queda en CU-003-002.
- Observación: el backend no excluye las cuentas de sistema, así que la búsqueda puede mostrar "Saldos iniciales", "Gastos sin registrar" o "Ingresos sin registrar" con el nombre en inglés que les pone el backend (por ejemplo, "Untracked spending (ARS)"; su descripción es "System-generated account"), y abrir su formulario de edición. En el listado de Cuentas esas cuentas no aparecen. ¿Es intencional? (ver también CU-001-001).
- Observación: el componente está en "002 Movimientos", pero la búsqueda abarca también cuentas, categorías y gastos recurrentes. Si se quiere, podría moverse a otro componente; no lo cambié.
- Capturas de la aplicación en producción (`release/0.0.6`) con datos ficticios, tomadas el 15/12/2026; están en `imagenes/prototipo/` (ver 10.5.4).

## Respuesta

<!-- Todo lo que esté debajo de este título es el texto que se compila al documento final. El título del caso de uso se arma con `id` y `nombre` del frontmatter. -->

**Historial de revisión de la especificación**

| Versión | Responsable | Descripción de la Revisión | Fecha |
| --- | --- | --- | --- |
| 1.0 | Martín Luraschi | Versión inicial | 14/12/2026 |
| 1.1 | Martín Luraschi | Vocabulario unificado: movimiento y línea, y textos de la interfaz actualizados | 15/12/2026 |

**Ficha del caso de uso**

| Campo | Detalle |
| ------ | ------------------ |
| Identificación | CU-002-005 |
| Nombre | Buscar en el espacio de trabajo |
| Componente | 002 Movimientos |
| Requerimientos | RF-04; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario encuentre desde cualquier pantalla, con un solo texto, los movimientos, cuentas, gastos recurrentes y categorías del espacio de trabajo y abra el que busca. |
| Descripción | El usuario abre la búsqueda desde la barra superior o con un atajo de teclado y escribe parte de un nombre o una descripción. Mientras escribe, el sistema le muestra los primeros resultados agrupados en movimientos, cuentas, gastos recurrentes, categorías de movimientos y categorías de cuentas. Al elegir un resultado, el sistema abre ese elemento; si un grupo tiene más coincidencias, puede abrir el listado completo filtrado por el mismo texto. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario selecciona "Buscar…" en la barra superior o presiona Ctrl K (⌘K en Mac). |
| Precondición | El usuario inició sesión y tiene un espacio de trabajo activo con rol Solo lectura o superior. |
| Poscondición | El sistema muestra los resultados de la búsqueda y, si el usuario elige uno, abre el elemento o el listado correspondiente; no se modifica ningún dato. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Al elegir un resultado se continúa en el caso de uso del elemento: un movimiento abre su modificación (CU-002-004), una cuenta su formulario (CU-001-001), una categoría su formulario (CU-001-002 o CU-001-003) y un gasto recurrente su detalle (CU-005-001); "Ver los N resultados" de los movimientos abre el libro diario filtrado (CU-002-003). Con el rol Solo lectura, los formularios se abren sin poder guardar. |
| Reglas de negocio | Solo se busca en el espacio de trabajo activo; el texto se recorta, no puede estar vacío y tiene hasta 100 caracteres; la búsqueda encuentra el texto en cualquier parte, sin distinguir mayúsculas ni acentos; cuentas, categorías y gastos recurrentes se buscan por nombre o descripción y los movimientos por descripción o nombre de categoría; se muestran hasta cinco resultados por grupo junto con el total de coincidencias; los grupos con nombre se ordenan alfabéticamente y los movimientos del más reciente al más antiguo. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Selecciona "Buscar…" en la barra superior o presiona Ctrl K. |
| 2 | Sistema | Abre el cuadro de búsqueda con la indicación "Escribe para buscar en todo el espacio de trabajo." |
| 3 | Usuario | Escribe el texto que busca. |
| 4 | Sistema | Muestra, mientras se escribe, hasta cinco resultados por grupo: Movimientos, Cuentas, Gastos recurrentes, Categorías de movimientos y Categorías de cuentas. |
| 5 | Usuario | Selecciona un resultado. |
| 6 | Sistema | Cierra la búsqueda y abre el elemento elegido. |
| 7 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario no tiene un espacio de trabajo activo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | No muestra el botón de búsqueda ni responde al atajo de teclado. |
| 1.a.2 | — | Fin del caso de uso. |

*3.a · El usuario cierra la búsqueda sin elegir un resultado*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Cierra el cuadro de búsqueda o presiona Escape. |
| 3.a.2 | Sistema | Cierra la búsqueda y borra el texto escrito. |
| 3.a.3 | — | Fin del caso de uso. |

*3.b · El texto supera los 100 caracteres*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Sistema | No admite más caracteres en el cuadro de búsqueda. |
| 3.b.2 | — | Vuelve al paso 4. |

*4.a · Ningún elemento coincide con el texto*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Informa "No se encontraron resultados." |
| 4.a.2 | — | Vuelve al paso 3. |

*4.b · No se puede realizar la búsqueda*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Sistema | Muestra el mensaje "No se pudo realizar la búsqueda" con el código de error. |
| 4.b.2 | — | Vuelve al paso 3. |

*5.a · Un grupo tiene más coincidencias que las mostradas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Muestra al final del grupo la opción "Ver los N resultados", con el total de coincidencias. |
| 5.a.2 | Usuario | Selecciona "Ver los N resultados". |
| 5.a.3 | Sistema | Cierra la búsqueda y abre el listado de ese grupo filtrado por el texto buscado. |
| 5.a.4 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-002-005 · Búsqueda en el espacio de trabajo](../../imagenes/prototipo/cu-002-005-pantalla.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Buscar en todo | Texto | Sí | No vacío; hasta 100 caracteres |

La búsqueda se abre desde cualquier pantalla con el atajo de teclado o con el ícono de lupa en pantallas chicas, muestra resultados a medida que se escribe sin necesidad de confirmar, y cada resultado muestra datos que ayudan a distinguirlo: la fecha y la categoría de los movimientos, el tipo y la moneda de las cuentas, el monto de los gastos recurrentes y el color de las categorías.
