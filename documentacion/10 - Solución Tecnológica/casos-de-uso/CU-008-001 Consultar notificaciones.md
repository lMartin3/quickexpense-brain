---
id: "CU-008-001"
nombre: "Consultar notificaciones"
componente: "008 Notificaciones"
core: false
estado: borrador
---

# CU-008-001 Consultar notificaciones

## Notas internas

- Antes CU-008-002 "Consultar alertas" del componente "008 Alertas" (reorganización del 14/12/2026). ~~CU-008-001 se eliminó el 14/12/2026, así que este caso de uso quedó sin la alerta que consultaba. ¿Se elimina también, o se convierte en "Consultar notificaciones"?~~ Resuelto (14/12/2026): se convirtió en "Consultar notificaciones", la bandeja de entrada que existe en el código (`release/0.0.5`). La alerta por inflación ya no existe como caso de uso: el aviso de lo que sube más que la inflación llega como notificación del reporte mensual (tipo `MONTHLY_REPORT_INFLATION`, CU-007-003).
- Código:
  - Backend: `expense/.../application/notification/NotificationInbox.kt` (`ListNotificationsQuery`, `GetNotificationQuery`, `GetUnreadNotificationCountQuery`, `MarkNotificationReadCommand`, `MarkAllNotificationsReadCommand`, todos con `RequiredAccess.AnyUser`: no dependen del espacio activo). Dominio en `expense/.../domain/notification/Notification.kt` (`NotificationType`, `NotificationCategory`, `NewNotification`).
  - Endpoints (`NotificationControllerDoc.kt`): `GET /notifications` (página, `unreadOnly`), `GET /notifications/unread-count`, `GET /notifications/{id}`, `POST /notifications/{id}/read`, `POST /notifications/read-all`, `GET /notifications/stream` (Server-Sent Events: `ready`, `notification`, `changed`).
  - Quién genera cada notificación: `NotificationSubscribers.kt` (suscriptores de eventos de dominio). Envío por canal: `web/.../application/service/notification/NotificationService.kt` (guarda en la bandeja y encola push, Telegram y email según las preferencias de CU-008-002).
  - Retención (`NotificationProperties.kt`, `NotificationCleanupJob`): las leídas se borran a los 90 días y todas al año (configurable).
  - Frontend: campana `src/components/notification-bell.tsx` (últimas 8, contador "99+"), página `src/app/dashboard/notifications/page.tsx` (filtro Todas / Sin leer, páginas de 20, 50 o 100), apertura `src/lib/notifications.ts` (`useOpenNotification`: marca leída, cambia de espacio si es miembro, navega al enlace o a la lista), página puente `src/app/dashboard/notifications/open/page.tsx` (destino de los enlaces de push, Telegram y email), actualización en vivo `src/context/NotificationContext.tsx` (aviso emergente con "Abrir"; si se corta la conexión, consulta cada 60 s, `NOTIFICATIONS_POLL_MS`). Textos en `messages/es/notifications.json`.
