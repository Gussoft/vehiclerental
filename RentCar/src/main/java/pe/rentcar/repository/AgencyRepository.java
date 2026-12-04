package pe.rentcar.repository;

import pe.rentcar.model.Agency;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AgencyRepository extends JpaRepository<Agency, Long> {
    List<Agency> findByDepartmentIgnoreCaseAndActiveTrue(String department);

    List<Agency> findByActiveTrue();
}
