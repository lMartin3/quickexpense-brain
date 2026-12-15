---
id: "CU-004-002"
nombre: "Gestionar espacios de trabajo"
componente: "004 Espacios de trabajo y usuarios"
core: false
estado: borrador
---

# CU-004-002 Gestionar espacios de trabajo

## Notas internas

- Código (rama `release/0.0.5`):
  - Comandos: `CreateWorkspaceCommand` (`RequiredAccess.AnyUser`; el creador queda como dueño y con rol `ADMIN`; zona horaria por defecto `America/Argentina/Buenos_Aires` si no se envía), `UpdateWorkspaceCommand` (actualización parcial; permiso `MANAGE_WORKSPACE`, que tienen `ADMIN` y el dueño), `DeleteWorkspaceCommand` (permiso `DELETE_WORKSPACE`, solo el dueño; borra también las invitaciones del espacio). Consultas: `ListWorkspacesQuery`, `GetWorkspaceQuery`.
  - `WorkspaceAccess.find`: si el espacio no existe o el usuario no es miembro, `WorkspaceNotFoundException` (404, para no revelar qué espacios existen); si es miembro sin el permiso, `UnauthorizedOperationException` (403).
  - Endpoints: `GET/POST /workspaces`, `GET/PATCH/DELETE /workspaces/{id}` (`WorkspaceController`, `WorkspaceControllerDoc`).
  - Validaciones del dominio: `Name` (no vacío, máximo 200 caracteres), `Description` (no en blanco), `HexColor` (3 o 6 dígitos hexadecimales, sin `#`), `ZoneId` válido. Campo `monthlyReportEnabled` (por defecto `true`) habilita el reporte mensual (CU-007-003).
  - Auditoría: los tres comandos tienen `auditTarget` de tipo `WORKSPACE`; modificar y eliminar guardan el estado anterior (`auditTrail.recordPrevious`).
  - Frontend: diálogo "Crear un espacio de trabajo" desde el selector (`WorkspaceSwitcher.tsx`) y página `/dashboard/workspace/settings` ("Configuración del espacio"); ambos usan `src/components/workspace-form.tsx` (zod: nombre obligatorio, color hexadecimal). El interruptor "Reporte mensual" solo aparece al editar. Al crear, el espacio nuevo queda activo (`WorkspaceContext.createWorkspace`). Al eliminar, si era el activo se selecciona el primero que quede y se vuelve a `/dashboard`.
  - El botón de editar (lápiz) del selector se oculta a quien no puede administrar el espacio; la página de configuración se muestra en solo lectura con el aviso "Solo los administradores y el propietario pueden cambiar esta configuración."; "Eliminar espacio de trabajo" solo se muestra al propietario.
