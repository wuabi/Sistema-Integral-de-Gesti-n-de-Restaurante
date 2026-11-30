import 'package:flutter/material.dart';

class ModuloScreen extends StatelessWidget {
  final String titulo;
  final IconData icono;

  const ModuloScreen({super.key, required this.titulo, required this.icono});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icono, color: const Color(0xFFB77923), size: 55),
            ),
            const SizedBox(height: 25),
            Text(
              titulo,
              style: const TextStyle(
                color: Color(0xFF302014),
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Este módulo estará disponible próximamente.',
              style: TextStyle(color: Color(0xFF82766B), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
