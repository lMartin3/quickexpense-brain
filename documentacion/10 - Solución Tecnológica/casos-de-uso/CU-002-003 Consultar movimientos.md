---
id: "CU-002-003"
nombre: "Consultar movimientos"
componente: "002 Movimientos"
core: false
estado: borrador
---

# CU-002-003 Consultar movimientos

## Notas internas

- Código (rama `release/0.0.5`):
  - Backend: `JournalController.getAllJournalEntries` / `JournalControllerDoc` (`GET /journal/entries` con `page`, `size` 1 a 100, `sort` por `date|creationDate|description` (por defecto `date,desc`), `from` inclusivo, `to` exclusivo, `q`, `accountId` y `categoryId` repetibles (máx. 20 cada uno), `minAmount`, `maxAmount`). `GetJournalEntriesPageQuery` (`WorkspaceQuery`, `READ_DATA`: incluye Solo lectura). Validaciones de `JournalEntrySearch` y `SearchText` (`InvalidPageRequestException`, 400): `from` anterior a `to`, montos no negativos, mínimo no mayor que máximo, hasta 20 IDs, texto de hasta 100 caracteres.
  - Búsqueda de texto: subcadena sin distinguir mayúsculas ni acentos sobre la descripción **o** el nombre de la categoría. Filtro de montos: alguna línea con monto en el rango; si además hay filtro de cuentas, la misma línea tiene que cumplir ambos.
  - Frontend: `src/app/dashboard/journal/page.tsx`, `JournalEntryRow.tsx`, `JournalFilters.tsx`, `PeriodFilter.tsx`, hooks `useJournalPeriod`, `useJournalFilters`, `useSearchQuery`, `usePageParams`. Textos en `messages/es/journal.json` (`list.*`). Todos los filtros viven en la URL (se conservan al volver o compartir el enlace).
  - Períodos: Todo, Esta semana, La semana pasada, Este mes, El mes pasado, Rango personalizado (semana de lunes a domingo).
  - El filtro de cuentas ofrece `isReportedAccount`: incluye "Gastos sin registrar" e "Ingresos sin registrar" (cuentas de sistema de la conciliación) y excluye las de patrimonio.
  - El orden por `creationDate` existe en el backend pero la pantalla no lo ofrece (solo Descripción y Fecha).
  - Desde el listado de cuentas, el nombre de la cuenta abre `/dashboard/journal?accountId=...` (CU-001-001). Desde la búsqueda global, "Ver los N resultados" abre `/dashboard/journal?q=...` (CU-002-005).
  - El chatbot también consulta movimientos (`ReadAiToolAdapter.getLatestJournalEntries`, `getJournalEntriesBetweenDates`, `searchJournalEntries`): eso queda en CU-003-002.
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
| Identificación | CU-002-003 |
| Nombre | Consultar movimientos |
| Componente | 002 Movimientos |
| Requerimientos | RF-04; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario encuentre y revise los movimientos registrados en el espacio de trabajo, filtrándolos por texto, período, cuentas, categorías y montos. |
| Descripción | El usuario abre el libro diario y ve sus movimientos del más reciente al más antiguo, con la descripción, las cuentas de origen y destino, los montos con su moneda, la fecha y la categoría. Puede buscar por descripción o categoría, elegir un período (esta semana, el mes pasado o un rango de fechas), filtrar por cuentas, categorías y montos mínimo y máximo, ordenar por descripción o fecha y recorrer los resultados por páginas. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario selecciona "Libro diario" en el menú "Finanzas". |
| Precondición | El usuario inició sesión y tiene un espacio de trabajo activo con rol Solo lectura o superior. |
| Poscondición | El sistema muestra los movimientos que cumplen los criterios elegidos; no se modifica ningún dato. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Desde cada movimiento del listado se puede modificarlo o eliminarlo (CU-002-004); los botones "Nuevo movimiento" y "Carga rápida" inician CU-002-001 y CU-002-002. También se llega al libro diario filtrado desde el nombre de una cuenta (CU-001-001) y desde la búsqueda global (CU-002-005). |
| Reglas de negocio | Solo se muestran movimientos del espacio de trabajo activo; el orden por defecto es por fecha, del más reciente al más antiguo; la búsqueda de texto tiene hasta 100 caracteres y encuentra la descripción o el nombre de la categoría sin distinguir mayúsculas ni acentos; los períodos incluyen ambos días extremos; se pueden elegir hasta 20 cuentas y 20 categorías; los montos mínimo y máximo no pueden ser negativos y el mínimo no puede superar al máximo; todos los filtros se combinan entre sí; la página muestra 20, 50 o 100 movimientos. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Selecciona "Libro diario" en el menú. |
| 2 | Sistema | Muestra la primera página de movimientos, del más reciente al más antiguo, con la descripción, las cuentas de origen (en rojo) y destino (en verde), los montos con su moneda, la fecha y la categoría. |
| 3 | Usuario | Escribe un texto en el buscador, elige un período en el selector "Período" y, en "Filtros", elige cuentas, categorías y un monto mínimo y máximo. |
| 4 | Sistema | Muestra solo los movimientos que cumplen todos los criterios e indica cuántos filtros hay activos. |
| 5 | Usuario | Ordena por descripción o por fecha, elige la cantidad de movimientos por página y recorre las páginas. |
| 6 | Sistema | Muestra la página pedida en el orden elegido. |
| 7 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario llega desde el listado de cuentas o desde la búsqueda global*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Muestra el libro diario ya filtrado por la cuenta seleccionada o por el texto buscado. |
| 1.a.2 | — | Vuelve al paso 3. |

