---
id: "CU-002-004"
nombre: "Modificar o eliminar movimiento"
componente: "002 Movimientos"
core: false
estado: borrador
---

# CU-002-004 Modificar o eliminar movimiento

## Notas internas

- **Corrección de relaciones (14/12/2026, autorizada por el autor):** Se explicita CU-005-004 como extensión condicionada del registro o modificación de un movimiento; no de la confirmación manual de una ocurrencia.

- Código (rama `release/0.0.5`):
  - Backend: `JournalController` / `JournalControllerDoc` (`GET /journal/entries/{id}`, `PATCH /journal/entries/{id}`, `DELETE /journal/entries/{id}`). `UpdateJournalEntryCommand` (actualización parcial: los campos nulos conservan su valor y una categoría vacía la quita) y `DeleteJournalEntryCommand` (`expense/application/journal/`). Ambos `WorkspaceCommand` (`WRITE_DATA`). Errores: `JournalEntryNotFoundException` (404) y las mismas reglas de `JournalEntryValidator` que CU-002-001.
  - Efecto sobre gastos recurrentes (`RecurringExpensePayments`):
    - `revert` (al eliminar): las ocurrencias que pagaba el asiento vuelven a PENDING, o se borran si el calendario del gasto (editado después) ya no las produce.
    - `sync` (al modificar): las ocurrencias pagadas toman el nuevo monto y la nueva fecha de pago; se desconfirman (PENDING o borradas, igual que arriba) si el asiento ya no mueve dinero entre las cuentas del gasto o si la edición hizo que deje de cumplir las reglas del gasto. Un asiento que no cumplía las reglas antes (vinculado a mano, o el gasto se editó después) no tiene que cumplirlas ahora.
    - Además `UpdateJournalEntryHandler` publica `JournalEntryUpdated`, y si el asiento no paga ninguna ocurrencia se intenta reconocer como pago igual que uno nuevo (`MatchRecurringExpenseCommand`, CU-005-004; doc del `PATCH`).
  - Frontend: edición en `src/app/dashboard/journal/edit/EditJournal.tsx` (misma pantalla que CU-002-001, con `?id=`; siempre reenvía todas las líneas). Eliminación desde `src/app/dashboard/journal/page.tsx` con `useConfirm` ("Eliminar asiento"). Los miembros Solo lectura ven el ícono "Ver" (`RowActions`) y el formulario sin "Guardar" (`ReadOnlyNotice`).
  - También se llega a la edición desde la búsqueda global (CU-002-005) y el chatbot puede modificar o eliminar asientos (`WriteAiToolAdapter.updateJournalEntry/deleteJournalEntry`, CU-003-001).
- Duda para el autor: la conciliación (CU-009) también puede crear, modificar o eliminar asientos; no revisé si un asiento que figura en una conciliación aplicada tiene alguna protección al eliminarlo desde el libro diario (`DeleteJournalEntryHandler` no controla nada de eso).
- Sugerencia: el caso de uso junta dos operaciones con pantallas distintas (formulario y diálogo de confirmación). Se podría separar en "Modificar movimiento" y "Eliminar movimiento", pero comparten el efecto sobre gastos recurrentes, así que lo dejé junto.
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
| Identificación | CU-002-004 |
| Nombre | Modificar o eliminar movimiento |
| Componente | 002 Movimientos |
| Requerimientos | RF-04; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario corrija o elimine un movimiento ya registrado y que los saldos de las cuentas y los pagos de gastos recurrentes queden consistentes con el cambio. |
| Descripción | El usuario abre un movimiento del libro diario y cambia su fecha, descripción, categoría o líneas, o lo elimina después de confirmar. Si el movimiento era el pago de un gasto recurrente, el sistema actualiza el monto y la fecha de ese pago, o lo vuelve a dejar pendiente si el movimiento ya no lo paga o fue eliminado. Los saldos de las cuentas se recalculan con el cambio. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario selecciona "Editar" o "Eliminar" en un movimiento del libro diario, o selecciona un movimiento en la búsqueda global. |
| Precondición | El usuario inició sesión, tiene un espacio de trabajo activo con rol Miembro o superior y el movimiento existe en ese espacio de trabajo. Con el rol Solo lectura solo puede verlo. |
| Poscondición | El movimiento queda modificado o eliminado, los saldos de las cuentas reflejan el cambio, las ocurrencias de gastos recurrentes que pagaba quedan actualizadas o vuelven a estar pendientes, y la operación queda en el registro de auditoría. |
| Casos de uso relacionados | Extendido por («extend»): CU-005-004 Reconocer automáticamente el pago de un gasto recurrente, al guardar un movimiento compatible. |
| Puntos de extensión y condiciones | En el paso 5, si el movimiento modificado no pagaba ninguna ocurrencia y ahora paga una ocurrencia pendiente de un gasto recurrente activo, el sistema la confirma automáticamente (CU-005-004). La pantalla de modificación es la misma que la de registro (CU-002-001). |
| Reglas de negocio | El movimiento modificado debe cumplir las mismas reglas que al registrarlo (descripción obligatoria; al menos dos líneas; montos mayores que cero; sin cuentas repetidas; débitos iguales a créditos en una moneda; dos líneas si hay dos monedas; ingresos solo con crédito y gastos solo con débito); al modificar un movimiento que paga un gasto recurrente, la ocurrencia toma el nuevo monto y la nueva fecha; si deja de mover dinero entre las cuentas del gasto o deja de cumplir sus reglas, la ocurrencia vuelve a estar pendiente; al eliminarlo, las ocurrencias que pagaba vuelven a estar pendientes; una ocurrencia que el calendario actual del gasto ya no produce se elimina en lugar de quedar pendiente. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Selecciona "Editar" en un movimiento del libro diario. |
| 2 | Sistema | Muestra el formulario "Editar movimiento" con la fecha, la categoría, la descripción y las líneas actuales. |
| 3 | Usuario | Modifica los datos o las líneas y selecciona "Guardar". |
| 4 | Sistema | Valida el movimiento, guarda los cambios y actualiza los saldos de las cuentas. |
| 5 | Sistema | Si el movimiento pagaba ocurrencias de gastos recurrentes, les asigna el nuevo monto y la nueva fecha de pago. |
| 6 | Sistema | Informa "Movimiento actualizado" y vuelve al libro diario. |
| 7 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario elige eliminar el movimiento*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Usuario | Selecciona "Eliminar" en un movimiento del libro diario. |
| 1.a.2 | Sistema | Pide confirmación con el diálogo "Eliminar movimiento", que muestra la descripción del movimiento. |
| 1.a.3 | Usuario | Confirma la eliminación. |
| 1.a.4 | Sistema | Elimina el movimiento, deja pendientes las ocurrencias de gastos recurrentes que pagaba y actualiza los saldos. |
| 1.a.5 | Sistema | Informa "Movimiento eliminado" y actualiza el listado. |
| 1.a.6 | — | Fin del caso de uso. |

