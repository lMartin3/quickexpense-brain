---
id: "CU-009-001"
nombre: "Conciliar cuenta"
componente: "009 Conciliación"
core: true
estado: borrador
---

# CU-009-001 Conciliar cuenta

## Notas internas

- **Corrección de relaciones (14/12/2026, autorizada por el autor):** Se agrega el punto de reconocimiento automático para los asientos guardados al aplicar. CU-009-002 conserva su extensión por origen del resumen y vuelve al flujo de aplicación del caso base.

- Conciliación manual contra un saldo de cierre: caso base del caso de uso core 4 (decisión del autor, 14/12/2026). La conciliación con resumen es su extensión (CU-009-002).
- Código (`release/0.0.5`):
  - Dominio: `expense/.../domain/entity/reconciliation/Reconciliation.kt` (estados `DRAFT`, `APPLIED`, `DISCARDED`; `withClosingBalance`, `addItem`, `removeItem`, `editItem`, `discard`, `markApplied`; solo un borrador puede cambiar, si no `ReconciliationNotDraftException` → 409), `ReconciliationItem.kt` (acciones `CREATE`, `UPDATE`, `DELETE`, `MATCH`, `ADJUST`; `BalanceAdjustment`; `UntrackedAccounts`), `EntryContent.kt` (un movimiento propuesto puede estar incompleto: una sola pata o sin descripción).
  - Comandos y consultas (`expense/.../application/reconciliation/`): `CreateManualReconciliationCommand` (`CreateManualReconciliation.kt`), `AddReconciliationEntryCommand`, `AddBalanceAdjustmentCommand`, `RemoveReconciliationItemCommand`, `SetClosingBalanceCommand` (`ReconciliationItemChanges.kt`), `EditReconciliationItemCommand`, `DiscardReconciliationCommand`, `CompleteReconciliationCommand`, `GetReconciliationApplyPlanQuery`, `GetReconciliationQuery`, `ListReconciliationsQuery`. Los comandos son `WorkspaceCommand` (permiso `WRITE_DATA`: rol Miembro o superior) y se auditan sobre la conciliación; las consultas son `WorkspaceQuery` (`READ_DATA`), salvo el plan de aplicación, que pide `WRITE_DATA`.
  - Ajuste de saldo (`BalanceAdjustments.kt`, `ReconciliationBalanceCalculator.kt`): se fecha al final del día, su monto se calcula cada vez que se lee la conciliación y otra vez al aplicarla; sin contrapartida elegida usa "Gastos sin registrar (moneda)" si falta dinero o "Ingresos sin registrar (moneda)" si sobra, cuentas de sistema que se crean con el primer ajuste en esa moneda; la descripción por defecto es la del último ajuste aplicado de la cuenta. La contrapartida elegida debe ser otra cuenta de la misma moneda.
  - Aplicar (`web/.../service/reconciliation/ReconciliationService.kt`, `apply`): en una sola transacción pide el plan (`GetReconciliationApplyPlanQuery`: rechaza si no es borrador, si hay movimientos aceptados incompletos → `IncompleteReconciliationException` 400, o si un movimiento existente cambió o se borró después → `StaleReconciliationException` 409), despacha eliminaciones, modificaciones y altas de asientos con los comandos de movimientos (mismas validaciones y auditoría que cualquier asiento) y termina con `CompleteReconciliationCommand`, que publica `AccountReconciled`.
  - `AccountReconciled` → `MarkReconciliationRemindersRead` (`NotificationSubscribers.kt`) marca leídos para todos los recordatorios `RECONCILIATION_DUE` de la cuenta; y la fecha de la última conciliación aplicada reinicia la cuenta de días del recordatorio (CU-009-003).
  - Endpoints (`ReconciliationControllerDoc.kt`): `POST /reconciliations/manual`, `GET /reconciliations`, `GET /reconciliations/{id}`, `POST /reconciliations/{id}/items`, `POST /reconciliations/{id}/adjustment`, `PUT /reconciliations/{id}/closing-balance`, `PATCH /reconciliations/{id}/items/{itemId}`, `DELETE /reconciliations/{id}/items/{itemId}`, `POST /reconciliations/{id}/apply`, `POST /reconciliations/{id}/discard`.
  - Chatbot (`web/.../service/ai/user/WriteAiToolAdapter.kt`): `createManualReconciliation`, `addReconciliationEntry`, `addBalanceAdjustment`, `removeReconciliationItem`, `setReconciliationClosingBalance`, `editReconciliationItem`, `applyReconciliation`, `discardReconciliation`; lectura en `ReadAiToolAdapter.kt` (`getReconciliations`, `getReconciliation`). En modo solo lectura (rol o preferencia del usuario) el asistente no tiene las herramientas de escritura (`AssistantService.kt`).
  - Frontend: `src/app/dashboard/reconciliations/new/NewReconciliation.tsx` (pestaña "Solo el saldo"), `src/app/dashboard/reconciliations/view/ViewReconciliation.tsx` (revisión), `ItemDialog.tsx` ("Agregar asiento" / "Editar asiento"), `AdjustmentDialog.tsx` ("Ajuste de saldo"), lista en `src/app/dashboard/reconciliations/page.tsx`. Textos en `messages/es/reconciliations.json`.
