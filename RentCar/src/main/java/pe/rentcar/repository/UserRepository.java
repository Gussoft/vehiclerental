package pe.rentcar.repository;

import pe.rentcar.model.AppUser;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface UserRepository extends JpaRepository<AppUser, Long> {
    Optional<AppUser> findByEmail(String email);

    boolean existsByEmail(String email);

    boolean existsByDocumentNumber(String n);

    boolean existsByRole(pe.rentcar.domain.Role role);
}
