// FILE: historial_screen.dart
import 'package:flutter/material.dart';
import '../services/attendance_service.dart';

class HistorialScreen extends StatelessWidget {
  final int userId;

  const HistorialScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Historial de Asistencias")),
      body: FutureBuilder(
        future: AttendanceService().obtenerHistorial(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text("Error obteniendo datos 😢"),
            );
          }

          final asistencias = snapshot.data as List;

          if (asistencias.isEmpty) {
            return const Center(
              child: Text(
                "No hay asistencias registradas todavía 📭",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            itemCount: asistencias.length,
            itemBuilder: (context, i) {
              final a = asistencias[i];

              return Card(
                margin: const EdgeInsets.all(12),
                elevation: 3,
                color: Colors.grey.shade100,
                child: ListTile(
                  leading: const Icon(Icons.location_on, color: Colors.black),
                  title: Text(
                    a["address"] ?? "Dirección no disponible",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Lat: ${a['latitude']}\n"
                    "Lon: ${a['longitude']}\n"
                    "Fecha: ${a['registered_at']}",
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
