---
id: "CU-002-001"
nombre: "Registrar movimiento desde la aplicación web"
componente: "002 Movimientos"
core: false
estado: borrador
---

# CU-002-001 Registrar movimiento desde la aplicación web

## Notas internas

- **Corrección de relaciones (14/12/2026, autorizada por el autor):** Se explicita CU-005-004 como extensión condicionada del registro o modificación de un movimiento; no de la confirmación manual de una ocurrencia.

- Fue el caso de uso core 3 hasta el 14/12/2026; dejó de ser core. Formulario completo de asiento por partida doble (`/dashboard/journal/edit`).
- Código (rama `release/0.0.5`):
  - Backend: `JournalController` / `JournalControllerDoc` (`POST /journal/entries`). `CreateJournalEntryCommand` + `CreateJournalEntryHandler` (`expense/application/journal/`), validado por `JournalEntryValidator`. Publica `JournalEntryCreated`.
  - Permiso: `WorkspaceCommand` (`WRITE_DATA`: Miembro, Administrador y dueño).
  - Validaciones del dominio: `JournalEntry` (al menos 2 líneas), `Posting` (monto > 0), `Description` (no en blanco), `JournalEntryValidator`: misma cuenta repetida (`DuplicateAccountException`), cuenta inexistente (`AccountNotFoundException`, 404), cuenta de otro espacio de trabajo (403), más de 2 líneas con monedas distintas, débitos distintos de créditos en una sola moneda, débito a cuenta de ingreso, crédito a cuenta de gasto. Todas son `DomainException` (400) salvo las indicadas.
  - Con dos monedas no se exige que los montos coincidan: el cociente entre ambos es el tipo de cambio implícito.
  - Frontend: `src/app/dashboard/journal/edit/EditJournal.tsx` (misma pantalla para alta y edición; la edición es CU-002-004). Textos en `messages/es/journal.json` (la interfaz dice "asiento"; cada línea se llama "movimiento" en la interfaz: "Agregar movimiento", "Quitar movimiento").
  - Cuentas ofrecidas: `isVisibleAccount` (sin cuentas de sistema ni de patrimonio), salvo las que ya están en el asiento.
- Relación corregida con autorización del autor: CU-005-004 extiende los pasos de guardado de movimientos compatibles de CU-002-001, CU-002-002 y CU-002-004; el suscriptor real es `MatchRecurringExpenseOnJournalEntrySaved`.
- Duda para el autor: el formulario no limita la cantidad de líneas ni el largo de la descripción; el backend tampoco tiene un máximo de descripción en el dominio.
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
| Identificación | CU-002-001 |
| Nombre | Registrar movimiento desde la aplicación web |
| Componente | 002 Movimientos |
| Requerimientos | RF-03; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario registre cualquier movimiento de dinero entre sus cuentas por partida doble, con todas sus líneas, y que los saldos de las cuentas queden actualizados. |
| Descripción | El usuario registra un movimiento completo indicando la fecha, una descripción, una categoría opcional y las líneas que lo componen: en cada línea elige la cuenta, el monto y si es débito o crédito. Mientras carga, ve los totales de débitos y créditos para comprobar que el movimiento está balanceado. Este formulario permite registrar operaciones con más de dos cuentas o entre cuentas de distinta moneda, que la carga rápida (CU-002-002) no cubre. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario selecciona "Nuevo movimiento" en el libro diario o en el menú "Finanzas". |
| Precondición | El usuario inició sesión, tiene un espacio de trabajo activo con rol Miembro o superior y existen en él las cuentas que va a usar. |
| Poscondición | El movimiento queda registrado con sus líneas, los saldos de las cuentas involucradas reflejan el cambio y la operación queda en el registro de auditoría. |
| Casos de uso relacionados | Extendido por («extend»): CU-005-004 Reconocer automáticamente el pago de un gasto recurrente, al guardar un movimiento compatible. |
| Puntos de extensión y condiciones | Después del paso 7, si el movimiento paga una ocurrencia pendiente de un gasto recurrente activo (mueve dinero entre las cuentas de ese gasto y su fecha corresponde a una ocurrencia sin pagar), el sistema la confirma automáticamente (CU-005-004). |
| Reglas de negocio | El movimiento tiene una descripción y al menos dos líneas; cada línea tiene una cuenta del espacio de trabajo y un monto mayor que cero; una cuenta no puede aparecer en más de una línea; si todas las cuentas tienen la misma moneda, la suma de los débitos es igual a la suma de los créditos; si las cuentas tienen monedas distintas, el movimiento tiene exactamente dos líneas y los montos expresan el tipo de cambio; una cuenta de ingreso solo admite créditos y una cuenta de gasto solo admite débitos; la categoría es opcional. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Selecciona "Nuevo movimiento". |
| 2 | Sistema | Muestra el formulario con la fecha y hora actuales y sin líneas cargadas. |
| 3 | Usuario | Indica la fecha, la categoría y la descripción del movimiento. |
| 4 | Usuario | Selecciona "Agregar línea" y, en cada línea, elige la cuenta, ingresa el monto y elige "Débito" o "Crédito". |
| 5 | Sistema | Muestra los totales de débitos y créditos a medida que se cargan las líneas. |
| 6 | Usuario | Selecciona "Guardar". |
| 7 | Sistema | Registra el movimiento y actualiza los saldos de las cuentas. |
| 8 | Sistema | Informa "Movimiento creado" y vuelve al libro diario. |
| 9 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario tiene el rol Solo lectura*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | En lugar del formulario, informa que con acceso de solo lectura no se pueden agregar datos y ofrece "Volver". |
| 1.a.2 | — | Fin del caso de uso. |

