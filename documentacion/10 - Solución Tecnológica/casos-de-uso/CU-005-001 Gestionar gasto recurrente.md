---
id: "CU-005-001"
nombre: "Gestionar gasto recurrente"
componente: "005 Gastos recurrentes"
core: true
estado: borrador
---

# CU-005-001 Gestionar gasto recurrente

## Notas internas

- Caso de uso core 3 (antes core 2; orden del 14/12/2026). Junto con CU-005-002 y CU-005-003 forma el caso de uso core: se diagraman los tres.
- Relevado contra el código el 14/12/2026 (rama `release/0.0.5` del backend y del frontend).
- Backend:
  - Comandos: `CreateRecurringExpenseCommand`, `UpdateRecurringExpenseCommand` (reemplazo completo), `DeleteRecurringExpenseCommand` (`expense/.../application/recurring/`). Son `WorkspaceCommand`: requieren `WRITE_DATA` (rol Miembro o superior). Consultas `GetRecurringExpensesPageQuery`, `GetRecurringExpenseQuery`, `ListRecurringExpensesQuery`: `WorkspaceQuery`, requieren `READ_DATA` (Solo lectura o superior).
  - Validaciones: `RecurringExpenseAssembler` (origen ASSET o LIABILITY, destino EXPENSE, moneda de alguna de las dos cuentas, cuenta y categoría del espacio), entidad `RecurringExpense` (monto > 0, cuentas distintas, días de anticipación >= 0, FIXED sin estrategia y VARIABLE con estrategia, fin no anterior al inicio), `RecurrenceRule`/`RecurrenceEnd` (intervalo >= 1, días del mes 1..31 o LAST, cantidad >= 1), `EstimationStrategy.MatchPercentage` (0 < % <= 100), `Name` (no vacío, hasta 200 caracteres).
  - Ocurrencias al crear o editar: `RecurringExpenseMaterializer.reconcile` (borra las PENDING que el calendario ya no produce, nunca toca CONFIRMED ni SKIPPED, crea las que vencen hasta hoy + días de anticipación). Al crear sin `backfill`, `materializeFrom` = hoy; al reactivar un gasto pausado, `materializeFrom` = hoy (salta el período en pausa).
  - Al eliminar, las ocurrencias se borran en cascada en la base de datos; los movimientos no se tocan.
  - Endpoints: `GET/POST /recurring-expenses`, `GET/PUT/DELETE /recurring-expenses/{id}` (`RecurringExpenseController`, `RecurringExpenseControllerDoc`). Búsqueda `q` hasta 100 caracteres, sin distinguir mayúsculas ni acentos; orden por name, amount, startDate, currency, active.
  - Asistente de IA: `createRecurringExpense`, `updateRecurringExpense` (parcial), `deleteRecurringExpense`, `getRecurringExpenses` en `WriteAiToolAdapter`/`ReadAiToolAdapter` (lo cubre CU-003-001 / CU-003-002).
