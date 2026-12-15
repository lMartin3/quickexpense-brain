---
id: "CU-005-004"
nombre: "Reconocer automáticamente el pago de un gasto recurrente"
componente: "005 Gastos recurrentes"
core: false
estado: borrador
---

# CU-005-004 Reconocer automáticamente el pago de un gasto recurrente

## Notas internas

- **Corrección de relaciones (14/12/2026, autorizada por el autor):** El disparador real es el guardado de un asiento. Se sustituye el «extend» de CU-005-002 por extensiones condicionadas de los casos que crean o modifican movimientos; la confirmación manual no participa.

- El registro o modificación de movimientos por web, carga rápida, chatbot o conciliación dispara el reconocimiento automático.
- Relevado contra el código el 14/12/2026 (rama `release/0.0.5`). No existe `openspec/specs/` en esta rama: las reglas salen del código.
- Disparo: `CreateJournalEntryHandler` publica `JournalEntryCreated` y `UpdateJournalEntryHandler` publica `JournalEntryUpdated` (ambos `JournalEntrySaved`). El suscriptor `MatchRecurringExpenseOnJournalEntrySaved` despacha `MatchRecurringExpenseCommand` (`WorkspaceCommand`, en el contexto del usuario). `CreateJournalEntryCommand` lo usan `JournalController` (web y carga rápida), `WriteAiToolAdapter` (chatbot) y `ReconciliationService` (conciliación). También lo publica `CreateAccountHandler` para el movimiento de saldo inicial, que nunca empareja porque no debita una cuenta de gastos.
- `SimpleEventBus`: la entrega se difiere hasta que termina correctamente el comando que publicó el evento. Si el comando participa en una transacción exterior (chat o conciliación), esa transacción todavía puede revertirse. El bus registra los errores de suscriptores sin propagarlos como fallo del comando original.
- Reglas en `MatchRecurringExpenseHandler`, `RecurringExpensePaymentReader.followsRules`/`amountPaid` y `RecurringExpense.matchesAmount`/`occurrencesPayableOn`:
  - Candidatos: gastos activos del espacio cuya cuenta de origen está entre las acreditadas y la de destino entre las debitadas (`findActiveIdsByAccounts`), bloqueados en orden fijo.
  - Reglas: crédito a la cuenta de origen, débito a la de destino, misma categoría si ambos la tienen, monto en la moneda del gasto exacto (FIXED) o dentro de ±% (VARIABLE: `|pagado − monto| × 100 <= monto × %`).
  - Ventana (`MAX_DAYS_LATE = 30`, `MAX_DAYS_EARLY = 5`): la última ocurrencia en o antes de la fecha, hasta 30 días de atraso, y las siguientes hasta `max(leadDays, min(5, (días entre ocurrencias − 1) / 2))` días antes.
  - Toma la ocurrencia más cercana a la fecha que esté PENDING o que todavía no exista (si su fecha no es anterior a `materializeFrom`, la crea al confirmarla).
  - Desempate (`BEST_FIRST`): la descripción del movimiento contiene el nombre del gasto (sin mayúsculas ni acentos) → misma categoría → menos días de diferencia → menor diferencia relativa de monto. Si los dos mejores empatan, no confirma.
  - Si el movimiento ya paga una ocurrencia, no hace nada. Al editar un movimiento, `RecurringExpensePayments.sync` corre antes: si la edición desconfirmó la ocurrencia, el reconocimiento vuelve a buscar una.
