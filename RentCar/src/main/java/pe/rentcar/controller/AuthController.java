package pe.rentcar.controller;

import pe.rentcar.dto.AuthDtos.*;
import pe.rentcar.service.AuthService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.tags.Tag;

@RestController
@RequestMapping("/api/auth")
@Tag(name = "Autenticación")
public class AuthController {
    private final AuthService service;

    public AuthController(AuthService s) {
        service = s;
    }

    @PostMapping("/register")
    public AuthResponse register(@Valid @RequestBody RegisterRequest x) {
        return service.register(x);
    }

    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest x) {
        return service.login(x);
    }
}