- Movimientos editados después (rechazo por desactualizado): en la conciliación manual no puede ocurrir, porque sus ítems no modifican ni eliminan movimientos existentes (solo los crean). Se documenta como regla de negocio acá y como camino alternativo en CU-009-002, que es donde aparecen ítems sobre movimientos existentes.
- Diferencias entre interfaz y backend (a decidir si se documentan como reglas):
  - La web solo ofrece cuentas de activo y pasivo ("Cuentas bancarias, de efectivo y tarjetas", `isStatementAccount`); el backend acepta cualquier cuenta del espacio.
  - La web no deja elegir una fecha futura (`disableFuture`); el backend no lo valida.
- Relación propuesta (no agregada): el camino por chatbot (1.b) es una de las acciones de CU-003-001 Gestionar datos financieros mediante el chatbot. ¿Se modela algún «include» o «extend» entre ambos?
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
| Identificación | CU-009-001 |
| Nombre | Conciliar cuenta |
| Componente | 009 Conciliación |
| Requerimientos | RF-20; RNF transversales (ver 10.4.3) |
| Objetivo | Que el saldo registrado de una cuenta coincida con el saldo real que tiene al final de un día, registrando los movimientos que faltaban y un ajuste por la diferencia que no se puede explicar. |
| Descripción | Como usuario, quiero comparar el saldo que QuickExpense tiene registrado para una cuenta (por ejemplo, el efectivo de la billetera o la deuda de una tarjeta) con el saldo real que conozco, agregar los gastos que recuerdo y no había cargado, y dejar que un ajuste cubra el resto, revisando todo antes de que cambie la cuenta. Puedo hacerlo desde la aplicación web o pidiéndoselo al chatbot. |
| Actores primarios | Usuario |
| Actores secundarios | Telegram; API de Anthropic (solo en el camino por chatbot) |
| Evento disparador | El usuario selecciona "Nueva conciliación" o le pide al chatbot conciliar una cuenta. |
| Precondición | El usuario es miembro del espacio de trabajo activo con rol Miembro o superior y la cuenta pertenece a ese espacio. Por chatbot, además, tiene la cuenta de Telegram vinculada (CU-003-003) y el acceso de escritura del asistente activado. |
| Poscondición | Si se aplica, los movimientos aceptados quedan registrados en la cuenta, el saldo al final del día coincide con el ingresado, la conciliación queda "Aplicada", los recordatorios de conciliación de la cuenta quedan leídos y su cuenta de días se reinicia (CU-009-003); si se descarta, queda "Descartada" y la cuenta no cambia. En ambos casos el cambio queda en el registro de auditoría. |
| Casos de uso relacionados | Extendido por («extend»): CU-009-002 Conciliar cuenta con un resumen bancario o de tarjeta; CU-005-004 Reconocer automáticamente el pago de un gasto recurrente, al guardar movimientos durante la aplicación. |
| Puntos de extensión y condiciones | Punto de extensión "Origen de la conciliación" (paso 3): si el usuario elige "Subir un archivo" o "Pegar texto" en lugar de "Solo el saldo", se ejecuta CU-009-002, que vuelve a este caso de uso en el paso 5. Aplicar una conciliación reinicia el recordatorio de CU-009-003. Punto "Reconocimiento de pago al guardar movimiento" (paso de aplicación): los movimientos creados o modificados pueden activar CU-005-004 si cumplen sus reglas. |
| Reglas de negocio | Nada cambia en la cuenta hasta que el usuario aplica la conciliación; el saldo se ingresa como se lo diría: el dinero disponible en una cuenta de activo y la deuda en una de pasivo; el saldo corresponde al final del día indicado; la conciliación manual empieza con un ajuste de saldo aceptado; hay como máximo un ajuste por conciliación y necesita un saldo final, que no se puede quitar mientras exista el ajuste; el monto del ajuste es la diferencia que queda después de los demás cambios aceptados y se recalcula cada vez; sin otra cuenta elegida, el dinero faltante va a "Gastos sin registrar" y el sobrante sale de "Ingresos sin registrar" de la moneda de la cuenta, que se crean si no existen; la otra cuenta del ajuste debe ser distinta de la conciliada y de la misma moneda; por defecto, la descripción del ajuste es la del último ajuste aplicado en la cuenta; cada movimiento agregado debe mover la cuenta conciliada y no repetir cuentas; solo los movimientos agregados por el usuario y el ajuste se pueden quitar; no se aplica si algún movimiento aceptado está incompleto (sin descripción o sin la otra cuenta) ni si un movimiento existente que la conciliación modifica o elimina cambió después de crearla; todos los cambios se aplican juntos o ninguno, con las mismas validaciones que cualquier movimiento; una conciliación aplicada o descartada ya no se puede modificar; los miembros de solo lectura pueden ver las conciliaciones, pero no crearlas ni modificarlas. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Selecciona "Nueva conciliación". |
| 2 | Sistema | Muestra el formulario con la cuenta y las opciones de "Conciliar con": "Subir un archivo", "Pegar texto" y "Solo el saldo". |
| 3 | Usuario | Selecciona la cuenta, elige "Solo el saldo", ingresa la fecha y el saldo (la deuda, si es una cuenta de pasivo) y presiona "Empezar conciliación". |
| 4 | Sistema | Crea la conciliación en borrador y muestra el saldo ingresado frente al saldo de la cuenta en esa fecha, la diferencia y un ajuste de saldo que la cubre. |
| 5 | Usuario | Presiona "Agregar movimiento" e ingresa un movimiento que recuerda: fecha, descripción, categoría y las cuentas con sus montos. |
| 6 | Sistema | Agrega el movimiento como aceptado y recalcula el ajuste y la diferencia. |
| 7 | Usuario | Presiona "Aplicar cambios". |
| 8 | Sistema | Solicita confirmación indicando cuántos movimientos se crearán, modificarán o eliminarán. |
| 9 | Usuario | Confirma. |
| 10 | Sistema | Aplica todos los cambios aceptados, marca la conciliación como aplicada, da por leídos los recordatorios de conciliación de la cuenta e informa "Conciliación aplicada". |
| 11 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario tiene rol de solo lectura en el espacio de trabajo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Informa que el usuario tiene acceso de solo lectura y no puede agregar nada; en una conciliación existente, muestra los datos sin permitir revisarla ni aplicarla. |
| 1.a.2 | — | Fin del caso de uso. |

