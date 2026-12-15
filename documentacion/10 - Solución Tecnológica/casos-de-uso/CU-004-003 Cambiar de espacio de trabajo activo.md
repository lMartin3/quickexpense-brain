---
id: "CU-004-003"
nombre: "Cambiar de espacio de trabajo activo"
componente: "004 Espacios de trabajo y usuarios"
core: false
estado: borrador
---

# CU-004-003 Cambiar de espacio de trabajo activo

## Notas internas

- Código (rama `release/0.0.5`):
  - Frontend: selector `src/components/WorkspaceSwitcher.tsx` (barra lateral) y contexto `src/context/WorkspaceContext.tsx` (`selectWorkspace`, `fetchWorkspaces`). La selección se guarda en la cookie `quickexpense_workspace_id` (un año, `src/utils/workspaceCookie.ts`). Al cambiar, `queryClient.invalidateQueries()` vuelve a pedir todos los datos.
  - `src/utils/apiFetch.ts` agrega la cabecera `X-Workspace` con el id guardado; el proxy (`src/app/api/proxy/[...path]/route.ts`) también la toma de la cookie.
  - Backend: `WorkspaceAuthenticationFilter` lee `X-Workspace` y solo lo usa si el usuario pertenece a ese espacio (`UserWorkspaceCache`); si no, lo ignora como si no se hubiera enviado. Las operaciones que necesitan espacio fallan con `WorkspaceContextMissingException` ("Workspace context is missing", 400). `AuthorizationMiddleware` verifica el permiso del rol para los mensajes `RequiredAccess.InWorkspace`.
  - `apiFetch.detectRejectedWorkspace`: si una respuesta 400 dice "Workspace context is missing" y la solicitud llevaba un espacio, borra la cookie y emite `quickexpense:workspace-rejected`; `WorkspaceContext` muestra el aviso `workspaces.toasts.accessLost` ("Ya no tienes acceso a {name}, así que se seleccionó otro espacio de trabajo."), recarga la lista y selecciona el primero.
  - Al cargar: si la cookie apunta a un espacio que ya no está en la lista, selecciona el primero; si no hay cookie, selecciona el primero; si no hay espacios, ninguno.
  - La barra lateral oculta las secciones con `requiresWorkspace` mientras no hay espacio activo (`app-sidebar.tsx`).
- El espacio activo es por navegador (cookie), no se guarda en el servidor. El chatbot de Telegram no usa el espacio activo: usa el espacio por defecto del chatbot de las preferencias (CU-004-007).
- Desde el selector también se llega a crear un espacio (CU-004-002) y a "Configuración del espacio" (lápiz por espacio, solo si el usuario puede administrarlo; al editar otro espacio, primero lo selecciona como activo).
- No hay endpoint ni comando propio: el cambio es del frontend; el backend solo valida la cabecera en cada solicitud. No hay registro de auditoría del cambio.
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
| Identificación | CU-004-003 |
| Nombre | Cambiar de espacio de trabajo activo |
| Componente | 004 Espacios de trabajo y usuarios |
| Requerimientos | RF-09; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario elija sobre qué espacio de trabajo opera la aplicación web, de modo que todas las pantallas muestren y modifiquen solo los datos de ese espacio. |
| Descripción | El usuario que pertenece a varios espacios de trabajo quiere pasar de uno a otro desde la barra lateral para ver y registrar los datos de cada uno sin mezclarlos. La aplicación recuerda el último espacio elegido en el navegador y lo vuelve a abrir en el siguiente ingreso. Si el espacio elegido deja de estar disponible porque el usuario salió, lo quitaron o se eliminó, la aplicación avisa y selecciona otro. |
| Actores primarios | Usuario |
| Actores secundarios | Ninguno |
| Evento disparador | El usuario abre el selector de espacios de trabajo de la barra lateral y elige un espacio distinto del activo. |
| Precondición | El usuario tiene una sesión iniciada (CU-004-001) y es miembro, con cualquier rol, de al menos un espacio de trabajo. |
| Poscondición | El espacio elegido queda como espacio activo en el navegador, todas las pantallas muestran sus datos y las operaciones siguientes se hacen sobre él. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Desde el selector también se puede crear un espacio o abrir su configuración (CU-004-002 Gestionar espacios de trabajo). El espacio activo vale solo para la aplicación web: el chatbot de Telegram trabaja sobre el espacio por defecto que el usuario elige en CU-004-007 Configurar preferencias de usuario. Lo que el usuario puede hacer en el espacio activo depende de su rol en él. |
| Reglas de negocio | El selector muestra solo los espacios de trabajo a los que el usuario pertenece; el espacio activo se recuerda en el navegador; si no hay uno recordado o el recordado ya no está disponible, se selecciona el primero de la lista; el sistema ignora un espacio al que el usuario no pertenece, y las operaciones que necesitan un espacio fallan como si no se hubiera elegido ninguno; sin espacio activo, las secciones que dependen de él no se muestran. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Abre el selector de espacios de trabajo de la barra lateral. |
| 2 | Sistema | Muestra la lista "Espacios de trabajo" con el nombre y el color de cada espacio al que pertenece el usuario y marca el espacio activo. |
| 3 | Usuario | Elige otro espacio de la lista. |
| 4 | Sistema | Marca el espacio elegido como activo, lo recuerda en el navegador y vuelve a cargar los datos de la pantalla con los de ese espacio. |
| 5 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · Es el primer ingreso o el espacio recordado ya no está disponible*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Al cargar el panel, selecciona automáticamente el primer espacio de la lista y lo recuerda en el navegador. |
| 1.a.2 | — | Fin del caso de uso. |

*2.a · El usuario no pertenece a ningún espacio de trabajo*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 2.a.1 | Sistema | Muestra "No hay espacios de trabajo disponibles" en el selector y, en el panel, "No hay un espacio de trabajo seleccionado" con el botón "Crea tu primer espacio de trabajo"; oculta las secciones que requieren un espacio. |
| 2.a.2 | Usuario | Elige crear un espacio de trabajo (CU-004-002). |
| 2.a.3 | — | Fin del caso de uso. |

*3.a · El usuario elige editar un espacio desde el selector*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 3.a.1 | Usuario | Presiona el botón de edición de un espacio que administra. |
| 3.a.2 | Sistema | Selecciona ese espacio como activo y abre "Configuración del espacio" (CU-004-002). |
| 3.a.3 | — | Fin del caso de uso. |

*4.a · Durante el uso, el espacio activo deja de estar disponible (el usuario salió, lo quitaron o el espacio se eliminó)*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 4.a.1 | Sistema | Detecta que ya no puede operar sobre el espacio activo y muestra el aviso "Ya no tienes acceso a {nombre}, así que se seleccionó otro espacio de trabajo.". |
| 4.a.2 | Sistema | Vuelve a cargar la lista de espacios, selecciona el primero disponible (o ninguno, si no queda ninguno) y vuelve a cargar los datos. |
| 4.a.3 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-004-003 · Selector de espacio de trabajo](../../imagenes/prototipo/cu-004-003-pantalla.png)

El caso de uso no tiene formulario: el selector de la barra lateral muestra el espacio activo (nombre, color y descripción) y, al abrirse, la lista de espacios con una marca en el activo, un botón de edición en los que el usuario administra y las opciones "Crear espacio de trabajo" y "Configuración del espacio".

Criterios de usabilidad: el espacio activo está siempre visible en la barra lateral con su color, el cambio se hace en un solo clic y se recuerda entre sesiones, y si el espacio deja de estar disponible el sistema avisa y elige otro en lugar de mostrar errores.
