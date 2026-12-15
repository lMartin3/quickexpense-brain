---
id: "CU-004-007"
nombre: "Configurar preferencias de usuario"
componente: "004 Espacios de trabajo y usuarios"
core: false
estado: borrador
---

# CU-004-007 Configurar preferencias de usuario

## Notas internas

- Idioma de la interfaz y espacio de trabajo por defecto del chatbot. En el código hay además un tercer campo: permitir que el asistente de IA haga cambios. El correo ya no es una preferencia (se quitó); el correo del usuario sale de Keycloak (CU-004-001).
- Código (rama `release/0.0.5`):
  - `SaveUserSettingsCommand` / `SaveUserSettingsHandler` (`RequiredAccess.AnyUser`, sin auditoría): crea o reemplaza las preferencias del usuario. El espacio por defecto del chatbot tiene que existir y el usuario tiene que pertenecer a él (si no, `WorkspaceNotFoundException` 404 o `UnauthorizedOperationException` 403). El idioma es un `LanguageCode` ISO 639-1 de dos letras en minúsculas (si no, `IllegalArgumentException`, 400). `allowAiAssistantWriteAccess` nulo conserva el valor actual (por defecto `true`). La vinculación de Telegram se conserva siempre.
  - `GetUserSettingsQuery` (404 `UserSettingsNotFoundException` si el usuario nunca guardó preferencias; el frontend lo toma como valores por defecto).
  - Endpoints (`UserSettingsController`, `UserSettingsControllerDoc`): `GET /user-settings`, `POST /user-settings` (responde 201). Los de Telegram (`POST /user-settings/telegram/link`, `DELETE /user-settings/telegram`) son de CU-003-003.
  - Usos: `defaultChatbotWorkspaceId` → `TelegramChatIntegration.process` (si es nulo, el bot responde `NO_DEFAULT_WORKSPACE_MESSAGE`; si el usuario ya no pertenece, `NOT_A_WORKSPACE_MEMBER_MESSAGE`). `allowAiAssistantWriteAccess` → `AssistantAccessResolver` (si es falso, la corrida del asistente es de solo lectura y `AuthorizationMiddleware` rechaza todo comando). `uiLanguage` → idioma de la interfaz (`LocaleSync`), de las notificaciones y correos al usuario (`NotificationService`, `ChannelSenders`), de los correos de invitación que el usuario envía (`CreateInvitationHandler`), del reporte (`ReportController.userLanguage`) y pista de idioma para transcribir audios de Telegram (`TelegramChatIntegration.contentLanguage`).
  - `RemoveMemberHandler` vacía el espacio por defecto del chatbot cuando el usuario sale o lo quitan de ese espacio (CU-004-006).
  - Frontend: `/dashboard/settings` ("Configuración", `src/app/dashboard/settings/EditSettings.tsx`). La página tiene tres bloques: conexión con Telegram (`TelegramConnection.tsx`, CU-003-003), preferencias de notificación (`NotificationSettings.tsx`, CU-008-002) y el formulario de este CU (espacio predeterminado del bot, interruptor del asistente, idioma; botones "Guardar" y "Restablecer"). `useSaveUserSettings` siempre manda los tres campos (lee los actuales antes de guardar).
  - El idioma también se cambia desde el menú del usuario de la barra lateral (`nav-user.tsx`), que guarda al instante; si falla, muestra "No se pudo guardar tu preferencia de idioma". En las páginas sin sesión, `LanguageToggle` solo cambia la cookie del navegador y no guarda nada en el servidor.
  - Idiomas ofrecidos: "Predeterminado del navegador" (guarda `null`), English y Español (`src/i18n/config.ts`). Un código guardado que el frontend no soporta se muestra igual para no borrarlo.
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
| Identificación | CU-004-007 |
| Nombre | Configurar preferencias de usuario |
| Componente | 004 Espacios de trabajo y usuarios |
| Requerimientos | RF-11; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario elija el idioma de la aplicación, el espacio de trabajo sobre el que trabaja el chatbot de Telegram y si el asistente de IA puede hacer cambios en su nombre. |
| Descripción | El usuario quiere elegir en qué idioma se muestra la aplicación y le llegan los avisos, en qué espacio de trabajo registra el bot de Telegram lo que le escribe, y si el asistente puede crear, editar o eliminar datos o solo consultarlos. Las preferencias son personales: valen para todos los espacios de trabajo y para todos los dispositivos del usuario. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario ingresa a "Configuración" desde la barra lateral, o elige un idioma en el menú del usuario. |
| Precondición | El usuario tiene una sesión iniciada (CU-004-001). |
| Poscondición | Las preferencias del usuario quedan guardadas y, si cambió el idioma, la aplicación se muestra en el idioma elegido. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | La misma pantalla "Configuración" contiene la vinculación de la cuenta de Telegram (CU-003-003 Vincular o desvincular la cuenta de Telegram) y las preferencias de notificación (CU-008-002 Configurar preferencias de notificación), que se especifican en sus propios casos de uso. El espacio por defecto y el permiso del asistente se aplican en CU-003-001 y CU-003-002. |
| Reglas de negocio | El espacio por defecto del chatbot es opcional y debe ser uno al que el usuario pertenece; si el usuario sale del espacio o lo quitan, la preferencia se vacía; sin espacio por defecto, el chatbot no puede trabajar y se lo indica al usuario; el permiso del asistente para hacer cambios está activado por defecto; si está desactivado, el asistente solo consulta datos en todos los espacios, y si está activado igual lo limita el rol del usuario en cada espacio; el idioma es "Predeterminado del navegador" o un idioma soportado (español o inglés), identificado por su código de dos letras; el idioma elegido se usa en la interfaz, en las notificaciones y correos que recibe el usuario y en los correos de invitación que envía; las preferencias no se registran en el registro de auditoría porque no pertenecen a un espacio de trabajo. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Ingresa a "Configuración". |
| 2 | Sistema | Muestra la conexión con Telegram, las preferencias de notificación y el formulario de preferencias con los valores actuales: espacio de trabajo predeterminado del bot, permiso del asistente de IA e idioma. |
| 3 | Usuario | Elige el espacio de trabajo predeterminado del bot, activa o desactiva "Permitir que el asistente de IA haga cambios", elige el idioma y presiona "Guardar". |
| 4 | Sistema | Valida y guarda las preferencias, informa "Configuración guardada" y, si cambió el idioma, muestra la aplicación en el idioma elegido. |
| 5 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario cambia el idioma desde el menú del usuario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Usuario | Abre el menú del usuario en la barra lateral y elige un idioma o "Predeterminado del navegador". |
| 1.a.2 | Sistema | Guarda el idioma en las preferencias y muestra la aplicación en ese idioma. |
| 1.a.3 | — | Fin del caso de uso. |

