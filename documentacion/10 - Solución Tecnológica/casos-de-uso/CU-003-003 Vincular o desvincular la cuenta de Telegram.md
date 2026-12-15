---
id: "CU-003-003"
nombre: "Vincular o desvincular la cuenta de Telegram"
componente: "003 Asistente por chat"
core: false
estado: borrador
---

# CU-003-003 Vincular o desvincular la cuenta de Telegram

## Notas internas

- Incluye la desvinculación (reorganización del 14/12/2026).
- ~~Hoy se configura el ID de Telegram en la configuración del usuario (`user_settings`).~~ Ya no es así (14/12/2026): el ID no se escribe a mano. El usuario crea en Configuración un enlace de un solo uso al bot y, al seguirlo, Telegram envía `/start <código>` desde su chat privado, lo que vincula ese chat. El ID del chat sigue guardándose en `user_settings`, pero lo escribe el sistema.
- Relevado contra el código (`release/0.0.5`) el 14/12/2026:
  - Endpoints: `POST /user-settings/telegram/link` (crea el enlace; 503 si Telegram no responde, `TelegramUnavailableException`) y `DELETE /user-settings/telegram` (desvincula; 204). `UserSettingsController` → `TelegramLinkService`.
  - Comandos: `CreateTelegramLinkCommand` (`RequiredAccess.AnyUser`; guarda solo el hash del código, borra los enlaces vencidos y los anteriores del usuario), `LinkTelegramChatCommand` (`SystemOnly`, lo ejecuta la integración; consume el código; si el chat estaba vinculado a otro usuario, se lo quita), `UnlinkTelegramCommand` (`AnyUser`; borra los enlaces pendientes y el chat vinculado). Ninguno se registra en la auditoría (solo tocan la configuración propia del usuario).
  - Vigencia del enlace: `TelegramLinkToken.VALIDITY` = 10 minutos. Enlace: `https://t.me/<bot>?start=<código>`; el nombre del bot se pide a Telegram (`getMe`) antes de guardar el código.
  - `/start` lo atiende `TelegramChatIntegration.handleCommand` → `TelegramLinkService.handleStart`, antes de buscar al remitente; pasa por la misma cola y los mismos reintentos que los mensajes del chatbot (CU-003-001). Mensajes fijos (en inglés): `LINKED_MESSAGE`, `ALREADY_LINKED_MESSAGE`, `MOVED_MESSAGE`, `START_LINKED_MESSAGE`, `PRIVATE_CHAT_ONLY_MESSAGE`, `invalidLinkMessage`, `notLinkedMessage`, `unlinkedMessage`.
  - Solo se vincula desde un chat `private`; desde un grupo se rechaza ("otherwise everyone in a group could use the account").
  - Frontend: `src/app/dashboard/settings/TelegramConnection.tsx` (tarjeta "Telegram" en Configuración). Consulta la configuración cada 3 s mientras espera, muestra la cuenta vinculada (`telegramUsername` o `telegramFirstName`) y avisa si falta el espacio de trabajo predeterminado del bot. Textos en `messages/es/settings.json` (`settings.telegram`).
  - Mensajes a chats desconocidos: cualquier mensaje (que no sea `/start` con código) de un chat no vinculado recibe `notLinkedMessage` con el enlace a Configuración (`quickexpense.frontend.base-url` + `quickexpense.telegram.settings-path`).
