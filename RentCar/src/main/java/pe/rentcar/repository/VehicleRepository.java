package pe.rentcar.repository;

import jakarta.persistence.LockModeType;
import pe.rentcar.model.Vehicle;
import pe.rentcar.domain.VehicleStatus;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface VehicleRepository extends JpaRepository<Vehicle, Long> {
    boolean existsByPlateIgnoreCase(String plate);

    boolean existsByCurrentAgencyId(Long agencyId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select v from Vehicle v where v.id=:id")
    java.util.Optional<Vehicle> findByIdForUpdate(@Param("id") Long id);

    @Query("select v from Vehicle v where v.status=:status and v.currentAgency.active=true and lower(v.currentAgency.department)=lower(:department) and not exists (select r.id from Rental r where r.vehicle=v and r.status in (pe.rentcar.domain.RentalStatus.PENDING_PAYMENT, pe.rentcar.domain.RentalStatus.CONFIRMED, pe.rentcar.domain.RentalStatus.ACTIVE) and r.startAt < :endAt and r.endAt > :startAt)")
    List<Vehicle> available(@Param("status") VehicleStatus status, @Param("department") String department, @Param("startAt") LocalDateTime startAt, @Param("endAt") LocalDateTime endAt);
}
