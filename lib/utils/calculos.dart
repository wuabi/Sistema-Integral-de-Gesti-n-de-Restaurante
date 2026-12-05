class Calculos {
  static double redondearDosDecimales(double valor) {
    if (!valor.isFinite) return 0.0;
    return (valor * 100).roundToDouble() / 100;
  }

  /// Calcula el subtotal de un platillo.
  static double calcularSubtotalPlatillo({
    required double precio,
    required int cantidad,
  }) {
    if (!precio.isFinite || cantidad <= 0) return 0.0;
    return redondearDosDecimales(precio * cantidad);
  }

  /// Suma los subtotales de los detalles de un pedido.
  static double calcularSubtotalPedido(List<double> subtotales) {
    var subtotalCentavos = 0;
    for (final subtotal in subtotales) {
      subtotalCentavos += ((subtotal.isFinite ? subtotal : 0) * 100).round();
    }
    return subtotalCentavos / 100;
  }

  /// Calcula el descuento aplicado sobre el subtotal.
  static double calcularDescuento({
    required double subtotal,
    required double porcentaje,
  }) {
    if (subtotal <= 0 || porcentaje <= 0) return 0.0;

    final porcentajeValido = porcentaje.clamp(0.0, 100.0);
    return redondearDosDecimales(subtotal * porcentajeValido / 100);
  }

  /// Calcula el total después de aplicar el descuento.
  static double calcularTotal({
    required double subtotal,
    required double descuento,
  }) {
    final total = subtotal - descuento;
    return redondearDosDecimales(total < 0 ? 0.0 : total);
  }

  /// Calcula el cambio que se debe entregar al cliente.
  static double calcularCambio({
    required double montoRecibido,
    required double total,
  }) {
    final cambio = montoRecibido - total;
    return redondearDosDecimales(cambio < 0 ? 0.0 : cambio);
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
    return redondearDosDecimales(ventasTotales / cantidadPedidos);
  }
}