- Observación: "Cancelar" en la web solo oculta el enlace; el código sigue siendo válido en el servidor hasta que vence, se usa o se crea otro. ¿Se documenta así o se agrega una invalidación?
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
| Identificación | CU-003-003 |
| Nombre | Vincular o desvincular la cuenta de Telegram |
| Componente | 003 Asistente por chat |
| Requerimientos | RF-07; RNF-13; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario conecte su cuenta de Telegram con su cuenta de QuickExpense, para usar el asistente por chat y recibir notificaciones por Telegram, o la desconecte cuando ya no quiera usarlo. |
| Descripción | Desde la página de Configuración, el usuario pide conectar Telegram. El Sistema le da un enlace al bot que solo sirve una vez y vence a los 10 minutos. El usuario lo abre en Telegram, toca Iniciar y su chat privado con el bot queda vinculado: el bot lo confirma en Telegram y la página web lo muestra como conectado sin necesidad de recargarla. No tiene que copiar ni escribir ningún identificador. Cuando quiera, puede desconectar la cuenta desde la misma página y el bot deja de responderle. |
| Actores primarios | Usuario |
| Actores secundarios | Telegram |
| Evento disparador | El Usuario presiona "Conectar Telegram" o "Desconectar" en la tarjeta Telegram de la página de Configuración. |
| Precondición | El Usuario inició sesión en la aplicación web y tiene una cuenta de Telegram; no se requiere ningún rol en un espacio de trabajo. |
| Poscondición | Al vincular: el chat privado de Telegram del Usuario queda asociado a su cuenta y a ninguna otra, y el enlace usado deja de servir. Al desvincular: el Usuario no tiene ningún chat de Telegram asociado y sus enlaces pendientes dejan de servir. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | La vinculación es precondición de CU-003-001 y CU-003-002. Para que el bot sepa en qué espacio de trabajo guardar los datos, el Usuario además debe elegir el espacio de trabajo predeterminado del bot (CU-004-007). |
| Reglas de negocio | Cada enlace sirve una sola vez y vence a los 10 minutos; crear un enlace nuevo invalida el anterior del mismo usuario; solo se puede vincular un chat privado con el bot, nunca un grupo; un chat de Telegram está vinculado a un solo usuario a la vez, y vincularlo desde otra cuenta lo quita de la anterior; un usuario tiene un solo chat de Telegram vinculado; desvincular invalida también los enlaces pendientes; el bot no responde mensajes de chats no vinculados, salvo para indicar cómo conectarlos. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | En la tarjeta Telegram de la página de Configuración, presiona "Conectar Telegram". |
| 2 | Sistema | Genera un enlace al bot de un solo uso, válido por 10 minutos, que reemplaza cualquier enlace anterior del Usuario. |
| 3 | Sistema | Muestra los pasos "Abre el enlace en Telegram" y "Toca Iniciar en el chat con el bot", los botones "Abrir Telegram", "Copiar enlace" y "Cancelar", y el tiempo que falta para que el enlace venza. |
| 4 | Usuario | Presiona "Abrir Telegram" y, en el chat privado con el bot, toca Iniciar. |
| 5 | Telegram | Envía al Sistema el comando de inicio con el código del enlace. |
| 6 | Sistema | Verifica el código, vincula ese chat de Telegram con la cuenta del Usuario e invalida el código. |
| 7 | Sistema | Confirma en Telegram que la cuenta quedó conectada a QuickExpense e invita al Usuario a enviar gastos, comprobantes o preguntas. |
| 8 | Sistema | En la página de Configuración, detecta la vinculación, muestra el aviso "Telegram conectado" y la tarjeta con "Conectado como" y el nombre de la cuenta de Telegram. |
| 9 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El Usuario ya tiene una cuenta de Telegram vinculada y quiere desconectarla*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Usuario | Presiona "Desconectar" en la tarjeta Telegram. |
| 1.a.2 | Sistema | Pide confirmación con el mensaje "¿Desconectar Telegram?" y aclara que el bot dejará de responder los mensajes de esa cuenta. |
| 1.a.3 | Usuario | Confirma la desconexión. |
| 1.a.4 | Sistema | Desvincula el chat de Telegram e invalida los enlaces pendientes del Usuario. |
| 1.a.5 | Sistema | Muestra el aviso "Telegram desconectado" y avisa en Telegram que la cuenta fue desconectada, con el enlace a Configuración para volver a conectarla. |
| 1.a.6 | — | Fin del caso de uso. |

*1.b · El Usuario cancela la confirmación de desconexión*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.1 | Sistema | Cierra la confirmación sin cambiar nada. |
| 1.b.2 | — | Fin del caso de uso. |

*1.c · No se puede desconectar la cuenta*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.c.1 | Sistema | Muestra el aviso "No se pudo desconectar Telegram" con el motivo, y la cuenta sigue vinculada. |
| 1.c.2 | — | Fin del caso de uso. |

*2.a · Telegram no está disponible para generar el enlace*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | No genera el enlace y muestra el aviso "No se pudo crear el enlace" con el motivo. |
| 2.a.2 | — | Vuelve al paso 1. |

