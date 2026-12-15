---
id: "CU-001-003"
nombre: "Gestionar categorías de movimientos"
componente: "001 Cuentas y categorías"
core: false
estado: borrador
---

# CU-001-003 Gestionar categorías de movimientos

## Notas internas

- Código (rama `release/0.0.5`):
  - Backend: `JournalCategoryController` / `JournalCategoryControllerDoc` (`GET /journal-categories` paginado con `q` y `sort=name`, `GET /journal-categories/{id}`, `POST`, `PUT /journal-categories/{id}`, `DELETE /journal-categories/{id}`). Comandos y consultas en `expense/application/category/`: `CreateJournalCategoryCommand`, `UpdateJournalCategoryCommand`, `DeleteJournalCategoryCommand`, `GetJournalCategoryQuery`, `GetJournalCategoriesPageQuery`, `ListJournalCategoriesQuery`.
  - Permisos: comandos `WorkspaceCommand` (`WRITE_DATA`: Miembro, Administrador y dueño); consultas `WorkspaceQuery` (`READ_DATA`, incluye Solo lectura).
  - Validaciones: `Name` (no vacío, máx. 200), `Description` (no en blanco), `HexColor` (3 o 6 dígitos hexadecimales). `DeleteJournalCategoryHandler` rechaza la categoría si la usa algún asiento o algún gasto recurrente (`ResourceReferencedException`, 409). Update parcial: los campos nulos conservan su valor.
  - Frontend: `src/app/dashboard/journal/categories/page.tsx` y `.../categories/edit/page.tsx`, con los componentes compartidos `category-table.tsx` y `category-form.tsx` (`kind="journal"`). En la interfaz se llaman **"Categorías de asientos"** (`messages/es/categories.json`): la ficha usa "categorías de movimientos" como concepto y cita el título real de la pantalla.
  - El chatbot también las gestiona (`WriteAiToolAdapter.createJournalEntryCategory/updateJournalEntryCategory/deleteJournalEntryCategory`): eso queda en CU-003-001.
- **Posible defecto a verificar** (igual que CU-001-002): el formulario manda `description: ""` cuando la descripción está vacía y el backend rechaza descripciones en blanco. Según el código, crear o guardar una categoría sin descripción fallaría. No lo probé.
- Duda para el autor: ¿unificar el vocabulario de la interfaz ("asiento") con el de la documentación ("movimiento")?
- Sugerencia: podría unirse con CU-001-002 (misma pantalla y formulario).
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
| Identificación | CU-001-003 |
| Nombre | Gestionar categorías de movimientos |
| Componente | 001 Cuentas y categorías |
| Requerimientos | RF-02; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario clasifique sus movimientos con categorías propias (por ejemplo, supermercado, alquiler o sueldo) para buscarlos y analizarlos. |
| Descripción | El usuario define las categorías con las que clasifica sus movimientos y sus gastos recurrentes, con un nombre, una descripción y un color que las distingue en los listados. Puede consultarlas, buscarlas por nombre o descripción, modificarlas y eliminar las que no usa ningún movimiento ni gasto recurrente. Las categorías se asignan al registrar o modificar un movimiento y permiten filtrar el libro diario y analizar los gastos en los informes. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario selecciona "Categorías" dentro de "Libro diario" en el menú "Finanzas". |
| Precondición | El usuario inició sesión y tiene un espacio de trabajo activo. Para consultar alcanza con el rol Solo lectura; para crear, modificar o eliminar categorías, el rol debe ser Miembro o superior. |
| Poscondición | La categoría de movimientos queda creada, modificada o eliminada en el espacio de trabajo activo y el cambio queda en el registro de auditoría. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Las categorías creadas acá se ofrecen en el campo "Categoría" de los formularios de movimientos (CU-002-001, CU-002-002, CU-002-004) y de gastos recurrentes (CU-005-001), en el filtro del libro diario (CU-002-003) y en el informe de gastos (CU-007-002). En la interfaz la pantalla se titula "Categorías de movimientos". |
| Reglas de negocio | El nombre es obligatorio y tiene hasta 200 caracteres; la descripción, si se informa, no puede estar en blanco; el color es opcional y se expresa en hexadecimal de 3 o 6 dígitos; al modificar, los campos que se dejan vacíos conservan su valor; no se puede eliminar una categoría que usa algún movimiento o algún gasto recurrente. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Selecciona "Categorías" dentro de "Libro diario" en el menú. |
| 2 | Sistema | Muestra la página "Categorías de movimientos" con las categorías ordenadas por nombre, su descripción y su color, paginadas. |
| 3 | Usuario | Selecciona "Nueva categoría". |
| 4 | Sistema | Muestra el formulario de alta. |
| 5 | Usuario | Ingresa el nombre, la descripción y elige un color de la paleta, del selector o escribiéndolo. |
| 6 | Usuario | Selecciona "Guardar". |
| 7 | Sistema | Crea la categoría, informa "Categoría creada" y vuelve al listado. |
| 8 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*2.a · El usuario busca, ordena o cambia de página*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Usuario | Escribe un texto en el buscador, invierte el orden por nombre, cambia la cantidad por página (20, 50 o 100) o pasa de página. |
| 2.a.2 | Sistema | Muestra las categorías cuyo nombre o descripción contiene el texto, en el orden y la página pedidos; si ninguna coincide, lo informa. |
| 2.a.3 | — | Vuelve al paso 2. |

