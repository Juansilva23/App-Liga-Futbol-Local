import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// =====================================================================
//  CONFIGURACIÓN
// =====================================================================
// En web (Edge o iPhone/Safari) usa la misma dirección desde donde se abrió la
// página, así no hay que escribir la IP a mano.
// Android por USB: corre `adb reverse tcp:3000 tcp:3000` y se queda en localhost.
// Emulador de Android: cambia localhost por 10.0.2.2
final String apiBaseUrl =
kIsWeb ? 'http://${Uri.base.host}:3000' : 'http://192.168.88.10:3000';

// Usuario que inició sesión
String usuarioActual = '';

// Modo oscuro (se cambia en Más > Configuración)
final ValueNotifier<ThemeMode> temaApp =
ValueNotifier<ThemeMode>(ThemeMode.light);

const Color kVerde = Color(0xFF2E7D32);

// =====================================================================
//  CONEXIÓN CON EL SERVIDOR (backend/server.js)
// =====================================================================
Future<http.Response> enviarSolicitud(
    String ruta, Map<String, dynamic> datos) {
  return http
      .post(
    Uri.parse('$apiBaseUrl$ruta'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(datos),
  )
      .timeout(const Duration(seconds: 10));
}

Future<void> mostrarAlerta(
    BuildContext context, String titulo, String mensaje) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

// =====================================================================
//  DATOS DE EJEMPLO DE LA LIGA (puedes cambiarlos)
// =====================================================================
class Juego {
  final String rival;
  final int gf;
  final int gc;
  const Juego(this.rival, this.gf, this.gc);

  // G = ganó, E = empató, P = perdió
  String get letra => gf > gc ? 'G' : (gf == gc ? 'E' : 'P');
}

class Equipo {
  final String nombre;
  final int pg;
  final int pe;
  final int pp;
  final int gf;
  final int gc;
  final int amarillas;
  final int rojas;
  final List<Juego> ultimos; // del más reciente al más viejo

  const Equipo(this.nombre, this.pg, this.pe, this.pp, this.gf, this.gc,
      this.amarillas, this.rojas, this.ultimos);

  int get pj => pg + pe + pp;
  int get dg => gf - gc;
  int get pts => pg * 3 + pe;
}

class Jugador {
  final String nombre;
  final String equipo;
  final int numero;
  final String posicion;
  final int asistencias;
  final int amarillas;
  final int rojas;
  final List<int> golesPorPartido; // el último es el partido más reciente

  const Jugador(this.nombre, this.equipo, this.numero, this.posicion,
      this.asistencias, this.amarillas, this.rojas, this.golesPorPartido);

  int get goles => golesPorPartido.fold(0, (a, b) => a + b);
  int get partidos => golesPorPartido.length;
}

class Partido {
  final int jornada;
  final String fecha;
  final String hora;
  final String local;
  final String visita;
  final String cancha;
  const Partido(this.jornada, this.fecha, this.hora, this.local, this.visita,
      this.cancha);
}

class ResultadoJornada {
  final String local;
  final int golesLocal;
  final int golesVisita;
  final String visita;
  final String fecha;
  const ResultadoJornada(
      this.local, this.golesLocal, this.golesVisita, this.visita, this.fecha);
}

final List<Equipo> equipos = [
  Equipo('Real Amigos', 5, 0, 1, 15, 6, 8, 1, [
    const Juego('La Piedad', 2, 1),
    const Juego('Tigres FC', 2, 1),
    const Juego('San José', 3, 0),
    const Juego('Deportivo Morelos', 2, 0),
    const Juego('Rangers', 4, 2),
  ]),
  Equipo('La Piedad', 4, 1, 1, 7, 4, 10, 0, [
    const Juego('Real Amigos', 1, 2),
    const Juego('Unión FC', 2, 0),
    const Juego('Rangers', 1, 1),
    const Juego('Furia Roja', 1, 0),
    const Juego('Los Pumas', 2, 1),
  ]),
  Equipo('Tigres FC', 4, 0, 2, 12, 8, 9, 1, [
    const Juego('Deportivo Morelos', 2, 1),
    const Juego('Real Amigos', 1, 2),
    const Juego('Atlético Alemán', 3, 1),
    const Juego('San José', 2, 3),
    const Juego('Furia Roja', 4, 1),
  ]),
  Equipo('Deportivo Morelos', 3, 1, 2, 11, 9, 12, 2, [
    const Juego('Tigres FC', 1, 2),
    const Juego('Real Amigos', 0, 2),
    const Juego('Unión FC', 3, 1),
    const Juego('Los Pumas', 4, 1),
    const Juego('San José', 2, 2),
  ]),
  Equipo('San José', 3, 1, 2, 10, 9, 7, 1, [
    const Juego('Atlético Alemán', 2, 0),
    const Juego('Real Amigos', 0, 3),
    const Juego('Tigres FC', 3, 2),
    const Juego('Deportivo Morelos', 2, 2),
    const Juego('Los Pumas', 3, 1),
  ]),
  Equipo('Atlético Alemán', 2, 2, 2, 8, 7, 6, 0, [
    const Juego('San José', 0, 2),
    const Juego('Tigres FC', 1, 3),
    const Juego('Rangers', 2, 2),
    const Juego('Furia Roja', 1, 1),
    const Juego('Unión FC', 2, 0),
  ]),
  Equipo('Rangers', 2, 2, 2, 8, 8, 5, 0, [
    const Juego('Unión FC', 3, 1),
    const Juego('Real Amigos', 2, 4),
    const Juego('La Piedad', 1, 1),
    const Juego('Atlético Alemán', 2, 2),
    const Juego('Los Pumas', 1, 0),
  ]),
  Equipo('Unión FC', 2, 1, 3, 7, 10, 11, 2, [
    const Juego('Rangers', 1, 3),
    const Juego('La Piedad', 0, 2),
    const Juego('Deportivo Morelos', 1, 3),
    const Juego('Atlético Alemán', 0, 2),
    const Juego('Furia Roja', 2, 0),
  ]),
  Equipo('Furia Roja', 1, 3, 2, 6, 8, 4, 0, [
    const Juego('Los Pumas', 1, 1),
    const Juego('La Piedad', 0, 1),
    const Juego('Atlético Alemán', 1, 1),
    const Juego('Unión FC', 0, 2),
    const Juego('Tigres FC', 1, 4),
  ]),
  Equipo('Los Pumas', 0, 3, 3, 4, 10, 13, 2, [
    const Juego('Furia Roja', 1, 1),
    const Juego('La Piedad', 1, 2),
    const Juego('Deportivo Morelos', 1, 4),
    const Juego('San José', 1, 3),
    const Juego('Rangers', 0, 1),
  ]),
];

final List<Jugador> jugadores = [
  Jugador('Juan Pérez', 'Real Amigos', 10, 'Delantero', 3, 1, 0,
      [1, 2, 1, 1, 1, 2]),
  Jugador('Carlos Ramírez', 'La Piedad', 9, 'Delantero', 2, 2, 0,
      [0, 1, 2, 1, 1, 1]),
  Jugador('Luis García', 'Tigres FC', 11, 'Extremo', 4, 0, 0,
      [1, 0, 2, 1, 2, 0]),
  Jugador('Daniel Torres', 'Deportivo Morelos', 7, 'Delantero', 1, 1, 0,
      [0, 1, 1, 2, 0, 1]),
  Jugador('Miguel Sánchez', 'San José', 8, 'Mediocampista', 3, 3, 1,
      [1, 1, 0, 1, 2, 0]),
  Jugador('Roberto Díaz', 'Atlético Alemán', 14, 'Delantero', 0, 1, 0,
      [0, 1, 1, 0, 1, 1]),
  Jugador('Andrés Loera', 'Rangers', 20, 'Extremo', 2, 0, 0,
      [1, 0, 0, 1, 0, 1]),
  Jugador('Fernando Vega', 'Unión FC', 5, 'Mediocampista', 1, 2, 0,
      [0, 1, 0, 1, 1, 0]),
  Jugador('Héctor Mora', 'Furia Roja', 17, 'Delantero', 1, 0, 0,
      [0, 0, 1, 0, 1, 0]),
  Jugador('Iván Cruz', 'Los Pumas', 3, 'Defensa', 0, 4, 1,
      [0, 0, 0, 1, 0, 0]),
  Jugador('Jorge Ortiz', 'La Piedad', 6, 'Defensa', 1, 2, 0,
      [0, 0, 1, 0, 0, 0]),
  Jugador('Pablo Reyes', 'Real Amigos', 1, 'Portero', 0, 0, 0,
      [0, 0, 0, 0, 0, 0]),
];

final List<Partido> partidos = [
  const Partido(7, 'Sáb 28 Nov', '10:00 AM', 'Real Amigos', 'La Piedad',
      'Campo Municipal'),
  const Partido(7, 'Sáb 28 Nov', '12:00 PM', 'Tigres FC', 'Deportivo Morelos',
      'Campo Municipal'),
  const Partido(7, 'Sáb 28 Nov', '04:00 PM', 'San José', 'Atlético Alemán',
      'Unidad Deportiva'),
  const Partido(
      7, 'Dom 29 Nov', '06:00 PM', 'Rangers', 'Unión FC', 'Campo Municipal'),
  const Partido(7, 'Lun 30 Nov', '07:00 PM', 'Furia Roja', 'Los Pumas',
      'Unidad Deportiva'),
  const Partido(8, 'Sáb 5 Dic', '10:00 AM', 'La Piedad', 'Tigres FC',
      'Campo Municipal'),
  const Partido(8, 'Sáb 5 Dic', '12:00 PM', 'Real Amigos', 'San José',
      'Campo Municipal'),
  const Partido(8, 'Dom 6 Dic', '04:00 PM', 'Deportivo Morelos', 'Rangers',
      'Unidad Deportiva'),
  const Partido(8, 'Dom 6 Dic', '06:00 PM', 'Atlético Alemán', 'Furia Roja',
      'Campo Municipal'),
  const Partido(8, 'Lun 7 Dic', '07:00 PM', 'Unión FC', 'Los Pumas',
      'Unidad Deportiva'),
];

final List<ResultadoJornada> resultados = [
  const ResultadoJornada('Real Amigos', 2, 1, 'La Piedad', '21 Nov 2026'),
  const ResultadoJornada(
      'Tigres FC', 2, 1, 'Deportivo Morelos', '21 Nov 2026'),
  const ResultadoJornada('San José', 2, 0, 'Atlético Alemán', '22 Nov 2026'),
  const ResultadoJornada('Rangers', 3, 1, 'Unión FC', '22 Nov 2026'),
  const ResultadoJornada('Furia Roja', 1, 1, 'Los Pumas', '23 Nov 2026'),
];

// Equipos ordenados por puntos, diferencia de goles y goles a favor
List<Equipo> tablaOrdenada() {
  final lista = List<Equipo>.from(equipos);
  lista.sort((a, b) {
    if (b.pts != a.pts) return b.pts.compareTo(a.pts);
    if (b.dg != a.dg) return b.dg.compareTo(a.dg);
    return b.gf.compareTo(a.gf);
  });
  return lista;
}

String signo(int n) => n > 0 ? '+$n' : '$n';

String textoGoles(int n) => n == 1 ? '1 gol' : '$n goles';

// =====================================================================
//  WIDGETS REUTILIZABLES
// =====================================================================
PreferredSizeWidget barraLiga({List<Widget> acciones = const []}) {
  return AppBar(
    title: const Row(
      children: [
        Icon(Icons.sports_soccer),
        SizedBox(width: 8),
        Flexible(
          child: Text(
            'Liga De Futbol Local',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
    actions: acciones,
  );
}

Widget celda(String texto, {double ancho = 34, bool negrita = false}) {
  return SizedBox(
    width: ancho,
    child: Text(
      texto,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 12,
        fontWeight: negrita ? FontWeight.bold : FontWeight.normal,
      ),
    ),
  );
}

Widget nombreEquipoCelda(String nombre) {
  return Expanded(
    child: Row(
      children: [
        const Icon(Icons.shield, size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            nombre,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    ),
  );
}

Widget filaTabla(List<Widget> hijos, {VoidCallback? onTap}) {
  return InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Row(children: hijos),
    ),
  );
}

void abrirEquipo(BuildContext context, Equipo e) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => EquipoDetallePage(e)),
  );
}

void abrirJugador(BuildContext context, Jugador j) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => JugadorDetallePage(j)),
  );
}