*4.a · El usuario quita una línea*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Usuario | Selecciona "Quitar línea" en una línea. |
| 4.a.2 | Sistema | Quita la línea y recalcula los totales. |
| 4.a.3 | — | Vuelve al paso 4. |

*5.a · Las cuentas elegidas tienen monedas distintas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Muestra el aviso "Estás trabajando con un movimiento en varias monedas". |
| 5.a.2 | — | Vuelve al paso 4. |

*6.a · Faltan datos o hay datos inválidos en el formulario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Marca los campos con error y muestra el motivo: "La fecha es obligatoria", "La descripción es obligatoria", "La cuenta es obligatoria" o "El monto debe ser mayor que 0". |
| 6.a.2 | — | Vuelve al paso 3. |

*6.b · El usuario cancela el registro*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.b.1 | Usuario | Selecciona "Cancelar". |
| 6.b.2 | Sistema | Vuelve al libro diario sin guardar. |
| 6.b.3 | — | Fin del caso de uso. |

*7.a · El movimiento tiene menos de dos líneas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | No registra el movimiento e informa que debe tener al menos dos líneas, conservando los datos cargados. |
| 7.a.2 | — | Vuelve al paso 4. |

*7.b · En una sola moneda, los débitos no suman lo mismo que los créditos*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.b.1 | Sistema | No registra el movimiento e informa que el movimiento no está balanceado, conservando los datos cargados. |
| 7.b.2 | — | Vuelve al paso 4. |

*7.c · Con monedas distintas, el movimiento tiene más de dos líneas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.c.1 | Sistema | No registra el movimiento e informa que un movimiento en varias monedas solo puede tener dos líneas. |
| 7.c.2 | — | Vuelve al paso 4. |

*7.d · Una cuenta aparece en más de una línea*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.d.1 | Sistema | No registra el movimiento e informa que no se puede usar la misma cuenta más de una vez. |
| 7.d.2 | — | Vuelve al paso 4. |

*7.e · Se debita una cuenta de ingreso o se acredita una cuenta de gasto*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.e.1 | Sistema | No registra el movimiento e informa qué tipo de línea no admite la cuenta. |
| 7.e.2 | — | Vuelve al paso 4. |

*7.f · Una de las cuentas elegidas ya no existe*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.f.1 | Sistema | No registra el movimiento e informa que la cuenta no se encontró. |
| 7.f.2 | — | Vuelve al paso 4. |

**Prototipo de la interfaz de usuario**

![CU-002-001 · Movimiento nuevo con tres líneas](../../imagenes/prototipo/cu-002-001-pantalla.png)

![CU-002-001 · Error por un movimiento que no balancea](../../imagenes/prototipo/cu-002-001-error.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Fecha | Fecha y hora | Sí | Por defecto, la fecha y hora actuales |
| Categoría | Lista con búsqueda | No | Una categoría de movimientos del espacio de trabajo |
| Descripción | Texto | Sí | No vacía |
| Cuenta (por línea) | Lista con búsqueda | Sí | Una cuenta del espacio de trabajo, sin repetir en otra línea |
| Monto (por línea) | Número decimal | Sí | Mayor que cero |
| Tipo (por línea) | Selección (Débito, Crédito) | Sí | Una cuenta de ingreso solo admite crédito y una de gasto solo débito |
| Líneas | Lista de líneas | Sí | Al menos dos; en una moneda, débitos iguales a créditos; en dos monedas, exactamente dos líneas |

Las cuentas se muestran con su moneda entre paréntesis y se eligen con búsqueda, los totales de débitos y créditos se actualizan mientras se escribe y un aviso advierte cuando el movimiento mezcla monedas; las cuentas creadas por el sistema (saldos iniciales, gastos e ingresos sin registrar) no se ofrecen en la lista.
