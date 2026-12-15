---
id: "CU-004-006"
nombre: "Gestionar miembros y roles"
componente: "004 Espacios de trabajo y usuarios"
core: false
estado: borrador
---

# CU-004-006 Gestionar miembros y roles

## Notas internas

- Incluye abandonar el espacio y transferir la propiedad (reorganización del 14/12/2026; confirmado por el autor el 14/12/2026).
- ~~A confirmar: cambiar el rol o quitar a un miembro. Hoy no hay operaciones para administrar miembros.~~ Corrección (14/12/2026): en `release/0.0.5` existen las operaciones para listar, cambiar el rol, quitar, abandonar y transferir la propiedad.
- Código (rama `release/0.0.5`):
  - `expense/.../application/workspace/`: `ListWorkspaceMembersQuery` (cualquier miembro; dueño primero, después por nombre, los de identidad desconocida al final), `ChangeMemberRoleCommand` (permiso `MANAGE_MEMBERS`), `RemoveMemberCommand` (`MANAGE_MEMBERS` para quitar a otro; `READ_DATA` para quitarse a sí mismo, es decir, abandonar), `TransferWorkspaceOwnershipCommand` (permiso `TRANSFER_OWNERSHIP`, solo el dueño). Todos `RequiredAccess.AnyUser` con verificación en `WorkspaceAccess.find`.
  - Reglas en `Workspace`: `changeRole` (no se puede cambiar el rol del dueño), `removeMember` (no se puede quitar al dueño; tiene que transferir antes), `transferOwnership` (el nuevo dueño tiene que ser miembro y queda `ADMIN`; el anterior queda `ADMIN`; si ya es el dueño, error). Errores: `InvalidMembershipChangeException` (400), `MemberNotFoundException` (404), `UnauthorizedOperationException` (403).
  - Roles y permisos: `WorkspaceRole` (`READ_ONLY`: leer; `MEMBER`: leer y escribir; `ADMIN`: además administrar el espacio y los miembros); el dueño tiene todos los permisos, incluidos `DELETE_WORKSPACE` y `TRANSFER_OWNERSHIP`.
  - Al quitar o abandonar: si el espacio era el espacio por defecto del chatbot del usuario quitado, se pone en `null` (`RemoveMemberHandler`), para que el asistente deje de responder en ese espacio. `WorkspaceSQLRepository.save` invalida la caché de espacios del usuario quitado para que pierda el acceso de inmediato.
  - Eventos y notificaciones (`NotifyWorkspaceMembershipChanges`, categoría `WORKSPACE_MEMBERSHIP`): `MemberRoleChanged` → al miembro afectado ("Tu rol en {workspace} cambió"; no se publica si el rol no cambió); `MemberRemoved` → al quitado ("Te quitaron de {workspace}"), no cuando abandona (actor = destinatario); `WorkspaceOwnershipTransferred` → al nuevo dueño ("Te transfirieron {workspace}"). Nadie recibe aviso de lo que hizo él mismo.
  - Auditoría: objetivo `MEMBER` (con `MemberSnapshot`, el rol anterior) para cambiar rol y quitar; `WORKSPACE` (estado anterior) para transferir.
  - Endpoints (`WorkspaceMemberController`, `WorkspaceMemberControllerDoc`): `GET /workspaces/{workspaceId}/members`, `PATCH /workspaces/{workspaceId}/members/{userId}`, `DELETE /workspaces/{workspaceId}/members/{userId}`, `POST /workspaces/{workspaceId}/transfer-ownership`.
  - Frontend: `/dashboard/workspace/members` (`src/app/dashboard/workspace/members/page.tsx`, "Gestión de miembros"). Rol editable con una lista solo si el usuario puede administrar miembros y la fila no es del dueño; "Quitar" en filas ajenas; "Salir del espacio" en la fila propia si no es el dueño; "Hacer propietario a {nombre}" solo para el dueño. La transferencia usa `confirm({ confirmationText: currentWorkspace.name })`: el botón de confirmar se habilita solo si se escribe el nombre exacto del espacio ("Escribe {nombre} para confirmar.").
