package pe.rentcar.dto;

import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.time.*;

import pe.rentcar.domain.*;

public class ApiDtos {
    public record UserResponse(Long id, String email, Role role, DocumentType documentType, String documentNumber,
                               String firstName, String lastName, String phone, String address, boolean enabled,
                               Instant createdAt) {
    }

    public record UpdateUserRequest(@Email String email, @NotBlank String firstName, @NotBlank String lastName,
                                    String phone, String address, Boolean enabled) {
    }

    public record VehicleRequest(@NotBlank String plate, @NotBlank String brand, @NotBlank String model,
                                 @Min(1900) Integer year, @NotBlank String category, @Min(1) Integer seats,
                                 @NotNull @DecimalMin("0.01") BigDecimal hourlyRate,
                                 @NotNull @DecimalMin("0.01") BigDecimal dailyRate, @NotNull Long currentAgencyId,
                                 String description, VehicleStatus status) {
    }

    public record VehicleResponse(Long id, String plate, String brand, String model, Integer year, String category,
                                  Integer seats, BigDecimal hourlyRate, BigDecimal dailyRate, VehicleStatus status,
                                  Long agencyId, String agencyName, String department, String description) {
    }

    public record AgencyRequest(@NotBlank String name, @NotBlank String department, String province, String address,
                                String phone, Boolean active) {
    }

    public record AgencyResponse(Long id, String name, String department, String province, String address, String phone,
                                 boolean active) {
    }

    public record RentalResponse(Long id, Long vehicleId, String vehicle, String plate, Long userId, String customer,
                                 Long pickupAgencyId, String pickupAgency, Long returnAgencyId, String returnAgency,
                                 LocalDateTime startAt, LocalDateTime endAt, BigDecimal total, String status,
                                 LocalDateTime createdAt, LocalDateTime returnedAt) {
    }

    public record PaymentRequest(@NotNull PaymentMethod method, String operationReference) {
    }

    public record PaymentResponse(Long id, Long rentalId, PaymentMethod method, PaymentStatus status, BigDecimal amount,
                                  String operationReference, LocalDateTime paidAt) {
    }

    public record RateRequest(@NotNull @DecimalMin("0.01") BigDecimal hourlyRate,
                              @NotNull @DecimalMin("0.01") BigDecimal dailyRate) {
    }
}
