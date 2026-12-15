---
id: "CU-005-003"
nombre: "Generar ocurrencias pendientes de gastos recurrentes"
componente: "005 Gastos recurrentes"
core: false
estado: borrador
---

# CU-005-003 Generar ocurrencias pendientes de gastos recurrentes

## Notas internas

- Relacionado con el caso de uso core 3. Lo dispara un proceso programado (actor: Tiempo).
- Relevado contra el código el 14/12/2026 (rama `release/0.0.5`).
- Proceso programado: `RecurringExpenseMaterializationJob` (`web/.../service/recurring/`), `@Scheduled` con retardo inicial de 30 s (`quickexpense.recurring-expenses.materialization-initial-delay`) y luego cada 1 h (`materialization-interval`), con ShedLock para que corra en un solo nodo. Despacha `MaterializeDueRecurringExpensesCommand` como sistema (`RequiredAccess.SystemOnly`).
- `RecurringExpenseMaterializer.materializeAllDue`: por cada gasto activo (`findAllActiveIds`), en su propia transacción, crea las ocurrencias PENDING con fecha entre la marca `materializedUntil` (o `materializeFrom`) y hoy + `leadDays` en la zona horaria del espacio; si falla uno, registra el error y sigue con los demás. Las ocurrencias futuras no se guardan, se calculan del calendario (`RecurrenceSchedule`).
- Notificación: `notifyDue` publica `RecurringExpenseInstancesDue` (una por gasto, con todas las fechas) solo para los espacios cuya `NotificationSendWindow` está abierta (desde `quickexpense.notifications.send-hour`, por defecto 9, hasta la medianoche, en la zona horaria del espacio). `claimNotifications` toma cada ocurrencia una sola vez y descarta las que ya no están PENDING; también se descartan las de gastos desactivados. El suscriptor `NotifyRecurringExpensesDue` notifica a todos los miembros (incluidos los de solo lectura y el dueño) con `NotificationType.RECURRING_EXPENSE_DUE`, categoría `RECURRING_EXPENSES` (canales por defecto PUSH y TELEGRAM; siempre se guarda en la bandeja). Enlace: `/dashboard/recurring-expenses/view?id=...`.
- Las ocurrencias que crea `reconcile` al crear o editar un gasto con fecha anterior a hoy (historial) no se notifican; las de hoy en adelante sí (`saveMissing(..., notify = true)`).
- Entrega: `NotificationService` (push a cada navegador suscripto, Telegram si el usuario lo vinculó, email si el correo está verificado). Textos en `web/src/main/resources/i18n/notifications/messages_es.properties` y `messages/es/notifications.json` del frontend.
- Duda para el autor: las notificaciones push del navegador usan el servicio push del navegador (Web Push). No figura en la lista de actores externos; ¿se agrega como actor secundario o se deja como canal del Sistema?
- Propuesta (no agregada): relación con CU-008-001 Consultar notificaciones (donde el usuario ve la notificación) y con CU-008-002 Configurar preferencias de notificación (canales de la categoría "Gastos recurrentes").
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
| Identificación | CU-005-003 |
| Nombre | Generar ocurrencias pendientes de gastos recurrentes |
| Componente | 005 Gastos recurrentes |
| Requerimientos | RF-13; RNF-16; RNF transversales (ver 10.4.3) |
| Objetivo | Que cada pago de un gasto recurrente quede registrado como ocurrencia pendiente cuando vence, y que los miembros del espacio sepan qué pagos vencen. |
| Descripción | Sin que el usuario tenga que hacer nada, el sistema revisa periódicamente los gastos recurrentes activos y, cuando llega la fecha de un pago (o los días de anticipación configurados antes de ella), crea la ocurrencia pendiente correspondiente. Así el usuario encuentra en el detalle de cada gasto los pagos que tiene que hacer y puede confirmarlos u omitirlos. Además, a una hora razonable del día, cada miembro del espacio recibe una notificación con los pagos que vencen, en la aplicación y por los canales que eligió. |
| Actores primarios | Tiempo |
| Actores secundarios | Usuario (miembros del espacio que reciben la notificación); Telegram; Servidor de correo |
| Evento disparador | Se cumple el intervalo del proceso programado: al iniciar el sistema y luego cada hora. |
| Precondición | Existe al menos un gasto recurrente activo en algún espacio de trabajo. |
| Poscondición | Cada gasto recurrente activo tiene registradas como pendientes las ocurrencias que vencieron hasta el día actual más sus días de anticipación, y los miembros de su espacio recibieron una única notificación por cada ocurrencia nueva que sigue pendiente. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Las ocurrencias que genera este proceso son las que el usuario confirma u omite en CU-005-002, o que el sistema confirma en CU-005-004. Al crear o editar un gasto (CU-005-001) el sistema genera en el momento las ocurrencias que ya vencen; este proceso genera las que vencen después. |
| Reglas de negocio | Solo generan ocurrencias los gastos recurrentes activos; una ocurrencia se genera cuando su fecha estimada es igual o anterior al día actual más los días de anticipación del gasto, en la zona horaria del espacio; no se generan ocurrencias anteriores al inicio del seguimiento del gasto (su creación, su reactivación o, si se pidió, su fecha de inicio); se respeta el fin de la recurrencia, por fecha o por cantidad de ocurrencias; cada fecha genera una sola ocurrencia; las ocurrencias futuras no se guardan, se calculan a partir del calendario; cada ocurrencia se notifica una sola vez, agrupada por gasto, a todos los miembros del espacio, incluidos los de solo lectura; las notificaciones se envían desde la hora de envío de notificaciones (9 h por defecto) hasta la medianoche, en la zona horaria del espacio; no se notifican las ocurrencias que se confirmaron u omitieron antes del envío, las de gastos pausados en el ínterin ni las de fechas pasadas agregadas al crear o editar un gasto; la falla de un gasto no detiene el procesamiento de los demás. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Tiempo | Se cumple el intervalo de ejecución del proceso programado. |
| 2 | Sistema | Recorre los gastos recurrentes activos de todos los espacios de trabajo. |
| 3 | Sistema | Calcula, para cada gasto, las fechas de su calendario que vencieron desde la última generación hasta el día actual más sus días de anticipación, en la zona horaria del espacio. |
| 4 | Sistema | Registra una ocurrencia en estado Pendiente por cada fecha nueva. |
| 5 | Sistema | Verifica que en la zona horaria del espacio ya sea la hora de envío de notificaciones. |
| 6 | Sistema | Notifica a cada miembro del espacio, en una sola notificación por gasto recurrente, los pagos que vencen, y la guarda en su bandeja de notificaciones. |
| 7 | Telegram | Entrega el mensaje del bot a los miembros que vincularon su cuenta y eligieron ese canal. |
| 8 | Servidor de correo | Entrega el email a los miembros que eligieron ese canal y tienen el correo verificado. |
| 9 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El sistema estuvo fuera de servicio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Al reiniciarse, ejecuta el proceso a los pocos segundos y genera todas las ocurrencias que vencieron mientras estuvo detenido. |
| 1.a.2 | — | Vuelve al paso 2. |