- Observación: un administrador puede cambiar su propio rol (por ejemplo, bajarse a Miembro); ni el backend ni el frontend lo impiden. No se documentó como camino aparte.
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
| Identificación | CU-004-006 |
| Nombre | Gestionar miembros y roles |
| Componente | 004 Espacios de trabajo y usuarios |
| Requerimientos | RF-10; RNF transversales (ver 10.4.3) |
| Objetivo | Que los miembros vean quién tiene acceso al espacio de trabajo y con qué rol; que los administradores y el propietario cambien roles y quiten miembros; que cualquier miembro pueda salir del espacio, y que el propietario pueda transferir la propiedad a otro miembro. |
| Descripción | El administrador de un espacio de trabajo compartido quiere ver a los miembros y decidir qué puede hacer cada uno (solo ver, también registrar datos, o también administrar el espacio), y quitar a quien ya no deba tener acceso. Cualquier miembro quiere poder salir de un espacio, y el propietario quiere poder entregarle el espacio a otro miembro, por ejemplo antes de salir. Las personas afectadas reciben una notificación. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario ingresa a "Gestión de miembros" desde la barra lateral. |
| Precondición | El usuario tiene una sesión iniciada y es miembro del espacio de trabajo activo con cualquier rol. Para cambiar roles y quitar miembros, tiene rol Administrador o es el propietario; para transferir la propiedad, es el propietario. |
| Poscondición | Los roles y la lista de miembros quedan actualizados, o la propiedad queda en manos de otro miembro; los usuarios quitados pierden el acceso de inmediato; el cambio queda en el registro de auditoría y los miembros afectados reciben una notificación. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Las altas de miembros se hacen por invitación (CU-004-004 y CU-004-005). Si quien sale o es quitado tenía este espacio como espacio por defecto del chatbot (CU-004-007), esa preferencia queda vacía. Las notificaciones se entregan según CU-008-001 y CU-008-002. Si el espacio que el usuario abandona era el activo, se selecciona otro (CU-004-003). |
| Reglas de negocio | Los roles son Solo lectura (ve cuentas, movimientos, gastos recurrentes e informes), Miembro (además crea, edita y elimina) y Administrador (además cambia la configuración del espacio y gestiona los miembros); el propietario tiene todos los permisos, incluso eliminar el espacio y transferir la propiedad; cualquier miembro puede ver la lista de miembros; solo los administradores y el propietario cambian roles y quitan miembros; nadie puede cambiar el rol del propietario ni quitarlo; el propietario no puede salir del espacio sin antes transferir la propiedad; solo el propietario transfiere la propiedad, y solo a un miembro del espacio; el nuevo propietario queda como Administrador y el anterior sigue como Administrador; cualquier miembro que no sea el propietario puede salir del espacio; quien sale o es quitado pierde el acceso de inmediato y, si tenía este espacio como espacio por defecto del chatbot, la preferencia se vacía; se notifica al miembro cuyo rol cambió, al miembro quitado y al nuevo propietario, y nadie recibe aviso de lo que hizo él mismo; la lista muestra primero al propietario y después a los demás por nombre. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Ingresa a "Gestión de miembros". |
| 2 | Sistema | Muestra los miembros del espacio activo con su nombre, su correo, su rol y las marcas "Propietario" y "Tú", junto con la descripción de cada rol; a los administradores y al propietario les permite elegir el rol de cada miembro que no sea el propietario. |
| 3 | Usuario | Elige un rol nuevo para un miembro. |
| 4 | Sistema | Cambia el rol, notifica al miembro afectado e informa "Se actualizó el rol de {nombre}". |
| 5 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*2.a · No hay un espacio de trabajo activo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Muestra "Selecciona un espacio de trabajo para gestionar sus miembros.". |
| 2.a.2 | — | Fin del caso de uso. |

*2.b · El usuario tiene rol Solo lectura o Miembro*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.b.1 | Sistema | Muestra la lista con los roles en modo de solo lectura y ofrece únicamente "Salir del espacio" en la fila del propio usuario (que sigue como en 3.b). |
| 2.b.2 | — | Fin del caso de uso. |

