---
id: "CU-004-004"
nombre: "Invitar miembro a un espacio de trabajo"
componente: "004 Espacios de trabajo y usuarios"
core: false
estado: borrador
---

# CU-004-004 Invitar miembro a un espacio de trabajo

## Notas internas

- ~~No implementado: invitación por email, dentro del MVP.~~ Corrección (14/12/2026): está implementado en `release/0.0.5` (invitación por correo con enlace, QR y código; listar, modificar y revocar).
- Código (rama `release/0.0.5`):
  - Comandos y consultas en `expense/.../application/invitation/`: `CreateInvitationCommand`, `ListInvitationsQuery`, `UpdateInvitationCommand`, `RevokeInvitationCommand`. Todos con `RequiredAccess.AnyUser` y verificación propia del permiso `MANAGE_MEMBERS` (`ADMIN` y dueño) con `WorkspaceAccess.find`.
  - Endpoints (`WorkspaceInvitationController`, `WorkspaceInvitationControllerDoc`): `GET/POST /workspaces/{workspaceId}/invitations`, `PATCH/DELETE /workspaces/{workspaceId}/invitations/{invitationId}`.
  - Dominio: `Invitation` (vencimiento por defecto 7 días, `DEFAULT_VALIDITY`; máximo un mes calendario, `maxExpiry`; debe ser futuro, si no `InvalidInvitationExpiryException`; correo normalizado en minúsculas). `InvitationCode`: 8 caracteres del alfabeto `ABCDEFGHJKMNPQRSTUVWXYZ23456789` (sin I, L, O, 0 ni 1); se acepta con o sin guion y en minúsculas.
  - Errores: `AlreadyMemberException` (409, el correo pertenece a un miembro), `InvitationAlreadyPendingException` (409, ya hay una invitación vigente para ese correo); una vencida se reemplaza. `InvitationNotFoundException` (404) al modificar o revocar una que no existe en el espacio.
  - Correo: `InvitationEmailNotifier` arma el correo (HTML con botón, QR del enlace y texto plano) en el idioma del que invita (`uiLanguage`, `en` o `es`; si no, inglés) y lo guarda en la cola `EmailOutbox` dentro de la misma transacción. El enlace es `<frontend>/join/<código>`; el código también se ingresa en `<frontend>/join`. Textos en `web/src/main/resources/i18n/emails/messages_es.properties` (asunto "{0} te invitó a unirte a {1} en QuickExpense").
  - Envío: `EmailOutboxDispatcher` envía en segundo plano apenas se confirma la transacción y cada 30 s; si falla, reintenta a los 1 min, 5 min, 30 min, 2 h y 6 h (`EmailOutboxProperties.backoff`) y después lo da por perdido (`markDead`). Los correos enviados se borran a los 2 días (contienen códigos) y los perdidos a los 7.
  - Notificación en la aplicación: `NotifyInvitationReceived` avisa (tipo `INVITATION_RECEIVED`, categoría `INVITATIONS`) a los usuarios que ya existen con ese correo verificado y que no son miembros; abre `/join/<código>`.
  - Modificar no reenvía el correo; un vencimiento nuevo se cuenta desde ahora y renueva una invitación vencida.
  - Auditoría: objetivo `INVITATION`; se guarda `InvitationSnapshot` (correo, rol, vencimiento) sin el código, porque todos los miembros ven el registro.
  - Frontend: sección "Invitaciones" (`src/app/dashboard/workspace/members/InvitationsSection.tsx`) dentro de "Gestión de miembros", visible solo para administradores y propietario; diálogo `InvitationDialog.tsx` (opciones de validez 1, 3, 7, 14 y 28 días; por defecto 7; al editar, "Mantener la actual" si no venció). El correo no se puede cambiar en una invitación existente: hay que revocarla e invitar de nuevo.