*1.b · El usuario pide la conciliación al chatbot*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.1 | Usuario | Envía un mensaje al bot por Telegram con la cuenta y el saldo que tiene. |
| 1.b.2 | Sistema | Interpreta el pedido con la API de Anthropic, crea la conciliación en borrador y responde con el saldo registrado, la diferencia y el ajuste propuesto. |
| 1.b.3 | Usuario | Indica los movimientos que recuerda, la cuenta a la que va la diferencia si la conoce, y pide aplicar o descartar la conciliación. |
| 1.b.4 | Sistema | Agrega los movimientos, modifica el ajuste si corresponde, aplica o descarta la conciliación y responde con el resultado. |
| 1.b.5 | — | Fin del caso de uso. |

*1.c · El asistente está en modo de solo lectura*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.c.1 | Sistema | Responde que no puede modificar datos porque el rol del usuario solo permite leer o porque el usuario desactivó el acceso de escritura del asistente. |
| 1.c.2 | — | Fin del caso de uso. |

*3.a · Faltan datos o no son válidos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | Señala el campo con el error: "Selecciona la cuenta del resumen", "Elige la fecha del saldo" o "Ingresa el saldo". |
| 3.a.2 | — | Vuelve al paso 3. |

*3.b · El usuario elige "Subir un archivo" o "Pegar texto"*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Sistema | Ejecuta CU-009-002 Conciliar cuenta con un resumen bancario o de tarjeta. |
| 3.b.2 | — | Vuelve al paso 5. |

