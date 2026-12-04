# RentCar Perú — Aplicación iOS

Aplicación nativa desarrollada con **SwiftUI**, compatible con iOS 17 o superior. El proyecto está preparado para abrirse directamente en Xcode y conectarse al backend Java 17 / Spring Boot existente.

## Funcionalidades

### Usuario
- Registro e inicio de sesión con JWT.
- Consulta de agencias activas y búsqueda de vehículos disponibles por departamento y rango de fechas.
- Filtros por categoría: AUTO y CAMIONETA.
- Ficha del vehículo con imagen de referencia ampliada, placa, año, asientos, ubicación y tarifas por hora/día.
- Reserva con agencia de recojo, agencia de devolución (puede ser otra sede), fechas y método de pago.
- Registro opcional de referencia de pago para Yape/tarjeta/efectivo. El backend mantiene el pago pendiente hasta la confirmación administrativa o la integración de una pasarela real.
- Historial, detalle y cancelación de alquileres cuando el estado lo permite.
- Descarga y compartición del voucher PDF del backend.
- Consulta y actualización de datos personales.

### Administrador (`ROLE_ADMIN`)
- Panel para consultar reservas, registrar recojos y devoluciones y cancelar reservas permitidas.
- Consulta de pagos y confirmación o marcado como fallido.
- Alta, edición, actualización de tarifas y desactivación lógica de vehículos.
- Alta, edición y desactivación lógica de agencias.
- Consulta, edición y habilitación/deshabilitación de usuarios.
- Creación de otros administradores.

## Estructura

```text
RentCarPeru/
├── App/                 # Punto de entrada y navegación raíz
├── Core/
│   ├── Design/          # Colores, botones y componentes comunes
│   ├── Networking/      # APIClient y servicios REST
│   └── Security/        # Token JWT en Keychain
├── Features/
│   ├── Auth/
│   ├── Home/
│   ├── Vehicles/
│   ├── Rentals/
│   ├── Profile/
│   └── Admin/
├── Models/              # DTOs Codable
└── Resources/           # Info.plist
```

La capa de vistas no construye solicitudes HTTP directamente. Las vistas llaman a `RentCarService`, que utiliza `APIClient`; los modelos de red son DTOs y no entidades del backend. El token se almacena en Keychain.

## Abrir en Xcode

1. Descomprime el ZIP.
2. Abre `RentCarPeru.xcodeproj`.
3. Selecciona el esquema **RentCarPeru**.
4. Selecciona un simulador iPhone o tu iPhone conectado.
5. En **Signing & Capabilities**, selecciona tu Team de desarrollo si Xcode lo solicita.
6. Ejecuta con `⌘ + R`.

No requiere CocoaPods, Swift Package Manager ni dependencias externas.

## Conexión con el backend

La URL inicial está configurada como `http://localhost:8080`.

- **Simulador iOS en el mismo Mac:** `http://localhost:8080` normalmente apunta al backend ejecutándose en ese Mac.
- **iPhone físico:** en la pestaña **Mi cuenta → Conexión**, reemplaza la URL por la IP local de tu Mac, por ejemplo `http://192.168.1.20:8080`. El iPhone y el Mac deben estar en la misma red y el firewall debe permitir el puerto 8080.
- **Servidor publicado:** utiliza la URL HTTPS de tu backend.

Comprueba primero que el backend responde desde el Mac, por ejemplo en `http://localhost:8080/swagger-ui.html`.

> Para facilitar pruebas locales, `Info.plist` permite conexiones HTTP mediante App Transport Security. Antes de distribuir la aplicación, publica el backend con HTTPS y elimina `NSAllowsArbitraryLoads`.

## Imágenes referenciales

La aplicación usa una fotografía referencial para **AUTO** y otra para **CAMIONETA**, servidas desde Unsplash. La miniatura aparece en cada tarjeta y la misma imagen se muestra en mayor tamaño al abrir el detalle. No son fotografías reales de la unidad reservada ni vienen del backend. Requieren conexión a internet; si no cargan, se muestra un icono local de respaldo.

- Auto: fotografía de [Lenszone en Unsplash](https://unsplash.com/photos/a-white-toyota-car-is-parked-outdoors-DjLraiQJ9js).
- Camioneta: fotografía de [Peter Pryharski en Unsplash](https://unsplash.com/photos/white-toyota-tacoma-crew-cab-pickup-truck-parked-outdoors-rHTSg9ofcuc).

## Contratos del backend utilizados

- `POST /api/auth/register`, `POST /api/auth/login`
- `GET /api/agencies`, `GET /api/vehicles/available`
- `POST /api/rentals`, `GET /api/rentals/mine`, `GET /api/rentals/{id}`, `POST /api/rentals/{id}/cancel`, `POST /api/rentals/{id}/payment`, `GET /api/rentals/{id}/voucher`
- `GET /api/users/me`, `PUT /api/users/me`
- Administración: `/api/admin/users`, `/api/admin/vehicles`, `/api/admin/agencies`, `/api/admin/rentals`, `/api/admin/payments` y sus operaciones de gestión.

## Consideraciones

- La aplicación registra solicitudes de pago; no cobra tarjetas ni valida operaciones Yape por sí misma. La confirmación sigue siendo responsabilidad del administrador o de una pasarela/webhook confiable.
- Los precios y estados mostrados provienen del backend. El cálculo final de la reserva lo realiza el backend.
- Las fechas se envían como `LocalDateTime` (`yyyy-MM-dd'T'HH:mm:ss`) para coincidir con el contrato actual de Spring Boot.
- El proyecto fue revisado mediante análisis sintáctico de Swift y validación del proyecto/plist en este entorno. **No se pudo ejecutar una compilación iOS real aquí**, porque no hay Xcode ni SDK de iOS en el entorno; la compilación y prueba final deben hacerse en tu MacBook Air M5.
