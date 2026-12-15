---
id: "CU-009-003"
nombre: "Recordar conciliación de cuenta"
componente: "009 Conciliación"
core: false
estado: borrador
---

# CU-009-003 Recordar conciliación de cuenta

## Notas internas

- Antes CU-009-002 (reorganización del 14/12/2026).
- Caso de uso separado de CU-009-001 (decisión del autor, 14/12/2026). El nombre es propuesta.
- Implementado en `release/0.0.5` (backend `d2a4cce`, frontend `30e974b`), todavía no integrado en `master`.
- Según el código: cada cuenta de activo o pasivo puede recordar a todos los miembros del espacio que la concilien cuando pasa una cantidad de días sin conciliar, y repetir el aviso cada esa misma cantidad de días mientras siga sin conciliar. Está desactivado por defecto y se configura desde la página de la cuenta. El aviso sale a la hora de envío de notificaciones en la zona horaria del espacio, por la categoría "Recordatorios de conciliación". Al aplicar una conciliación (CU-009-001) los recordatorios se marcan como leídos y la cuenta de días se reinicia. Verificado contra el código el 14/12/2026: correcto. Aclaraciones: "todos los miembros" incluye al dueño y a los de solo lectura; el intervalo va de 1 a 365 días y se sugiere 30; si la cuenta nunca se concilió, los días se cuentan desde que se activó el recordatorio (y desde la última reactivación, si se desactivó y se volvió a activar).
- Tiene dos partes: el usuario configura el recordatorio y el Tiempo (proceso programado) lo envía. ¿Se separan en dos casos de uso, como CU-005-001 y CU-005-003? Opinión en el reporte del 14/12/2026 (no se separó).
- Código:
  - Dominio: `expense/.../domain/entity/reconciliation/ReconciliationReminder.kt` (`INTERVAL_DAYS = 1..365`, `DEFAULT_INTERVAL_DAYS = 30`, `ACCOUNT_TYPES = ASSET, LIABILITY`, `nextReminderOn`: intervalo desde la última conciliación o desde `enabledOn`, o desde el último recordatorio si ya se envió uno desde entonces).
  - Aplicación: `expense/.../application/reconciliation/ReconciliationReminders.kt` (`SetReconciliationReminderCommand`, `WorkspaceCommand` → rol Miembro o superior, auditado sobre la cuenta; `GetReconciliationReminderQuery`; `SendDueReconciliationRemindersCommand`, `SystemOnly`; `ReconciliationReminderSender`: registra el día del envío en su propia transacción antes de publicar `ReconciliationReminderDue`, así sale una sola vez aunque varias ejecuciones lo vean; un error en una cuenta no frena las demás). Ventana de envío: `NotificationSendWindow.kt` (desde `sendHour` hasta medianoche, en la zona horaria del espacio).
  - Proceso programado: `web/.../service/reconciliation/ReconciliationReminderJob.kt` (`@Scheduled`, a los 40 s del arranque y después cada 1 h; ShedLock para un solo nodo). Hora de envío: `quickexpense.notifications.send-hour`, por defecto 9 (`NOTIFICATION_SEND_HOUR`).
  - Notificación: `NotifyReconciliationDue` (`NotificationSubscribers.kt`), tipo `RECONCILIATION_DUE`, categoría `RECONCILIATION_REMINDERS` (por defecto push y Telegram), enlace `/dashboard/reconciliations?accountId=...`. Al aplicar una conciliación, `MarkReconciliationRemindersRead` los marca leídos para todos.
  - Endpoints: `GET /accounts/{id}/reconciliation-reminder`, `PUT /accounts/{id}/reconciliation-reminder` (`AccountControllerDoc.kt`).
  - Chatbot: `setAccountReconciliationReminder` (`WriteAiToolAdapter.kt`) y `getAccountReconciliationReminder` (`ReadAiToolAdapter.kt`).
  - Frontend: `src/app/dashboard/accounts/edit/ReconciliationReminderCard.tsx` (tarjeta "Recordatorios de conciliación" en "Editar cuenta", solo para cuentas de activo y pasivo), `src/hooks/useReconciliationReminder.ts`. Textos en `messages/es/accounts.json` (`reminder`).