*2.b · El usuario tiene el rol Solo lectura*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Muestra el listado sin el botón "Nueva categoría" y ofrece en cada categoría solo la opción "Ver". |
| 2.b.2 | Usuario | Selecciona "Ver" en una categoría. |
| 2.b.3 | Sistema | Muestra el formulario de la categoría sin el botón "Guardar" y con el aviso "Acceso de solo lectura". |
| 2.b.4 | — | Fin del caso de uso. |

*3.a · El usuario elige modificar una categoría*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Selecciona "Editar" en una categoría del listado. |
| 3.a.2 | Sistema | Muestra el formulario "Editar categoría" con los datos actuales. |
| 3.a.3 | Usuario | Cambia el nombre, la descripción o el color y selecciona "Guardar". |
| 3.a.4 | Sistema | Guarda los cambios, informa "Categoría actualizada" y vuelve al listado. |
| 3.a.5 | — | Fin del caso de uso. |

*3.b · El usuario elige eliminar una categoría*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Usuario | Selecciona "Eliminar" en una categoría del listado. |
| 3.b.2 | Sistema | Pide confirmación con el diálogo "Eliminar categoría", que muestra el nombre de la categoría. |
| 3.b.3 | Usuario | Confirma la eliminación. |
| 3.b.4 | Sistema | Elimina la categoría, informa "Categoría eliminada" y actualiza el listado. |
| 3.b.5 | — | Fin del caso de uso. |

*3.c · Al eliminar, el usuario no confirma*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.c.1 | Usuario | Cierra el diálogo sin confirmar. |
| 3.c.2 | — | Vuelve al paso 2. |

*3.d · Al eliminar, la categoría la usa algún movimiento o gasto recurrente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.d.1 | Sistema | No elimina la categoría e informa "No se pudo eliminar" junto con el motivo. |
| 3.d.2 | — | Vuelve al paso 2. |

*3.e · Al modificar, la categoría ya no existe*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.e.1 | Sistema | Informa que no se pudo cargar o guardar la categoría porque no se encontró. |
| 3.e.2 | — | Fin del caso de uso. |

*3.f · El usuario con rol Solo lectura abre el alta de categoría*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.f.1 | Sistema | En lugar del formulario, informa que con acceso de solo lectura no se pueden agregar datos y ofrece "Volver". |
| 3.f.2 | — | Fin del caso de uso. |

*6.a · Falta el nombre o el color tiene un formato inválido*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Marca los campos con error y muestra el motivo: "El nombre es obligatorio" o "Ingresa un color hexadecimal como #3B82F6". |
| 6.a.2 | — | Vuelve al paso 5. |

*6.b · El usuario cancela el alta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.b.1 | Usuario | Selecciona "Cancelar". |
| 6.b.2 | Sistema | Vuelve al listado sin guardar. |
| 6.b.3 | — | Fin del caso de uso. |

*7.a · El sistema rechaza los datos (nombre de más de 200 caracteres o descripción en blanco)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | No crea la categoría, muestra el motivo sobre el formulario y conserva los datos cargados. |
| 7.a.2 | — | Vuelve al paso 5. |

**Prototipo de la interfaz de usuario**

![CU-001-003 · Listado de categorías de movimientos](../../imagenes/prototipo/cu-001-003-pantalla.png)

![CU-001-003 · Edición de una categoría de movimientos](../../imagenes/prototipo/cu-001-003-formulario.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Nombre | Texto | Sí | No vacío; hasta 200 caracteres |
| Descripción | Texto | No | Si se informa, no puede estar en blanco |
| Color | Color hexadecimal (paleta, selector o texto) | No | 3 o 6 dígitos hexadecimales, p. ej., #3B82F6 |

El color se elige con una paleta de colores predefinidos o con un selector, sin necesidad de escribir el código, y acompaña al nombre de la categoría en el libro diario y en la búsqueda; la eliminación pide confirmación y los errores se muestran junto a cada campo.
