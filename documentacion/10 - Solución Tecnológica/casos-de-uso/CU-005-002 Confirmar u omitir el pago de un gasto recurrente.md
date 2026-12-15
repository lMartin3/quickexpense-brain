---
id: "CU-005-002"
nombre: "Confirmar u omitir el pago de un gasto recurrente"
componente: "005 Gastos recurrentes"
core: false
estado: borrador
---

# CU-005-002 Confirmar u omitir el pago de un gasto recurrente

## Notas internas

- **Corrección de relaciones (14/12/2026, autorizada por el autor):** Se elimina CU-005-004 como extensión de la confirmación manual: reconocer un pago al guardar un movimiento no requiere que el usuario abra una ocurrencia.

- Relacionado con el caso de uso core 3 («extend» de CU-005-001, según 10.5.1).
- Relevado contra el código el 14/12/2026 (rama `release/0.0.5`).
- Backend:
  - `UpdateRecurringExpenseInstanceCommand` (reemplazo completo; la fecha estimada no puede cambiar) y `CreateRecurringExpenseInstanceCommand` (ocurrencia por adelantado: la fecha debe ser una ocurrencia del calendario y no tener ya una ocurrencia, si no `RecurringExpenseInstanceAlreadyExistsException`, 409). Ambos son `WorkspaceCommand` (`WRITE_DATA`, rol Miembro o superior).
  - `RecurringExpenseInstanceEditor`: confirmar exige `journalEntryId`; el movimiento debe existir, ser del espacio, mover dinero para el gasto (`RecurringExpensePaymentReader.amountPaid`) y no pagar otra ocurrencia (`JournalEntryAlreadyLinkedException`, 409). **No exige que el movimiento cumpla las reglas del gasto** (monto, categoría, fechas): "el usuario sabe más". Otros estados no aceptan movimiento y limpian monto, fecha y vínculo.
  - Entidad `RecurringExpenseInstance`: CONFIRMED exige movimiento, monto real y fecha real; los demás estados no los admiten. Monto real > 0.
  - Sincronización con el movimiento: `RecurringExpensePayments.sync` (llamado por `UpdateJournalEntryHandler`) y `.revert` (llamado por `DeleteJournalEntryHandler`). Al editar el movimiento se actualizan monto y fecha reales; la ocurrencia se desconfirma si el movimiento deja de mover dinero para el gasto o si la edición hizo que deje de cumplir las reglas (si las cumplía antes). Al eliminarlo, vuelve a PENDING, o se borra si el calendario ya no produce esa fecha.
  - Endpoints: `POST /recurring-expenses/{id}/instances`, `PUT /recurring-expenses/{id}/instances/{instanceId}`, `GET .../instances` (`RecurringExpenseController`).
  - Asistente de IA: `createRecurringExpenseInstance` y `updateRecurringExpenseInstance` en `WriteAiToolAdapter` (lo cubre CU-003-001).