- Frontend: `src/app/dashboard/recurring-expenses/page.tsx` (lista), `edit/EditRecurringExpense.tsx` (formulario), `view/ViewRecurringExpense.tsx` (detalle). Textos en `messages/es/recurringExpenses.json`.
- **Hallazgo (14/12/2026):** el formulario web no tiene los campos "días de anticipación" (`leadDays`) ni "completar historial" (`backfill`): solo se pueden indicar mediante el chatbot. Como la edición web reemplaza el gasto entero y `leadDays` vale 0 por defecto, **editar desde la web un gasto que tenía días de anticipación los vuelve a 0**. Decidir si se agregan al formulario o si se documenta como limitación.
- Duda: los errores del backend (por ejemplo, cuenta de origen de tipo incorrecto) se muestran en el frontend con el texto del backend, en inglés. En la ficha se describe como "informa el error".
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
| Identificación | CU-005-001 |
| Nombre | Gestionar gasto recurrente |
| Componente | 005 Gastos recurrentes |
| Requerimientos | RF-13; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario defina, consulte, modifique, pause o elimine los gastos que se repiten periódicamente, para que el sistema genere sus ocurrencias y pueda seguir sus pagos. |
| Descripción | El usuario registra los gastos que paga con regularidad, como el alquiler, los servicios o las suscripciones. Para cada uno indica desde qué cuenta se paga y a qué cuenta de gastos va, el monto y la moneda, cada cuánto se repite y cuándo termina. Si el monto cambia de un pago a otro, lo marca como costo variable e indica una tolerancia en porcentaje. Puede asignarle una categoría de movimiento, pausarlo cuando deja de pagarlo por un tiempo y eliminarlo cuando ya no corresponde. A partir de esta definición, el sistema genera las ocurrencias pendientes y reconoce los pagos. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario necesita registrar un gasto que se repite periódicamente, o revisar o cambiar uno existente. |
| Precondición | El usuario inició sesión y es miembro del espacio de trabajo activo; para crear, modificar o eliminar necesita el rol Miembro o superior, y con rol Solo lectura solo puede consultar. Existen en el espacio al menos una cuenta de activo o de pasivo y una cuenta de gastos. |
| Poscondición | El gasto recurrente queda creado, modificado o eliminado en el espacio de trabajo activo, sus ocurrencias pendientes quedan generadas según el calendario y la operación queda en el registro de auditoría. |
| Casos de uso relacionados | Extendido por («extend»): CU-005-002 Confirmar u omitir el pago de un gasto recurrente |
| Puntos de extensión y condiciones | Desde el detalle del gasto recurrente, en la tabla de ocurrencias, el usuario puede confirmar u omitir un pago (CU-005-002). Las ocurrencias que vencen después de guardar el gasto las genera el proceso programado (CU-005-003). Los días de anticipación y la opción de generar las ocurrencias pasadas desde la fecha de inicio no están en el formulario web: hoy solo se indican mediante el asistente de chat. |
| Reglas de negocio | El nombre es obligatorio y tiene hasta 200 caracteres; la cuenta de origen debe ser de activo o de pasivo y la de destino, de gastos, ambas del espacio de trabajo activo y distintas entre sí; la moneda debe ser la de la cuenta de origen o la de la cuenta de destino; el monto debe ser mayor que cero; el intervalo de repetición es un número entero mayor o igual a 1; la repetición semanal usa el día de la semana de la fecha de inicio; la mensual requiere al menos un día del mes (del 1 al 31 o el último día; en un mes más corto se usa su último día) y la anual, un mes y un día; la fecha de fin no puede ser anterior a la de inicio y la cantidad de ocurrencias debe ser al menos 1; un costo fijo no lleva tolerancia y un costo variable requiere una tolerancia mayor que 0 % y de hasta 100 %; los días de anticipación no pueden ser negativos; la categoría, si se indica, debe ser una categoría de movimientos del espacio; al crear, las ocurrencias se generan desde el día actual en la zona horaria del espacio, salvo que se pida generarlas desde la fecha de inicio; al editar se reemplaza la definición completa, se eliminan las ocurrencias pendientes que el nuevo calendario ya no produce y se conservan las confirmadas y las omitidas; un gasto en pausa no genera ocurrencias y al reactivarlo no se generan las del período en pausa; al eliminar el gasto se eliminan sus ocurrencias, pero no los movimientos registrados. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Ingresa a la sección "Gastos recurrentes". |
| 2 | Sistema | Muestra la lista paginada de gastos recurrentes del espacio con su nombre, cuentas, monto, frecuencia, fecha de inicio y estado (Activo o En pausa). |
| 3 | Usuario | Presiona "Nuevo gasto recurrente". |
| 4 | Sistema | Muestra el formulario con la fecha de inicio en el día actual, repetición cada 1 mes, sin fecha de fin, costo fijo y estado activo. |
| 5 | Usuario | Ingresa el nombre y, opcionalmente, una descripción; selecciona la cuenta de origen y la cuenta de destino. |
| 6 | Sistema | Ofrece como moneda la de la cuenta de origen o la de la cuenta de destino, y propone la de origen. |
| 7 | Usuario | Ingresa el monto, la fecha de inicio, cada cuánto se repite, cuándo finaliza, el tipo de costo y, opcionalmente, una categoría. |
| 8 | Usuario | Presiona "Guardar". |
| 9 | Sistema | Valida los datos, registra el gasto recurrente y genera sus ocurrencias pendientes desde el día actual. |
| 10 | Sistema | Informa "Gasto recurrente creado" y muestra el detalle del gasto con su resumen y su tabla de ocurrencias. |
| 11 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*2.a · El usuario busca un gasto recurrente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Usuario | Escribe un texto en "Buscar por nombre o descripción". |
| 2.a.2 | Sistema | Muestra los gastos cuyo nombre o descripción contienen el texto, sin distinguir mayúsculas ni acentos, o informa que ninguno coincide. |
| 2.a.3 | — | Vuelve al paso 2. |