*3.a · Un gasto no tiene fechas nuevas vencidas o su recurrencia ya finalizó*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | No registra ocurrencias para ese gasto y continúa con el siguiente. |
| 3.a.2 | — | Vuelve al paso 3. |

*4.a · Falla el procesamiento de un gasto*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Descarta los cambios de ese gasto, registra el error y continúa con los demás. |
| 4.a.2 | Sistema | Reintenta el gasto en la siguiente ejecución. |
| 4.a.3 | — | Vuelve al paso 3. |

*5.a · Todavía no es la hora de envío de notificaciones en el espacio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Guarda la notificación como pendiente y no la envía. |
| 5.a.2 | — | Vuelve al paso 1; se envía en la primera ejecución posterior a esa hora. |

*6.a · La ocurrencia se confirmó u omitió antes del envío*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | No notifica esa ocurrencia, porque ya no hay un pago pendiente. |
| 6.a.2 | — | Fin del caso de uso. |

*6.b · El gasto se pausó antes del envío*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.b.1 | Sistema | Descarta la notificación de las ocurrencias de ese gasto. |
| 6.b.2 | — | Fin del caso de uso. |

*7.a · El miembro no vinculó Telegram, no tiene el correo verificado o no eligió esos canales*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | Entrega la notificación solo en la bandeja de notificaciones y por los demás canales que el miembro tenga disponibles. |
| 7.a.2 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-005-003 · Ocurrencia pendiente generada](../../imagenes/prototipo/cu-005-003-pantalla.png)

El proceso no tiene pantalla propia. Cada miembro recibe una notificación con el título "Vence" seguido del nombre del gasto y, como cuerpo, el monto y la fecha de vencimiento con el nombre del espacio (ejemplo ilustrativo: "Vence Alquiler" y "ARS 350.000,00 vence el 10 de enero de 2027, en Casa."); si vencen varios pagos del mismo gasto, el cuerpo indica cuántos son y la fecha del último. La notificación aparece en la bandeja de la aplicación y, según los canales elegidos para la categoría "Gastos recurrentes", como notificación push, mensaje del bot de Telegram o email; al abrirla se muestra el detalle del gasto recurrente.

Los pagos de un mismo gasto se agrupan en una sola notificación para no saturar al usuario, y el envío espera a la hora configurada en la zona horaria del espacio para no notificar durante la noche.
