---
id: "CU-004-005"
nombre: "Aceptar o rechazar invitación a un espacio de trabajo"
componente: "004 Espacios de trabajo y usuarios"
core: false
estado: borrador
---

# CU-004-005 Aceptar o rechazar invitación a un espacio de trabajo

## Notas internas

- Incluye el rechazo (reorganización del 14/12/2026).
- ~~A confirmar cuando se diseñe la invitación por email.~~ Corrección (14/12/2026): la invitación por correo ya está implementada en `release/0.0.5`; la ficha se completó desde el código.
- Código (rama `release/0.0.5`):
  - Consultas y comandos en `expense/.../application/invitation/`: `GetInvitationPreviewQuery` (`RequiredAccess.Public`, sin sesión; no revela el correo invitado), `GetReceivedInvitationQuery`, `AcceptInvitationCommand`, `DeclineInvitationCommand` (los tres con `RequiredAccess.AnyUser`). Búsqueda en `InvitationLookup`: `byCode` (código normalizado con `InvitationCode.parse`) y `forCurrentUser` (el correo verificado del usuario tiene que coincidir con el invitado, ignorando mayúsculas; si no, el mismo `InvitationNotFoundException` que si no existiera, para no revelar invitaciones ajenas).
  - Endpoints (`InvitationController`, `InvitationControllerDoc`): `GET /invitations/{code}/preview` (público, `SecurityConfig` lo permite sin token), `GET /invitations/{code}`, `POST /invitations/{code}/accept` (409 si venció), `POST /invitations/{code}/decline` (se puede rechazar aunque haya vencido).
  - Aceptar: si el usuario ya es miembro conserva su rol (no se cambia) y la invitación se borra igual; si no, se agrega con el rol de la invitación (`Workspace.addMember`). En ambos casos se publica `InvitationAccepted` (con `joined`). Rechazar publica `InvitationDeclined`.
  - Notificaciones (`NotifyWorkspaceMembershipChanges`): `INVITATION_ACCEPTED` a quien invitó solo si `joined` es verdadero; `INVITATION_DECLINED` a quien invitó. En ambos casos solo si quien invitó sigue siendo miembro y no es el mismo usuario. Categoría `WORKSPACE_MEMBERSHIP` (canales por defecto: push y Telegram, ver CU-008-002).
  - Auditoría: aceptar registra objetivo `MEMBER` (o `INVITATION` si ya era miembro) con el estado anterior de la invitación; rechazar registra `INVITATION`.
  - Frontend: `/join` (`src/app/join/page.tsx`, ingresar el código a mano), `/join/<código>` (`src/app/join/[code]/page.tsx`, vista previa pública; sin sesión ofrece "Iniciar sesión para unirme" con `callbackUrl` a `/join/<código>/accept`), `/join/<código>/accept` (`src/app/join/[code]/accept/page.tsx`; si no hay sesión, inicia sesión automáticamente; si la invitación no es para la cuenta muestra "Esta invitación no es para esta cuenta" con "Iniciar sesión con otra cuenta" (`federatedLogout`) e "Ir al panel"). Al aceptar guarda el espacio como activo (cookie) y redirige a `/dashboard`.
  - La notificación "Te invitaron a {espacio}" (CU-004-004) abre `/join/<código>`.
