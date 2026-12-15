---
id: "CU-004-001"
nombre: "Iniciar sesión"
componente: "004 Espacios de trabajo y usuarios"
core: false
estado: borrador
---

# CU-004-001 Iniciar sesión

## Notas internas

- Autenticación federada con Keycloak.
- La aplicación no tiene registro ni contraseñas propias. Al usar la aplicación con un token válido, `AuthenticatedUserSyncFilter` crea o actualiza la copia local del usuario en la tabla `users` con los datos del token (correo, correo verificado, nombre). Si la sincronización falla, la solicitud sigue igual (cambio del 13/11/2026).
- Código (rama `release/0.0.5`):
  - Frontend: NextAuth con `KeycloakProvider` en `src/app/api/auth/[...nextauth]/route.ts` (sesión JWT con `maxAge` de 30 minutos; renueva el token de acceso con el refresh token un minuto antes de que venza; si la renovación falla marca `RefreshAccessTokenError` y `SessionGuard` vuelve a llamar a `signIn("keycloak")`).
  - `src/middleware.ts` (`withAuth`) protege `/dashboard/:path*` y `/private`; sin sesión redirige a `/` (página de inicio). La página de inicio (`src/app/page.tsx`) muestra el botón "Iniciar sesión con Keycloak" (`Login.tsx`) y, si ya hay sesión con correo, redirige a `/dashboard`.
  - `src/app/api/proxy/[...path]/route.ts` agrega `Authorization: Bearer <token>` a cada llamada al backend (y renueva el token si hace falta).
  - Backend: `SecurityConfig` exige token en todo salvo `/invitations/*/preview`, salud y métricas. `AuthenticatedUserSyncFilter` despacha `RecordAuthenticatedUserCommand` (`RecordAuthenticatedUserHandler`): correo inválido se descarta, nombre recortado a 200 caracteres; se vuelve a escribir solo si cambió la identidad o pasaron 6 horas (`quickexpense.users.sync-interval`, por defecto `PT6H`). El nombre sale de `name`, si no `preferred_username`, si no `given_name` + `family_name`.
  - El identificador del usuario (`UserId`) es el `sub` de Keycloak (`AuthenticationService.getCurrentUserId`).
- Bug conocido en Plane: **QUICK-55** (prioridad alta, estado Todo): el primer inicio de sesión con Keycloak falla y redirige a otra página de inicio de sesión; el usuario tiene que volver a hacer clic. No va en la Respuesta.
- Observación: existe una página propia `/auth/signin` (`src/app/auth/signin/page.tsx`, "Usa tu cuenta de Keycloak para continuar.") con manejo de errores, pero `authOptions` no la declara en `pages.signIn` y el middleware manda a `/`. Parece no usarse; quizás tenga relación con QUICK-55. No se describió en la ficha.
- Duda para el autor: ¿el registro de cuentas nuevas en Keycloak (autorregistro) está habilitado? Es configuración del servidor de Keycloak, no del código. La ficha no lo menciona.
- Duda para el autor: ¿cerrar sesión ("Cerrar sesión" en el menú del usuario, `federatedLogout`, que también cierra la sesión de Keycloak) entra en este caso de uso o queda fuera? No hay un CU para cerrar sesión en 10.5.1. No se agregó como camino alternativo.
- Observación: si el token de Keycloak no trae correo, la página de inicio no redirige al panel (`session.user.email` es condición en `src/app/page.tsx`). No se verificó qué ve el usuario en ese caso; no se documentó.
- Observación: el middleware agrega `callbackUrl` al redirigir a `/`, pero `Login.tsx` llama a `signIn("keycloak")` sin pasarlo y la página de inicio redirige siempre a `/dashboard`; por eso la ficha no dice que se vuelva a la página pedida.
- Posible relación a proponer (no agregada): CU-004-005 usa este caso de uso para volver a la invitación después de iniciar sesión (`signIn("keycloak", { callbackUrl: "/join/<código>/accept" })`).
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
| Identificación | CU-004-001 |
| Nombre | Iniciar sesión |
| Componente | 004 Espacios de trabajo y usuarios |
| Requerimientos | RF-08; RNF transversales (ver 10.4.3) |
| Objetivo | Que el usuario acceda al panel de la aplicación web identificado con su cuenta de Keycloak, y que el sistema conozca su nombre y su correo para mostrarlo a los demás miembros y para validar las invitaciones. |
| Descripción | El usuario quiere entrar a la aplicación con su cuenta de Keycloak, sin crear un usuario ni una contraseña aparte, para acceder a sus espacios de trabajo. La aplicación no tiene registro ni contraseñas propias: delega la autenticación en Keycloak. Al volver de Keycloak, el sistema abre el panel y guarda una copia de los datos de la cuenta (correo, si el correo está verificado y nombre), que mantiene actualizada en los siguientes usos. |
| Actores primarios | Usuario |
| Actores secundarios | Keycloak |
| Evento disparador | El usuario presiona "Iniciar sesión con Keycloak" en la página de inicio, o intenta abrir una página del panel sin tener una sesión iniciada. |
| Precondición | El usuario tiene una cuenta en Keycloak y no tiene una sesión iniciada en la aplicación. |
| Poscondición | El usuario tiene una sesión iniciada y ve el panel; el sistema tiene una copia actualizada de su correo, del estado de verificación del correo y de su nombre. |
| Casos de uso relacionados | Ninguno |
| Puntos de extensión y condiciones | Al terminar, el sistema selecciona el espacio de trabajo activo según CU-004-003 Cambiar de espacio de trabajo activo; si el usuario no pertenece a ningún espacio, el panel le ofrece crear uno (CU-004-002 Gestionar espacios de trabajo). El chatbot de Telegram no usa este caso de uso: identifica al usuario por la cuenta de Telegram vinculada (CU-003-003). |
| Reglas de negocio | La aplicación no registra usuarios ni guarda contraseñas: la identidad la administra Keycloak; el usuario se identifica con el identificador de su cuenta de Keycloak; todas las páginas del panel y todas las operaciones requieren una sesión válida, salvo la vista previa de una invitación; la sesión vence tras 30 minutos sin actividad y el acceso se renueva automáticamente mientras Keycloak lo permita; la copia local del usuario se actualiza cuando cambian sus datos o, como mínimo, cada 6 horas de uso; un correo con formato inválido no se guarda y el nombre se recorta a 200 caracteres; si la copia local no se puede actualizar, el usuario sigue usando la aplicación normalmente. |