*3.a · El Usuario usa Telegram en otro dispositivo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Presiona "Copiar enlace". |
| 3.a.2 | Sistema | Copia el enlace, muestra "Copiado" y advierte que no lo comparta, porque quien lo abra puede conectar su cuenta de Telegram a la del Usuario. |
| 3.a.3 | Usuario | Abre el enlace en el otro dispositivo y toca Iniciar en el chat con el bot. |
| 3.a.4 | — | Vuelve al paso 5. |

*3.b · El Usuario presiona "Cancelar"*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Sistema | Deja de mostrar el enlace y vuelve a mostrar la opción "Conectar Telegram". |
| 3.b.2 | — | Fin del caso de uso. |

*4.a · El enlace vence sin que el Usuario lo use*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Muestra "El enlace venció antes de usarse. Crea uno nuevo para volver a intentarlo." y el botón "Crear un enlace nuevo". |
| 4.a.2 | — | Vuelve al paso 1. |

*4.b · El Usuario le escribe al bot sin haber seguido el enlace*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Sistema | Responde en Telegram que la cuenta todavía no está conectada a QuickExpense y envía el enlace a la página de Configuración para conectarla. |
| 4.b.2 | — | Vuelve al paso 1. |

*5.a · El enlace se abre desde un grupo de Telegram y no desde el chat privado con el bot*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | No vincula el chat y responde que, por seguridad, Telegram solo se puede conectar desde un chat privado con el bot, abriendo otra vez el enlace. |
| 5.a.2 | — | Vuelve al paso 4. |

*5.b · El Usuario inicia el chat con el bot sin un enlace*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.b.1 | Sistema | Responde si ese chat ya está conectado a QuickExpense o, si no lo está, cómo conectarlo, con el enlace a la página de Configuración. |
| 5.b.2 | — | Fin del caso de uso. |

*6.a · El código no existe, ya se usó o venció*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | No vincula el chat y responde que el enlace ya no funciona, porque solo sirve una vez y vence a los 10 minutos, e indica crear uno nuevo en Configuración. |
| 6.a.2 | — | Vuelve al paso 1. |

*6.b · El chat ya estaba vinculado a la cuenta del Usuario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.b.1 | Sistema | Mantiene la vinculación y responde en Telegram que la cuenta ya estaba conectada. |
| 6.b.2 | — | Vuelve al paso 8. |

*6.c · El chat estaba vinculado a otra cuenta de QuickExpense*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.c.1 | Sistema | Quita el chat de la otra cuenta y lo vincula a la cuenta del Usuario. |
| 6.c.2 | Sistema | Responde en Telegram que la cuenta estaba conectada a otra cuenta de QuickExpense y que ahora quedó conectada a la cuenta desde la que se creó el enlace. |
| 6.c.3 | — | Vuelve al paso 8. |

*6.d · Falla el procesamiento del comando de inicio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.d.1 | Sistema | Descarta la vinculación y reintenta el mensaje, avisando al Usuario de la demora, según los caminos 10.a y 10.b de CU-003-001. |
| 6.d.2 | — | Vuelve al paso 6. |

*8.a · El Usuario no eligió un espacio de trabajo predeterminado del bot*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 8.a.1 | Sistema | Además de mostrar la cuenta conectada, le indica que elija un espacio de trabajo predeterminado del bot, para que el bot sepa dónde guardar lo que le envía. |
| 8.a.2 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-003-003 · Sección de Telegram sin cuenta vinculada](../../imagenes/prototipo/cu-003-003-pantalla.png)

![CU-003-003 · Enlace de vinculación generado](../../imagenes/prototipo/cu-003-003-enlace.png)

La tarjeta Telegram de la página de Configuración no tiene campos para completar: según el estado, muestra el botón "Conectar Telegram", los pasos y botones para usar el enlace con la cuenta regresiva de su vencimiento, o la cuenta conectada con el botón "Desconectar".

La página detecta sola la vinculación, sin que el Usuario tenga que recargarla, y muestra cuánto falta para que venza el enlace. Para usar Telegram en otro dispositivo se puede copiar el enlace, con la advertencia de no compartirlo, y la desconexión pide confirmación indicando qué cuenta de Telegram se desconecta.
