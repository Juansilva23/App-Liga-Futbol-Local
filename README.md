# Liga Futbol Local

App móvil hecha con **Flutter** para seguir una liga de fútbol local: tabla general, estadísticas de equipos y jugadores, próximos partidos, últimos resultados y detalle de cada equipo y jugador. Incluye **crear cuenta**, **iniciar sesión** y **cerrar sesión**, con las cuentas guardadas en un archivo JSON a través de un servidor Node.js.

Proyecto de la materia de Programación Móvil, UPRR (Ingeniería en Tecnologías de la Información e Innovación Digital).

**Autor:** Juan Angel Silva

## Capturas

| Inicio | Tabla general | Menú Más |
|---|---|---|
| ![Inicio](imagen1.png) | ![Tabla](imagen2.png) | ![Más](imagen3.png) |

## Funcionalidades

- Pantalla de bienvenida con **Iniciar Sesión** y **Crear Cuenta**.
- Registro y login contra un servidor propio (las contraseñas se guardan con hash bcrypt).
- Barra de navegación con 5 secciones: **Inicio, Tabla, Estadísticas, Partidos y Más**.
- Inicio: selector de jornada, próximos partidos, accesos rápidos y últimos resultados.
- Tabla general ordenada por puntos, diferencia de goles y goles a favor.
- Estadísticas de equipos (general, goles, tarjetas) y de jugadores (goles, asistencias, tarjetas).
- Próximos partidos filtrados por día.
- Detalle de jugador (estadísticas, historial reciente, goles por partido) y de equipo (información, últimos 5 partidos, jugadores).
- Menú Más: perfil, notificaciones, ayuda, configuración (modo oscuro) y cierre de sesión.

## Tecnologías

- **App:** Flutter / Dart, paquete `http`.
- **Servidor:** Node.js con Express, `cors` y `bcryptjs`.
- **Base de datos:** archivo JSON (`backend/data/usuarios.json`).

## Estructura del proyecto

```
lib/main.dart            App completa (pantallas, datos de ejemplo y conexión al servidor)
backend/server.js        Servidor Express: /registro y /login
backend/data/            Aquí se crea usuarios.json (no se sube al repositorio)
android/ ios/ web/       Plataformas de Flutter
icon.png, imagen*.png    Logo y capturas para la ficha del App Store
```

## Base de datos (JSON)

Las cuentas de usuario se guardan en `backend/data/usuarios.json`. El archivo **se crea solo** la primera vez que alguien registra una cuenta y se actualiza en cada registro.

Formato (un arreglo de usuarios):

```json
[
  {
    "nombre": "ejemplo",
    "passwordHash": "$2b$10$XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"
  }
]
```

- `nombre`: usuario, único (no se permiten repetidos).
- `passwordHash`: la contraseña protegida con **bcrypt** (10 rondas). Nunca se guarda la contraseña en texto normal.

El servidor lee todo el archivo, modifica la lista en memoria y vuelve a escribir el JSON completo.

### Endpoints del servidor

| Método | Ruta | Cuerpo | Respuesta |
|---|---|---|---|
| POST | `/registro` | `{ "nombre": "...", "contrasena": "..." }` | `201` cuenta creada, `409` usuario repetido, `400` datos incompletos |
| POST | `/login` | `{ "nombre": "...", "contrasena": "..." }` | `200 {"correcto": true}` o `401 {"correcto": false}` |

## Cómo ejecutarla

Requisitos: Flutter, Node.js y Android Studio (para Android).

1. **Servidor**
   ```
   cd backend
   npm install express cors bcryptjs
   node server.js
   ```
   Queda escuchando en `http://localhost:3000` y muestra la IP de la red local.

2. **App (Flutter)**
   ```
   flutter pub get
   flutter run
   ```
   - En **web**, la app usa la misma dirección desde la que se abrió.
   - En **Android por USB**: `adb reverse tcp:3000 tcp:3000`.
   - En un **Android en la misma Wi-Fi**: cambia la IP de `apiBaseUrl` en `lib/main.dart` por la de tu computadora.

3. **Compilar el APK**
   ```
   flutter build apk --release
   ```

4. **Versión web servida por el mismo servidor**
   ```
   flutter build web --release
   ```
   Después, con el servidor encendido, abre `http://IP-DE-LA-PC:3000` desde el navegador del teléfono.

## Seguridad

- Las contraseñas se guardan con hash bcrypt.
- `backend/data/usuarios.json` y `node_modules/` están en `.gitignore`, así que no se suben al repositorio.
- No hay llaves, tokens ni archivos `.env` en el proyecto.
- La IP de `apiBaseUrl` es una dirección de red local, no un dato privado.

## Limitaciones

- La app necesita que el servidor esté encendido y que el teléfono esté en la misma red.
- Los datos de equipos, jugadores y partidos son **datos de ejemplo** escritos en `lib/main.dart`.

## Uso de inteligencia artificial

Usé **Claude** como asistente durante todo el proyecto. Detallo qué hizo la IA y qué hice yo.

### Lo que hizo la IA
- Generó la mayor parte del código de Flutter (`lib/main.dart`): pantallas, navegación, datos de ejemplo y conexión con el servidor.
- Generó el servidor Node.js (`backend/server.js`) con los endpoints `/registro` y `/login`, el guardado en JSON y el hash de contraseñas con bcrypt.
- Explicó cómo funciona el código y me ayudó a interpretar errores de compilación (Gradle, NDK, permisos de internet).
- Ayudó a redactar el README y los textos de la ficha del App Store.

### Lo que hice yo
- Definí la idea de la app y las pantallas, a partir de mis mockups de diseño.
- Instalé y configuré el entorno: Flutter, Android Studio, Node.js y el SDK de Android.
- Ejecuté y probé la app en el navegador y en dispositivo, y reporté los errores que fueron saliendo.
- Corregí la configuración de mi equipo y de Android (NDK, permisos, IP del servidor).
- Armé el repositorio, tomé las capturas, compilé el APK, publiqué el Release y llené la ficha del store.

Revisé y probé el código antes de usarlo, pero no todo el código fue escrito por mí desde cero.

## Descarga

El APK de Android está en la sección **Releases** de este repositorio (`ligafutbollocal.apk`).
