package pe.rentcar.config;

import pe.rentcar.model.AppUser;
import pe.rentcar.domain.*;
import pe.rentcar.repository.UserRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.time.Instant;

@Component
public class AdminBootstrap implements ApplicationRunner {
    private final UserRepository users;
    private final PasswordEncoder encoder;
    @Value("${app.bootstrap-admin.email:}")
    private String email;
    @Value("${app.bootstrap-admin.password:}")
    private String password;
    @Value("${app.bootstrap-admin.document-number:}")
    private String document;

    public AdminBootstrap(UserRepository u, PasswordEncoder e) {
        users = u;
        encoder = e;
    }

    @Override
    public void run(ApplicationArguments args) {
        if (email.isBlank() || password.isBlank() || document.isBlank() || users.existsByRole(Role.ROLE_ADMIN)) return;
        if (password.length() < 12)
            throw new IllegalStateException("APP_ADMIN_PASSWORD debe tener al menos 12 caracteres");
        AppUser u = new AppUser();
        u.setEmail(email.toLowerCase());
        u.setPassword(encoder.encode(password));
        u.setRole(Role.ROLE_ADMIN);
        u.setDocumentType(DocumentType.DNI);
        u.setDocumentNumber(document);
        u.setFirstName("Administrador");
        u.setLastName("Sistema");
        u.setEnabled(true);
        u.setCreatedAt(Instant.now());
        users.save(u);
    }
}
