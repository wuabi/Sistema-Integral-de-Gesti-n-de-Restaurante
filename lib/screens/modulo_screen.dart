import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class ModuloScreen extends StatelessWidget {
  final String titulo;
  final String descripcion;
  final IconData icono;

  const ModuloScreen({
    super.key,
    required this.titulo,
    required this.descripcion,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Container(
          width: 450,
          padding: const EdgeInsets.all(35),
          decoration: BoxDecoration(
            color: AppColors.charcoal800,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, size: 55, color: AppColors.gold400),
              const SizedBox(height: 22),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.gold400,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                descripcion,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
              const Divider(color: AppColors.border),
              const SizedBox(height: 10),
              const Text(
                'MÓDULO EN DESARROLLO',
                style: TextStyle(
                  color: AppColors.gold500,
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