*1.a.2.a · No se puede guardar el idioma elegido en el menú*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.2.a.1 | Sistema | Informa "No se pudo guardar tu preferencia de idioma" con el motivo y mantiene el idioma anterior. |
| 1.a.2.a.2 | — | Fin del caso de uso. |

*2.a · El usuario todavía no guardó preferencias*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Muestra el formulario con los valores por defecto: sin espacio predeterminado, el asistente con permiso para hacer cambios y el idioma del navegador. |
| 2.a.2 | — | Vuelve al paso 3. |

*3.a · El usuario descarta los cambios*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Presiona "Restablecer". |
| 3.a.2 | Sistema | Vuelve a mostrar los valores guardados. |
| 3.a.3 | — | Vuelve al paso 3. |

*3.b · El usuario quita el espacio predeterminado del bot*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Usuario | Borra la selección del espacio de trabajo predeterminado del bot y presiona "Guardar". |
| 3.b.2 | Sistema | Guarda las preferencias sin espacio predeterminado; desde entonces, el chatbot le indica al usuario que no tiene un espacio configurado. |
| 3.b.3 | — | Fin del caso de uso. |

*4.a · El espacio elegido ya no es válido (el usuario dejó de pertenecer o el espacio no existe)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Rechaza el guardado y muestra el error en la pantalla. |
| 4.a.2 | — | Vuelve al paso 3. |

*4.b · El guardado falla por otro motivo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Sistema | Muestra el error en la pantalla y conserva los valores que ingresó el usuario. |
| 4.b.2 | — | Vuelve al paso 3. |

**Prototipo de la interfaz de usuario**

![CU-004-007 · Preferencias del usuario](../../imagenes/prototipo/cu-004-007-pantalla.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Espacio de trabajo predeterminado del bot | Lista con búsqueda (se puede vaciar) | No | Uno de los espacios de trabajo del usuario |
| Permitir que el asistente de IA haga cambios | Interruptor | No | Activado por defecto |
| Idioma | Lista (Predeterminado del navegador, English, Español) | No | Código de idioma de dos letras; por defecto, el del navegador |

Criterios de usabilidad: cada campo explica su efecto debajo de la etiqueta, "Restablecer" se habilita solo si hay cambios sin guardar, el idioma se aplica en el momento y también se puede cambiar desde el menú del usuario, y el idioma elegido se mantiene en los demás dispositivos del usuario.