- Tipos de notificación existentes (11, en 5 categorías): membresía (`MEMBER_ROLE_CHANGED`, `MEMBER_REMOVED`, `OWNERSHIP_TRANSFERRED`, `INVITATION_ACCEPTED`, `INVITATION_DECLINED`), invitaciones (`INVITATION_RECEIVED`), gastos recurrentes (`RECURRING_EXPENSE_DUE`), recordatorios de conciliación (`RECONCILIATION_DUE`), reportes (`MONTHLY_REPORT`, `MONTHLY_REPORT_EMPTY`, `MONTHLY_REPORT_INFLATION`).
- Relación propuesta (no agregada): abrir una notificación cambia el espacio de trabajo activo, que es lo que hace CU-004-003. ¿Se modela como «include» de CU-004-003 Cambiar de espacio de trabajo activo?
- Decisión sobre el límite con CU-008-002: la apertura de una notificación desde un enlace de push, Telegram o email queda acá (camino 1.b), porque es consultar una notificación; la suscripción push del dispositivo queda en CU-008-002, porque es configurar un canal.
- Duda: el texto que muestra la web para el recordatorio de conciliación ("Hora de conciliar {account}", con los días) no es el mismo que mandan push, Telegram y email (`messages_es.properties`: "Recordatorio: reconciliar {account}", sin los días). ¿Se unifica?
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
| Identificación | CU-008-001 |
| Nombre | Consultar notificaciones |
| Componente | 008 Notificaciones |
| Requerimientos | RF-19; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario vea los avisos que QuickExpense le envió en todos sus espacios de trabajo, sepa cuáles no leyó y llegue desde cada uno a la página que corresponde. |
| Descripción | Como usuario, quiero ver en un solo lugar todo lo que QuickExpense me avisó (cambios en mis membresías, invitaciones, pagos de gastos recurrentes que vencen, recordatorios de conciliación y el reporte mensual), saber cuántos avisos tengo sin leer y abrir cada uno para ir directamente a lo que se refiere, aunque sea de otro espacio de trabajo. La campana del encabezado muestra los últimos avisos y la cantidad sin leer, y se actualiza sola mientras la aplicación está abierta. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario presiona la campana del encabezado, abre la página "Notificaciones" o toca el enlace de una notificación recibida por push, Telegram o email. |
| Precondición | El usuario inició sesión. No requiere un rol en particular: cada usuario consulta sus propias notificaciones, de todos sus espacios de trabajo. |
| Poscondición | Las notificaciones abiertas quedan marcadas como leídas (o todas, si el usuario lo pidió), el contador de no leídas se actualiza en todas las pestañas abiertas y, si la notificación lo indica, el espacio de trabajo activo es el de la notificación. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Las notificaciones las generan otros casos de uso: CU-004-004 y CU-004-005 (invitación recibida, aceptada o rechazada), CU-004-006 (cambio de rol, quita del espacio o transferencia de la propiedad), CU-005-003 (vencimiento de pagos de gastos recurrentes), CU-007-003 (reporte mensual y su actualización con la inflación) y CU-009-003 (recordatorio de conciliación). Los canales adicionales a la bandeja se eligen en CU-008-002. |
| Reglas de negocio | Toda notificación llega a la bandeja, sin importar las preferencias de canal; cada usuario ve solo sus notificaciones; la lista va de la más nueva a la más antigua; abrir una notificación la marca como leída; abrir una notificación cambia al espacio de trabajo al que se refiere solo si el usuario sigue siendo miembro; una notificación sin enlace abre la página de notificaciones; las notificaciones leídas se eliminan a los 90 días y todas al año; al aplicar la conciliación de una cuenta, sus recordatorios de conciliación quedan leídos para todos los miembros; nadie recibe una notificación de una acción que realizó él mismo; los textos se muestran en el idioma del usuario. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Presiona la campana del encabezado. |
| 2 | Sistema | Muestra la cantidad de notificaciones sin leer y las ocho más recientes, cada una con su texto, cuándo llegó y una marca si no se leyó. |
| 3 | Usuario | Presiona "Ver todas las notificaciones". |
| 4 | Sistema | Muestra la página "Notificaciones" con todas las notificaciones del usuario, de todos sus espacios de trabajo, paginadas y de la más nueva a la más antigua. |
| 5 | Usuario | Selecciona una notificación. |
| 6 | Sistema | Marca la notificación como leída, cambia al espacio de trabajo al que se refiere y abre la página relacionada (por ejemplo, el gasto recurrente que vence, las conciliaciones de la cuenta o el reporte del mes). |
| 7 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario abre "Notificaciones" desde el menú lateral*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Usuario | Selecciona "Notificaciones" en el menú lateral. |
| 1.a.2 | — | Vuelve al paso 4. |

*1.b · El usuario toca el enlace de una notificación recibida por push, Telegram o email*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.1 | Usuario | Toca el enlace de la notificación en el dispositivo, en el mensaje del bot o en el correo. |
| 1.b.2 | Sistema | Muestra "Abriendo la notificación…" mientras la busca. |
| 1.b.3 | — | Vuelve al paso 6. |