- Duda para el autor: si la persona invitada no tiene cuenta, la crea en Keycloak (el texto de la interfaz dice "La dirección no necesita tener una cuenta todavía"). Si el autorregistro de Keycloak está habilitado es configuración del servidor, no del código. La ficha no detalla cómo se crea la cuenta.
- Observación: los errores del backend (por ejemplo, "The invitation has expired") se muestran en inglés tal cual.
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
| Identificación | CU-004-005 |
| Nombre | Aceptar o rechazar invitación a un espacio de trabajo |
| Componente | 004 Espacios de trabajo y usuarios |
| Requerimientos | RF-10; RNF transversales (ver 10.4.3) |
| Objetivo | Que la persona invitada se una al espacio de trabajo con el rol de la invitación, o la rechace, y que quien la invitó se entere de la respuesta. |
| Descripción | La persona invitada a un espacio de trabajo quiere abrir el enlace del correo, escanear su código QR o ingresar el código a mano para ver quién la invitó, a qué espacio y con qué rol, y decidir si se une o no. Para ver la invitación no hace falta iniciar sesión; para responderla, sí, y con la cuenta cuyo correo verificado es el invitado. Al unirse, el espacio queda seleccionado y puede empezar a usarlo. |
| Actores primarios | Usuario |
| Actores secundarios | Keycloak |
| Evento disparador | El usuario abre el enlace o escanea el código QR del correo de invitación, ingresa el código en la página "Unirse a un espacio de trabajo" o abre la notificación "Te invitaron a {espacio}". |
| Precondición | Existe una invitación vigente para el correo del usuario (CU-004-004) y el usuario tiene su código. Para aceptarla o rechazarla, tiene una cuenta en Keycloak con ese correo verificado. |
| Poscondición | Si acepta, el usuario es miembro del espacio de trabajo con el rol de la invitación y el espacio queda activo; si rechaza, no se une. En ambos casos la invitación deja de existir, el cambio queda en el registro de auditoría y quien invitó recibe una notificación. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Para responder, el usuario inicia sesión con CU-004-001 Iniciar sesión, y el sistema lo devuelve a la invitación. La notificación a quien invitó se entrega según CU-008-001 y CU-008-002. |
| Reglas de negocio | Cualquiera que tenga el código puede ver la vista previa (espacio, quién invitó, rol y vencimiento), que no muestra el correo invitado; el código se acepta con o sin guion y en mayúsculas o minúsculas; solo puede aceptar o rechazar el usuario cuyo correo verificado coincide con el invitado, y para cualquier otra cuenta la invitación se trata como inexistente; una invitación vencida no se puede aceptar, pero sí rechazar; si el usuario ya era miembro, conserva su rol actual; al aceptar o rechazar, la invitación se elimina y el código deja de funcionar; quien invitó recibe una notificación cuando la persona se une o rechaza, salvo que ya no sea miembro del espacio. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Abre el enlace del correo de invitación (o escanea su código QR). |
| 2 | Sistema | Muestra, sin requerir sesión, la invitación: "Te invitaron a {espacio}", quién invitó y con qué rol, el código, la fecha de vencimiento y el botón "Iniciar sesión para unirme". |
| 3 | Usuario | Presiona "Iniciar sesión para unirme". |
| 4 | Keycloak | Autentica al usuario (CU-004-001) y lo devuelve a la aplicación. |
| 5 | Sistema | Verifica que el correo verificado de la cuenta es el invitado y pregunta "¿Unirte a {espacio}?", con el correo invitado, quién invitó, el rol y el vencimiento, y los botones "Unirme a {espacio}" y "Rechazar". |
| 6 | Usuario | Presiona "Unirme a {espacio}". |
| 7 | Sistema | Agrega al usuario como miembro con el rol de la invitación, elimina la invitación y notifica a quien la envió. |
| 8 | Sistema | Selecciona el espacio como activo, informa "Te uniste a {espacio}" y muestra el panel. |
| 9 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario ingresa el código a mano*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Usuario | Ingresa a la página "Unirse a un espacio de trabajo", escribe el código del correo y presiona "Continuar". |
| 1.a.2 | Sistema | Verifica que el código tenga 8 letras y números válidos. |
| 1.a.3 | — | Vuelve al paso 2. |

*1.a.2.a · El código no tiene el formato de un código de invitación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.2.a.1 | Sistema | Indica "Eso no parece un código de invitación. Tiene 8 letras y números, como ABCD-2345.". |
| 1.a.2.a.2 | — | Vuelve al paso 1.a.1. |

