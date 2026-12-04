package pe.rentcar.repository;

import pe.rentcar.model.Payment;

import java.util.*;

import org.springframework.data.jpa.repository.JpaRepository;

public interface PaymentRepository extends JpaRepository<Payment, Long> {
    Optional<Payment> findByRentalId(Long rentalId);

    List<Payment> findAllByOrderByIdDesc();
}