- Asistente de IA: la descripción de `createJournalEntry` y `updateJournalEntry` en `WriteAiToolAdapter` advierte que la ocurrencia se confirma sola.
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
| Identificación | CU-005-004 |
| Nombre | Reconocer automáticamente el pago de un gasto recurrente |
| Componente | 005 Gastos recurrentes |
| Requerimientos | RF-14; RNF transversales (ver 10.4.3) |
| Objetivo | Que el pago de un gasto recurrente quede confirmado y vinculado con su movimiento en cuanto el usuario lo registra, sin que tenga que confirmarlo a mano. |
| Descripción | Cuando el usuario registra un pago, ya sea desde la aplicación web, la carga rápida, el chatbot o una conciliación, el sistema revisa si ese movimiento corresponde a alguno de sus gastos recurrentes: si sale de la cuenta de origen y llega a la cuenta de destino del gasto, con el monto esperado y cerca de la fecha de una ocurrencia sin pagar. Si encuentra un único gasto que encaja mejor que los demás, confirma esa ocurrencia con el monto y la fecha reales del movimiento. Ante la duda no confirma nada, y el usuario puede hacerlo a mano. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario registra o modifica un movimiento en el espacio de trabajo activo. |
| Precondición | El usuario inició sesión y es miembro del espacio de trabajo activo con rol Miembro o superior. El movimiento se guardó correctamente y existe al menos un gasto recurrente activo en el espacio. |
| Poscondición | Si el movimiento paga una ocurrencia, esta queda confirmada, con el monto y la fecha reales del movimiento y vinculada con él, y la operación queda en el registro de auditoría; si no, el movimiento queda guardado sin vínculo. |
| Casos de uso relacionados | «extend»: CU-002-001, CU-002-002, CU-002-004, CU-003-001 y CU-009-001, en sus pasos de registro o modificación de movimientos. CU-005-002 ofrece la confirmación manual, como objetivo separado. |
| Puntos de extensión y condiciones | Punto de extensión "Reconocimiento de pago al guardar movimiento": después de guardar un movimiento nuevo o editado en los casos relacionados, se busca un gasto recurrente activo compatible y se confirma una ocurrencia solo si existe un único mejor candidato. En CU-002-004 solo se aplica a la modificación, no a la eliminación. En CU-009-001 se activa al crear o modificar movimientos durante la aplicación de la conciliación; CU-009-002 vuelve a ese mismo flujo. No extiende la confirmación manual de CU-005-002. |
| Reglas de negocio | Solo participan los gastos recurrentes activos del espacio cuya cuenta de origen recibe un crédito y cuya cuenta de destino recibe un débito en el movimiento; si el gasto y el movimiento tienen categoría, debe ser la misma; el monto se toma en la moneda del gasto (lo que llega a la cuenta de destino o, si esta usa otra moneda, lo que sale de la cuenta de origen) y debe ser igual al monto del gasto si el costo es fijo, o estar dentro del porcentaje de tolerancia si es variable; la ocurrencia que puede pagarse es la última vencida, con hasta 30 días de atraso, o una próxima, con tantos días de anticipación como tenga el gasto o hasta 5 días antes si el movimiento está más cerca de ella que de la anterior; se elige la ocurrencia pendiente más cercana a la fecha del movimiento, y si todavía no se generó se crea al confirmarla, salvo que sea anterior al inicio del seguimiento del gasto; entre varios gastos candidatos gana, en este orden, el que el movimiento nombra en su descripción (sin distinguir mayúsculas ni acentos), el de la misma categoría, el de la ocurrencia más cercana en fecha y el de monto más parecido; si los mejores candidatos empatan no se confirma ninguno; un movimiento paga como máximo una ocurrencia; la fecha del pago es la del movimiento en la zona horaria del espacio; una falla del reconocimiento no impide guardar el movimiento. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Registra o modifica un movimiento desde la aplicación web, la carga rápida, el chatbot o una conciliación. |
| 2 | Sistema | Guarda el movimiento. |
| 3 | Sistema | Busca los gastos recurrentes activos cuyas cuentas de origen y destino participan en el movimiento y cuyas reglas de categoría y monto cumple. |
| 4 | Sistema | Identifica, para cada gasto encontrado, la ocurrencia sin pagar más cercana a la fecha del movimiento dentro de la ventana permitida. |
| 5 | Sistema | Elige el mejor candidato según la mención en la descripción, la categoría, la cercanía de la fecha y la del monto. |
| 6 | Sistema | Confirma la ocurrencia elegida con el monto y la fecha reales del movimiento y la vincula con él. |
| 7 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario modifica un movimiento que ya paga una ocurrencia*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Actualiza el monto y la fecha reales de la ocurrencia, o la vuelve a pendiente si el movimiento dejó de pagarla, según las reglas de CU-005-002. |
| 1.a.2 | Sistema | Si la ocurrencia sigue confirmada, no busca otra. |
| 1.a.3 | — | Fin del caso de uso; si la ocurrencia volvió a pendiente, vuelve al paso 3. |

*3.a · El movimiento ya paga una ocurrencia*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | No modifica ninguna ocurrencia. |
| 3.a.2 | — | Fin del caso de uso. |

*3.b · Ningún gasto recurrente activo cumple las reglas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Sistema | Deja el movimiento guardado sin vincularlo con ninguna ocurrencia. |
| 3.b.2 | — | Fin del caso de uso. |

*4.a · No hay una ocurrencia sin pagar dentro de la ventana*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Descarta el gasto, porque las ocurrencias cercanas a la fecha ya están confirmadas u omitidas, o son anteriores al inicio del seguimiento. |
| 4.a.2 | — | Vuelve al paso 5 con los gastos restantes; si no queda ninguno, fin del caso de uso. |

*4.b · La ocurrencia todavía no se generó*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Sistema | Toma la fecha de la ocurrencia del calendario del gasto y la crea al confirmarla. |
| 4.b.2 | — | Vuelve al paso 5. |

*5.a · Los mejores candidatos empatan*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | No confirma ninguna ocurrencia y deja el movimiento sin vincular. |
| 5.a.2 | Usuario | Puede confirmar la ocurrencia correcta a mano (CU-005-002). |
| 5.a.3 | — | Fin del caso de uso. |

*6.a · Falla el reconocimiento*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Registra el error sin deshacer el movimiento, que ya quedó guardado. |
| 6.a.2 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-005-004 · Ocurrencia confirmada automáticamente por un movimiento](../../imagenes/prototipo/cu-005-004-pantalla.png)

El caso de uso no tiene pantalla propia: el resultado se ve en la tabla "Ocurrencias" del detalle del gasto recurrente, donde la ocurrencia aparece con el estado Confirmada, su monto real, su fecha real y el enlace "Ver movimiento".

El reconocimiento ahorra al usuario confirmar a mano cada pago que ya registró y, ante la duda, no confirma nada, para no vincular un pago con la ocurrencia equivocada.