*1.b · Al eliminar, el usuario no confirma*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.1 | Usuario | Cierra el diálogo sin confirmar. |
| 1.b.2 | — | Fin del caso de uso. |

*1.c · Al eliminar, el movimiento ya no existe*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.c.1 | Sistema | Informa "No se pudo eliminar" junto con el motivo. |
| 1.c.2 | — | Fin del caso de uso. |

*1.d · El usuario tiene el rol Solo lectura*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.d.1 | Usuario | Selecciona "Ver" en un movimiento. |
| 1.d.2 | Sistema | Muestra el formulario del movimiento sin el botón "Guardar" y con el aviso "Acceso de solo lectura". |
| 1.d.3 | — | Fin del caso de uso. |

*2.a · El movimiento ya no existe*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Muestra el aviso "No se pudo cargar el movimiento" con el código de error. |
| 2.a.2 | — | Fin del caso de uso. |

*3.a · Faltan datos o hay datos inválidos en el formulario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | Marca los campos con error y muestra el motivo: "La fecha es obligatoria", "La descripción es obligatoria", "La cuenta es obligatoria" o "El monto debe ser mayor que 0". |
| 3.a.2 | — | Vuelve al paso 3. |

*3.b · El usuario cancela la modificación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Usuario | Selecciona "Cancelar". |
| 3.b.2 | Sistema | Vuelve al libro diario sin guardar. |
| 3.b.3 | — | Fin del caso de uso. |

*4.a · El movimiento modificado no cumple las reglas del movimiento*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | No guarda los cambios, muestra el motivo (líneas insuficientes, débitos y créditos distintos, más de dos líneas con dos monedas, cuenta repetida, tipo de línea no admitido por la cuenta o cuenta inexistente) y conserva los datos cargados. |
| 4.a.2 | — | Vuelve al paso 3. |

*4.b · Otro miembro eliminó el movimiento mientras se editaba*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Sistema | No guarda los cambios e informa que el movimiento no se encontró. |
| 4.b.2 | — | Fin del caso de uso. |

*5.a · Con la modificación, el movimiento deja de pagar una ocurrencia de gasto recurrente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Deja la ocurrencia pendiente de pago, o la elimina si el calendario actual del gasto ya no la produce. |
| 5.a.2 | — | Vuelve al paso 6. |

*5.b · El movimiento no pagaba ninguna ocurrencia y ahora corresponde a un gasto recurrente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.b.1 | Sistema | Reconoce el movimiento como pago de la ocurrencia pendiente y la confirma (CU-005-004). |
| 5.b.2 | — | Vuelve al paso 6. |

**Prototipo de la interfaz de usuario**

![CU-002-004 · Edición de un movimiento](../../imagenes/prototipo/cu-002-004-pantalla.png)

![CU-002-004 · Confirmación para eliminar un movimiento](../../imagenes/prototipo/cu-002-004-eliminar.png)

La modificación usa el mismo formulario que el registro de un movimiento (ver CU-002-001), cargado con los datos actuales y con el título "Editar movimiento":

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Fecha | Fecha y hora | Sí | No vacía |
| Categoría | Lista con búsqueda | No | Una categoría de movimientos; si se quita, el movimiento queda sin categoría |
| Descripción | Texto | Sí | No vacía |
| Cuenta (por línea) | Lista con búsqueda | Sí | Una cuenta del espacio de trabajo, sin repetir en otra línea |
| Monto (por línea) | Número decimal | Sí | Mayor que cero |
| Tipo (por línea) | Selección (Débito, Crédito) | Sí | Una cuenta de ingreso solo admite crédito y una de gasto solo débito |
| Líneas | Lista de líneas | Sí | Al menos dos; en una moneda, débitos iguales a créditos; en dos monedas, exactamente dos líneas |

La eliminación se hace desde el listado y siempre pide confirmación mostrando la descripción del movimiento; los miembros de solo lectura abren el mismo formulario para consultar el movimiento, pero sin poder guardarlo.