*3.c · El usuario cancela*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.c.1 | Usuario | Presiona "Cancelar". |
| 3.c.2 | Sistema | Vuelve a la lista de conciliaciones sin crear nada. |
| 3.c.3 | — | Fin del caso de uso. |

*4.a · La cuenta no existe o no pertenece al espacio de trabajo activo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Informa el error y no crea la conciliación. |
| 4.a.2 | — | Vuelve al paso 3. |

*4.b · El saldo de la cuenta ya coincide con el ingresado*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Sistema | Muestra "Coincide con el saldo que ingresaste" y el ajuste con "Nada que ajustar". |
| 4.b.2 | — | Vuelve al paso 7. |

*5.a · El usuario acepta o rechaza un elemento*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Usuario | Marca o desmarca la casilla "Aplicar" de un elemento. |
| 5.a.2 | Sistema | Incluye o excluye el elemento de los cambios a aplicar y recalcula el ajuste y la diferencia. |
| 5.a.3 | — | Vuelve al paso 5. |

*5.b · El usuario edita un movimiento agregado*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.b.1 | Usuario | Presiona "Editar movimiento", cambia los datos y guarda. |
| 5.b.2 | Sistema | Reemplaza el movimiento propuesto, lo marca como aceptado, recalcula el ajuste y la diferencia e informa "Movimiento actualizado". |
| 5.b.3 | — | Vuelve al paso 5. |

*5.c · El usuario quita un movimiento agregado o el ajuste de saldo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.c.1 | Usuario | Presiona "Quitar" en el elemento. |
| 5.c.2 | Sistema | Lo elimina de la conciliación, recalcula la diferencia e informa "Quitado". |
| 5.c.3 | — | Vuelve al paso 5. |

*5.d · El usuario edita el ajuste de saldo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.d.1 | Usuario | Presiona "Editar ajuste" y cambia la otra cuenta (o la deja en "Automática: gastos o ingresos sin registrar"), la descripción o la categoría. |
| 5.d.2 | Sistema | Guarda el ajuste como aceptado y recalcula su movimiento. |
| 5.d.3 | — | Vuelve al paso 5. |

*5.d.2.a · La otra cuenta del ajuste es la misma cuenta conciliada o está en otra moneda*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.d.2.a.1 | Sistema | Informa que el ajuste necesita otra cuenta de la misma moneda que la conciliada y no guarda el cambio. |
| 5.d.2.a.2 | — | Vuelve al paso 5. |

*5.e · El usuario cambia el saldo final*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.e.1 | Usuario | Presiona "Cambiar el saldo" e ingresa otro valor. |
| 5.e.2 | Sistema | Guarda el saldo, informa "Saldo final actualizado" y recalcula el ajuste y la diferencia. |
| 5.e.3 | — | Vuelve al paso 5. |

*5.e.1.a · El usuario deja el saldo vacío mientras la conciliación tiene un ajuste de saldo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.e.1.a.1 | Sistema | Informa que el ajuste necesita el saldo final y que primero hay que quitar el ajuste. |
| 5.e.1.a.2 | — | Vuelve al paso 5. |

*5.f · La conciliación no tiene ajuste y queda una diferencia*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.f.1 | Usuario | Presiona "Cubrir la diferencia restante". |
| 5.f.2 | Sistema | Agrega el ajuste de saldo aceptado por la diferencia que queda. |
| 5.f.3 | — | Vuelve al paso 5. |

*5.g · El movimiento ingresado no es válido*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.g.1 | Sistema | Señala el error: falta la fecha, la descripción o una cuenta, un monto no es mayor que cero, ningún movimiento es de la cuenta conciliada o una cuenta aparece dos veces. |
| 5.g.2 | — | Vuelve al paso 5. |

