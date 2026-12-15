---
id: "CU-008-002"
nombre: "Configurar preferencias de notificación"
componente: "008 Notificaciones"
core: false
estado: borrador
---

# CU-008-002 Configurar preferencias de notificación

## Notas internas

- Solo en el código hasta la reorganización del 14/12/2026.
- Código:
  - Dominio: `expense/.../domain/notification/Notification.kt` (`NotificationChannel`: PUSH, TELEGRAM, EMAIL; `NotificationCategory` con `channels` permitidos y `defaultChannels`), `NotificationPreferences.kt` (matriz; solo se guardan las celdas que el usuario cambió; un canal no permitido lanza `InvalidNotificationPreferenceException`), `PushSubscription.kt` (endpoint https de hasta 2000 caracteres, clave p256dh de 65 bytes, secreto auth de 16 bytes; si no, `InvalidPushSubscriptionException`).
  - Aplicación: `expense/.../application/notification/NotificationSettings.kt` (`GetNotificationPreferencesQuery`, `SaveNotificationPreferencesCommand`, `SavePushSubscriptionCommand`, `DeletePushSubscriptionCommand`; todos `RequiredAccess.AnyUser`, sin auditoría porque solo cambian la configuración propia).
  - Endpoints (`NotificationControllerDoc.kt`): `GET /notifications/preferences`, `PATCH /notifications/preferences`, `GET /notifications/push` (si push está habilitado y la clave pública VAPID), `PUT /notifications/push/subscriptions` (rechaza si push está deshabilitado o si el endpoint no es de un servicio de push conocido: FCM, Mozilla, Apple, Windows), `DELETE /notifications/push/subscriptions`.
  - Push se habilita solo con las claves VAPID configuradas (`quickexpense.notifications.push`, `WebPushClient`). Una suscripción que otro usuario guardó desde el mismo navegador pasa al usuario actual.
  - Envío (`NotificationService.kt`): push a cada navegador suscripto, Telegram solo si el usuario vinculó su cuenta, email solo si su dirección está verificada.
  - Frontend: `src/app/dashboard/settings/NotificationSettings.tsx` (tarjeta "Notificaciones" en la página "Configuración", `/dashboard/settings`; cada casilla guarda al instante), `src/hooks/usePushNotifications.ts` (estados: no compatible, deshabilitado en el servidor, bloqueado, desactivado, activado; en cada visita vuelve a registrar la suscripción del dispositivo). Textos en `messages/es/notifications.json` (`settings`).
- Categorías, canales permitidos y por defecto: Membresía de espacios (los tres; por defecto push y Telegram), Invitaciones (push y Telegram; el email no es una opción porque la invitación siempre se envía por email), Gastos recurrentes (los tres; push y Telegram), Recordatorios de conciliación (los tres; push y Telegram), Reporte mensual (los tres; por defecto solo email).
- Decisión: nada de este caso de uso se mueve a CU-008-001. CU-008-001 es consultar la bandeja (que recibe todo, sin configuración posible) y abrir una notificación, incluso desde un enlace de push, Telegram o email; acá queda todo lo que decide por qué canales llega cada categoría, incluida la suscripción push del dispositivo, que es la condición para que el canal push funcione en ese navegador.
- Actor secundario "Servicio de push del navegador": no está en la lista de actores de la plantilla. Es el servicio externo (FCM, Mozilla, Apple, Windows) que crea la suscripción y entrega los avisos. ¿Se agrega a 10.4.5 o se nombra de otra forma?
- Relación con CU-003-003: el aviso de Telegram no vinculado remite a vincular la cuenta, pero no es «include» ni «extend» (son pasos independientes de la misma página).
- No hay herramientas del asistente de IA para las preferencias de notificación.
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
| Identificación | CU-008-002 |
| Nombre | Configurar preferencias de notificación |
| Componente | 008 Notificaciones |
| Requerimientos | RF-19; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario elija por qué canales (push, Telegram o email) recibe cada categoría de notificaciones y active o desactive las notificaciones push en el dispositivo que está usando. |
| Descripción | Como usuario, quiero decidir cómo me entero de cada tipo de aviso: por ejemplo, recibir los vencimientos de gastos recurrentes en el celular y por Telegram, y el reporte mensual solo por email. Además, quiero activar las notificaciones push en los dispositivos donde las quiero y desactivarlas donde no. Todas las notificaciones aparecen igual en la campana de la aplicación. |
| Actores primarios | Usuario |
| Actores secundarios | Servicio de push del navegador |
| Evento disparador | El usuario abre la sección "Notificaciones" de la página "Configuración". |
| Precondición | El usuario inició sesión. No requiere un rol en particular: las preferencias son del usuario y valen para todos sus espacios de trabajo. |
| Poscondición | Las preferencias quedan guardadas y las notificaciones siguientes de cada categoría se envían por los canales elegidos; si el usuario activó o desactivó push, el dispositivo queda suscripto o deja de recibir notificaciones push. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Las notificaciones por Telegram necesitan la cuenta de Telegram vinculada (CU-003-003); las de email, una dirección verificada; las push, que el servidor tenga configuradas sus claves de push (VAPID) y que el navegador las admita. Las notificaciones que se configuran acá las generan los casos de uso listados en CU-008-001. |
| Reglas de negocio | Cada categoría tiene canales permitidos y canales por defecto: Membresía de espacios, Gastos recurrentes y Recordatorios de conciliación admiten push, Telegram y email, y por defecto usan push y Telegram; Invitaciones admite push y Telegram, por defecto ambos, y siempre se envía por email a la dirección invitada; Reporte mensual admite los tres canales y por defecto usa solo email; mientras el usuario no cambie una celda, vale el valor por defecto; no se puede activar un canal que la categoría no admite; la bandeja de la aplicación recibe todas las notificaciones sin importar estas preferencias; las notificaciones push llegan a todos los dispositivos donde el usuario las activó; solo se aceptan suscripciones de servicios de push conocidos. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Abre la página "Configuración" y va a la sección "Notificaciones". |
| 2 | Sistema | Muestra el estado de las notificaciones push en este dispositivo y una tabla con una fila por categoría (Membresía de espacios, Invitaciones, Gastos recurrentes, Recordatorios de conciliación y Reporte mensual) y una columna por canal (Push, Telegram y Email), con las casillas según lo elegido o los valores por defecto. |
| 3 | Usuario | Marca o desmarca la casilla de un canal en una categoría. |
| 4 | Sistema | Guarda el cambio e informa "Preferencias de notificaciones guardadas". |
| 5 | Usuario | Presiona "Activar" en "Notificaciones push en este dispositivo". |
| 6 | Sistema | Solicita al navegador el permiso para mostrar notificaciones. |
| 7 | Usuario | Concede el permiso en el navegador. |
| 8 | Servicio de push del navegador | Crea la suscripción del dispositivo. |
| 9 | Sistema | Registra la suscripción del dispositivo e informa "Notificaciones push activadas". |
| 10 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*2.a · El usuario no vinculó su cuenta de Telegram*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Muestra el aviso "Telegram no está conectado: conéctalo arriba para recibir notificaciones ahí." y permite igualmente elegir el canal Telegram, que no se usa hasta que la cuenta se vincule (CU-003-003). |
| 2.a.2 | — | Vuelve al paso 3. |