- Duda: el título del recordatorio no es el mismo en la web ("Hora de conciliar {account}", `messages/es/notifications.json`) que en push, Telegram y email ("Recordatorio: reconciliar {account}", `messages_es.properties`), y solo la web dice cuántos días pasaron. ¿Se unifica? En la ficha se usa el texto de la web.
- Duda: el texto de validación del intervalo en la web usa voseo ("Elegí entre {min} y {max} días.") mientras el resto de la interfaz usa tuteo. En la ficha se parafrasea.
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
| Identificación | CU-009-003 |
| Nombre | Recordar conciliación de cuenta |
| Componente | 009 Conciliación |
| Requerimientos | RF-21; RNF-16; RNF transversales (ver 10.4.3) |
| Objetivo | Que los miembros de un espacio de trabajo reciban un aviso cuando una cuenta pasa demasiados días sin conciliarse, para que sus saldos no se alejen de la realidad. |
| Descripción | Como usuario, quiero que QuickExpense me recuerde conciliar una cuenta (por ejemplo, la billetera o la tarjeta) cuando pasa una cantidad de días que elijo sin hacerlo, y que me lo vuelva a recordar cada tantos días mientras no la concilie. El recordatorio llega a todos los miembros del espacio por la campana y por los canales que cada uno eligió, y deja de insistir cuando alguien concilia la cuenta. |
| Actores primarios | Usuario (configura el recordatorio); Tiempo (dispara el envío) |
| Actores secundarios | Telegram; Servidor de correo; Servicio de push del navegador |
| Evento disparador | El usuario abre la tarjeta "Recordatorios de conciliación" de una cuenta; para el envío, el proceso programado que revisa cada hora los recordatorios pendientes. |
| Precondición | Para configurar: el usuario es miembro del espacio de trabajo activo con rol Miembro o superior y la cuenta es de activo o de pasivo. Para enviar: la cuenta tiene el recordatorio activado. |
| Poscondición | El recordatorio queda activado o desactivado con su intervalo; cuando corresponde, cada miembro del espacio tiene la notificación en su bandeja y la recibe por los canales que eligió, y queda registrado el día del envío para no repetirlo antes del siguiente intervalo. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Aplicar una conciliación de la cuenta (CU-009-001 o CU-009-002) da por leídos sus recordatorios para todos los miembros y vuelve a contar los días desde ese momento. La notificación se consulta en CU-008-001 y sus canales se eligen en CU-008-002, en la categoría "Recordatorios de conciliación" (por defecto, push y Telegram). |
| Reglas de negocio | Solo las cuentas de activo y de pasivo pueden tener recordatorio; está desactivado por defecto; el intervalo es un número entero de 1 a 365 días y se sugiere 30; los días se cuentan desde la última conciliación aplicada o, si la cuenta nunca se concilió, desde que se activó el recordatorio; el recordatorio se repite cada intervalo mientras la cuenta siga sin conciliarse; se envía a todos los miembros del espacio, incluidos el dueño y los de solo lectura; sale a partir de la hora de envío de notificaciones (por defecto, las 9) en la zona horaria del espacio de trabajo, y lo que vence antes espera hasta esa hora; cada recordatorio se envía una sola vez, aunque el servidor haya estado detenido; aplicar una conciliación marca como leídos los recordatorios de la cuenta para todos y reinicia la cuenta de días. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Abre la página "Editar cuenta" de una cuenta de activo o de pasivo. |
| 2 | Sistema | Muestra la tarjeta "Recordatorios de conciliación" con el estado del recordatorio, el intervalo (30 días si nunca se configuró) y la fecha de la última conciliación. |
| 3 | Usuario | Marca "Recordar cuando no se concilie en", ingresa la cantidad de días y presiona "Guardar recordatorio". |
| 4 | Sistema | Guarda el recordatorio, informa "Recordatorios de conciliación activados" y muestra la fecha del próximo recordatorio. |
| 5 | Tiempo | Inicia la revisión periódica de recordatorios pendientes. |
| 6 | Sistema | Detecta que la cuenta cumplió el intervalo sin conciliarse y que en el espacio de trabajo ya pasó la hora de envío de notificaciones. |
| 7 | Sistema | Registra el envío y notifica a todos los miembros del espacio "Hora de conciliar" la cuenta, indicando desde cuándo no se concilia, por la bandeja de notificaciones y por los canales que cada uno eligió. |
| 8 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario tiene rol de solo lectura*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Muestra la tarjeta con el estado y las fechas, pero con los controles deshabilitados y sin el botón "Guardar recordatorio". |
| 1.a.2 | — | Fin del caso de uso. |