*1.b.2.a · La notificación del enlace ya no existe o pertenece a otro usuario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.2.a.1 | Sistema | Informa "Esta notificación ya no existe." y ofrece el botón "Ver todas las notificaciones". |
| 1.b.2.a.2 | Usuario | Presiona "Ver todas las notificaciones". |
| 1.b.2.a.3 | — | Vuelve al paso 4. |

*1.c · Llega una notificación nueva mientras la aplicación está abierta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.c.1 | Sistema | Actualiza el contador de la campana y la lista, y muestra un aviso emergente con el texto de la notificación y el botón "Abrir". |
| 1.c.2 | Usuario | Presiona "Abrir". |
| 1.c.3 | — | Vuelve al paso 6. |

*1.d · Se corta la conexión en vivo con el servidor*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.d.1 | Sistema | Consulta las notificaciones cada minuto hasta que la conexión se restablece, y al restablecerla trae lo que llegó mientras tanto. |
| 1.d.2 | — | Vuelve al paso 1. |

*2.a · El usuario no tiene notificaciones*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Muestra "Estás al día." en la campana, o "Todavía no hay notificaciones." en la página. |
| 2.a.2 | — | Fin del caso de uso. |

*2.b · El usuario marca todas las notificaciones como leídas*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Usuario | Presiona "Marcar todo como leído" en la campana o en la página (el botón solo está habilitado si hay notificaciones sin leer). |
| 2.b.2 | Sistema | Marca como leídas todas las notificaciones del usuario, pone el contador en cero y actualiza las demás pestañas abiertas. |
| 2.b.3 | — | Vuelve al paso 2. |

*4.a · El usuario filtra solo las notificaciones sin leer*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Usuario | Selecciona "Sin leer". |
| 4.a.2 | Sistema | Muestra solo las notificaciones sin leer o, si no hay, "No hay notificaciones sin leer.". |
| 4.a.3 | — | Vuelve al paso 5. |

*4.b · El usuario cambia de página o la cantidad de notificaciones por página*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Usuario | Cambia de página o elige mostrar 20, 50 o 100 notificaciones por página. |
| 4.b.2 | — | Vuelve al paso 4. |

*6.a · La notificación no tiene página relacionada*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Marca la notificación como leída y abre la página "Notificaciones" (por ejemplo, el aviso de que quitaron al usuario de un espacio de trabajo). |
| 6.a.2 | — | Fin del caso de uso. |

*6.b · El usuario ya no es miembro del espacio de trabajo de la notificación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.b.1 | Sistema | Marca la notificación como leída y abre su página sin cambiar el espacio de trabajo activo. |
| 6.b.2 | — | Fin del caso de uso. |

*6.c · La notificación es una invitación a un espacio de trabajo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.c.1 | Sistema | Marca la notificación como leída y abre la página de la invitación, donde el usuario la acepta o la rechaza (CU-004-005). |
| 6.c.2 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-008-001 · Bandeja de notificaciones](../../imagenes/prototipo/cu-008-001-pantalla.png)

![CU-008-001 · Notificaciones recientes desde la campana](../../imagenes/prototipo/cu-008-001-campana.png)

![CU-008-001 · Campana sin notificaciones](../../imagenes/prototipo/cu-008-001-campana-vacia.png)

![CU-008-001 · Bandeja de notificaciones vacía](../../imagenes/prototipo/cu-008-001-vacio.png)

La campana del encabezado despliega las ocho notificaciones más recientes con el botón "Marcar todo como leído" y el enlace "Ver todas las notificaciones"; la página "Notificaciones" muestra la lista completa con el selector "Todas" / "Sin leer" y la paginación, sin campos para completar.

Cada notificación lleva un ícono según su categoría, una marca visible y accesible cuando no se leyó y la hora relativa ("hace 2 minutos"), que se actualiza sola; la campana anuncia la cantidad sin leer a los lectores de pantalla y la lista se actualiza en vivo sin recargar la página.
