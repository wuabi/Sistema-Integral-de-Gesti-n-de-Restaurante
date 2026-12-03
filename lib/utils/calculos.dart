class Calculos {
  /// Calcula el subtotal de un platillo.
  static double calcularSubtotalPlatillo({
    required double precio,
    required int cantidad,
  }) {
    return precio * cantidad;
  }

  /// Suma los subtotales de los detalles de un pedido.
  static double calcularSubtotalPedido(List<double> subtotales) {
    return subtotales.fold(0.0, (total, subtotal) => total + subtotal);
  }

  /// Calcula el descuento aplicado sobre el subtotal.
  static double calcularDescuento({
    required double subtotal,
    required double porcentaje,
  }) {
    if (subtotal <= 0 || porcentaje <= 0) return 0.0;

    final porcentajeValido = porcentaje.clamp(0.0, 100.0);
    return subtotal * porcentajeValido / 100;
  }

  /// Calcula el total después de aplicar el descuento.
  static double calcularTotal({
    required double subtotal,
    required double descuento,
  }) {
    final total = subtotal - descuento;
    return total < 0 ? 0.0 : total;
  }

  /// Calcula el cambio que se debe entregar al cliente.
  static double calcularCambio({
    required double montoRecibido,
    required double total,
  }) {
    final cambio = montoRecibido - total;
    return cambio < 0 ? 0.0 : cambio;
  }

  /// Calcula el total de unidades de un carrito.
  static int calcularCantidadProductos(List<int> cantidades) {
    return cantidades.fold(0, (total, cantidad) => total + cantidad);
  }

  /// Calcula el promedio de venta.
  static double calcularTicketPromedio({
    required double ventasTotales,
    required int cantidadPedidos,
  }) {
    if (cantidadPedidos <= 0) return 0.0;
    return ventasTotales / cantidadPedidos;
  }
}