*1.b · La cuenta no es de activo ni de pasivo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.1 | Sistema | No muestra la tarjeta de recordatorios; si se intenta configurar de otro modo, informa que solo las cuentas de activo y pasivo se concilian. |
| 1.b.2 | — | Fin del caso de uso. |

*1.c · El usuario configura el recordatorio desde el chatbot*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.c.1 | Usuario | Le pide al bot por Telegram que active o desactive el recordatorio de una cuenta, con la cantidad de días. |
| 1.c.2 | Sistema | Guarda el recordatorio y responde con su estado y la fecha del próximo recordatorio. |
| 1.c.3 | — | Vuelve al paso 5. |

*3.a · El intervalo no es válido*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | Informa que se debe elegir entre 1 y 365 días y deshabilita "Guardar recordatorio". |
| 3.a.2 | — | Vuelve al paso 3. |

*3.b · El usuario desactiva el recordatorio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Usuario | Desmarca "Recordar cuando no se concilie en" y presiona "Guardar recordatorio". |
| 3.b.2 | Sistema | Guarda el cambio, informa "Recordatorios de conciliación desactivados" y deja de enviar recordatorios de la cuenta. |
| 3.b.3 | — | Fin del caso de uso. |

*3.c · El usuario consulta las conciliaciones de la cuenta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.c.1 | Usuario | Presiona "Conciliaciones". |
| 3.c.2 | Sistema | Muestra la lista de conciliaciones de la cuenta. |
| 3.c.3 | — | Fin del caso de uso. |

*6.a · La cuenta todavía no cumplió el intervalo, o se concilió dentro de él*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | No envía nada. |
| 6.a.2 | — | Vuelve al paso 5. |

*6.b · En el espacio de trabajo todavía no es la hora de envío de notificaciones*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.b.1 | Sistema | Deja el recordatorio pendiente hasta una revisión posterior a esa hora. |
| 6.b.2 | — | Vuelve al paso 5. |

*6.c · La cuenta nunca se concilió*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.c.1 | Sistema | Cuenta los días desde que se activó el recordatorio y, al cumplirse el intervalo, notifica que la cuenta todavía no se concilió. |
| 6.c.2 | — | Fin del caso de uso. |

*6.d · La cuenta o el espacio de trabajo ya no existen*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.d.1 | Sistema | No envía el recordatorio. |
| 6.d.2 | — | Fin del caso de uso. |

*7.a · Falla el envío del recordatorio de una cuenta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | Registra el error y continúa con los recordatorios de las demás cuentas. |
| 7.a.2 | — | Fin del caso de uso. |

*7.b · Un miembro concilia la cuenta después de recibir el recordatorio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.b.1 | Usuario | Aplica una conciliación de la cuenta (CU-009-001). |
| 7.b.2 | Sistema | Marca como leídos los recordatorios de la cuenta para todos los miembros y vuelve a contar los días desde esa conciliación. |
| 7.b.3 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-009-003 · Recordatorio de conciliación en la configuración de la cuenta](../../imagenes/prototipo/cu-009-003-pantalla.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Recordar cuando no se concilie en | Casilla de verificación | No | Desmarcada por defecto |
| Días sin conciliar antes de recordar | Número entero | Sí | Entre 1 y 365; se sugiere 30 |

Cada miembro recibe la notificación "Hora de conciliar" seguida del nombre de la cuenta, con el texto "(cuenta) no se concilia desde el (fecha) (hace N días), en (espacio de trabajo)." o, si nunca se concilió, "(cuenta) todavía no se concilió, en (espacio de trabajo)."; al abrirla se llega a la lista de conciliaciones de esa cuenta.

La tarjeta muestra la fecha de la última conciliación y la del próximo recordatorio, explicando que se repite cada intervalo hasta que la cuenta se concilie, y el botón de guardar solo se habilita cuando hay un cambio válido; desde la misma tarjeta se llega a las conciliaciones de la cuenta.