- Frontend: `view/ViewRecurringExpense.tsx` (tabla "Ocurrencias", botón "Omitir" con confirmación si estaba confirmada) y `view/InstanceDialog.tsx` (diálogo "Agregar ocurrencia" / "Editar ocurrencia"; el selector "Asiento" lista los movimientos de la cuenta que paga, filtrados a los que mueven dinero para el gasto; no filtra los que ya pagan otra ocurrencia, eso lo rechaza el backend).
- La lista de ocurrencias muestra solo las ocurrencias guardadas; las futuras no se muestran (se calculan del calendario).
- Duda para el autor: 10.5.1 anota "CU-005-002 «extend» de CU-005-001". Confirmar esa relación: la confirmación de un pago es un objetivo propio del usuario y se inicia desde el detalle del gasto, pero no es una variante opcional de dar de alta o editar el gasto.
- Propuesta (no agregada): relación con CU-002-004 Modificar o eliminar movimiento, que es donde ocurre la sincronización de la ocurrencia confirmada.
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
| Identificación | CU-005-002 |
| Nombre | Confirmar u omitir el pago de un gasto recurrente |
| Componente | 005 Gastos recurrentes |
| Requerimientos | RF-13; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario registre qué pasó con cada ocurrencia de un gasto recurrente: si se pagó, vinculándola con el movimiento del pago, o si no corresponde pagarla. |
| Descripción | Cada vez que vence un gasto recurrente, el sistema crea una ocurrencia pendiente. Cuando el usuario paga, registra el pago como un movimiento y lo vincula con la ocurrencia, que queda confirmada con el monto y la fecha reales de ese movimiento. Si un mes no corresponde pagar, omite la ocurrencia. También puede registrar una ocurrencia antes de que venza, para confirmarla u omitirla por adelantado. Si después modifica o elimina el movimiento del pago, la ocurrencia se mantiene en sintonía con él. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario pagó, o decidió no pagar, una ocurrencia de un gasto recurrente. |
| Precondición | El usuario inició sesión y es miembro del espacio de trabajo activo con rol Miembro o superior. Existe el gasto recurrente y, para confirmar, el movimiento del pago ya está registrado. |
| Poscondición | La ocurrencia queda confirmada y vinculada con el movimiento que la pagó, con su monto y fecha reales, u omitida, o de nuevo pendiente; la operación queda en el registro de auditoría. |
| Casos de uso relacionados | «extend»: CU-005-001 Gestionar gasto recurrente. CU-005-004 reconoce pagos al guardar movimientos y no extiende este caso de uso. |
| Puntos de extensión y condiciones | Se inicia desde la tabla de ocurrencias del detalle de un gasto recurrente (CU-005-001), cuando el usuario elige confirmar, omitir o dejar pendiente una ocurrencia. El reconocimiento automático al guardar un movimiento pertenece a CU-005-004 y no requiere iniciar esta confirmación manual. |
| Reglas de negocio | Confirmar una ocurrencia exige vincular el movimiento que la pagó; el movimiento debe pertenecer al espacio y mover dinero para el gasto (llegar a su cuenta de destino o, si esta usa otra moneda, salir de su cuenta de origen); un movimiento solo puede pagar una ocurrencia; el monto y la fecha reales se toman del movimiento, en la moneda del gasto y en la zona horaria del espacio; al confirmar a mano no se exige que el monto ni la fecha coincidan con lo esperado; una ocurrencia omitida o pendiente no tiene monto, fecha ni movimiento; la fecha estimada identifica la ocurrencia y no se puede cambiar; una ocurrencia nueva debe caer en una fecha del calendario del gasto que todavía no tenga ocurrencia; si se modifica el movimiento vinculado, la ocurrencia toma su nuevo monto y fecha, y vuelve a pendiente si el movimiento deja de mover dinero para el gasto o deja de cumplir las reglas del gasto que cumplía; si se elimina el movimiento, la ocurrencia vuelve a pendiente, o se elimina si el calendario del gasto ya no incluye esa fecha. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Abre el detalle de un gasto recurrente. |
| 2 | Sistema | Muestra la tabla "Ocurrencias" con la fecha estimada, el estado (Pendiente, Confirmada u Omitida), el monto real, la fecha real y el movimiento vinculado de cada ocurrencia registrada. |
| 3 | Usuario | Presiona "Editar" en una ocurrencia pendiente. |
| 4 | Sistema | Muestra el diálogo "Editar ocurrencia" con la fecha estimada bloqueada y el estado actual. |
| 5 | Usuario | Selecciona el estado "Confirmada". |
| 6 | Sistema | Ofrece los movimientos que mueven dinero para el gasto, con su fecha, descripción y monto, del más reciente al más antiguo. |
| 7 | Usuario | Selecciona el movimiento del pago y presiona "Guardar". |
| 8 | Sistema | Verifica que el movimiento pertenezca al espacio, mueva dinero para el gasto y no pague otra ocurrencia. |
| 9 | Sistema | Confirma la ocurrencia con el monto y la fecha reales del movimiento, la vincula con él e informa "Ocurrencia actualizada". |
| 10 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*2.a · El usuario tiene rol Solo lectura*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Muestra la tabla de ocurrencias sin las acciones "Agregar ocurrencia", "Omitir" ni "Editar". |
| 2.a.2 | — | Fin del caso de uso. |

*2.b · El gasto todavía no tiene ocurrencias registradas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Informa "Todavía no se registraron ocurrencias. Agrega una para seguir una ocurrencia de este gasto". |
| 2.b.2 | — | Vuelve al paso 3 por el camino 3.d. |