*2.b · La categoría Invitaciones en el canal Email*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Muestra la casilla marcada y deshabilitada, con la aclaración "Las invitaciones siempre se envían por email a la dirección invitada.". |
| 2.b.2 | — | Vuelve al paso 3. |

*4.a · El cambio no se puede guardar*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Informa "No se pudieron guardar las preferencias de notificaciones" y mantiene el valor anterior (por ejemplo, si se intenta activar un canal que la categoría no admite). |
| 4.a.2 | — | Vuelve al paso 3. |

*5.a · El navegador no admite notificaciones push*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Informa "Este navegador no admite notificaciones push." o, en iPhone y iPad, indica que primero hay que agregar QuickExpense a la pantalla de inicio y abrirlo desde ahí. |
| 5.a.2 | — | Fin del caso de uso. |

*5.b · El servidor no tiene configuradas las claves de push*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.b.1 | Sistema | Informa "Las notificaciones push no están configuradas en este servidor." y no ofrece el botón "Activar". |
| 5.b.2 | — | Fin del caso de uso. |

*5.c · El dispositivo ya recibe notificaciones push y el usuario las desactiva*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.c.1 | Usuario | Presiona "Desactivar". |
| 5.c.2 | Sistema | Elimina la suscripción del dispositivo, la da de baja en el navegador e informa "Notificaciones push desactivadas". |
| 5.c.3 | — | Fin del caso de uso. |

*7.a · El usuario bloquea las notificaciones o ya las tenía bloqueadas para el sitio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | Informa que las notificaciones están bloqueadas para el sitio y que hay que permitirlas en la configuración del sitio del navegador antes de volver a intentarlo. |
| 7.a.2 | — | Fin del caso de uso. |

*7.b · El usuario cierra la solicitud de permiso sin responder*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.b.1 | Sistema | Mantiene las notificaciones push desactivadas en el dispositivo. |
| 7.b.2 | — | Vuelve al paso 5. |

*9.a · El servidor rechaza la suscripción o falla el registro*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 9.a.1 | Sistema | Informa "No se pudieron cambiar las notificaciones push" (por ejemplo, si la suscripción no es de un servicio de push conocido o sus datos no son válidos). |
| 9.a.2 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-008-002 · Preferencias de notificación por canal](../../imagenes/prototipo/cu-008-002-pantalla.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Push de cada categoría | Casilla de verificación | No | Por defecto marcada, salvo en Reporte mensual |
| Telegram de cada categoría | Casilla de verificación | No | Por defecto marcada, salvo en Reporte mensual; solo se envía con Telegram vinculado |
| Email de cada categoría | Casilla de verificación | No | Por defecto marcada solo en Reporte mensual; en Invitaciones, siempre marcada y no editable |
| Notificaciones push en este dispositivo | Botón "Activar" / "Desactivar" | No | Requiere navegador compatible, permiso concedido y claves de push configuradas en el servidor |

Cada casilla se guarda al instante, sin un botón de guardar, y confirma el resultado con un aviso emergente; cada casilla tiene una etiqueta accesible que nombra el canal y la categoría, y la página explica en lenguaje simple por qué un canal no está disponible (Telegram sin vincular, push bloqueado o no compatible, con la indicación específica para iPhone y iPad).
