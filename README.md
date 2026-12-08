# Brasa & Oro — Sistema de Gestión de Restaurante

## 1. Nombre del proyecto

**Brasa & Oro — Sistema de Gestión de Restaurante**

## 2. Integrantes

- Loany Nohelia Matamoros Mejía
- Nury Fabiola Velásquez Caceres
- Samantha Polette Posso Salgado

## 3. Descripción general

Brasa & Oro es un restaurante de tipo *steakhouse* y parrilla. Este proyecto proporciona una aplicación para apoyar sus tareas administrativas y operativas: organizar el menú y las mesas, registrar pedidos, dar seguimiento a su preparación, procesar cobros y consultar reportes.

La información principal se almacena en Cloud Firestore y varias pantallas reciben actualizaciones en tiempo real.

## 4. Plataforma seleccionada

La plataforma configurada en el proyecto es **Web**, mediante Flutter Web. La aplicación se ejecuta en un navegador; la configuración actual de Firebase (`lib/firebase_options.dart`) contiene opciones para Web.

## 5. Tecnologías utilizadas

- **Flutter** y **Dart**: interfaz y lógica de la aplicación.
- **Firebase Core**: inicialización de Firebase.
- **Cloud Firestore**: base de datos documental y sincronización en tiempo real.
- **`pdf` y `printing`**: generación, impresión y guardado de comprobantes e informes.
- **Visual Studio Code**: entorno de desarrollo recomendado.
- **Google Chrome**: ejecución local de la versión web.

## 6. Módulos implementados

La aplicación cuenta con las doce pantallas funcionales requeridas:

1. **Dashboard**: indicadores generales del restaurante y accesos rápidos.
2. **Gestión de categorías**: creación, edición, orden y activación de categorías.
3. **Gestión de platillos**: listado, búsqueda, filtrado y disponibilidad.
4. **Formulario de platillos**: registro y edición de alimentos y bebidas.
5. **Gestión de mesas**: disponibilidad, ocupación, capacidad y ubicación.
6. **Nuevo pedido**: selección de mesa o modalidad para llevar, cliente y platillos.
7. **Carrito y confirmación**: revisión de cantidades, descuento y total antes de crear el pedido.
8. **Gestión de pedidos**: listado general, búsqueda, filtros por estado y acciones operativas.
9. **Detalle del pedido**: consulta del consumo, resumen del cobro y seguimiento de estados.
10. **Panel de cocina**: control de pedidos pendientes, en preparación y listos.
11. **Caja y cobros**: registro de pagos, consulta de pagos y comprobantes.
12. **Reportes e historial**: consultas de ventas, pedidos y estadísticas por periodo.

Los formularios secundarios de categorías y mesas se presentan como ventanas de diálogo.

## 7. Estructura de las seis colecciones de Firestore

Los nombres de las colecciones están escritos tal como se usan en Firestore. Los campos indicados son los que maneja el modelo de la aplicación; `id` corresponde al identificador del documento.

| Colección | Campos principales |
|---|---|
| `categorias` | `nombre` (String), `descripcion` (String), `activo` (Boolean), `orden` (Integer). |
| `platillos` | `categoriaId` (String), `nombre` (String), `descripcion` (String), `precio` (Number), `disponible` (Boolean), `tiempoPreparacion` (Integer), `imagenUrl` (String). |
| `mesas` | `numero` (Integer), `capacidad` (Integer), `estado` (String: `disponible`, `ocupada` o `fuera_servicio`), `ubicacion` (String), `pedidoActualId` (String o `null`). |
| `pedidos` | `numeroPedido` (String), `mesaId` (String; vacío para pedidos para llevar), `cliente` (String), `cantidadPersonas` (Integer), `estado` (String), `fechaCreacion` y `fechaCierre` (Timestamp), `subtotal`, `descuento` y `total` (Number), `observaciones` (String), `historialEstados` (lista de `{ estado, fecha, motivo? }`). |
| `detalle_pedidos` | `pedidoId` (String), `platilloId` (String), `nombrePlatillo` (String), `precioUnitario` (Number), `cantidad` (Integer), `subtotal` (Number), `observaciones` (String). El nombre y precio guardados son una instantánea del pedido. |
| `pagos` | `pedidoId` (String), `metodoPago` (String: `efectivo`, `tarjeta` o `transferencia`), `montoTotal`, `montoRecibido` y `cambio` (Number), `referencia` (String o `null`), `fechaPago` (Timestamp). |

