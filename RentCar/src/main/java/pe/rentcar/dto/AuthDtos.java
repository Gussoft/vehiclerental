package pe.rentcar.dto;

import pe.rentcar.domain.DocumentType;
import jakarta.validation.constraints.*;

public class AuthDtos {
    public record RegisterRequest(@NotBlank @Email String email, @NotBlank @Size(min = 8) String password,
                                  @NotNull DocumentType documentType, @NotBlank String documentNumber,
                                  @NotBlank String firstName, @NotBlank String lastName, String phone, String address) {
    }

    public record LoginRequest(@NotBlank @Email String email, @NotBlank String password) {
    }

    public record AuthResponse(String token, String tokenType, String role) {
    }
}
