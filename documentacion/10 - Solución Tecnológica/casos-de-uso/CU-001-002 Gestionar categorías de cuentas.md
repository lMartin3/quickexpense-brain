---
id: "CU-001-002"
nombre: "Gestionar categorías de cuentas"
componente: "001 Cuentas y categorías"
core: false
estado: borrador
---

# CU-001-002 Gestionar categorías de cuentas

## Notas internas

- Código (rama `release/0.0.5`):
  - Backend: `AccountCategoryController` / `AccountCategoryControllerDoc` (`GET /accountcategories` paginado con `q` y `sort=name`, `GET /accountcategories/{id}`, `POST`, `PATCH /accountcategories/{id}`, `DELETE /accountcategories/{id}`). Comandos y consultas en `expense/application/category/`: `CreateAccountCategoryCommand`, `UpdateAccountCategoryCommand`, `DeleteAccountCategoryCommand`, `GetAccountCategoryQuery`, `GetAccountCategoriesPageQuery`, `ListAccountCategoriesQuery`.
  - Permisos: comandos `WorkspaceCommand` (`WRITE_DATA`: Miembro, Administrador y dueño); consultas `WorkspaceQuery` (`READ_DATA`, incluye Solo lectura).
  - Validaciones: `Name` (no vacío, máx. 200), `Description` (no en blanco), `HexColor` (3 o 6 dígitos hexadecimales, sin `#`). `DeleteAccountCategoryHandler` rechaza la categoría si alguna cuenta la usa (`ResourceReferencedException`, 409). `UpdateAccountCategoryHandler`: los campos nulos conservan su valor; categoría inexistente: `CategoryNotFoundException` (404).
  - Frontend: `src/app/dashboard/accounts/categories/page.tsx` y `.../categories/edit/page.tsx`, que usan los componentes compartidos `src/components/categories/category-table.tsx` y `category-form.tsx` (mismo código que CU-001-003, con `kind="account"`). Textos en `messages/es/categories.json`. Paginación de 20, 50 o 100.
  - El chatbot también gestiona categorías de cuentas (`WriteAiToolAdapter.createAccountCategory/updateAccountCategory/deleteAccountCategory`): eso queda en CU-003-001.
- **Posible defecto a verificar:** el formulario manda `description: ""` cuando la descripción queda vacía, y el backend construye `Description("")`, que lanza "Description must not be blank". Según el código, crear o guardar una categoría sin descripción fallaría con un error 400. No lo probé en la aplicación; si se confirma, o se corrige el frontend (mandar `undefined`, como hace el formulario de cuentas) o la ficha tiene que decir que la descripción es obligatoria.
- No hay control de nombres repetidos entre categorías.
- Sugerencia: CU-001-002 y CU-001-003 comparten pantalla, formulario y reglas (solo cambia qué referencias impiden eliminar). Podrían unirse en un solo caso de uso "Gestionar categorías" si se quiere achicar el capítulo.
- Capturas de la aplicación en producción (`release/0.0.6`) con datos ficticios, tomadas el 15/12/2026; están en `imagenes/prototipo/` (ver 10.5.4).

## Respuesta

<!-- Todo lo que esté debajo de este título es el texto que se compila al documento final. El título del caso de uso se arma con `id` y `nombre` del frontmatter. -->

**Historial de revisión de la especificación**

| Versión | Responsable | Descripción de la Revisión | Fecha |
| --- | --- | --- | --- |
| 1.0 | Martín Luraschi | Versión inicial | 14/12/2026 |

**Ficha del caso de uso**

| Campo | Detalle |
| ------ | ------------------ |
| Identificación | CU-001-002 |
| Nombre | Gestionar categorías de cuentas |
| Componente | 001 Cuentas y categorías |
| Requerimientos | RF-02; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario agrupe sus cuentas en categorías propias (por ejemplo, bancos, tarjetas o efectivo) para ordenarlas y analizarlas. |
| Descripción | El usuario define las categorías con las que agrupa sus cuentas, con un nombre, una descripción y un color que lo ayuda a reconocerlas en los listados. Puede consultarlas, buscarlas por nombre o descripción, modificarlas y eliminar las que ninguna cuenta usa. Las categorías se asignan después al crear o modificar una cuenta (CU-001-001). |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario selecciona "Categorías" dentro de "Cuentas" en el menú "Finanzas". |
| Precondición | El usuario inició sesión y tiene un espacio de trabajo activo. Para consultar alcanza con el rol Solo lectura; para crear, modificar o eliminar categorías, el rol debe ser Miembro o superior. |
| Poscondición | La categoría de cuentas queda creada, modificada o eliminada en el espacio de trabajo activo y el cambio queda en el registro de auditoría. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Las categorías creadas acá son las que se ofrecen en el campo "Categoría" del formulario de cuentas (CU-001-001) y en los informes de gastos agrupados por categoría de cuenta (CU-007-002). |
| Reglas de negocio | El nombre es obligatorio y tiene hasta 200 caracteres; la descripción, si se informa, no puede estar en blanco; el color es opcional y se expresa en hexadecimal de 3 o 6 dígitos; al modificar, los campos que se dejan vacíos conservan su valor; no se puede eliminar una categoría que usa alguna cuenta. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Selecciona "Categorías" dentro de "Cuentas" en el menú. |
| 2 | Sistema | Muestra la página "Categorías de cuentas" con las categorías ordenadas por nombre, su descripción y su color, paginadas. |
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

*3.d · Al eliminar, alguna cuenta usa la categoría*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.d.1 | Sistema | No elimina la categoría e informa "No se pudo eliminar" junto con la cantidad de cuentas que la usan. |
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

![CU-001-002 · Listado de categorías de cuentas](../../imagenes/prototipo/cu-001-002-pantalla.png)

![CU-001-002 · Formulario de una categoría de cuentas](../../imagenes/prototipo/cu-001-002-formulario.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Nombre | Texto | Sí | No vacío; hasta 200 caracteres |
| Descripción | Texto | No | Si se informa, no puede estar en blanco |
| Color | Color hexadecimal (paleta, selector o texto) | No | 3 o 6 dígitos hexadecimales, p. ej., #3B82F6 |

El color se elige con una paleta de colores predefinidos o con un selector, sin necesidad de escribir el código, y se muestra como un punto de color junto al nombre en los listados; la eliminación pide confirmación y los errores se muestran junto a cada campo.
