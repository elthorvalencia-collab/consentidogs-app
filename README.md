# ConsentiDogs Tampico — App Android descargable (v1)

App de la estética canina **ConsentiDogs Tampico** (by Sandra Valencia), lista para
descargar como APK directo, sin pasar todavía por Google Play.

- 🌐 **Página web:** https://elthorvalencia-collab.github.io/consentidogs-app/
- 📲 **Descarga directa de la app (Android):** https://github.com/elthorvalencia-collab/consentidogs-app/releases/download/v1.8/consentidogs.apk

- 📍 Av. Lázaro Cárdenas 607, colonia Tampico Altamira, Altamira, Tamaulipas
- 🕙 Lunes a sábado, 10:00 am – 5:00 pm
- 📞 Teléfono / WhatsApp: 833 109 3572
- 📷 Instagram: @consentidogs_tampico

## Qué trae

- **Inicio** con el logo real, la frase “Tu peludito merece consentirse” y accesos rápidos.
- **Servicios y paquetes** (Básico y Completo). Los precios nacen como **“Por confirmar”**
  y **solo la administradora** los puede cambiar, desde su panel con PIN.
- **Agendar cita**: calendario de 21 días, solo lunes a sábado (domingo deshabilitado),
  horas de 10:00 am a 4:00 pm (cierre 5:00 pm), datos del dueño y del perrito.
  Al confirmar, la cita se guarda en la app y se puede **enviar por WhatsApp al negocio**
  con el resumen ya escrito, para que el negocio sí la reciba.
- **Pago**: transferencia (datos editables por la administradora), WhatsApp o en la estética,
  con subida de foto del comprobante y vista previa.
- **Mi perrito**: perfil editable, historial de citas, recordatorio si la cita es hoy o mañana,
  y **puntos de fidelidad** (+10 al agendar, +10 al completar; canjes: baño gratis 100 pts,
  20% de descuento 50 pts).
- **Galería** antes/después con deslizador y fotos que agrega la administradora.
- **Reseñas** con estrellas, **Ubicación** con botón “Cómo llegar” y **Contacto**
  (llamar, WhatsApp, Instagram, Facebook).
- **Enlace directo a la página web** del negocio en Inicio, Más y Contacto
  (se abre fuera de la app, en el navegador del celular).
- **Panel de administrador** con PIN de 4 dígitos (se crea la primera vez): editar precios
  y datos de transferencia, ver citas, aprobar/rechazar pagos, marcar citas completadas
  (suma puntos), subir fotos y ver reseñas.

## Cuentas de cliente (v1.8)

- **Entrar con Google** real (Google Identity Services) en la página y en la
  versión web/iPhone: crea o activa un perfil separado con nombre, correo y foto
  si Google los comparte, sin mezclar perrito, citas ni puntos. En Android
  WebView Google no permite iniciar sesión dentro de la app, así que el botón
  abre la versión web segura; dentro del APK siguen invitado, usuario + PIN y
  teléfono/WhatsApp.
- **Facebook sigue en registro** (pendiente de Meta) y no está encendido.
- Registro de administradora cerrado: solo entra la dueña ya registrada.
- Privacidad: https://elthorvalencia-collab.github.io/consentidogs-app/privacidad.html
  · Términos: https://elthorvalencia-collab.github.io/consentidogs-app/terminos.html

## Cómo compila

Es un proyecto Android mínimo en **Java** (sin Kotlin): una `MainActivity` con WebView
a pantalla completa y toda la interfaz en `app/src/main/assets/index.html`
(HTML/CSS/JS en un solo archivo, sin frameworks ni CDN; funciona offline salvo los
enlaces externos).

- `applicationId`: `mx.consentidogs.tampico` · versión 1.0 (versionCode 1)
- compileSdk / targetSdk 35 · **minSdk 26 (Android 8+)** · Android Gradle Plugin 8.7.3 · Java 17
- El logo va **embebido como data URI** dentro del HTML y el ícono de la app es
  **vectorial adaptativo** (huella rosa/dorada): el repositorio es **100% texto**,
  sin archivos binarios, y es **público sin secretos** en el código.

La compilación se hace en **GitHub Actions** con el workflow
`.github/workflows/build-apk.yml`: instala Java 17 y Gradle, corre
`gradle assembleDebug` (no hay wrapper), sube el artefacto
**`consentidogs-debug-apk`** y además **publica el APK como asset de la release
pública `v1.8`** (`consentidogs.apk`), para que los clientes lo descarguen de un
toque desde la página web. En recompilaciones actualiza el asset con `--clobber`.

## Página web (GitHub Pages)

En `docs/index.html` vive la página del negocio (una sola página HTML/CSS/JS sin
CDN, responsive, con el logo embebido): portada con botón grande **“Descargar la
app gratis”** (descarga directa del APK de la release v1.8, con los pasos de
instalación) y **“Agendar por WhatsApp”**, ¿por qué elegirnos?, servicios y
paquetes (precios “por confirmar”), formulario de cita (solo lunes a sábado,
10:00 am–4:00 pm) que envía el resumen por WhatsApp, galería antes/después,
ubicación con “Cómo llegar”, contacto y botón de descarga repetido al final.
Se publica con **GitHub Pages** desde la carpeta `docs/` del repo público
`elthorvalencia-collab/consentidogs-app`.

> Es un APK *debug* para descarga directa e instalación manual. Para Google Play
> se necesitará después la cuenta de Play Console (pago único), un AAB firmado
> con clave de subida y targetSdk 36.

## Limitaciones honestas de esta v1

- **Sin servidor todavía**: los datos (citas, precios, perfil, puntos, reseñas y fotos)
  viven en **cada teléfono** (localStorage). La cita sí llega al negocio por WhatsApp,
  pero los precios que cambie la administradora en su teléfono **no** se reflejan
  automáticamente en los teléfonos de los clientes. La sincronización real llega
  en la siguiente etapa con servidor.
- El PIN de administrador es una protección local sencilla (hash simple en el teléfono),
  pensada para que los clientes no editen precios en ese aparato; no es seguridad de servidor.
- El comprobante de pago se ve en vista previa, pero WhatsApp no permite adjuntarlo
  automáticamente: el cliente lo adjunta con el clip 📎 en el chat que se abre.
- Las fotos de la galería se guardan reducidas en el teléfono; si el espacio local
  se llena, se muestran solo durante esa sesión.
- Los recordatorios se ven dentro de la app (hoy/mañana); aún no hay notificaciones push.

## Horario de Navidad 2026

ConsentiDogs cierra el **25 de diciembre de 2026** y el **1 de enero de 2027** (confirmado por Héctor). La página y la app muestran el aviso en portada, deshabilitan esos días al agendar y bloquean confirmar cita en esas fechas. El aviso se oculta solo desde el 2 de enero de 2027; el bloqueo queda en el código sin efecto para fechas pasadas.
