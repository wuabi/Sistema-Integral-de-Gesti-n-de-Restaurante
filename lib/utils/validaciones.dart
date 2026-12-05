class Validaciones {
  /// Comprueba que un campo no esté vacío.
  static String? validarCampoObligatorio(
    String? valor, {
    String nombreCampo = 'Este campo',
  }) {
    if (valor == null || valor.trim().isEmpty) {
      return '$nombreCampo es obligatorio';
    }

    return null;
  }

  /// Comprueba que un número sea válido y positivo.
  static String? validarNumeroPositivo(
    String? valor, {
    String nombreCampo = 'El valor',
  }) {
    if (valor == null || valor.trim().isEmpty) {
      return '$nombreCampo es obligatorio';
    }

    final numero = double.tryParse(valor.trim());

    if (numero == null || !numero.isFinite) {
      return '$nombreCampo debe ser un número válido';
    }

    if (numero <= 0) {
      return '$nombreCampo debe ser mayor que cero';
    }

    return null;
  }

  /// Comprueba que una cantidad sea un entero positivo.
  static String? validarCantidad(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'La cantidad es obligatoria';
    }

    final cantidad = int.tryParse(valor.trim());

    if (cantidad == null || cantidad <= 0) {
      return 'Ingrese una cantidad válida';
    }

    return null;
  }

  /// Comprueba que un precio sea mayor que cero.
  static String? validarPrecio(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El precio es obligatorio';
    }

    final precio = double.tryParse(valor.trim());

    if (precio == null || !precio.isFinite || precio <= 0) {
      return 'Ingrese un precio válido';
    }

    return null;
  }

  /// Comprueba que un descuento esté entre 0 y 100.
  static String? validarDescuento(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return null;
    }

    final descuento = double.tryParse(valor.trim());

    if (descuento == null ||
        !descuento.isFinite ||
        descuento < 0 ||
        descuento > 100) {
      return 'El descuento debe estar entre 0 y 100';
    }

    return null;
  }

  /// Comprueba que el número de personas sea válido.
  static String? validarCantidadPersonas(
    String? valor, {
    required int capacidadMesa,
  }) {
    final error = validarCantidad(valor);

    if (error != null) return error;

    final personas = int.parse(valor!.trim());

    if (personas > capacidadMesa) {
      return 'La mesa solo tiene capacidad para $capacidadMesa personas';
    }

    return null;
  }

  /// Comprueba que el monto recibido cubra el total.
  static String? validarMontoRecibido({
    required double montoRecibido,
    required double total,
  }) {
    if (!montoRecibido.isFinite || montoRecibido < 0) {
      return 'Ingrese un monto válido';
    }

    if (montoRecibido < total) {
      return 'El monto recibido es insuficiente';
    }

    return null;
  }

  /// Comprueba que un estado pertenezca a los estados permitidos.
  static bool validarEstado(String estado, List<String> estadosPermitidos) {
    return estadosPermitidos.contains(estado);
  }
}
