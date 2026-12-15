---
id: "CU-001-001"
nombre: "Gestionar cuentas"
componente: "001 Cuentas y categorías"
core: false
estado: borrador
---

# CU-001-001 Gestionar cuentas

## Notas internas

- Código (rama `release/0.0.5`):
  - Backend: `AccountController` / `AccountControllerDoc` (`POST /accounts`, `PATCH /accounts/{id}`, `GET /accounts` paginado con `q` y `sort` por `name|type|currency`, `GET /accounts/{id}`, `DELETE /accounts/{id}`). Comandos y consultas: `CreateAccountCommand`, `UpdateAccountCommand`, `DeleteAccountCommand`, `GetAccountQuery`, `GetAccountsPageQuery`, `ListAccountsQuery` (`expense/application/account/`).
  - Permisos: los comandos son `WorkspaceCommand` (permiso `WRITE_DATA`: roles Miembro y Administrador, y el dueño); las consultas son `WorkspaceQuery` (`READ_DATA`: también Solo lectura). Lo verifica `AuthorizationMiddleware`.
  - Validaciones: `Name` (no vacío, máx. 200), `CurrencyCode` (`^[A-Z]{3}$`), `Description` (no en blanco), `Balance` (>= 0), `AccountType.allowsInitialBalance` (ASSET, LIABILITY, EQUITY). `DeleteAccountHandler`: rechaza cuentas con `accountFlag` (de sistema), cuentas con asientos (`DomainException`, 400) y cuentas usadas por gastos recurrentes (`ResourceReferencedException`, 409).
  - Saldo inicial: `CreateAccountHandler` crea un asiento "Initial balance" contra la cuenta de sistema `INITIAL_BALANCE_SOURCE` (tipo EQUITY, una por moneda, `SpecialAccounts.getOrCreate`) y publica `JournalEntryCreated`.
  - `Account.update`: los campos nulos conservan su valor. El frontend no permite quitar la categoría (`clearable={!isEdit}`) ni vaciar la descripción (manda `undefined`).
  - Frontend: `src/app/dashboard/accounts/page.tsx` (listado con pestañas por tipo, buscador, orden), `src/app/dashboard/accounts/edit/EditAccount.tsx` (alta y edición), `ReconciliationReminderCard.tsx` (tarjeta "Recordatorios de conciliación", solo Activo y Pasivo, solo al editar). Textos en `messages/es/accounts.json`.
  - También se pueden crear cuentas desde la conciliación con un diálogo rápido (`quick-account-dialog.tsx`, usado en `reconciliations/view/AdjustmentDialog.tsx` e `ItemDialog.tsx`) y desde el chatbot (`WriteAiToolAdapter.createAccount/updateAccount/deleteAccount`): eso queda en CU-009-001 y CU-003-001.
- Recordatorio de conciliación: se configura desde la pantalla de edición de la cuenta (`GET/PUT /accounts/{id}/reconciliation-reminder`, `SetReconciliationReminderCommand`), pero se describe en CU-009-003. Acá solo se menciona.
- Cuentas de sistema (`AccountFlag`): "Saldos iniciales (moneda)" (EQUITY, la crea el saldo inicial) y "Gastos sin registrar (moneda)" / "Ingresos sin registrar (moneda)" (EXPENSE / INCOME, las crea el ajuste de saldo de la conciliación, `BalanceAdjustments`). Qué ve el usuario según el código:
  - No aparecen en el listado de Cuentas ni en el formulario completo de asiento (`isVisibleAccount` excluye EQUITY y cuentas con `accountFlag`).
  - Sí aparecen en el filtro de cuentas del libro diario (`isReportedAccount`), en saldos e informes, y en la carga rápida (CU-002-002), que filtra solo por tipo.
  - Sí aparecen en la búsqueda global (CU-002-005), con el nombre en inglés que les pone el backend ("Untracked spending (ARS)"); desde ahí se abre su formulario de edición, y el backend permite cambiarles nombre, descripción y categoría (`UpdateAccountHandler` no controla `accountFlag`). Solo la eliminación está bloqueada.
- Duda para el autor: ¿las cuentas de sistema deberían poder editarse? Hoy el backend lo permite y la interfaz solo las oculta del listado.
- Duda para el autor: el saldo inicial de una cuenta de **Pasivo** se registra como débito a la cuenta (igual que en un Activo), y según el comentario de `AccountType` un débito disminuye un pasivo. Verificar si el saldo inicial de una deuda queda con el signo correcto.
- No hay control de nombres repetidos entre cuentas.
- Capturas de la aplicación en producción (`release/0.0.6`) con datos ficticios, tomadas el 15/12/2026; están en `imagenes/prototipo/` (ver 10.5.4).

