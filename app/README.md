# App de Reservas (Flutter)

Una sola app para los tres roles; lo que se ve depende del rol de la cuenta. Corre en web, Android e iOS.

| Rol | Pantallas |
|---|---|
| Cliente | Inicio, Reservar, Asistente, Boletos y Cuenta: ver la disponibilidad, reservar, pagar, cancelar, pagar deudas por daños y preguntarle al asistente de IA, que propone reservas y cancelaciones en tarjetas que el cliente confirma |
| Coordinador | Agenda (quién juega en cada cancha, marcar si llegó y reportar daños con fotos), Daños (sus reportes y lo que decidió el admin) y Cuenta |
| Admin | Agenda (además, cancelar una reserva que no ha empezado, con un motivo que el cliente ve y devolución total), Sede (horario, canchas, precios, festivos y roles de los usuarios), Cobros (valorar daños, deudas con pago en efectivo y reembolsos) y Cuenta |

Si alguien abre una ruta que no es de su rol, la app lo lleva a su primera pantalla. Al cambiarle el rol a una cuenta, el cambio se ve la próxima vez que cargue su perfil.

## Configuración

La app lee su configuración de un archivo JSON que no se sube al repositorio.

1. Copiar `config/ejemplo.json` como `config/dev.json`.
2. Llenar los valores del proyecto `reservas-dev` de Supabase:

| Variable | De dónde sale |
|---|---|
| `SUPABASE_URL` | Project Settings > API > Project URL |
| `SUPABASE_PUBLISHABLE_KEY` | Project Settings > API Keys > Publishable key (`sb_publishable_...`) |
| `API_URL` | La API local: `http://localhost:3000/api` |

La llave publicable puede ir en la app: con el RLS activo y sin políticas públicas no da acceso a nada sin pasar por la API. La llave secreta (`sb_secret_...`) **nunca** va en la app; si se pone por error, la app se niega a arrancar.

## Correr en desarrollo

Con la API corriendo (`cd api && npm run start:dev`):

```bash
flutter pub get
flutter run -d chrome --web-port 5000 --dart-define-from-file=config/dev.json
```

El puerto fijo `5000` importa: es la dirección a la que vuelve Wompi después de pagar (`PAGOS_URL_RETORNO=http://localhost:5000/pago/resultado` en `api/.env`). Con la pasarela simulada (la de desarrollo), el pago se aprueba o se rechaza en un checkout de prueba dentro de la app.

## Modo demo

Para revisar el diseño o mostrar el proyecto sin API ni cuenta. Está publicado en [GitHub Pages](https://jorgelopez04.github.io/Reservas-cancha/) (`.github/workflows/demo.yml`), y en local:

```bash
flutter run -d chrome --web-port 5001 -t lib/main_demo.dart
```

Arranca con una sesión de muestra y una API falsa en memoria (`lib/demo/api_demo.dart`) con reservas, turnos y una deuda cuyas fechas se calculan a partir de hoy. Se puede reservar y pagar con el checkout de prueba. Con `?entrar` al final de la dirección (`http://localhost:5001/?entrar`) arranca en la pantalla de entrar; ahí el formulario no funciona porque no hay Supabase. Una barra arriba cambia de rol (cliente, coordinador o admin) sin recargar, y con `?rol=coordinador` o `?rol=admin` (`http://localhost:5001/?rol=admin`) arranca con ese rol y datos de muestra de agenda, daños, deudas, reembolsos, canchas, festivos y usuarios. El asistente del modo demo no usa IA: responde con un guion a unas pocas frases (qué hay libre, precios, mis reservas, cancelar) y devuelve las mismas tarjetas que el real. Nada del modo demo entra en la app real: solo lo usa `main_demo.dart`.

## Pruebas y análisis

```bash
dart run build_runner build
flutter analyze
flutter test
```

`build_runner` genera el código de los modelos (`*.freezed.dart`, `*.g.dart`). Las pruebas de los modelos usan respuestas reales de la API guardadas en `test/fixtures/api.json`.

## Estructura

| Carpeta | Contenido |
|---|---|
| `lib/config/` | Lectura de la configuración |
| `lib/core/` | Cliente HTTP, errores de la API, formato de fechas y pesos, tema y movimiento |
| `lib/datos/` | Modelos (freezed) y repositorios, uno por recurso de la API |
| `lib/estado/` | Providers de Riverpod y la lógica de selección de turnos |
| `lib/rutas/` | Navegación con go_router; sin sesión, todo lleva a `/entrar`, y cada rol solo llega a sus pantallas |
| `lib/componentes/` | Piezas reutilizables: deportes y sus superficies, cancha dibujada, balón con física, botón de mantener, precio que rueda, boleto |
| `lib/demo/` | La API falsa del modo demo y su barra para cambiar de rol |
| `lib/pantallas/` | Entrar, inicio, reservar, asistente, boletos, cuenta y pago; en `gestion/`, el panel del coordinador y del admin |

## Diseño

Cada deporte tiene el color real de su cancha: grama para el fútbol, polvo de ladrillo para el tenis, parqué para el baloncesto y arena para el voleibol. Elegir un deporte cambia de superficie la cabecera entera; el verde lima es la marca (el color de la pelota de tenis) y queda para la acción principal y la selección. Los títulos son grandes, como un marcador, y las superficies se separan con escalones de tono, sin líneas finas ni brillos.

- Tema claro y oscuro: sigue al sistema hasta que se elige otro, con el sol/luna de la pantalla de entrar o en Cuenta → Apariencia, y la elección se guarda.
- Las líneas de cal de cada cancha se trazan solas al aparecer y al cambiar de deporte.
- Un balón con física (gravedad, rebotes que pierden fuerza y rodadura) aparece solo en tres momentos: cruza la pantalla de entrar, cae al elegir deporte en Reservar y entra al arco, a la canasta o pasa la red al confirmar el pago.
- La grilla de turnos: un toque elige un turno, otro en la misma cancha extiende la selección (máximo 3 horas) y mantener y arrastrar elige varias de una vez. Los turnos ocupados se ven rayados.
- Reservar, pagar y cancelar se confirman manteniendo presionado, para que un toque accidental no comprometa nada.
- Los precios ruedan cifra por cifra al cambiar, y el estado de cada boleto es un sello.
- La navegación es una barra fija abajo en todas las pantallas; en las anchas sus destinos se agrupan al centro y el contenido se centra.
- Inicio es un estadio: la cabecera es la cancha del próximo partido con su cuenta regresiva (o una cancha que cambia de deporte si no hay partido). Debajo, una guía de tres pasos para quien empieza (se cierra una vez y no vuelve), los turnos libres de hoy para reservar de un toque y los deportes de la sede.
- Reservar va en tres pasos numerados: deporte, día y turno. Solo se ofrecen los deportes que tienen canchas activas.
- En Cuenta se ven y se editan el nombre, el celular y la fecha de nacimiento (se elige en un calendario). Si falta el celular, Inicio invita a completarlo.
- Todo lo que se toca se hunde un poco al presionar. Las animaciones de interfaz duran menos de 300 ms y usan curvas propias. Si el sistema pide reducir el movimiento, se quitan desplazamientos, escalas y el balón (queda quieto en su lugar).
