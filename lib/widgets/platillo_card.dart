import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class PlatilloImagen extends StatelessWidget {
  final String url;
  final double width;
  final double height;
  final double borderRadius;

  const PlatilloImagen({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    this.borderRadius = 10,
  });

  bool get _esUrlValida {
    final uri = Uri.tryParse(url.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Widget _contenidoPredeterminado() {
    return Container(
      width: width,
      height: height,
      color: AppColors.charcoal700,
      child: const Icon(Icons.restaurant, color: AppColors.gold400),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_esUrlValida) return _contenidoPredeterminado();

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url.trim(),
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progreso) {
          if (progreso == null) return child;

          return SizedBox(
            width: width,
            height: height,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.gold400,
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _contenidoPredeterminado();
        },
      ),
    );
  }
}
