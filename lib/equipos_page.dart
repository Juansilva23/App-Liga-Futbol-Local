import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'main.dart' show apiBaseUrl, mostrarAlerta;
import 'package:http/http.dart' as http;

class Equipo {
  final int id;
  final String nombre;
  final String ciudad;
  final String color; // "#RRGGBB"

  Equipo({required this.id, required this.nombre, required this.ciudad, required this.color});

  factory Equipo.fromJson(Map<String, dynamic> j) => Equipo(
    id: j['id'],
    nombre: j['nombre'],
    ciudad: j['ciudad'] ?? '',
    color: j['color'] ?? '#007AFF',
  );

  Color get colorFlutter {
    final hex = color.replaceAll('#', '');
    return Color(int.tryParse('FF$hex', radix: 16) ?? 0xFF007AFF);
  }
}

/// El equipo elegido. Cualquier pantalla que lo escuche se actualiza sola.
final ValueNotifier<Equipo?> equipoSeleccionado = ValueNotifier<Equipo?>(null);

/// La palabra o frase que se agrega al inicio de TODOS los equipos
/// cuando seleccionas uno. Empieza en "NO" y cambia con el botón Enviar de Inicio.
final ValueNotifier<String> palabra = ValueNotifier<String>('NO');

class EquiposPage extends StatefulWidget {
  const EquiposPage({super.key});

  @override
  State<EquiposPage> createState() => _EquiposPageState();
}

class _EquiposPageState extends State<EquiposPage> {
  List<Equipo> equipos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    palabra.addListener(refrescar);
    cargar();
  }

  void refrescar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    palabra.removeListener(refrescar);
    super.dispose();
  }

  Future<void> cargar() async {
    try {
      final r = await http.get(Uri.parse('$apiBaseUrl/equipos'));
      final lista = (jsonDecode(r.body) as List)
          .map((e) => Equipo.fromJson(e))
          .toList();
      if (!mounted) return;
      setState(() {
        equipos = lista;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => cargando = false);
      mostrarAlerta(context, 'Error', 'No se pudo cargar los equipos');
    }
  }

  Future<void> formulario([Equipo? e]) async {
    final nombre = TextEditingController(text: e?.nombre ?? '');
    final ciudad = TextEditingController(text: e?.ciudad ?? '');
    final color = TextEditingController(text: e?.color ?? '#007AFF');

    final guardar = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(e == null ? 'Nuevo equipo' : 'Editar equipo'),
        content: Column(
          children: [
            const SizedBox(height: 8),
            CupertinoTextField(controller: nombre, placeholder: 'Nombre'),
            const SizedBox(height: 8),
            CupertinoTextField(controller: ciudad, placeholder: 'Ciudad'),
            const SizedBox(height: 8),
            CupertinoTextField(controller: color, placeholder: 'Color (#RRGGBB)'),
          ],
        ),
        actions: [
          CupertinoDialogAction(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.pop(ctx, false)),
          CupertinoDialogAction(
              child: const Text('Guardar'),
              onPressed: () => Navigator.pop(ctx, true)),
        ],
      ),
    );
    if (guardar != true || nombre.text.trim().isEmpty) return;

    final datos = jsonEncode({
      'nombre': nombre.text.trim(),
      'ciudad': ciudad.text.trim(),
      'color': color.text.trim(),
    });
    final headers = {'Content-Type': 'application/json'};
    try {
      if (e == null) {
        await http.post(Uri.parse('$apiBaseUrl/equipos'), headers: headers, body: datos);
      } else {
        final r = await http.put(Uri.parse('$apiBaseUrl/equipos/${e.id}'),
            headers: headers, body: datos);
        // si editaste el equipo seleccionado, refresca la app
        if (equipoSeleccionado.value?.id == e.id) {
          equipoSeleccionado.value = Equipo.fromJson(jsonDecode(r.body));
        }
      }
      await cargar();
    } catch (_) {
      if (!mounted) return;
      mostrarAlerta(context, 'Error', 'No se pudo guardar');
    }
  }

  Future<void> confirmarEliminar(Equipo e) async {
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Eliminar equipo'),
        content: Text('¿Seguro que quieres eliminar a ${e.nombre}?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Eliminar'),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (ok == true) await eliminar(e);
  }

  Future<void> eliminar(Equipo e) async {
    try {
      await http.delete(Uri.parse('$apiBaseUrl/equipos/${e.id}'));
      if (equipoSeleccionado.value?.id == e.id) equipoSeleccionado.value = null;
      await cargar();
    } catch (_) {
      if (!mounted) return;
      mostrarAlerta(context, 'Error', 'No se pudo eliminar');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Equipos'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => formulario(),
          child: const Icon(CupertinoIcons.add),
        ),
      ),
      child: SafeArea(
        child: cargando
            ? const Center(child: CupertinoActivityIndicator())
            : ValueListenableBuilder<Equipo?>(
          valueListenable: equipoSeleccionado,
          builder: (context, elegido, _) => ListView(
            children: equipos.map((e) {
              final activo = elegido?.id == e.id;
              return Dismissible(
                key: ValueKey(e.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: CupertinoColors.destructiveRed,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(CupertinoIcons.delete, color: CupertinoColors.white),
                ),
                onDismissed: (_) => eliminar(e),
                child: GestureDetector(
                  onTap: () => equipoSeleccionado.value = e,
                  child: Container(
                    color: CupertinoColors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                                color: e.colorFlutter, shape: BoxShape.circle)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text((elegido != null ? '${palabra.value} ' : '') + e.nombre,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: CupertinoColors.black)),
                              Text(e.ciudad,
                                  style: const TextStyle(
                                      fontSize: 14, color: CupertinoColors.systemGrey)),
                            ],
                          ),
                        ),
                        if (activo)
                          const Icon(CupertinoIcons.check_mark_circled_solid,
                              color: CupertinoColors.activeGreen),
                        CupertinoButton(
                          padding: const EdgeInsets.only(left: 12),
                          onPressed: () => formulario(e),
                          child: const Icon(CupertinoIcons.pencil),
                        ),
                        CupertinoButton(
                          padding: const EdgeInsets.only(left: 4),
                          onPressed: () => confirmarEliminar(e),
                          child: const Icon(
                            CupertinoIcons.delete,
                            color: CupertinoColors.destructiveRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}