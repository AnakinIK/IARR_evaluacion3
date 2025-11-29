import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class FotoEntregaScreen extends StatefulWidget {
  const FotoEntregaScreen({super.key});

  @override
  State<FotoEntregaScreen> createState() => _FotoEntregaScreenState();
}

class _FotoEntregaScreenState extends State<FotoEntregaScreen> {
  Uint8List? _previewBytes;
  XFile? _pickedFile;
  final picker = ImagePicker();
  final descripcionController = TextEditingController();

  // ------------------------------
  // TOMAR FOTO
  // ------------------------------
  Future<void> tomarFoto() async {
    final img = await picker.pickImage(source: ImageSource.camera);

    if (img != null) {
      final bytes = await img.readAsBytes();
      setState(() {
        _previewBytes = bytes;
        _pickedFile = img;
      });
    }
  }

  // ------------------------------
  // SUBIR FOTO (A TU API) - placeholder
  // ------------------------------
  Future<void> subirFoto() async {
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Primero toma una foto")),
      );
      return;
    }

    // Aquí iría la lógica para subir la foto a tu API.
    // Por ahora mostramos un mensaje de éxito simulando la subida.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Foto subida correctamente ✔")),
    );
  }

  // ------------------------------
  // PREVIEW
  // ------------------------------
  Widget vistaPrevia() {
    if (_previewBytes == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.pink.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          "No hay foto tomada",
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.memory(
        _previewBytes!,
        width: 200,
        height: 200,
        fit: BoxFit.cover,
      ),
    );
  }

  @override
  void dispose() {
    descripcionController.dispose();
    super.dispose();
  }

  // ------------------------------
  // UI
  // ------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Subir Foto"),
        backgroundColor: Colors.black,
        elevation: 3,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 10,
                    color: Colors.black12,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "Foto de evidencia",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),
                  vistaPrevia(),

                  const SizedBox(height: 15),
                  TextField(
                    controller: descripcionController,
                    decoration: InputDecoration(
                      labelText: "Descripción",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: tomarFoto,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text("Tomar Foto"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      ElevatedButton.icon(
                        onPressed: subirFoto,
                        icon: const Icon(Icons.upload),
                        label: const Text("Subir"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black87,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
