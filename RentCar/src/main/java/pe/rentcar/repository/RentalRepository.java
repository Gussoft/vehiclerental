package pe.rentcar.repository;

import pe.rentcar.model.Rental;
import pe.rentcar.domain.RentalStatus;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.*;

public interface RentalRepository extends JpaRepository<Rental, Long> {
    List<Rental> findByUserIdOrderByIdDesc(Long userId);

    @Query("select count(r)>0 from Rental r where r.vehicle.id=:vehicleId and r.status in :statuses and r.startAt < :endAt and r.endAt > :startAt")
    boolean existsOverlap(@Param("vehicleId") Long vehicleId, @Param("statuses") Collection<RentalStatus> statuses, @Param("startAt") LocalDateTime startAt, @Param("endAt") LocalDateTime endAt);

    List<Rental> findAllByOrderByCreatedAtDesc();
}
