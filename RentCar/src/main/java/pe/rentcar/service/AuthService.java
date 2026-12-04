package pe.rentcar.service;

import pe.rentcar.dto.AuthDtos.*;
import pe.rentcar.model.AppUser;
import pe.rentcar.domain.Role;
import pe.rentcar.repository.UserRepository;
import pe.rentcar.security.JwtService;
import org.springframework.stereotype.Service;
import org.springframework.security.crypto.password.PasswordEncoder;
import pe.rentcar.exception.BusinessException;
import org.springframework.http.HttpStatus;

import java.time.Instant;

@Service
public class AuthService {
    private final UserRepository repo;
    private final PasswordEncoder encoder;
    private final JwtService jwt;

    public AuthService(UserRepository r, PasswordEncoder e, JwtService j) {
        repo = r;
        encoder = e;
        jwt = j;
    }

    public AuthResponse register(RegisterRequest x) {
        if (repo.existsByEmail(x.email()) || repo.existsByDocumentNumber(x.documentNumber()))
            throw new BusinessException("Correo o documento ya registrado", HttpStatus.CONFLICT);
        AppUser u = new AppUser();
        u.setEmail(x.email().toLowerCase());
        u.setPassword(encoder.encode(x.password()));
        u.setRole(Role.ROLE_USUARIO);
        u.setDocumentType(x.documentType());
        u.setDocumentNumber(x.documentNumber());
        u.setFirstName(x.firstName());
        u.setLastName(x.lastName());
        u.setPhone(x.phone());
        u.setAddress(x.address());
        u.setEnabled(true);
        u.setCreatedAt(Instant.now());
        repo.save(u);
        return new AuthResponse(jwt.generate(u.getEmail(), u.getRole().name()), "Bearer", u.getRole().name());
    }

    public AuthResponse login(LoginRequest x) {
        AppUser u = repo.findByEmail(x.email().toLowerCase()).orElseThrow(() -> new BusinessException("Credenciales inválidas", HttpStatus.UNAUTHORIZED));
        if (!u.isEnabled() || !encoder.matches(x.password(), u.getPassword()))
            throw new BusinessException("Credenciales inválidas", HttpStatus.UNAUTHORIZED);
        return new AuthResponse(jwt.generate(u.getEmail(), u.getRole().name()), "Bearer", u.getRole().name());
    }
}