*3.a · El usuario omite una ocurrencia pendiente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Presiona "Omitir" en la ocurrencia. |
| 3.a.2 | Sistema | Marca la ocurrencia como Omitida e informa "Ocurrencia omitida". |
| 3.a.3 | — | Fin del caso de uso. |

*3.b · El usuario omite una ocurrencia confirmada*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Usuario | Presiona "Omitir" en una ocurrencia confirmada. |
| 3.b.2 | Sistema | Pide confirmación con el aviso de que se desvinculará su movimiento. |
| 3.b.3 | Usuario | Confirma. |
| 3.b.4 | Sistema | Marca la ocurrencia como Omitida, borra su monto y fecha reales y la desvincula del movimiento, que se conserva; informa "Ocurrencia omitida". |
| 3.b.5 | — | Fin del caso de uso. |

*3.c · El usuario vuelve una ocurrencia al estado Pendiente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.c.1 | Usuario | Edita una ocurrencia confirmada u omitida, selecciona el estado "Pendiente" y presiona "Guardar". |
| 3.c.2 | Sistema | Deja la ocurrencia pendiente, sin monto, fecha ni movimiento, e informa "Ocurrencia actualizada". |
| 3.c.3 | — | Fin del caso de uso. |

*3.d · El usuario registra una ocurrencia por adelantado*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.d.1 | Usuario | Presiona "Agregar ocurrencia". |
| 3.d.2 | Sistema | Muestra el diálogo "Agregar ocurrencia" con el estado Pendiente. |
| 3.d.3 | Usuario | Ingresa la fecha estimada. |
| 3.d.4 | — | Vuelve al paso 5; si elige Pendiente u Omitida, guarda sin vincular un movimiento. |

*6.a · Ningún movimiento mueve dinero para el gasto*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Informa "Ningún movimiento mueve dinero para este gasto. Primero registra el pago en el libro diario". |
| 6.a.2 | — | Fin del caso de uso. |

*7.a · El usuario guarda una ocurrencia confirmada sin elegir el movimiento*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | Marca el campo con "Vincula el movimiento del pago para confirmar esta ocurrencia". |
| 7.a.2 | — | Vuelve al paso 7. |

*8.a · El movimiento ya paga otra ocurrencia*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 8.a.1 | Sistema | Rechaza la confirmación e informa que el movimiento ya paga otra ocurrencia de un gasto recurrente. |
| 8.a.2 | — | Vuelve al paso 7. |

*8.b · El movimiento no existe, no pertenece al espacio o no mueve dinero para el gasto*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 8.b.1 | Sistema | Rechaza la confirmación e informa el error. |
| 8.b.2 | — | Vuelve al paso 7. |

*8.c · La fecha de la ocurrencia nueva no corresponde al calendario o ya tiene ocurrencia*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 8.c.1 | Sistema | Rechaza la ocurrencia e informa que la fecha no es una ocurrencia del gasto o que ya existe una ocurrencia para esa fecha. |
| 8.c.2 | — | Vuelve al paso 3. |

**Prototipo de la interfaz de usuario**

![CU-005-002 · Gasto recurrente con una ocurrencia pendiente](../../imagenes/prototipo/cu-005-002-pantalla.png)

![CU-005-002 · Confirmación del pago de una ocurrencia](../../imagenes/prototipo/cu-005-002-confirmar.png)

![CU-005-002 · Ocurrencia omitida](../../imagenes/prototipo/cu-005-002-omitir.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Fecha estimada | Fecha | Sí | Fecha del calendario del gasto sin ocurrencia registrada; no se puede cambiar al editar |
| Estado | Selección: Pendiente, Confirmada u Omitida | Sí | Por defecto, Pendiente |
| Movimiento | Selección con búsqueda | Sí, si el estado es Confirmada | Movimiento del espacio que mueve dinero para el gasto y no paga otra ocurrencia; solo con estado Confirmada |

El selector de movimientos solo aparece al elegir "Confirmada" y se limita a los movimientos que mueven dinero para el gasto, con su fecha, descripción y monto para reconocerlos. La fecha estimada queda bloqueada al editar porque identifica la ocurrencia, y omitir una ocurrencia confirmada pide confirmación porque desvincula su pago.