*2.a · El espacio de trabajo todavía no tiene movimientos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Informa "Todavía no hay movimientos." |
| 2.a.2 | — | Fin del caso de uso. |

*2.b · No se pueden cargar los movimientos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Muestra el aviso "No se pudieron cargar los movimientos" con el código de error. |
| 2.b.2 | — | Fin del caso de uso. |

*3.a · El usuario elige un rango personalizado*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Elige "Rango personalizado" en el selector de período. |
| 3.a.2 | Sistema | Muestra un calendario para elegir el día inicial y el día final. |
| 3.a.3 | Usuario | Elige ambos días. |
| 3.a.4 | Sistema | Aplica el rango cuando ambos días están elegidos. |
| 3.a.5 | — | Vuelve al paso 4. |

*3.b · Un monto del filtro no es un número válido o el mínimo supera al máximo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Sistema | Marca el campo y muestra "Ingresa un número mayor o igual a 0." o "El mínimo no puede ser mayor que el máximo.", sin aplicar ese filtro. |
| 3.b.2 | — | Vuelve al paso 3. |

*3.c · El usuario intenta elegir más de 20 cuentas o categorías*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.c.1 | Sistema | No permite agregar más elementos e indica cuántos de los 20 posibles están elegidos. |
| 3.c.2 | — | Vuelve al paso 3. |

*3.d · El usuario borra los filtros*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.d.1 | Usuario | Selecciona "Borrar filtros". |
| 3.d.2 | Sistema | Quita los filtros de cuentas, categorías y montos. |
| 3.d.3 | — | Vuelve al paso 2. |

*4.a · Ningún movimiento cumple los criterios*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Informa "Ningún movimiento coincide con los filtros." o, si hay texto buscado, que ningún movimiento coincide con ese texto. |
| 4.a.2 | — | Vuelve al paso 3. |

*4.b · El usuario selecciona un movimiento para modificarlo o eliminarlo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Usuario | Selecciona "Editar" o "Eliminar" en un movimiento (o "Ver", si tiene el rol Solo lectura). |
| 4.b.2 | — | Fin del caso de uso; continúa en CU-002-004. |

**Prototipo de la interfaz de usuario**

![CU-002-003 · Listado de movimientos](../../imagenes/prototipo/cu-002-003-pantalla.png)

![CU-002-003 · Filtros del listado de movimientos](../../imagenes/prototipo/cu-002-003-filtros.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Buscar | Texto | No | Hasta 100 caracteres; busca en la descripción y en el nombre de la categoría |
| Período | Selección (Todo, Esta semana, La semana pasada, Este mes, El mes pasado, Rango personalizado) | No | Por defecto, Todo |
| Rango personalizado | Rango de fechas | Solo con Rango personalizado | Día inicial no posterior al final |
| Cuentas | Lista de selección múltiple con búsqueda | No | Hasta 20 cuentas |
| Categorías | Lista de selección múltiple con búsqueda | No | Hasta 20 categorías |
| Monto mínimo | Número decimal | No | Mayor o igual que 0 |
| Monto máximo | Número decimal | No | Mayor o igual que 0 y no menor que el mínimo |

Los créditos se muestran en rojo y los débitos en verde, los movimientos entre monedas muestran ambas monedas, los filtros quedan guardados en la dirección de la página y un contador indica cuántos filtros están activos.