*1.b · El usuario ya tiene cuenta y abre la notificación de la invitación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.1 | Usuario | Abre la notificación "Te invitaron a {espacio}". |
| 1.b.2 | — | Vuelve al paso 2. |

*2.a · No existe una invitación con ese código (ya se aceptó, rechazó o revocó, o el espacio se eliminó)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Muestra "No se encontró la invitación" con la opción "Ingresar un código". |
| 2.a.2 | — | Fin del caso de uso. |

*2.b · La invitación venció*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Muestra "Esta invitación venció", con la fecha de vencimiento y la sugerencia de pedirle una nueva a quien invitó. |
| 2.b.2 | — | Fin del caso de uso. |

*2.c · El usuario ya tiene una sesión iniciada*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.c.1 | Sistema | Muestra el botón "Unirme a {espacio}" en lugar de "Iniciar sesión para unirme". |
| 2.c.2 | Usuario | Presiona "Unirme a {espacio}". |
| 2.c.3 | — | Vuelve al paso 5. |

*5.a · La cuenta no tiene el correo invitado o no lo tiene verificado*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Sistema | Muestra "Esta invitación no es para esta cuenta", con el correo de la sesión actual y las opciones "Iniciar sesión con otra cuenta" e "Ir al panel". |
| 5.a.2 | Usuario | Elige "Iniciar sesión con otra cuenta". |
| 5.a.3 | Sistema | Cierra la sesión en la aplicación y en Keycloak. |
| 5.a.4 | — | Vuelve al paso 1. |

*5.b · La invitación venció (con sesión iniciada)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.b.1 | Sistema | Muestra "Esta invitación venció" y ofrece solo "Rechazar" (que sigue como en 6.a) e "Ir al panel". |
| 5.b.2 | Usuario | Presiona "Ir al panel". |
| 5.b.3 | — | Fin del caso de uso. |

*6.a · El usuario rechaza la invitación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Usuario | Presiona "Rechazar". |
| 6.a.2 | Sistema | Pide confirmación: "¿Rechazar la invitación?" "No te unirás a {espacio} y esta invitación dejará de funcionar.". |
| 6.a.3 | Usuario | Confirma con "Rechazar". |
| 6.a.4 | Sistema | Elimina la invitación, notifica a quien la envió y muestra "Invitación rechazada" con la opción "Ir al panel". |
| 6.a.5 | — | Fin del caso de uso. |

*6.a.3.a · El usuario cancela el rechazo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.3.a.1 | Sistema | Cierra la confirmación sin cambios. |
| 6.a.3.a.2 | — | Vuelve al paso 5. |

*7.a · La invitación venció entre que se mostró y se aceptó*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | Informa que la invitación venció y no agrega al usuario. |
| 7.a.2 | — | Fin del caso de uso. |

*7.b · El usuario ya es miembro del espacio de trabajo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.b.1 | Sistema | Conserva el rol actual del usuario, elimina la invitación y no notifica a quien la envió. |
| 7.b.2 | — | Vuelve al paso 8. |

**Prototipo de la interfaz de usuario**

![CU-004-005 · Miembro incorporado después de aceptar la invitación](../../imagenes/prototipo/cu-004-005-pantalla.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Código de invitación (solo en "Unirse a un espacio de trabajo") | Texto | Sí | 8 letras y números del alfabeto de códigos, sin contar guiones ni espacios; sin distinguir mayúsculas de minúsculas |

Las páginas de la invitación y de aceptación no tienen otros campos: muestran el espacio, quién invitó, el rol, el vencimiento y los botones para unirse o rechazar.

Criterios de usabilidad: la invitación se puede ver antes de iniciar sesión, el código se puede escribir con o sin guion y en minúsculas, después de iniciar sesión el usuario vuelve directamente a la invitación, los mensajes explican por qué no se puede usar una invitación y qué hacer, y rechazar pide confirmación.