- Observación (posible bug, no verificado en ejecución): las tablas `accounts`, `account_categories`, `journal_entries`, `journal_categories`, `documents`, `recurring_expenses`, `recurring_expense_instances`, `reconciliations` y `account_reconciliation_reminders` tienen clave foránea a `workspaces` **sin** `ON DELETE CASCADE`, y `DeleteWorkspaceHandler` solo borra las invitaciones. Eliminar un espacio que ya tiene datos probablemente falle con un error de integridad (no mapeado en `ApiExceptionHandler`, sería un 500). No hay prueba de integración que lo cubra. **Pregunta al autor:** ¿qué debería pasar con los datos al eliminar un espacio? La ficha no lo menciona hasta que se decida.
- Observación: el espacio por defecto del chatbot (`user_settings.default_chatbot_workspace_id`) no se limpia al eliminar el espacio (sí al quitar o abandonar, ver CU-004-006). El bot de Telegram responde que el usuario no pertenece al espacio. No se documentó como regla.
- Observación: desde el frontend no se puede borrar la descripción una vez cargada: si se deja vacía, `workspace-form.tsx` la manda como `undefined`, el `PATCH` la omite y el backend conserva la anterior. No se documentó.
- Observación: el frontend no limita el nombre a 200 caracteres; si se supera, el backend responde con el mensaje en inglés "Name must not be longer than 200 characters", que se muestra tal cual. En general, los mensajes de error del backend se muestran sin traducir (`useErrorMessage`).
- Decisión tomada al redactar: crear, editar y eliminar van en un solo CU (como dice el nombre en 10.5.1). La creación es el escenario principal; editar y eliminar son caminos alternativos.
- Posible relación a proponer (no agregada): el interruptor "Reporte mensual" habilita CU-007-003 Enviar el reporte mensual automáticamente.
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
| Identificación | CU-004-002 |
| Nombre | Gestionar espacios de trabajo |
| Componente | 004 Espacios de trabajo y usuarios |
| Requerimientos | RF-09; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario cree espacios de trabajo para separar sus finanzas (por ejemplo, las personales de las de su hogar), y que los administradores mantengan su configuración y el propietario pueda eliminarlos. |
| Descripción | El usuario quiere crear un espacio de trabajo con un nombre, una descripción, un color y una zona horaria para registrar ahí sus cuentas y movimientos por separado. Quien crea el espacio queda como su propietario. Más adelante, los administradores y el propietario pueden cambiar esos datos y activar o desactivar el reporte mensual de gastos que reciben los miembros. Solo el propietario puede eliminar el espacio. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario elige "Crear espacio de trabajo" en el selector de espacios de trabajo o en el panel, o abre "Configuración del espacio" para editar o eliminar el espacio activo. |
| Precondición | El usuario tiene una sesión iniciada (CU-004-001). Para editar, es miembro del espacio de trabajo activo con rol Administrador o es su propietario; para eliminar, es su propietario. |
| Poscondición | El espacio de trabajo queda creado con el usuario como propietario y seleccionado como activo, o queda modificado, o queda eliminado junto con sus invitaciones pendientes; cada cambio queda en el registro de auditoría del espacio. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | El espacio recién creado pasa a ser el espacio activo (CU-004-003); al eliminar el espacio activo, el sistema selecciona otro. El indicador "Reporte mensual" define si los miembros reciben el reporte de CU-007-003 Enviar el reporte mensual automáticamente. Los miembros se invitan y administran en CU-004-004 y CU-004-006. |
| Reglas de negocio | Cualquier usuario con sesión puede crear un espacio de trabajo y queda como propietario con rol Administrador; el nombre es obligatorio y tiene como máximo 200 caracteres; la descripción es opcional; el color es un código hexadecimal de 3 o 6 dígitos; la zona horaria es una zona válida (por defecto, la del navegador al crear; si no se indica, America/Argentina/Buenos_Aires) y define cuándo empieza un nuevo día en el espacio; el reporte mensual está activado al crear el espacio; solo los administradores y el propietario pueden editar el espacio; solo el propietario puede eliminarlo; al eliminar el espacio se eliminan sus invitaciones; un usuario que no es miembro no puede ver ni modificar el espacio, y el sistema responde como si no existiera. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Abre el selector de espacios de trabajo de la barra lateral y elige "Crear espacio de trabajo". |
| 2 | Sistema | Muestra el formulario "Crear un espacio de trabajo" con la zona horaria del navegador precargada. |
| 3 | Usuario | Ingresa el nombre y, opcionalmente, la descripción; elige el color y la zona horaria, y presiona "Crear espacio de trabajo". |
| 4 | Sistema | Valida los datos y crea el espacio de trabajo con el usuario como propietario. |
| 5 | Sistema | Selecciona el espacio nuevo como espacio activo, cierra el formulario y muestra el panel con sus datos. |
| 6 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario no pertenece a ningún espacio de trabajo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Muestra en el panel el mensaje "No hay un espacio de trabajo seleccionado" con el botón "Crea tu primer espacio de trabajo". |
| 1.a.2 | Usuario | Presiona "Crea tu primer espacio de trabajo". |
| 1.a.3 | — | Vuelve al paso 2. |

