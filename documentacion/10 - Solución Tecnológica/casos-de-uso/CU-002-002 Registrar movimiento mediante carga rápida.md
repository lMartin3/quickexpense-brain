---
id: "CU-002-002"
nombre: "Registrar movimiento mediante carga rápida"
componente: "002 Movimientos"
core: false
estado: borrador
---

# CU-002-002 Registrar movimiento mediante carga rápida

## Notas internas

- **Corrección de relaciones (14/12/2026, autorizada por el autor):** Se explicita CU-005-004 como extensión condicionada del registro o modificación de un movimiento; no de la confirmación manual de una ocurrencia.

- Formulario simplificado de ingreso, gasto o transferencia entre dos cuentas (`/dashboard/journal/quick`).
- Código (rama `release/0.0.5`):
  - Frontend: `src/app/dashboard/journal/quick/QuickJournal.tsx`. Textos en `messages/es/journal.json` (`quick.*`). Arma un asiento de dos líneas: crédito a la cuenta de origen y débito a la de destino. Si las monedas difieren, pide "Monto recibido (moneda)" y muestra el tipo de cambio resultante (`1 {to} = {rate} {from}`).
  - Cuentas por tipo (`FROM_ACCOUNT_TYPE` / `TO_ACCOUNT_TYPE`): Ingreso = Ingreso → Activo; Transferencia = Activo → Activo; Gasto = Activo → Gasto. Al cambiar de tipo descarta las cuentas que no corresponden.
  - Backend: el mismo endpoint y comando que CU-002-001 (`POST /journal/entries`, `CreateJournalEntryCommand`, `JournalEntryValidator`), así que valen las mismas reglas; con los filtros del formulario, en la práctica solo pueden fallar la cuenta inexistente y la descripción en blanco. Publica `JournalEntryCreated`, que dispara el reconocimiento de gastos recurrentes (CU-005-004).
  - Permiso: `WRITE_DATA`. El frontend muestra "Acceso de solo lectura" a los miembros Solo lectura (`CannotCreate`).
- Observaciones del código para el autor:
  - Las cuentas de **Pasivo** no se ofrecen en ningún tipo: no se puede registrar con la carga rápida un gasto pagado con tarjeta de crédito ni el pago de la tarjeta. ¿Es intencional?
  - La lista filtra solo por tipo, sin excluir cuentas de sistema: como destino de un Gasto aparece "Gastos sin registrar (moneda)" y como origen de un Ingreso aparece "Ingresos sin registrar (moneda)" (cuentas que crea la conciliación). En el formulario completo (CU-002-001) esas cuentas no se ofrecen. ¿Es intencional?
- Propuesta de relación: CU-005-004 podría ser «extend» también de este caso de uso (ver nota en CU-002-001).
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
| Identificación | CU-002-002 |
| Nombre | Registrar movimiento mediante carga rápida |
| Componente | 002 Movimientos |
| Requerimientos | RF-03; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario registre en un solo paso un ingreso, un gasto o una transferencia entre dos cuentas sin tener que armar las líneas de débito y crédito. |
| Descripción | El usuario elige si el movimiento es un ingreso, una transferencia o un gasto, indica el monto, la fecha, una descripción y, opcionalmente, una categoría, y selecciona la cuenta de origen y la de destino. El sistema le ofrece solo las cuentas que corresponden al tipo elegido y arma por él el movimiento de partida doble. Si las dos cuentas tienen monedas distintas, el usuario indica también el monto recibido y el sistema le muestra el tipo de cambio resultante. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario selecciona "Carga rápida" en el libro diario o en el menú "Finanzas". |
| Precondición | El usuario inició sesión, tiene un espacio de trabajo activo con rol Miembro o superior y existen en él las cuentas de origen y destino que va a usar. |
| Poscondición | El movimiento queda registrado con dos líneas (crédito a la cuenta de origen y débito a la de destino), los saldos de ambas cuentas reflejan el cambio y la operación queda en el registro de auditoría. |
| Casos de uso relacionados | Extendido por («extend»): CU-005-004 Reconocer automáticamente el pago de un gasto recurrente, al guardar un movimiento compatible. |
| Puntos de extensión y condiciones | Después del paso 8, si el movimiento paga una ocurrencia pendiente de un gasto recurrente activo, el sistema la confirma automáticamente (CU-005-004). Para movimientos con más de dos cuentas o con cuentas de pasivo se usa el formulario completo (CU-002-001). |
| Reglas de negocio | Un ingreso va de una cuenta de ingreso a una cuenta de activo; una transferencia va de una cuenta de activo a otra; un gasto va de una cuenta de activo a una cuenta de gasto; las cuentas de origen y destino son distintas; el monto es mayor que cero; la descripción es obligatoria y la categoría, opcional; si las cuentas tienen monedas distintas, el monto recibido es obligatorio y mayor que cero, y el cociente entre ambos montos es el tipo de cambio. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Selecciona "Carga rápida". |
| 2 | Sistema | Muestra el formulario con el tipo "Gasto" seleccionado y la fecha y hora actuales. |
| 3 | Usuario | Elige el tipo de movimiento: "Ingreso", "Transferencia" o "Gasto". |
| 4 | Sistema | Ofrece como cuentas de origen y de destino solo las que corresponden al tipo elegido. |
| 5 | Usuario | Ingresa la fecha, el monto, la descripción y la categoría, y elige la cuenta de origen y la cuenta de destino. |
| 6 | Usuario | Selecciona "Guardar". |
| 7 | Sistema | Valida los datos. |
| 8 | Sistema | Registra el movimiento y actualiza los saldos de las dos cuentas. |
| 9 | Sistema | Informa "Movimiento creado" y vuelve al libro diario. |
| 10 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario tiene el rol Solo lectura*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | En lugar del formulario, informa que con acceso de solo lectura no se pueden agregar datos y ofrece "Volver". |
| 1.a.2 | — | Fin del caso de uso. |

