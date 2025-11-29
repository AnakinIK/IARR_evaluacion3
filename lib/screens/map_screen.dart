// FILE: map_screen.dart
// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/attendance_service.dart';
import 'historial_screen.dart';

// 🔥 IMPORTANTE: lo que integra fotos
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'dart:convert';

// Import de la nueva pantalla de foto
import 'foto_entrega_screen.dart';

class MapScreen extends StatefulWidget {
  final int userId;
  const MapScreen({super.key, required this.userId});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? userLocation;
  bool loading = true;
  final MapController mapController = MapController();

  // -----------------------------
  // (Se conservan las variables de foto por compatibilidad,
  //  aunque la lógica principal de foto está ahora en FotoEntregaScreen)
  // -----------------------------
  Uint8List? _imageBytes;
  XFile? _pickedFile;
  final picker = ImagePicker();
  String? uploadedImageUrl;
  final descripcionController = TextEditingController();

  // -----------------------------
  // PAQUETES ASIGNADOS
  // -----------------------------
  List<Map<String, dynamic>> paquetes = [
    {"id": 101, "direccion": "Av. México 123"},
    {"id": 102, "direccion": "Calle Juárez 505"},
    {"id": 103, "direccion": "Insurgentes 900"},
    {"id": 104, "direccion": "Boulevard Hidalgo 77"},
  ];

  Map<String, dynamic>? paqueteSeleccionado;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  // ------------------------------------
  // OBTENER UBICACIÓN DEL USUARIO
  // ------------------------------------
  Future<void> getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => loading = false);
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      userLocation = LatLng(pos.latitude, pos.longitude);
      loading = false;
    });
  }

  // (Opcional: mantener estas funciones si quieres reusarlas desde aquí)
  Future<void> tomarFoto() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _pickedFile = pickedFile;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Foto tomada correctamente ✅")),
      );
    }
  }

  Future<void> subirFoto() async {
    if (_pickedFile == null || _imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Primero toma una foto!")),
      );
      return;
    }

    try {
      final uri = Uri.parse("http://127.0.0.1:8000/fotos/");

      var request = http.MultipartRequest('POST', uri);

      request.fields['descripcion'] = descripcionController.text;

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          _imageBytes!,
          filename: _pickedFile!.name,
        ),
      );

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        uploadedImageUrl = data["foto"]["ruta_foto"];

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Foto subida correctamente 🎉"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error al subir foto ❌ (${response.statusCode})"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ------------------------------------
  // REGISTRAR ASISTENCIA
  // ------------------------------------
  Future<void> registrarAsistencia() async {
    if (userLocation == null) return;

    final service = AttendanceService();
    final respuesta = await service.registrarAsistencia(
      widget.userId,
      userLocation!.latitude,
      userLocation!.longitude,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Entrega registrada ✔\n${respuesta['address']}",
        ),
      ),
    );
  }

  // ------------------------------------
  // MODAL SELECTOR DE PAQUETES
  // ------------------------------------
  void _mostrarSelectorPaqueteModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Seleccionar paquete",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...paquetes.map((p) {
                return ListTile(
                  title: Text(
                    "ID: ${p['id']} — ${p['direccion']}",
                    style: const TextStyle(color: Colors.white),
                  ),
                  leading: const Icon(
                    Icons.local_shipping,
                    color: Colors.white70,
                  ),
                  onTap: () {
                    setState(() => paqueteSeleccionado = p);
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Paquete seleccionado:\nID ${p['id']} — ${p['direccion']}",
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  // ------------------------------------
  // PREVIEW (se mantiene si deseas usar aquí)
  // ------------------------------------
  Widget fotoPreview() {
    if (_imageBytes == null) {
      return const Text(
        "No hay foto tomada",
        style: TextStyle(color: Colors.white70),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.memory(_imageBytes!, width: 150, height: 150, fit: BoxFit.cover),
    );
  }

  // ------------------------------------
  // BUILD
  // ------------------------------------
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF121212),
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),

      // -------------------------------
      // APPBAR
      // -------------------------------
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Mapa de Entrega"),
        actions: [
          // Historial
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistorialScreen(userId: widget.userId),
                ),
              );
            },
          ),

          // Abrir pantalla de foto (nueva pantalla tipo historial)
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FotoEntregaScreen(),
                ),
              );
            },
          ),

          // (Opcional) Subir Foto rápido — ahora simplemente llama a subirFoto local (si prefieres quitarlo, dime)
          IconButton(
            icon: const Icon(Icons.upload_outlined),
            onPressed: subirFoto,
          ),

          // Seleccionar paquete
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => _mostrarSelectorPaqueteModal(),
          ),
        ],
      ),

      // -------------------------------
      // BODY
      // -------------------------------
      body: Column(
        children: [
          Expanded(
            child: ClipRRect(
              child: FlutterMap(
                mapController: mapController,
                options: MapOptions(
                  center: userLocation!,
                  zoom: 17,
                ),
                children: [
                  TileLayer(
                    urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: userLocation!,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          size: 40,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // (Quitado) Selector de paquete abajo — ya está en modal/appbar

          // (Quitado) Bloque de foto abajo — ahora está en FotoEntregaScreen

          const SizedBox(height: 12),
        ],
      ),

      // ------------------------------------
      // BOTÓN PRINCIPAL
      // ------------------------------------
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        onPressed: registrarAsistencia,
        icon: const Icon(Icons.check),
        label: const Text("Registrar entrega"),
      ),
    );
  }
}
