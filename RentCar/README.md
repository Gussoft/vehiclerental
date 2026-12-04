# RentCar Perú - Backend

Backend REST para alquiler de autos, camionetas y SUV en Perú. Java 17, Spring Boot 3.4, PostgreSQL, Spring Security/JWT, JPA, Flyway, Lombok, OpenAPI y generación de voucher PDF.

## Requisitos
- JDK 17
- Maven 3.9+
- Docker y Docker Compose

## Ejecución
1. Copiar `.env.example` a `.env` y configurar secretos/credenciales.
2. `docker compose up -d` (Compose carga automáticamente el archivo `.env`).
3. Exportar las variables antes de iniciar Spring: `set -a && source .env && set +a` (Linux/macOS) o configurar las mismas variables en el entorno de ejecución de Windows.
4. `mvn clean spring-boot:run`
4. Swagger: http://localhost:8080/swagger-ui.html

## Variables
`DB_URL`, `DB_USER`, `DB_PASSWORD`, `JWT_SECRET`, `JWT_EXPIRATION_MS`, `APP_ADMIN_EMAIL`, `APP_ADMIN_PASSWORD`, `APP_ADMIN_DOCUMENT_NUMBER`. En una base vacía, configura los tres valores APP_ADMIN para crear el primer administrador. La contraseña inicial exige al menos 12 caracteres. En producción configura JWT_SECRET con al menos 32 bytes aleatorios.

## Seguridad
- Registro público siempre crea ROLE_USUARIO.
- ROLE_ADMIN se crea desde `POST /api/admin/users/admin`, protegido por ROLE_ADMIN; no hay asignación de rol desde registro público.
- `/api/admin/**` requiere ROLE_ADMIN. `/api/rentals/**` y `/api/users/**` requieren autenticación.
- Las respuestas HTTP usan DTOs y mappers; las entidades JPA no se exponen desde controllers.

## Endpoints principales
### Auth
- POST `/api/auth/register`
- POST `/api/auth/login`
### Perfil
- GET/PUT `/api/users/me`
### Público
- GET `/api/agencies?department=Lima`
- GET `/api/vehicles/available?department=Lima&startAt=2026-12-05T09:00:00&endAt=2026-12-06T18:00:00`
### Admin
- GET `/api/admin/users`; PUT `/api/admin/users/{id}`; POST `/api/admin/users/admin`
- GET/POST `/api/admin/vehicles`; GET/PUT/DELETE `/api/admin/vehicles/{id}`; PATCH `/api/admin/vehicles/{id}/rates`
- GET/POST `/api/admin/agencies`; PUT/DELETE `/api/admin/agencies/{id}`
- GET `/api/admin/rentals`; POST `/api/admin/rentals/{id}/pickup`; POST `/api/admin/rentals/{id}/return`; POST `/api/admin/rentals/{id}/cancel`
- GET `/api/admin/payments`; POST `/api/admin/payments/{rentalId}/confirm?reference=...`; POST `/api/admin/payments/{rentalId}/fail`
### Usuario autenticado
- POST `/api/rentals`; GET `/api/rentals/mine`; GET `/api/rentals/{id}`; POST `/api/rentals/{id}/cancel`; POST `/api/rentals/{id}/payment`; GET `/api/rentals/{id}/voucher`

## Pago
Se registra CASH, CARD o YAPE. La API deja el pago PENDING hasta que un administrador o una integración externa confiable confirme la operación mediante `/api/admin/payments/{rentalId}/confirm`. No se simula una confirmación real de Yape ni de tarjeta. La integración con adquirente/Yape requiere credenciales y webhooks del proveedor.

## Alquiler y disponibilidad
Se valida solapamiento temporal y se bloquea la fila del vehículo durante la creación de la reserva para reducir carreras concurrentes y evitar dobles reservas. La tarifa se calcula por bloques completos de 24 horas más las horas adicionales iniciadas. Las reservas permanecen PENDING_PAYMENT hasta confirmar el pago. El recojo cambia el alquiler a ACTIVE y el vehículo a RENTED; la devolución lo completa y actualiza su sede.

## Manejo de errores
`@RestControllerAdvice` devuelve `timestamp`, `status`, `error`, `message`, `path` y `validationErrors`.

## Consideraciones de producción
Configurar pasarela de pago, almacenamiento de vouchers, auditoría, políticas de cancelación/reembolso, verificación de identidad y comprobantes electrónicos SUNAT. El voucher PDF actual es un comprobante interno de reserva, no una factura/boleta tributaria.