*2.b · El espacio de trabajo no tiene gastos recurrentes*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Informa "Todavía no hay gastos recurrentes". |
| 2.b.2 | — | Vuelve al paso 3. |

*2.c · El usuario consulta un gasto recurrente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.c.1 | Usuario | Selecciona un gasto de la lista. |
| 2.c.2 | Sistema | Muestra el resumen del gasto (monto, cuentas, frecuencia, fecha de inicio, fin, tipo de costo, categoría y estado) y la tabla de ocurrencias. |
| 2.c.3 | — | Fin del caso de uso. |

*2.d · El gasto recurrente solicitado no existe o no pertenece al espacio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.d.1 | Sistema | Informa "No se encontró el gasto recurrente". |
| 2.d.2 | — | Fin del caso de uso. |

*2.e · El usuario tiene rol Solo lectura*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.e.1 | Sistema | Muestra la lista y el detalle sin las acciones "Nuevo gasto recurrente", "Editar" ni "Eliminar". |
| 2.e.2 | Sistema | Si el usuario abre el formulario, lo muestra sin la acción "Guardar" y con el aviso de acceso de solo lectura. |
| 2.e.3 | — | Fin del caso de uso. |

*3.a · El usuario modifica un gasto recurrente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Presiona "Editar" en el detalle del gasto. |
| 3.a.2 | Sistema | Muestra el formulario con los datos actuales y el aviso "Al guardar se reemplaza toda la definición de este gasto recurrente". |
| 3.a.3 | Usuario | Modifica los datos y presiona "Guardar". |
| 3.a.4 | Sistema | Valida los datos, reemplaza la definición, elimina las ocurrencias pendientes que el nuevo calendario ya no produce, conserva las confirmadas y omitidas, y genera las que falten. |
| 3.a.5 | Sistema | Informa "Gasto recurrente actualizado" y muestra el detalle del gasto. |
| 3.a.6 | — | Fin del caso de uso. |

*3.b · El usuario pausa o reactiva un gasto recurrente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Usuario | Edita el gasto, cambia el interruptor "Activo" y presiona "Guardar". |
| 3.b.2 | Sistema | Si el gasto queda en pausa, deja de generar ocurrencias; si se reactiva, las genera desde el día de la reactivación, sin las del período en pausa. |
| 3.b.3 | Sistema | Informa "Gasto recurrente actualizado". |
| 3.b.4 | — | Fin del caso de uso. |

*3.c · El usuario elimina un gasto recurrente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.c.1 | Usuario | Presiona "Eliminar" en la lista o en el detalle del gasto. |
| 3.c.2 | Sistema | Pide confirmación mostrando el nombre del gasto y el aviso "También se eliminarán todas sus ocurrencias". |
| 3.c.3 | Usuario | Confirma la eliminación. |
| 3.c.4 | Sistema | Elimina el gasto recurrente y sus ocurrencias, sin modificar los movimientos registrados, e informa "Gasto recurrente eliminado". |
| 3.c.5 | — | Fin del caso de uso. |

*3.d · El usuario cancela la eliminación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.d.1 | Usuario | Presiona "Cancelar" en el diálogo de confirmación. |
| 3.d.2 | Sistema | Cierra el diálogo sin eliminar nada. |
| 3.d.3 | — | Vuelve al paso 2. |

*7.a · El usuario elige una repetición mensual o anual*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | Si el período es "Meses", muestra "Días del mes" (del 1 al 31 y "Último día"); si es "Años", muestra "Mes" y "Día". |
| 7.a.2 | Usuario | Selecciona los días del mes, o el mes y el día. |
| 7.a.3 | — | Vuelve al paso 7. |