## 8. Diagrama de relaciones entre colecciones

```mermaid
erDiagram
    categorias ||--o{ platillos : categoriaId
    platillos ||--o{ detalle_pedidos : platilloId
    pedidos ||--|{ detalle_pedidos : pedidoId
    mesas o|--o{ pedidos : mesaId
    pedidos ||--o| pagos : pedidoId
```

- Una categoría puede contener varios platillos.
- Los detalles conectan cada pedido con sus platillos y guardan el nombre y precio aplicados en ese momento.
- Una mesa puede asociarse a distintos pedidos a lo largo del tiempo; `mesas.pedidoActualId` identifica el pedido que tiene asignado actualmente.
- Un pedido puede tener cero o un pago. La aplicación usa el identificador del pedido como identificador del documento en `pagos`.
- En pedidos para llevar, `mesaId` se guarda vacío y no hay relación con una mesa.

## 9. Diagrama del flujo de estados de los pedidos

```mermaid
stateDiagram-v2
    [*] --> Pendiente : Registrar pedido
    Pendiente --> EnPreparacion : Iniciar preparación
    EnPreparacion --> Listo : Marcar como listo
    Listo --> Entregado : Marcar como entregado
    Entregado --> Pagado : Registrar cobro
    Pendiente --> Cancelado : Cancelar con motivo
    EnPreparacion --> Cancelado : Cancelar con motivo
```

Los cambios quedan guardados en `historialEstados` con fecha; las cancelaciones también registran el motivo. Los pedidos creados antes de este historial no tienen fechas de cambios anteriores disponibles, pero el detalle muestra su estado actual.

## 10. Procesos de registro y cobro

### Registro de un pedido

1. Se selecciona una mesa disponible o la modalidad para llevar, además del cliente y la cantidad de personas.
2. Se agregan platillos y cantidades; el sistema valida su disponibilidad y los datos de la mesa.
3. En una transacción de Firestore se vuelven a verificar la mesa, los platillos y sus categorías activas.
4. Se calculan subtotal, descuento y total. El precio y nombre vigentes de cada platillo se guardan en `detalle_pedidos` como instantánea.
5. Se registra el pedido en estado `pendiente` junto con el primer evento del historial y sus detalles. Si se eligió una mesa, se marca como ocupada y se asocia al pedido.

### Cobro de un pedido

1. Caja permite cobrar pedidos en estado `entregado`.
2. Se selecciona el método de pago. Para efectivo se valida el monto recibido y se calcula el cambio; para transferencia se solicita la referencia.
3. Una transacción registra el pago, actualiza el pedido a `pagado`, añade el evento al historial y libera la mesa si todavía está asignada a ese pedido.
4. Al completar el cobro, la aplicación puede mostrar el comprobante y permite imprimirlo o guardarlo como PDF.

## 11. Configuración y ejecución

### Requisitos

- Flutter SDK instalado y disponible en `PATH`.
- Google Chrome.
- Acceso a un proyecto de Firebase con Cloud Firestore habilitado.

### Pasos

1. Clonar o descargar este repositorio y abrir la carpeta del proyecto.
2. Instalar dependencias:

   ```bash
   flutter pub get
   ```

3. Revisar `lib/firebase_options.dart`. La configuración incluida corresponde a Firebase Web. Si se utiliza otro proyecto Firebase, generar su configuración con FlutterFire CLI.
4. Crear Cloud Firestore y publicar las reglas del archivo `firestore.rules`:

   ```bash
   firebase deploy --only firestore:rules
   ```

   **Importante:** las reglas actuales contienen una fecha límite del **15 de diciembre de 2026**; deben revisarse y actualizarse antes de esa fecha para evitar que las operaciones dejen de estar permitidas.

5. Ejecutar la aplicación en Chrome:

   ```bash
   flutter run -d chrome
   ```

6. Verificar el proyecto:

   ```bash
   flutter analyze
   flutter test
   ```

## 12. Capturas de pantalla

Las siguientes capturas muestran la aplicación ejecutándose:

![Dashboard de Brasa & Oro](docs/capturas/dashboard.png)

![Gestión de mesas](docs/capturas/mesas.png)

![Gestión de categorías](docs/capturas/categorias.png)

![Gestión de platillos](docs/capturas/platillos.png)