*7.a · Hay movimientos aceptados incompletos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | Deshabilita "Aplicar cambios" e informa cuántos movimientos necesitan atención: los movimientos aceptados necesitan la otra cuenta para aplicar la conciliación. |
| 7.a.2 | — | Vuelve al paso 5. |

*7.b · El usuario descarta la conciliación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.b.1 | Usuario | Presiona "Descartar". |
| 7.b.2 | Sistema | Solicita confirmación: "Los cambios propuestos se descartarán sin modificar la cuenta." |
| 7.b.3 | Usuario | Confirma. |
| 7.b.4 | Sistema | Marca la conciliación como descartada sin modificar la cuenta e informa "Conciliación descartada". |
| 7.b.5 | — | Fin del caso de uso. |

*9.a · El usuario cancela la confirmación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 9.a.1 | Sistema | Cierra la confirmación sin aplicar nada. |
| 9.a.2 | — | Vuelve al paso 5. |

*10.a · La conciliación ya fue aplicada o descartada*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 10.a.1 | Sistema | Informa "No se pudo aplicar la conciliación" con el motivo y no modifica la cuenta. |
| 10.a.2 | — | Fin del caso de uso. |

*10.b · Un movimiento no supera las validaciones de los movimientos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 10.b.1 | Sistema | Informa "No se pudo aplicar la conciliación" con el motivo y no aplica ningún cambio. |
| 10.b.2 | — | Vuelve al paso 5. |

**Prototipo de la interfaz de usuario**

![CU-009-001 · Conciliación en borrador con el ajuste de saldo](../../imagenes/prototipo/cu-009-001-pantalla.png)

![CU-009-001 · Confirmación para aplicar la conciliación](../../imagenes/prototipo/cu-009-001-confirmacion.png)

![CU-009-001 · Conciliación nueva con el saldo real](../../imagenes/prototipo/cu-009-001-formulario.png)

![CU-009-001 · Listado de conciliaciones](../../imagenes/prototipo/cu-009-001-lista.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Cuenta | Lista con búsqueda | Sí | Cuenta de activo o pasivo del espacio de trabajo activo |
| Conciliar con | Pestañas | Sí | "Solo el saldo" en este caso de uso |
| Fecha | Fecha | Sí | No posterior a hoy; el saldo es al final de ese día |
| Saldo (o Deuda, en cuentas de pasivo) | Número decimal | Sí | Número válido |
| Agregar movimiento · Fecha | Fecha y hora | Sí | Obligatoria |
| Agregar movimiento · Descripción | Texto | Sí | No vacía |
| Agregar movimiento · Categoría | Lista con búsqueda | No | Categoría del espacio de trabajo |
| Agregar movimiento · Líneas (Cuenta, Monto, Tipo) | Lista de filas | Sí | Al menos uno de la cuenta conciliada; monto mayor que 0; Débito o Crédito; sin cuentas repetidas |
| Ajuste de saldo · Otra cuenta | Lista con búsqueda | No | Otra cuenta de la misma moneda; vacía usa gastos o ingresos sin registrar |
| Ajuste de saldo · Descripción | Texto | Sí | No vacía |
| Ajuste de saldo · Categoría | Lista con búsqueda | No | Categoría del espacio de trabajo |
| Saldo final | Número decimal | No | Vacío lo quita, salvo que haya un ajuste de saldo |

Ejemplo ilustrativo de la conversación con el chatbot:

> **Usuario:** Conté la billetera y tengo 20.000 pesos.
>
> **Sistema:** Creé una conciliación de Billetera al día de hoy. El saldo registrado es de $25.000, así que faltan $5.000, que irían a Gastos sin registrar. ¿Quieres agregar algún gasto que recuerdes antes de aplicarla?
>
> **Usuario:** Sí, un café de 2.000 en Comida. Después aplícala.
>
> **Sistema:** Listo: agregué el café de $2.000 en Comida y el ajuste quedó en $3.000. La conciliación está aplicada y el saldo de Billetera es de $20.000.

La revisión muestra en todo momento la diferencia que queda frente al saldo ingresado, nombra el saldo como "Deuda" en las cuentas de pasivo para que se ingrese como se lo diría, impide aplicar mientras falten datos e indica cuántos movimientos lo bloquean, y pide confirmación antes de aplicar o descartar, avisando que nada cambia en la cuenta hasta aplicar.