class CajaDato extends StatelessWidget {
  final String titulo;
  final String valor;
  const CajaDato(this.titulo, this.valor, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 6),
            Text(
              valor,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

Widget filaDatos(List<CajaDato> cajas) {
  return Row(
    children: cajas.map((c) => Expanded(child: c)).toList(),
  );
}

class AccesoRapido extends StatelessWidget {
  final IconData icono;
  final String texto;
  final VoidCallback onTap;
  const AccesoRapido(this.icono, this.texto, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
          child: Column(
            children: [
              Icon(icono, size: 36),
              const SizedBox(height: 8),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PartidoCard extends StatelessWidget {
  final Partido p;
  const PartidoCard(this.p, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(p.hora, style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text(p.fecha),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(p.local, textAlign: TextAlign.center)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('VS', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Expanded(child: Text(p.visita, textAlign: TextAlign.center)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16),
                const SizedBox(width: 4),
                Text(p.cancha),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ResultadoTile extends StatelessWidget {
  final ResultadoJornada r;
  const ResultadoTile(this.r, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(r.local,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '${r.golesLocal} - ${r.golesVisita}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: Text(r.visita,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(r.fecha, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
//  APP
// =====================================================================
void main() {
  runApp(const LigaApp());
}

class LigaApp extends StatelessWidget {
  const LigaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaApp,
      builder: (context, modo, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Liga De Futbol Local',
          themeMode: modo,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: kVerde),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: kVerde,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: const BienvenidaPage(),
        );
      },
    );
  }
}

// =====================================================================
//  PANTALLA DE BIENVENIDA
// =====================================================================
class BienvenidaPage extends StatelessWidget {
  const BienvenidaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const Icon(Icons.sports_soccer, size: 120),
              const SizedBox(height: 20),
              const Text(
                'Liga De Futbol Local',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '"Vive la pasion del fútbol de nuestra ciudad"',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: kVerde,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                    );
                  },
                  child: const Text('Iniciar Sesion'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CrearCuentaPage()),
                    );
                  },
                  child: const Text('Crear Cuenta'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
//  INICIAR SESIÓN (usa el servidor y el archivo usuarios.json)
// =====================================================================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usuario = TextEditingController();
  final TextEditingController contrasena = TextEditingController();
  bool cargando = false;
  bool ocultar = true;

  Future<void> iniciarSesion() async {
    final nombre = usuario.text.trim();
    if (nombre.isEmpty || contrasena.text.isEmpty) {
      await mostrarAlerta(context, 'Error', 'Escribe usuario y contraseña');
      return;
    }

    setState(() => cargando = true);
    try {
      final respuesta = await enviarSolicitud('/login', {
        'nombre': nombre,
        'contrasena': contrasena.text,
      });
      if (!mounted) return;
      setState(() => cargando = false);

      final resultado = jsonDecode(respuesta.body);
      if (respuesta.statusCode == 200 && resultado['correcto'] == true) {
        usuarioActual = nombre;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
              (route) => false,
        );
      } else {
        await mostrarAlerta(context, 'Error', 'Usuario o contraseña incorrectos');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => cargando = false);
      await mostrarAlerta(context, 'Error',
          'No se pudo conectar con el servidor. Comprueba que esté iniciado.');
    }
  }

  @override
  void dispose() {
    usuario.dispose();
    contrasena.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar Sesion')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const Icon(Icons.sports_soccer, size: 100),
              const SizedBox(height: 16),
              const Text(
                'Liga Futbol Local',
                style: TextStyle(
                  fontSize: 28,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                children: [
                  const SizedBox(
                    width: 100,
                    child: Text('Username', style: TextStyle(fontSize: 16)),
                  ),
                  Expanded(
                    child: TextField(
                      controller: usuario,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const SizedBox(
                    width: 100,
                    child: Text('Password', style: TextStyle(fontSize: 16)),
                  ),
                  Expanded(
                    child: TextField(
                      controller: contrasena,
                      obscureText: ocultar,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                              ocultar ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => ocultar = !ocultar),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: kVerde,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: cargando ? null : iniciarSesion,
                  child: cargando
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Entrar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
//  CREAR CUENTA (guarda el usuario en usuarios.json con bcrypt)
// =====================================================================
class CrearCuentaPage extends StatefulWidget {
  const CrearCuentaPage({super.key});

  @override
  State<CrearCuentaPage> createState() => _CrearCuentaPageState();
}

class _CrearCuentaPageState extends State<CrearCuentaPage> {
  final TextEditingController usuario = TextEditingController();
  final TextEditingController contrasena = TextEditingController();
  final TextEditingController confirmar = TextEditingController();
  bool cargando = false;
  bool ocultar = true;

  Future<void> crearCuenta() async {
    final nombre = usuario.text.trim();
    if (nombre.isEmpty || contrasena.text.isEmpty) {
      await mostrarAlerta(context, 'Error', 'Llena usuario y contraseña');
      return;
    }
    if (contrasena.text.length < 4) {
      await mostrarAlerta(
          context, 'Error', 'La contraseña debe tener al menos 4 caracteres');
      return;
    }
    if (contrasena.text != confirmar.text) {
      await mostrarAlerta(context, 'Error', 'Las contraseñas no coinciden');
      return;
    }

    setState(() => cargando = true);
    try {
      final respuesta = await enviarSolicitud('/registro', {
        'nombre': nombre,
        'contrasena': contrasena.text,
      });
      if (!mounted) return;
      setState(() => cargando = false);

      final resultado = jsonDecode(respuesta.body);
      if (respuesta.statusCode == 201) {
        await mostrarAlerta(
            context, 'Listo', 'Cuenta creada. Ya puedes iniciar sesión');
        if (!mounted) return;
        Navigator.pop(context);
      } else {
        await mostrarAlerta(context, 'Error',
            resultado['mensaje'] ?? 'No se pudo crear la cuenta');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => cargando = false);
      await mostrarAlerta(context, 'Error',
          'No se pudo conectar con el servidor. Comprueba que esté iniciado.');
    }
  }

  @override
  void dispose() {
    usuario.dispose();
    contrasena.dispose();
    confirmar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear Cuenta')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const Icon(Icons.sports_soccer, size: 100),
              const SizedBox(height: 16),
              const Text(
                'Liga Futbol Local',
                style: TextStyle(
                  fontSize: 28,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                children: [
                  const SizedBox(
                    width: 100,
                    child: Text('Username', style: TextStyle(fontSize: 16)),
                  ),
                  Expanded(
                    child: TextField(
                      controller: usuario,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const SizedBox(
                    width: 100,
                    child: Text('Password', style: TextStyle(fontSize: 16)),
                  ),
                  Expanded(
                    child: TextField(
                      controller: contrasena,
                      obscureText: ocultar,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                              ocultar ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => ocultar = !ocultar),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const SizedBox(
                    width: 100,
                    child: Text('Confirmar', style: TextStyle(fontSize: 16)),
                  ),
                  Expanded(
                    child: TextField(
                      controller: confirmar,
                      obscureText: ocultar,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: kVerde,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: cargando ? null : crearCuenta,
                  child: cargando
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Crear Cuenta'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
//  HOME: barra de abajo con 5 secciones
// =====================================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  int modoEst = 0; // 0 = equipos, 1 = jugadores

  void irA(int destino, {int? modo}) {
    setState(() {
      tab = destino;
      if (modo != null) modoEst = modo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: [
          InicioTab(irA: irA),
          const TablaTab(),
          EstadisticasTab(
            modo: modoEst,
            onModo: (m) => setState(() => modoEst = m),
          ),
          const PartidosTab(),
          const MasTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(
              icon: Icon(Icons.format_list_numbered), label: 'Tabla'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart), label: 'Estadísticas'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month), label: 'Partidos'),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'Más'),
        ],
      ),
    );
  }
}

// =====================================================================
//  TAB 1: INICIO
// =====================================================================
class InicioTab extends StatefulWidget {
  final void Function(int destino, {int? modo}) irA;
  const InicioTab({super.key, required this.irA});

  @override
  State<InicioTab> createState() => _InicioTabState();
}

class _InicioTabState extends State<InicioTab> {
  int jornada = 7;

  @override
  Widget build(BuildContext context) {
    final delaJornada =
    partidos.where((p) => p.jornada == jornada).take(2).toList();

    return Scaffold(
      appBar: barraLiga(acciones: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificacionesPage()),
            );
          },
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 140,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF66BB6A)],
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Vive la pasion del futbol!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Selector de jornada
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: jornada > 7 ? () => setState(() => jornada--) : null,
              ),
              Column(
                children: [
                  Text('Jornada $jornada',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Text('Próximos partidos'),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: jornada < 8 ? () => setState(() => jornada++) : null,
              ),
            ],
          ),
          for (final p in delaJornada) PartidoCard(p),
          const SizedBox(height: 8),

          // Accesos rápidos
          Row(
            children: [
              Expanded(
                child: AccesoRapido(Icons.emoji_events_outlined, 'TABLA GENERAL',
                        () => widget.irA(1)),
              ),
              Expanded(
                child: AccesoRapido(Icons.person_outline, 'JUGADORES',
                        () => widget.irA(2, modo: 1)),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: AccesoRapido(
                    Icons.sports_soccer, 'EQUIPOS', () => widget.irA(2, modo: 0)),
              ),
              Expanded(
                child: AccesoRapido(Icons.calendar_month_outlined,
                    'PRÓXIMOS PARTIDOS', () => widget.irA(3)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Últimos resultados
          Row(
            children: [
              const Text('Últimos Resultados',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ResultadosPage()),
                  );
                },
                child: const Text('ver todos >'),
              ),
            ],
          ),
          for (final r in resultados.take(2)) ResultadoTile(r),
        ],
      ),
    );
  }
}

class ResultadosPage extends StatelessWidget {
  const ResultadosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resultados')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final r in resultados) ResultadoTile(r),
        ],
      ),
    );
  }
}

// =====================================================================
//  TAB 2: TABLA GENERAL
// =====================================================================
class TablaTab extends StatelessWidget {
  const TablaTab({super.key});

  @override
  Widget build(BuildContext context) {
    final lista = tablaOrdenada();

    return Scaffold(
      appBar: barraLiga(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Tabla general', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          filaTabla([
            celda('#', ancho: 24, negrita: true),
            const Expanded(
              child: Text('Equipo',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            ),
            celda('PJ', negrita: true),
            celda('GF', negrita: true),
            celda('DG', negrita: true),
            celda('Pts', negrita: true),
          ]),
          const Divider(height: 1),
          for (int i = 0; i < lista.length; i++) ...[
            filaTabla(
              [
                celda('${i + 1}', ancho: 24),
                nombreEquipoCelda(lista[i].nombre),
                celda('${lista[i].pj}'),
                celda('${lista[i].gf}'),
                celda(signo(lista[i].dg)),
                celda('${lista[i].pts}', negrita: true),
              ],
              onTap: () => abrirEquipo(context, lista[i]),
            ),
            const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}

// =====================================================================
//  TAB 3: ESTADÍSTICAS (equipos y jugadores)
// =====================================================================
class EstadisticasTab extends StatefulWidget {
  final int modo;
  final ValueChanged<int> onModo;
  const EstadisticasTab({super.key, required this.modo, required this.onModo});

  @override
  State<EstadisticasTab> createState() => _EstadisticasTabState();
}

class _EstadisticasTabState extends State<EstadisticasTab> {
  int sub = 0;

  List<Widget> tablaEquipos(BuildContext context) {
    final lista = tablaOrdenada();
    List<String> cab;
    List<String> Function(Equipo) valores;
    double ancho = 26;

    if (sub == 0) {
      cab = ['PJ', 'PG', 'PE', 'PP', 'GF', 'GC', 'DG', 'Pts'];
      valores = (e) => [
        '${e.pj}',
        '${e.pg}',
        '${e.pe}',
        '${e.pp}',
        '${e.gf}',
        '${e.gc}',
        signo(e.dg),
        '${e.pts}',
      ];
    } else if (sub == 1) {
      lista.sort((a, b) => b.gf.compareTo(a.gf));
      cab = ['GF', 'GC', 'DG'];
      valores = (e) => ['${e.gf}', '${e.gc}', signo(e.dg)];
      ancho = 50;
    } else {
      lista.sort(
              (a, b) => (b.amarillas + b.rojas).compareTo(a.amarillas + a.rojas));
      cab = ['Amar.', 'Rojas'];
      valores = (e) => ['${e.amarillas}', '${e.rojas}'];
      ancho = 56;
    }

    return [
      filaTabla([
        celda('#', ancho: 22, negrita: true),
        const Expanded(
          child: Text('Equipo',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ),
        for (final c in cab) celda(c, ancho: ancho, negrita: true),
      ]),
      const Divider(height: 1),
      for (int i = 0; i < lista.length; i++) ...[
        filaTabla(
          [
            celda('${i + 1}', ancho: 22),
            nombreEquipoCelda(lista[i].nombre),
            for (final v in valores(lista[i])) celda(v, ancho: ancho),
          ],
          onTap: () => abrirEquipo(context, lista[i]),
        ),
        const Divider(height: 1),
      ],
    ];
  }

  List<Widget> tablaJugadores(BuildContext context) {
    final lista = List<Jugador>.from(jugadores);
    List<String> cab;
    List<String> Function(Jugador) valores;
    double ancho = 50;

    if (sub == 0) {
      lista.sort((a, b) => b.goles.compareTo(a.goles));
      cab = ['Goles'];
      valores = (j) => ['${j.goles}'];
    } else if (sub == 1) {
      lista.sort((a, b) => b.asistencias.compareTo(a.asistencias));
      cab = ['Asist.'];
      valores = (j) => ['${j.asistencias}'];
    } else {
      lista.sort(
              (a, b) => (b.amarillas + b.rojas).compareTo(a.amarillas + a.rojas));
      cab = ['Amar.', 'Rojas'];
      valores = (j) => ['${j.amarillas}', '${j.rojas}'];
      ancho = 46;
    }

    return [
      filaTabla([
        celda('#', ancho: 22, negrita: true),
        const Expanded(
          flex: 3,
          child: Text('Jugador',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ),
        const Expanded(
          flex: 2,
          child: Text('Equipo',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ),
        for (final c in cab) celda(c, ancho: ancho, negrita: true),
      ]),
      const Divider(height: 1),
      for (int i = 0; i < lista.length; i++) ...[
        filaTabla(
          [
            celda('${i + 1}', ancho: 22),
            Expanded(
              flex: 3,
              child: Text(lista[i].nombre,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13)),
            ),
            Expanded(
              flex: 2,
              child: Text(lista[i].equipo,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12)),
            ),
            for (final v in valores(lista[i])) celda(v, ancho: ancho),
          ],
          onTap: () => abrirJugador(context, lista[i]),
        ),
        const Divider(height: 1),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final etiquetas = widget.modo == 0
        ? ['General', 'Goles', 'Tarjetas']
        : ['Goles', 'Asistencias', 'Tarjetas'];

    return Scaffold(
      appBar: barraLiga(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.modo == 0
                ? 'Estadísticas de equipos'
                : 'Estadísticas de jugadores',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment<int>(value: 0, label: Text('Equipos')),
              ButtonSegment<int>(value: 1, label: Text('Jugadores')),
            ],
            selected: {widget.modo},
            onSelectionChanged: (s) {
              setState(() => sub = 0);
              widget.onModo(s.first);
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (int i = 0; i < 3; i++)
                ChoiceChip(
                  label: Text(etiquetas[i]),
                  selected: sub == i,
                  onSelected: (_) => setState(() => sub = i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...(widget.modo == 0 ? tablaEquipos(context) : tablaJugadores(context)),
        ],
      ),
    );
  }
}

// =====================================================================
//  TAB 4: PRÓXIMOS PARTIDOS
// =====================================================================
class PartidosTab extends StatefulWidget {
  const PartidosTab({super.key});

  @override
  State<PartidosTab> createState() => _PartidosTabState();
}

class _PartidosTabState extends State<PartidosTab> {
  int sel = 0;

  @override
  Widget build(BuildContext context) {
    final fechas = <String>[];
    for (final p in partidos) {
      if (!fechas.contains(p.fecha)) fechas.add(p.fecha);
    }
    final delDia = partidos.where((p) => p.fecha == fechas[sel]).toList();

    return Scaffold(
      appBar: barraLiga(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Próximos partidos',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < fechas.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(fechas[i]),
                      selected: sel == i,
                      onSelected: (_) => setState(() => sel = i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final p in delDia) PartidoCard(p),
        ],
      ),
    );
  }
}

// =====================================================================
//  TAB 5: MÁS (perfil, notificaciones, ayuda, configuración, cerrar sesión)
// =====================================================================
Future<void> cerrarSesion(BuildContext context) async {
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Cerrar sesión'),
      content: const Text('¿Seguro que quieres salir?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Salir'),
        ),
      ],
    ),
  );

  if (confirmar == true && context.mounted) {
    usuarioActual = '';
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const BienvenidaPage()),
          (route) => false,
    );
  }
}

class MasTab extends StatelessWidget {
  const MasTab({super.key});

  Widget opcion(BuildContext context, IconData icono, String titulo,
      VoidCallback onTap) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icono),
          title: Text(titulo),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
        const Divider(height: 1),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: barraLiga(),
      body: ListView(
        children: [
          ListTile(
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            leading: const CircleAvatar(
              radius: 28,
              child: Icon(Icons.person, size: 32),
            ),
            title: Text(
              usuarioActual,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            subtitle: const Text('Sesión iniciada'),
          ),
          const Divider(height: 1),
          opcion(context, Icons.person_outline, 'Mi perfil', () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PerfilPage()),
            );
          }),
          opcion(context, Icons.notifications_outlined, 'Notificaciones', () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificacionesPage()),
            );
          }),
          opcion(context, Icons.help_outline, 'Ayuda', () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AyudaPage()),
            );
          }),
          opcion(context, Icons.settings_outlined, 'Configuración', () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ConfiguracionPage()),
            );
          }),
          opcion(context, Icons.logout, 'Cerrar sesión', () {
            cerrarSesion(context);
          }),
        ],
      ),
    );
  }
}

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  String favorito = equipos.first.nombre;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              child: Icon(Icons.person, size: 60),
            ),
            const SizedBox(height: 16),
            Text(
              usuarioActual,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Text('Aficionado de la Liga Futbol Local'),
            const SizedBox(height: 32),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Equipo favorito',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DropdownButton<String>(
              value: favorito,
              isExpanded: true,
              items: equipos
                  .map((e) => DropdownMenuItem<String>(
                value: e.nombre,
                child: Text(e.nombre),
              ))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => favorito = v);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class NotificacionesPage extends StatefulWidget {
  const NotificacionesPage({super.key});

  @override
  State<NotificacionesPage> createState() => _NotificacionesPageState();
}