*1.b · El usuario quiere editar el espacio de trabajo activo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.1 | Usuario | Elige "Configuración del espacio" en el selector o en la barra lateral. |
| 1.b.2 | Sistema | Muestra el formulario con el nombre, la descripción, el color, la zona horaria y el interruptor "Reporte mensual". |
| 1.b.3 | Usuario | Modifica los datos y presiona "Guardar cambios". |
| 1.b.4 | Sistema | Valida los datos, guarda los cambios y muestra el mensaje "Espacio de trabajo actualizado". |
| 1.b.5 | — | Fin del caso de uso. |

*1.c · El usuario no es administrador ni propietario del espacio*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.c.1 | Sistema | Muestra la configuración del espacio en modo de solo lectura, con el aviso "Solo los administradores y el propietario pueden cambiar esta configuración.", y no ofrece guardar ni eliminar. |
| 1.c.2 | — | Fin del caso de uso. |

*1.d · El propietario quiere eliminar el espacio de trabajo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.d.1 | Usuario | En "Configuración del espacio", presiona "Eliminar espacio de trabajo". |
| 1.d.2 | Sistema | Pide confirmación con el mensaje "¿Seguro que quieres eliminar "{nombre}"?". |
| 1.d.3 | Usuario | Confirma la eliminación. |
| 1.d.4 | Sistema | Elimina el espacio de trabajo y sus invitaciones, selecciona otro espacio como activo si el eliminado lo era, muestra el mensaje "Espacio de trabajo eliminado" y vuelve al panel. |
| 1.d.5 | — | Fin del caso de uso. |

*1.d.3.a · El usuario cancela la eliminación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.d.3.a.1 | Sistema | Cierra la confirmación sin eliminar nada. |
| 1.d.3.a.2 | — | Fin del caso de uso. |

*3.a · El nombre está vacío o el color no es válido*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Sistema | Indica junto al campo "El nombre del espacio de trabajo es obligatorio" o "Ingresa un color hexadecimal como #3B82F6", y no envía el formulario. |
| 3.a.2 | — | Vuelve al paso 3. |

*3.b · El usuario cancela la creación*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.b.1 | Usuario | Presiona "Cancelar". |
| 3.b.2 | Sistema | Cierra el formulario sin crear el espacio. |
| 3.b.3 | — | Fin del caso de uso. |

*4.a · El sistema rechaza los datos (por ejemplo, un nombre de más de 200 caracteres o una zona horaria inválida)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Muestra el error en el formulario y no guarda los cambios. |
| 4.a.2 | — | Vuelve al paso 3. |

*4.b · El usuario ya no tiene permiso sobre el espacio (al editar o eliminar)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.b.1 | Sistema | Rechaza la operación porque el usuario dejó de ser miembro, ya no tiene el rol necesario o no es el propietario, y muestra el error en el formulario. |
| 4.b.2 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-004-002 · Configuración del espacio de trabajo](../../imagenes/prototipo/cu-004-002-pantalla.png)

![CU-004-002 · Creación de un espacio de trabajo](../../imagenes/prototipo/cu-004-002-crear.png)

| Campo | Tipo | Obligatorio | Validación |
| --- | --- | --- | --- |
| Nombre del espacio de trabajo | Texto | Sí | No vacío; hasta 200 caracteres |
| Descripción | Texto largo | No | Sin validación adicional |
| Color del espacio de trabajo | Color (selector con colores predefinidos) | Sí | Código hexadecimal de 3 o 6 dígitos |
| Zona horaria | Lista con búsqueda | No | Zona horaria válida; por defecto, la del navegador |
| Reporte mensual (solo al editar) | Interruptor | No | Activado por defecto |

Criterios de usabilidad: el mismo formulario sirve para crear (en un diálogo) y para editar (en una página), los errores se indican junto al campo, "Restablecer" descarta los cambios no guardados, la eliminación pide confirmación y los controles que el rol del usuario no permite se ocultan o quedan deshabilitados.
