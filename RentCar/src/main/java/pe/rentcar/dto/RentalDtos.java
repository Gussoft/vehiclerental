package pe.rentcar.dto;

import jakarta.validation.constraints.*;

import java.time.LocalDateTime;

import pe.rentcar.domain.PaymentMethod;

public class RentalDtos {
    public record CreateRentalRequest(@NotNull Long vehicleId, @NotNull Long pickupAgencyId,
                                      @NotNull Long returnAgencyId, @NotNull LocalDateTime startAt,
                                      @NotNull LocalDateTime endAt, @NotNull PaymentMethod paymentMethod) {
    }
}