class _NotificacionesPageState extends State<NotificacionesPage> {
  bool avisosPartidos = true;
  bool resultadosFinales = true;
  bool noticias = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Avisos de partidos'),
            value: avisosPartidos,
            onChanged: (v) => setState(() => avisosPartidos = v),
          ),
          SwitchListTile(
            title: const Text('Resultados finales'),
            value: resultadosFinales,
            onChanged: (v) => setState(() => resultadosFinales = v),
          ),
          SwitchListTile(
            title: const Text('Noticias de la liga'),
            value: noticias,
            onChanged: (v) => setState(() => noticias = v),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.sports_soccer),
            title: Text('La jornada 7 comienza el sábado 28 de noviembre'),
          ),
          const ListTile(
            leading: Icon(Icons.emoji_events_outlined),
            title: Text('Real Amigos ganó 2 - 1 a La Piedad'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Nuevo horario en la Unidad Deportiva'),
          ),
        ],
      ),
    );
  }
}

class AyudaPage extends StatelessWidget {
  const AyudaPage({super.key});

  @override
  Widget build(BuildContext context) {
    const preguntas = [
      ['¿Cómo veo la tabla general?',
        'Entra a la pestaña Tabla. Ahí están los equipos ordenados por puntos.'],
      ['¿Cómo veo las estadísticas de un jugador?',
        'En Estadísticas elige Jugadores y toca el nombre del jugador.'],
      ['¿Dónde veo los próximos partidos?',
        'En la pestaña Partidos elige el día para ver los encuentros.'],
      ['¿Cómo cierro sesión?',
        'Entra a Más y presiona Cerrar sesión.'],
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Ayuda')),
      body: ListView(
        children: [
          for (final p in preguntas)
            ExpansionTile(
              title: Text(p[0]),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(p[1]),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class ConfiguracionPage extends StatefulWidget {
  const ConfiguracionPage({super.key});

  @override
  State<ConfiguracionPage> createState() => _ConfiguracionPageState();
}

class _ConfiguracionPageState extends State<ConfiguracionPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Modo oscuro'),
            value: temaApp.value == ThemeMode.dark,
            onChanged: (v) {
              temaApp.value = v ? ThemeMode.dark : ThemeMode.light;
              setState(() {});
            },
          ),
          const ListTile(
            title: Text('Versión'),
            trailing: Text('1.0.0'),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//  DETALLE DE JUGADOR
// =====================================================================
class JugadorDetallePage extends StatefulWidget {
  final Jugador jugador;
  const JugadorDetallePage(this.jugador, {super.key});

  @override
  State<JugadorDetallePage> createState() => _JugadorDetallePageState();
}

class _JugadorDetallePageState extends State<JugadorDetallePage> {
  int vista = 0;

  @override
  Widget build(BuildContext context) {
    final j = widget.jugador;
    final eq = equipos.firstWhere((e) => e.nombre == j.equipo);
    final gpp = j.golesPorPartido;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de Jugador')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 32, child: Icon(Icons.person, size: 36)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(j.nombre,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    Text(j.equipo),
                    Chip(label: Text(j.posicion)),
                  ],
                ),
              ),
              Text('#${j.numero}',
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment<int>(value: 0, label: Text('Estadísticas')),
              ButtonSegment<int>(value: 1, label: Text('Partidos')),
            ],
            selected: {vista},
            onSelectionChanged: (s) => setState(() => vista = s.first),
          ),
          const SizedBox(height: 16),
          if (vista == 0) ...[
            filaDatos([
              CajaDato('Goles', '${j.goles}'),
              CajaDato('Asistencias', '${j.asistencias}'),
              CajaDato('Partidos jug.', '${j.partidos}'),
            ]),
            filaDatos([
              CajaDato('Tarjetas amarillas', '${j.amarillas}'),
              CajaDato('Tarjetas rojas', '${j.rojas}'),
            ]),
            const SizedBox(height: 16),
            Text('Historial reciente',
                style: Theme.of(context).textTheme.titleMedium),
            for (int i = 0; i < 3; i++)
              ListTile(
                dense: true,
                title: Text('vs ${eq.ultimos[i].rival}'),
                subtitle: Text('${eq.ultimos[i].gf} - ${eq.ultimos[i].gc}'),
                trailing: Text(textoGoles(gpp[gpp.length - 1 - i])),
              ),
            const SizedBox(height: 16),
            Text('Goles por partido',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (int i = 0; i < gpp.length; i++)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('${gpp[i]}'),
                        const SizedBox(height: 4),
                        Container(
                          width: 28,
                          height: 8.0 + gpp[i] * 28,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 4),
                        Text('P${i + 1}', style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                ],
              ),
            ),
          ] else ...[
            for (int i = 0; i < eq.ultimos.length; i++)
              Card(
                child: ListTile(
                  title: Text(
                      '${eq.nombre} ${eq.ultimos[i].gf} - ${eq.ultimos[i].gc} ${eq.ultimos[i].rival}'),
                  trailing: Text(textoGoles(gpp[gpp.length - 1 - i])),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

// =====================================================================
//  DETALLE DE EQUIPO
// =====================================================================
class EquipoDetallePage extends StatefulWidget {
  final Equipo equipo;
  const EquipoDetallePage(this.equipo, {super.key});

  @override
  State<EquipoDetallePage> createState() => _EquipoDetallePageState();
}

class _EquipoDetallePageState extends State<EquipoDetallePage> {
  int vista = 0;

  Color colorLetra(String letra) {
    if (letra == 'G') return Colors.green;
    if (letra == 'E') return Colors.grey;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.equipo;
    final maxGoles = (e.gf > e.gc ? e.gf : e.gc).toDouble();
    final susJugadores = jugadores.where((j) => j.equipo == e.nombre).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de Equipo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Icon(Icons.shield, size: 56),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.nombre,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const Text('Liga Local'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment<int>(value: 0, label: Text('Información')),
              ButtonSegment<int>(value: 1, label: Text('Jugadores')),
            ],
            selected: {vista},
            onSelectionChanged: (s) => setState(() => vista = s.first),
          ),
          const SizedBox(height: 16),
          if (vista == 0) ...[
            filaDatos([
              CajaDato('PJ', '${e.pj}'),
              CajaDato('PG', '${e.pg}'),
              CajaDato('PE', '${e.pe}'),
              CajaDato('PP', '${e.pp}'),
            ]),
            filaDatos([
              CajaDato('GF', '${e.gf}'),
              CajaDato('GC', '${e.gc}'),
              CajaDato('DG', signo(e.dg)),
              CajaDato('Pts', '${e.pts}'),
            ]),
            const SizedBox(height: 16),
            Text('Últimos 5 partidos',
                style: Theme.of(context).textTheme.titleMedium),
            for (final g in e.ultimos)
              ListTile(
                dense: true,
                title: Text('${e.nombre}  ${g.gf} - ${g.gc}  ${g.rival}'),
                trailing: CircleAvatar(
                  radius: 12,
                  backgroundColor: colorLetra(g.letra),
                  child: Text(g.letra,
                      style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
            const SizedBox(height: 16),
            Text('Goles a favor vs en contra',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                const SizedBox(width: 28, child: Text('GF')),
                Expanded(
                  child: LinearProgressIndicator(
                    value: e.gf / maxGoles,
                    minHeight: 12,
                  ),
                ),
                const SizedBox(width: 8),
                Text('${e.gf}'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const SizedBox(width: 28, child: Text('GC')),
                Expanded(
                  child: LinearProgressIndicator(
                    value: e.gc / maxGoles,
                    minHeight: 12,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Text('${e.gc}'),
              ],
            ),
          ] else ...[
            if (susJugadores.isEmpty)
              const Text('Sin jugadores registrados'),
            for (final j in susJugadores)
              Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${j.numero}')),
                  title: Text(j.nombre),
                  subtitle: Text(j.posicion),
                  trailing: Text(textoGoles(j.goles)),
                  onTap: () => abrirJugador(context, j),
                ),
              ),
          ],
        ],
      ),
    );
  }
}