**Escenario principal de éxito**

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1 | Usuario | Ingresa a la página de inicio de la aplicación. |
| 2 | Sistema | Muestra la página de bienvenida con el botón "Iniciar sesión con Keycloak". |
| 3 | Usuario | Presiona "Iniciar sesión con Keycloak". |
| 4 | Sistema | Redirige al usuario a la pantalla de inicio de sesión de Keycloak. |
| 5 | Usuario | Ingresa sus credenciales en Keycloak. |
| 6 | Keycloak | Valida las credenciales y devuelve al usuario a la aplicación con su identidad. |
| 7 | Sistema | Inicia la sesión y muestra el panel. |
| 8 | Sistema | Guarda o actualiza la copia local del usuario con su correo, el estado de verificación del correo y su nombre. |
| 9 | Sistema | Fin del caso de uso. |

**Caminos alternativos**

*1.a · El usuario ya tiene una sesión iniciada*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.a.1 | Sistema | Redirige al usuario directamente al panel. |
| 1.a.2 | — | Fin del caso de uso. |

*1.b · El usuario intenta abrir una página del panel sin sesión*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 1.b.1 | Sistema | Redirige al usuario a la página de inicio. |
| 1.b.2 | — | Vuelve al paso 2. |

*6.a · Keycloak rechaza las credenciales*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 6.a.1 | Keycloak | Informa el error en su propia pantalla de inicio de sesión. |
| 6.a.2 | — | Vuelve al paso 5. |

*7.a · Durante el uso, la sesión vence o no se puede renovar el acceso*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 7.a.1 | Sistema | Detecta que no puede renovar el acceso con Keycloak y redirige al usuario a la pantalla de inicio de sesión de Keycloak. |
| 7.a.2 | — | Vuelve al paso 5. |

*8.a · No se puede actualizar la copia local del usuario*

| N.° | Actor | Acción |
| -- | --- | ---------------- |
| 8.a.1 | Sistema | Registra la falla internamente y permite seguir usando la aplicación; vuelve a intentar la actualización en el siguiente uso. |
| 8.a.2 | — | Fin del caso de uso. |

**Prototipo de la interfaz de usuario**

![CU-004-001 · Página de inicio de la aplicación](../../imagenes/prototipo/cu-004-001-pantalla.png)

![CU-004-001 · Inicio de sesión en el servidor de identidad](../../imagenes/prototipo/cu-004-001-keycloak.png)

La página de inicio no tiene formulario propio: muestra el título "Panel de QuickExpense", el botón "Iniciar sesión con Keycloak" y los selectores de idioma y de tema; las credenciales se ingresan en la pantalla de Keycloak.

Criterios de usabilidad: un único botón lleva al inicio de sesión, el idioma y el tema se pueden cambiar antes de entrar, y la renovación del acceso es automática para que el usuario no tenga que volver a iniciar sesión mientras use la aplicación.