- Observación: los mensajes de error del backend (por ejemplo, "... already has a pending invitation ...") se muestran en inglés tal cual (`useErrorMessage`). La ficha los describe en lenguaje de usuario.
- Duda para el autor: el frontend limita la validez a 28 días aunque el backend acepta hasta un mes calendario. Se documentó el formulario (28 días) y la regla del backend (un mes).
- Observación: el correo en español usa voseo ("escaneá", "podés"), mientras que la interfaz usa tuteo ("Selecciona", "Ingresa"). No afecta la ficha.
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
| Identificación | CU-004-004 |
| Nombre | Invitar miembro a un espacio de trabajo |
| Componente | 004 Espacios de trabajo y usuarios |
| Requerimientos | RF-10; RNF transversales (ver 10.4.3) |
| Objetivo | Que un administrador o el propietario invite a una persona por correo a unirse al espacio de trabajo con un rol, y pueda seguir, modificar o revocar las invitaciones que todavía no se respondieron. |
| Descripción | El administrador de un espacio de trabajo compartido quiere invitar a otra persona con su correo para que se una con el rol que él elige. La persona recibe un correo con un enlace, un código QR y un código para unirse, aunque todavía no tenga cuenta. Mientras la invitación no se responda, el administrador puede verla en la lista con su vencimiento y su código, cambiarle el rol o el vencimiento, copiar el código para compartirlo por otro medio o revocarla. |
| Actores primarios | Usuario |
| Actores secundarios | Servidor de correo |
| Evento disparador | El usuario presiona "Invitar" en la sección "Invitaciones" de "Gestión de miembros". |
| Precondición | El usuario tiene una sesión iniciada y es miembro del espacio de trabajo activo con rol Administrador o es su propietario. |
| Poscondición | La invitación queda registrada con su código y su vencimiento, el correo de invitación queda en cola para su envío y el cambio queda en el registro de auditoría; si el correo invitado ya pertenece a un usuario con el correo verificado, ese usuario recibe además una notificación en la aplicación. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | La persona invitada responde la invitación en CU-004-005 Aceptar o rechazar invitación a un espacio de trabajo. La notificación al usuario invitado se entrega según CU-008-001 y sus canales según CU-008-002. |
| Reglas de negocio | Solo los administradores y el propietario pueden ver, crear, modificar y revocar invitaciones; el correo invitado no necesita pertenecer a un usuario y se guarda en minúsculas; no se puede invitar un correo que ya pertenece a un miembro del espacio; no se puede invitar un correo que ya tiene una invitación vigente al espacio; si el correo tiene una invitación vencida, la nueva la reemplaza; la invitación vence por defecto a los 7 días y como máximo un mes después de crearse o modificarse, y el vencimiento debe ser futuro; el código tiene 8 letras y números sin caracteres confundibles, y por sí solo no alcanza para unirse; el correo se escribe en el idioma de quien invita; modificar una invitación no reenvía el correo, y un vencimiento nuevo renueva una invitación vencida; el correo de una invitación existente no se puede cambiar; las invitaciones aceptadas, rechazadas o revocadas dejan de existir; si el envío del correo falla, se reintenta hasta cinco veces con esperas crecientes; el registro de auditoría guarda el correo, el rol y el vencimiento, pero no el código. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Ingresa a "Gestión de miembros". |
| 2 | Sistema | Muestra los miembros y la sección "Invitaciones" con las invitaciones pendientes y vencidas: correo, quién la envió y cuándo, rol, vencimiento y código. |
| 3 | Usuario | Presiona "Invitar". |
| 4 | Sistema | Muestra el formulario "Invitar a alguien" con el rol "Miembro" y la validez de 7 días precargados. |
| 5 | Usuario | Ingresa el correo electrónico, elige el rol y la validez, y presiona "Enviar invitación". |
| 6 | Sistema | Valida los datos, registra la invitación con un código nuevo y deja en cola el correo de invitación con el enlace, el código QR y el código. |
| 7 | Sistema | Informa "Invitación enviada a {correo}" y muestra la invitación en la lista. |
| 8 | Servidor de correo | Entrega el correo de invitación a la persona invitada. |
| 9 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*2.a · El usuario no es administrador ni propietario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Muestra solo la lista de miembros, sin la sección "Invitaciones". |
| 2.a.2 | — | Fin del caso de uso. |

*3.a · El usuario elige modificar una invitación existente*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Presiona el botón de edición de la invitación. |
| 3.a.2 | Sistema | Muestra el formulario "Editar invitación" con el rol actual y la validez; si la invitación no venció, ofrece "Mantener la actual" y, si venció, pide elegir una validez nueva. |
| 3.a.3 | Usuario | Cambia el rol o la validez y presiona "Guardar". |
| 3.a.4 | Sistema | Guarda los cambios sin enviar otro correo e informa "Invitación de {correo} actualizada". |
| 3.a.5 | — | Fin del caso de uso. |

