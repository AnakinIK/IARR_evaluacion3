// FILE: alumno_form.dart
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'foto_entrega_screen.dart';

class AlumnoForm extends StatefulWidget {
  const AlumnoForm({super.key});

  @override
  State<AlumnoForm> createState() => _AlumnoFormState();
}

class _AlumnoFormState extends State<AlumnoForm> {
  Uint8List? previewBytes;
  String? previewDesc;

  // Si en el futuro FotoEntregaScreen regresa datos via Navigator.pop,
  // aquí los recibiremos y mostraremos como mini-preview.
  Future<void> _openFotoScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FotoEntregaScreen()),
    );

    // Si la pantalla de foto devuelve datos (p. ej. {'bytes':..., 'desc':...}),
    // los procesamos aquí. Por ahora FotoEntregaScreen no devuelve nada,
    // así que esto es opcional y seguro.
    if (result is Map) {
      setState(() {
        previewBytes = result['bytes'] as Uint8List?;
        previewDesc = result['descripcion'] as String?;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final int userId = (args is int) ? args : 0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Panel de trabajador"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFFFFF), // blanco
              Color(0xFF000000), // negro
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            children: [
              // Encabezado con avatar estilo minimalista
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFFFFF), Color(0xFFFFF6FB)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    padding: const EdgeInsets.all(6),
                      child: const CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 34, color: Colors.black),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        const Text(
                          "Bienvenido",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Panel de trabajador",
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Acción extra (opcional)
                  IconButton(
                    icon: const Icon(Icons.settings, color: Colors.black54),
                    onPressed: () {
                      // placeholder para ajustes futuros
                    },
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Tarjeta principal
              Container(
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.14),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      "Acciones rápidas",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Botón grande: Ir al mapa
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.map),
                        label: const Text("Ir al mapa", style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 6,
                        ),
                        onPressed: () {
                          Navigator.pushNamed(context, "/mapa", arguments: userId);
                        },
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Botón: Ver historial
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.history),
                        label: const Text("Ver historial", style: TextStyle(fontSize: 16)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Colors.black),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(context, "/historial", arguments: userId);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ---------- Apartado tipo "menu" para la foto ----------
              Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white70.withOpacity(0.15)),
                ),
                child: Column(
                  children: [
                    // Título del apartado
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                        children: const [
                          Icon(Icons.photo_camera, color: Colors.black),
                          SizedBox(width: 10),
                          Text(
                            "Foto de entrega",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF333333),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Divider(height: 1),

                    // Item de menu: Abrir pantalla de foto (estilo historial)
                    ListTile(
                      leading: const Icon(Icons.upload_file, color: Colors.black),
                      title: const Text("Abrir gestor de fotos"),
                      subtitle: const Text("Tomar / subir foto y agregar descripción"),
                      trailing: const Icon(Icons.chevron_right, color: Colors.black54),
                      onTap: _openFotoScreen,
                    ),

                    // Mini-preview (si hay)
                    if (previewBytes != null) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(previewBytes!, width: 72, height: 72, fit: BoxFit.cover),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                previewDesc ?? "Descripción de la foto",
                                style: const TextStyle(color: Colors.black87),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.black54),
                              onPressed: () {
                                setState(() {
                                  previewBytes = null;
                                  previewDesc = null;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Pie con copyright o mensaje
              

              const SizedBox(height: 26),
            ],
          ),
        ),
      ),
    );
  }
}
