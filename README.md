
# Sistema Integral de Gestión de Restaurante

## 1. Descripción del proyecto

El Sistema Integral de Gestión de Restaurante es una aplicación desarrollada en Flutter y Firebase, diseñada para facilitar y organizar las operaciones administrativas y operativas de un restaurante.

El sistema permite gestionar categorías, platillos, mesas, pedidos, preparación de alimentos, cobros y reportes, manteniendo la información almacenada en Firebase Firestore.

## 2. Objetivo general

Desarrollar un sistema que permita administrar de manera eficiente los procesos de un restaurante mediante herramientas digitales, facilitando el control de pedidos, mesas, platillos, pagos y reportes.

## 3. Tecnologías utilizadas

- Flutter: desarrollo de la interfaz de usuario.
- Dart: lenguaje de programación.
- Firebase Core: conexión con Firebase.
- Cloud Firestore: almacenamiento de información en la nube.
- Visual Studio Code: entorno de desarrollo.

## 4. Estructura del proyecto

El proyecto está organizado en las siguientes carpetas:

- models: contiene los modelos de datos.
- services: contiene los servicios de conexión y operaciones con Firebase.
- screens: contiene las pantallas del sistema.
- utils: contiene funciones auxiliares, cálculos, validaciones y estilos.

## 5. Módulos del sistema

El sistema cuenta con los siguientes módulos:

1. Dashboard: muestra indicadores generales del restaurante.
2. Categorías: administración de categorías de platillos.
3. Platillos: registro y administración de productos del menú.
4. Mesas: gestión de mesas y disponibilidad.
5. Nuevo pedido: permite registrar pedidos de clientes.
6. Pedidos: consulta y administración de pedidos.
7. Detalle de pedido: visualización de la información de cada pedido.
8. Cocina: seguimiento de pedidos y preparación.
9. Caja: registro y control de cobros.
10. Reportes: consulta de información mediante rangos de fechas.
11. Pagos: consulta del historial de pagos.
12. Carrito: revisión de platillos, cantidades y descuentos antes de confirmar.

## 6. Base de datos

El sistema utiliza Cloud Firestore y cuenta con seis colecciones principales:

| Colección | Descripción |
|---|---|
| categorias | Almacena las categorías de los platillos. |
| platillos | Almacena la información de los productos del menú. |
| mesas | Registra las mesas y su disponibilidad. |
| pedidos | Almacena los pedidos realizados. |
| detalle_pedidos | Guarda los platillos y cantidades de cada pedido. |
| pagos | Almacena los cobros realizados. |

## 7. Funcionalidades principales

- Registro, consulta, modificación y eliminación de información según las operaciones disponibles en cada módulo.
- Búsqueda y filtrado de platillos y pedidos.
- Registro de pedidos y sus detalles mediante transacciones de Firestore.
- Control de estados de los pedidos.
- Seguimiento de pedidos desde cocina.
- Registro de pagos en efectivo, tarjeta y transferencia.
- Cálculo de montos recibidos y cambio.
- Visualización inmediata de la factura al registrar un pago, con opción de imprimir o guardar en PDF desde caja o historial.
- Aplicación de descuentos en pedidos.
- Liberación de mesas después del cobro.
- Consulta de historial de pagos.
- Generación de reportes por rangos de fechas.
- Actualización de información mediante consultas en tiempo real.

## 8. Instalación y ejecución

Para ejecutar el proyecto se necesita tener instalado Flutter y configurado Firebase.

Pasos:

1. Descargar o clonar el proyecto.
2. Abrir la carpeta del proyecto en Visual Studio Code.
3. Ejecutar el siguiente comando:

   flutter pub get

4. Verificar la configuración de Firebase.
5. Ejecutar la aplicación:

   flutter run

## 9. Verificación del proyecto

Para comprobar el estado del código se puede ejecutar:

   flutter analyze

Este comando permite identificar errores y advertencias en el proyecto.

## 10. Datos de prueba

Para comprobar el funcionamiento del sistema se recomienda utilizar:

- Categorías: Bebidas, Comidas y Postres.
- Platillos: Hamburguesa, Pizza, Refresco y Pastel.
- Mesas: Mesa 1, Mesa 2 y Mesa 3.
- Clientes: Cliente de prueba 1 y Cliente de prueba 2.
- Pedidos: pedidos con diferentes cantidades y platillos.
- Pagos: pruebas con efectivo, tarjeta y transferencia.

Los datos deben registrarse desde la aplicación o en Firebase Firestore, respetando los campos definidos en los modelos del proyecto.

## 11. Seguridad

El proyecto utiliza reglas de seguridad de Cloud Firestore para controlar el acceso a las colecciones de la base de datos.

Las reglas deben mantenerse actualizadas y configurarse de acuerdo con el mecanismo de autenticación y los permisos utilizados por la aplicación.

## 12. Autoría

Proyecto académico: Sistema Integral de Gestión de Restaurante.

Tecnologías principales: Flutter, Dart y Firebase.