*3.b · El usuario elige revocar una invitación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Usuario | Presiona el botón para revocar la invitación. |
| 3.b.2 | Sistema | Pide confirmación: "¿Revocar la invitación?" "{correo} ya no podrá unirse a {espacio} con esta invitación.". |
| 3.b.3 | Usuario | Confirma con "Revocar". |
| 3.b.4 | Sistema | Elimina la invitación e informa "Invitación de {correo} revocada". |
| 3.b.5 | — | Fin del caso de uso. |

*3.c · El usuario copia el código de una invitación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.c.1 | Usuario | Presiona "Copiar código" en la invitación. |
| 3.c.2 | Sistema | Copia el código al portapapeles y muestra "Copiado"; si no puede copiarlo, informa "No se pudo copiar el código". |
| 3.c.3 | — | Vuelve al paso 2. |

*5.a · El usuario cancela el formulario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 5.a.1 | Usuario | Presiona "Cancelar". |
| 5.a.2 | Sistema | Cierra el formulario sin guardar cambios. |
| 5.a.3 | — | Vuelve al paso 2. |

*6.a · El correo no tiene un formato válido*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Sistema | Indica "Ingresa un correo electrónico válido" junto al campo. |
| 6.a.2 | — | Vuelve al paso 5. |

*6.b · El correo pertenece a un miembro del espacio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.b.1 | Sistema | Informa en el formulario que el correo ya pertenece a un miembro del espacio de trabajo y no crea la invitación. |
| 6.b.2 | — | Vuelve al paso 5. |

*6.c · El correo ya tiene una invitación vigente al espacio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.c.1 | Sistema | Informa en el formulario que ya existe una invitación pendiente para ese correo y no crea otra. |
| 6.c.2 | — | Vuelve al paso 5. |

*6.d · El correo tiene una invitación vencida al espacio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.d.1 | Sistema | Elimina la invitación vencida y registra la nueva en su lugar. |
| 6.d.2 | — | Vuelve al paso 7. |

*6.e · El vencimiento no es válido (pasado o a más de un mes)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.e.1 | Sistema | Informa que la invitación debe vencer en el futuro y como máximo dentro de un mes, y no la guarda. |
| 6.e.2 | — | Vuelve al paso 5. |

*6.f · El usuario dejó de tener permiso para administrar miembros*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.f.1 | Sistema | Rechaza la operación e informa el error en el formulario. |
| 6.f.2 | — | Fin del caso de uso. |

*6.g · El correo invitado pertenece a un usuario con cuenta y el correo verificado*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.g.1 | Sistema | Además del correo, envía al usuario invitado la notificación "Te invitaron a {espacio}", que abre la invitación. |
| 6.g.2 | — | Vuelve al paso 7. |

*8.a · El servidor de correo no está disponible o rechaza el envío*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 8.a.1 | Sistema | Reintenta el envío al cabo de 1 minuto, 5 minutos, 30 minutos, 2 horas y 6 horas. |
| 8.a.2 | Sistema | Si todos los intentos fallan, deja de intentar; la invitación sigue vigente y el usuario puede compartir el código por otro medio (3.c). |
| 8.a.3 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-004-004 · Invitación de un miembro por correo electrónico](../../imagenes/prototipo/cu-004-004-pantalla.png)

![CU-004-004 · Invitación pendiente en la gestión de miembros](../../imagenes/prototipo/cu-004-004-pendiente.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Correo electrónico (solo al invitar) | Correo electrónico | Sí | Formato de correo válido; no debe pertenecer a un miembro ni tener una invitación vigente al espacio |
| Rol | Lista (Solo lectura, Miembro, Administrador) | Sí | Uno de los tres roles; por defecto, Miembro |
| Válida por | Lista (1, 3, 7, 14 o 28 días; al editar, también "Mantener la actual") | Sí | Por defecto, 7 días; el vencimiento debe ser futuro y a no más de un mes |

El correo de invitación, escrito en el idioma de quien invita, tiene el asunto "{quien invita} te invitó a unirte a {espacio} en QuickExpense", el botón "Unirme a {espacio}", un código QR con el mismo enlace, el código para ingresarlo a mano, la fecha de vencimiento y la aclaración de que solo se puede aceptar iniciando sesión con el correo invitado.

Criterios de usabilidad: el formulario explica qué puede hacer cada rol y en qué fecha vencerá la invitación, avisa que el correo se envía de inmediato y que la dirección no necesita tener cuenta, el código se muestra con un guion para leerlo mejor y se puede copiar con un clic, y revocar pide confirmación.