*7.b · El gasto recurrente tiene un fin*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.b.1 | Usuario | En "Finaliza" elige "En una fecha" o "Después de varias ocurrencias". |
| 7.b.2 | Sistema | Muestra el campo "Fecha de fin" o "Cantidad de ocurrencias", según la opción elegida. |
| 7.b.3 | Usuario | Ingresa la fecha de fin o la cantidad de ocurrencias. |
| 7.b.4 | — | Vuelve al paso 7. |

*7.c · El usuario elige costo variable*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.c.1 | Sistema | Muestra el campo "Tolerancia de la estimación (%)", que indica cuánto puede apartarse del monto el pago real. |
| 7.c.2 | Usuario | Ingresa el porcentaje de tolerancia. |
| 7.c.3 | — | Vuelve al paso 7. |

*9.a · Faltan datos o son inválidos en el formulario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 9.a.1 | Sistema | Marca cada campo con su error, por ejemplo "El nombre es obligatorio", "Las cuentas de origen y destino deben ser distintas", "El monto debe ser mayor que cero", "Selecciona al menos un día", "La fecha de fin no puede ser anterior a la de inicio" o "El porcentaje debe ser mayor que 0 y menor o igual a 100". |
| 9.a.2 | Usuario | Corrige los datos. |
| 9.a.3 | — | Vuelve al paso 8. |

*9.b · Las cuentas, la moneda o la categoría no son válidas para el gasto*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 9.b.1 | Sistema | Rechaza el gasto porque la cuenta de origen no es de activo ni de pasivo, la de destino no es de gastos, la moneda no es la de ninguna de las dos cuentas, o una cuenta o la categoría no existe o no pertenece al espacio. |
| 9.b.2 | Sistema | Informa el error sin guardar el gasto. |
| 9.b.3 | — | Vuelve al paso 5. |

**Prototipo de la interfaz de usuario**

![CU-005-001 · Listado de gastos recurrentes](../../imagenes/prototipo/cu-005-001-pantalla.png)

![CU-005-001 · Formulario de un gasto recurrente](../../imagenes/prototipo/cu-005-001-formulario.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Nombre | Texto | Sí | No vacío; hasta 200 caracteres |
| Descripción | Texto | No | Ninguna |
| Cuenta de origen | Selección con búsqueda | Sí | Cuenta de activo o de pasivo del espacio |
| Cuenta de destino | Selección con búsqueda | Sí | Cuenta de gastos del espacio; distinta de la cuenta de origen |
| Monto | Número decimal | Sí | Mayor que cero |
| Moneda | Selección | Sí | La de la cuenta de origen o la de la cuenta de destino |
| Fecha de inicio | Fecha | Sí | Por defecto, el día actual |
| Repetir cada | Número entero | Sí | Mayor o igual a 1 |
| Período | Selección: Días, Semanas, Meses o Años | Sí | Por defecto, Meses |
| Días del mes | Selección múltiple: 1 a 31 o Último día | Sí, si el período es Meses | Al menos un día |
| Mes | Selección | Sí, si el período es Años | Un mes del año |
| Día | Selección: 1 a 31 o Último día | Sí, si el período es Años | Un día del mes |
| Finaliza | Selección: Nunca, En una fecha o Después de varias ocurrencias | Sí | Por defecto, Nunca |
| Fecha de fin | Fecha | Sí, si finaliza en una fecha | No anterior a la fecha de inicio |
| Cantidad de ocurrencias | Número entero | Sí, si finaliza después de varias ocurrencias | Mayor o igual a 1 |
| Tipo de costo | Selección: Fijo o Variable | Sí | Por defecto, Fijo |
| Tolerancia de la estimación (%) | Número decimal | Sí, si el costo es variable | Mayor que 0 y menor o igual a 100 |
| Categoría | Selección con búsqueda | No | Categoría de movimientos del espacio |
| Activo | Interruptor | Sí | Por defecto, activado |

El formulario muestra solo los campos que corresponden a la frecuencia, al fin y al tipo de costo elegidos, limita cada lista de cuentas a los tipos válidos y propone la moneda a partir de las cuentas, de modo que el usuario no pueda elegir combinaciones que el sistema rechazaría. La eliminación pide confirmación porque también borra las ocurrencias, y los usuarios de solo lectura ven los datos sin acciones de edición.