## Respuesta

<!-- Todo lo que esté debajo de este título es el texto que se compila al documento final. El título del caso de uso se arma con `id` y `nombre` del frontmatter. -->

**Historial de revisión de la especificación**

| Versión | Responsable | Descripción de la Revisión | Fecha |
| --- | --- | --- | --- |
| 1.0 | Martín Luraschi | Versión inicial | 14/12/2026 |
| 1.1 | Martín Luraschi | Listado agrupado por categoría, a partir de la revisión con usuarios (10.5.5) | 15/12/2026 |

**Ficha del caso de uso**

| Campo | Detalle |
| ------ | ------------------ |
| Identificación | CU-001-001 |
| Nombre | Gestionar cuentas |
| Componente | 001 Cuentas y categorías |
| Requerimientos | RF-01; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario mantenga actualizadas las cuentas del espacio de trabajo (activos, pasivos, ingresos y gastos) sobre las que se registran los movimientos. |
| Descripción | El usuario da de alta las cuentas donde guarda o debe dinero (efectivo, bancos, tarjetas) y las cuentas que representan sus fuentes de ingreso y sus rubros de gasto. Cada cuenta tiene un tipo y una sola moneda, que no cambian después de crearla, y puede tener una descripción y una categoría. Al crear una cuenta de activo o pasivo puede indicar el saldo inicial. Luego puede consultar las cuentas por tipo, buscarlas, modificar su nombre, descripción o categoría y eliminar las que ya no usa. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario selecciona "Cuentas" en el menú "Finanzas". |
| Precondición | El usuario inició sesión y tiene un espacio de trabajo activo. Para consultar alcanza con el rol Solo lectura; para crear, modificar o eliminar cuentas, el rol debe ser Miembro o superior. |
| Poscondición | La cuenta queda creada, modificada o eliminada en el espacio de trabajo activo y el cambio queda en el registro de auditoría. Si se indicó un saldo inicial, queda registrado el movimiento que lo carga. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Desde el formulario de una cuenta de activo o pasivo existente se configura el recordatorio de conciliación (CU-009-003); desde el listado, el nombre de la cuenta abre sus movimientos (CU-002-003) y el ícono "Conciliaciones" abre sus conciliaciones (CU-009-001). Las cuentas creadas por el sistema (saldos iniciales, gastos e ingresos sin registrar) no se muestran en el listado. |
| Reglas de negocio | El nombre es obligatorio y tiene hasta 200 caracteres; la moneda es un código ISO de 3 letras; el tipo y la moneda no se pueden cambiar después de crear la cuenta; el saldo inicial es opcional, cero o positivo, y solo se admite en cuentas de activo y pasivo; la descripción, si se informa, no puede estar en blanco; al modificar, los campos que se dejan vacíos conservan su valor; no se puede eliminar una cuenta creada por el sistema, una cuenta con movimientos ni una cuenta usada por un gasto recurrente. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Selecciona "Cuentas" en el menú. |
| 2 | Sistema | Muestra las cuentas del espacio de trabajo agrupadas por categoría, en grupos que se pueden contraer, ordenados por el nombre de la categoría y con las cuentas sin categoría al final, en el grupo "Sin categoría"; arriba, pestañas por tipo (Todas, Activo, Pasivo, Ingreso, Gasto) con la cantidad de cuentas de cada una. |
| 3 | Usuario | Selecciona "Nueva cuenta". |
| 4 | Sistema | Muestra el formulario de alta, con el tipo de cuenta de la pestaña activa ya seleccionado. |
| 5 | Usuario | Elige el tipo de cuenta, ingresa el nombre, la descripción, la moneda, la categoría y, si el tipo lo admite, el saldo inicial. |
| 6 | Usuario | Selecciona "Guardar". |
| 7 | Sistema | Crea la cuenta y, si se indicó un saldo inicial, registra el movimiento que lo carga. |
| 8 | Sistema | Informa "Cuenta creada" y vuelve al listado, donde aparece la nueva cuenta. |
| 9 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*2.a · El usuario busca, filtra u ordena las cuentas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Usuario | Escribe un texto en el buscador, elige una pestaña de tipo o selecciona el encabezado de la columna Nombre, Moneda o Tipo de cuenta. |
| 2.a.2 | Sistema | Muestra las cuentas cuyo nombre o descripción contiene el texto, del tipo elegido y en el orden pedido; si ninguna coincide, lo informa. |
| 2.a.3 | — | Vuelve al paso 2. |