*3.a · El usuario quita a un miembro*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Presiona "Quitar a {nombre}" en la fila de otro miembro. |
| 3.a.2 | Sistema | Pide confirmación: "Quitar miembro" "¿Quitar a {nombre} de {espacio}? Perderá el acceso de inmediato.". |
| 3.a.3 | Usuario | Confirma con "Quitar". |
| 3.a.4 | Sistema | Quita al miembro, vacía su espacio por defecto del chatbot si era este, le envía la notificación "Te quitaron de {espacio}" e informa "Se quitó a {nombre}". |
| 3.a.5 | — | Fin del caso de uso. |

*3.b · El usuario sale del espacio de trabajo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Usuario | Presiona "Salir del espacio" en su propia fila. |
| 3.b.2 | Sistema | Pide confirmación: "Salir del espacio de trabajo" "¿Salir de {espacio}? Alguien tendrá que agregarte de nuevo para recuperar el acceso.". |
| 3.b.3 | Usuario | Confirma con "Salir del espacio". |
| 3.b.4 | Sistema | Quita al usuario del espacio, vacía su espacio por defecto del chatbot si era este, informa "Saliste de {espacio}", selecciona otro espacio como activo y muestra el panel. |
| 3.b.5 | — | Fin del caso de uso. |

*3.c · El propietario transfiere la propiedad*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.c.1 | Usuario | Presiona "Hacer propietario a {nombre}" en la fila de otro miembro. |
| 3.c.2 | Sistema | Pide confirmación con el mensaje "¿Hacer a {nombre} propietario de {espacio}? Seguirás como administrador, pero solo el nuevo propietario podrá eliminar el espacio o volver a transferirlo." y solicita escribir el nombre del espacio para habilitar el botón "Transferir propiedad". |
| 3.c.3 | Usuario | Escribe el nombre exacto del espacio y presiona "Transferir propiedad". |
| 3.c.4 | Sistema | Hace propietario al miembro elegido con rol Administrador, deja al usuario como Administrador, le envía al nuevo propietario la notificación "Te transfirieron {espacio}" e informa "{nombre} ahora es el propietario". |
| 3.c.5 | — | Fin del caso de uso. |

*3.d · El usuario cancela una confirmación (quitar, salir o transferir)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.d.1 | Sistema | Cierra la confirmación sin hacer cambios. |
| 3.d.2 | — | Vuelve al paso 2. |

*3.e · El propietario quiere salir del espacio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.e.1 | Sistema | No ofrece "Salir del espacio" en la fila del propietario e indica "Como propietario puedes hacer todo, incluso eliminar el espacio de trabajo. Para salir, primero transfiere la propiedad a otro miembro.". |
| 3.e.2 | — | Vuelve al paso 2. |

*4.a · La operación no se puede realizar (el miembro ya no pertenece al espacio, el usuario perdió el permiso o se intenta cambiar o quitar al propietario)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Rechaza el cambio y muestra el aviso "Algo salió mal" con el motivo. |
| 4.a.2 | — | Vuelve al paso 2. |

**Prototipo de la interfaz de usuario**

![CU-004-006 · Gestión de miembros](../../imagenes/prototipo/cu-004-006-pantalla.png)

![CU-004-006 · Cambio del rol de un miembro](../../imagenes/prototipo/cu-004-006-rol.png)

![CU-004-006 · Cambio del rol de una invitación pendiente](../../imagenes/prototipo/cu-004-006-rol-invitacion.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Rol (por miembro) | Lista (Solo lectura, Miembro, Administrador) | Sí | Editable solo por administradores y el propietario; no se muestra como editable en la fila del propietario |
| Confirmación de transferencia | Texto | Sí | Debe coincidir exactamente con el nombre del espacio de trabajo |

La pantalla muestra además, debajo de la lista, la descripción de cada rol y, para administradores y propietario, la sección "Invitaciones" de CU-004-004.

Criterios de usabilidad: cada acción aparece solo para quien puede hacerla, las acciones destructivas piden confirmación, la transferencia exige escribir el nombre del espacio para evitar errores, se explica qué permite cada rol y el resultado de cada acción se informa con un mensaje breve.
