class Formatos {
  /// Convierte un número a formato de moneda hondureña.
  static String moneda(double cantidad) {
    return 'L ${cantidad.toStringAsFixed(2)}';
  }

  /// Formatea una fecha como día/mes/año.
  static String fecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final anio = fecha.year.toString();

    return '$dia/$mes/$anio';
  }

  /// Formatea una fecha incluyendo la hora.
  static String fechaHora(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final anio = fecha.year.toString();
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minutos = fecha.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$anio $hora:$minutos';
  }

  /// Convierte el estado de un pedido a un texto legible.
  static String estadoPedido(String estado) {
    switch (estado) {
      case 'pendiente':
        return 'Pendiente';
      case 'en_preparacion':
        return 'En preparación';
      case 'listo':
        return 'Listo';
      case 'entregado':
        return 'Entregado';
      case 'pagado':
        return 'Pagado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return 'Desconocido';
    }
  }

  /// Convierte el estado de una mesa a un texto legible.
  static String estadoMesa(String estado) {
    switch (estado) {
      case 'disponible':
        return 'Disponible';
      case 'ocupada':
        return 'Ocupada';
      case 'fuera_servicio':
        return 'Fuera de servicio';
      default:
        return 'Desconocido';
    }
  }

  /// Convierte el método de pago a un texto legible.
  static String metodoPago(String metodo) {
    switch (metodo) {
      case 'efectivo':
        return 'Efectivo';
      case 'tarjeta':
        return 'Tarjeta';
      case 'transferencia':
        return 'Transferencia';
      default:
        return 'Desconocido';
    }
  }
}