*2.b · El usuario tiene el rol Solo lectura*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Muestra el listado sin el botón "Nueva cuenta" y ofrece en cada cuenta solo la opción "Ver". |
| 2.b.2 | Usuario | Selecciona "Ver" en una cuenta. |
| 2.b.3 | Sistema | Muestra el formulario de la cuenta sin el botón "Guardar" y con el aviso "Acceso de solo lectura". |
| 2.b.4 | — | Fin del caso de uso. |

*3.a · El usuario elige modificar una cuenta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Selecciona "Editar" en una cuenta del listado. |
| 3.a.2 | Sistema | Muestra el formulario con los datos de la cuenta, con el tipo y la moneda bloqueados y sin el saldo inicial; si la cuenta es de activo o pasivo, muestra también el recordatorio de conciliación (CU-009-003). |
| 3.a.3 | Usuario | Cambia el nombre, la descripción o la categoría y selecciona "Guardar". |
| 3.a.4 | Sistema | Guarda los cambios, informa "Cuenta actualizada" y vuelve al listado. |
| 3.a.5 | — | Fin del caso de uso. |

*3.b · El usuario elige eliminar una cuenta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Usuario | Selecciona "Eliminar" en una cuenta del listado. |
| 3.b.2 | Sistema | Pide confirmación con el diálogo "Eliminar cuenta", que muestra el nombre de la cuenta. |
| 3.b.3 | Usuario | Confirma la eliminación. |
| 3.b.4 | Sistema | Elimina la cuenta, informa "Cuenta eliminada" y actualiza el listado. |
| 3.b.5 | — | Fin del caso de uso. |

*3.c · Al eliminar, el usuario no confirma*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.c.1 | Usuario | Cierra el diálogo sin confirmar. |
| 3.c.2 | — | Vuelve al paso 2. |

*3.d · Al eliminar, la cuenta tiene movimientos, la usa un gasto recurrente o fue creada por el sistema*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.d.1 | Sistema | No elimina la cuenta e informa "No se pudo eliminar" junto con el motivo. |
| 3.d.2 | — | Vuelve al paso 2. |

*3.e · El usuario selecciona el nombre de una cuenta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.e.1 | Sistema | Abre el libro diario filtrado por esa cuenta (CU-002-003). |
| 3.e.2 | — | Fin del caso de uso. |

*3.f · El usuario con rol Solo lectura abre el alta de cuenta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.f.1 | Sistema | En lugar del formulario, informa que con acceso de solo lectura no se pueden agregar datos y ofrece "Volver". |
| 3.f.2 | — | Fin del caso de uso. |

*6.a · Faltan datos o hay datos con formato inválido*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Marca los campos con error y muestra el motivo: "El nombre es obligatorio", "La moneda debe ser un código ISO de 3 letras (p. ej., USD, EUR)" o "El saldo inicial debe ser cero o positivo". |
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
| 7.a.1 | Sistema | No crea la cuenta, muestra el motivo sobre el formulario y conserva los datos cargados. |
| 7.a.2 | — | Vuelve al paso 5. |

**Prototipo de la interfaz de usuario**

![CU-001-001 · Listado de cuentas agrupadas por categoría](../../imagenes/prototipo/cu-001-001-pantalla.png)

![CU-001-001 · Errores de validación al crear una cuenta](../../imagenes/prototipo/cu-001-001-error.png)

![CU-001-001 · Formulario de una cuenta nueva](../../imagenes/prototipo/cu-001-001-formulario.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Tipo de cuenta | Selección (Activo, Pasivo, Ingreso, Gasto) | Sí | No se puede cambiar después de crear la cuenta |
| Nombre | Texto | Sí | No vacío; hasta 200 caracteres |
| Descripción | Texto | No | Si se informa, no puede estar en blanco |
| Moneda | Texto de 3 letras | Sí | Código ISO en mayúsculas (p. ej., ARS, USD); no se puede cambiar después de crear la cuenta |
| Categoría | Lista con búsqueda | No | Una categoría de cuentas del espacio de trabajo |
| Saldo inicial | Número decimal | No | Cero o positivo; solo para Activo y Pasivo y solo al crear la cuenta |

El formulario preselecciona el tipo según la pestaña desde la que se abrió, pasa la moneda a mayúsculas mientras se escribe y muestra cada error junto a su campo; la eliminación siempre pide confirmación y los miembros de solo lectura ven los mismos datos sin poder modificarlos.