*4.a · Las cuentas ya elegidas no corresponden al nuevo tipo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Quita la cuenta de origen o de destino que no corresponde al tipo elegido. |
| 4.a.2 | — | Vuelve al paso 5. |

*5.a · Las cuentas de origen y destino tienen monedas distintas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Cambia el título del monto a "Monto enviado (moneda de origen)" y muestra el campo "Monto recibido (moneda de destino)". |
| 5.a.2 | Usuario | Ingresa el monto recibido en la moneda de la cuenta de destino. |
| 5.a.3 | Sistema | Muestra el tipo de cambio que resulta de los dos montos. |
| 5.a.4 | — | Vuelve al paso 6. |

*6.a · El usuario cancela el registro*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Usuario | Selecciona "Cancelar". |
| 6.a.2 | Sistema | Vuelve al libro diario sin guardar. |
| 6.a.3 | — | Fin del caso de uso. |

*7.a · Faltan datos o hay datos inválidos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | Marca los campos con error y muestra el motivo: "El monto debe ser mayor que 0", "La descripción es obligatoria", "Elige la cuenta de donde sale el dinero", "Elige la cuenta a donde va el dinero" o "La fecha es obligatoria". |
| 7.a.2 | — | Vuelve al paso 5. |

*7.b · La cuenta de origen y la de destino son la misma*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.b.1 | Sistema | Marca la cuenta de destino con el mensaje "Las cuentas de origen y destino deben ser distintas". |
| 7.b.2 | — | Vuelve al paso 5. |

*7.c · Las monedas difieren y falta el monto recibido o no es mayor que cero*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.c.1 | Sistema | Marca el monto recibido con el mensaje "El monto debe ser mayor que 0". |
| 7.c.2 | — | Vuelve al paso 5. |

*8.a · Una de las cuentas elegidas ya no existe*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 8.a.1 | Sistema | No registra el movimiento, informa que la cuenta no se encontró y conserva los datos cargados. |
| 8.a.2 | — | Vuelve al paso 5. |

**Prototipo de la interfaz de usuario**

![CU-002-002 · Carga rápida de un gasto](../../imagenes/prototipo/cu-002-002-pantalla.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Tipo | Selección (Ingreso, Transferencia, Gasto) | Sí | Por defecto, Gasto |
| Fecha | Fecha y hora | Sí | Por defecto, la fecha y hora actuales |
| Monto (o Monto enviado) | Número decimal | Sí | Mayor que cero |
| Descripción | Texto | Sí | No vacía |
| Categoría | Lista con búsqueda | No | Una categoría de movimientos del espacio de trabajo |
| Cuenta de origen | Lista con búsqueda | Sí | Ingreso: cuenta de ingreso; Transferencia y Gasto: cuenta de activo |
| Cuenta de destino | Lista con búsqueda | Sí | Ingreso y Transferencia: cuenta de activo; Gasto: cuenta de gasto; distinta de la de origen |
| Monto recibido | Número decimal | Solo si las monedas difieren | Mayor que cero, en la moneda de la cuenta de destino |

El tipo de movimiento se elige con botones con íconos y limita las cuentas que se pueden elegir, sin que el usuario tenga que indicar débitos y créditos; los títulos de los montos indican la moneda de cada cuenta y el tipo de cambio se calcula y se muestra al instante.
