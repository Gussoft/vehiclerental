package pe.rentcar.service;

import pe.rentcar.repository.*;
import pe.rentcar.model.*;
import pe.rentcar.exception.*;
import org.springframework.stereotype.Service;

@Service
public class LookupService {
    private final UserRepository users;
    private final AgencyRepository agencies;
    private final VehicleRepository vehicles;
    private final RentalRepository rentals;
    private final PaymentRepository payments;

    public LookupService(UserRepository u, AgencyRepository a, VehicleRepository v, RentalRepository r, PaymentRepository p) {
        users = u;
        agencies = a;
        vehicles = v;
        rentals = r;
        payments = p;
    }

    public AppUser user(Long id) {
        return users.findById(id).orElseThrow(() -> new ResourceNotFoundException("Usuario no encontrado: " + id));
    }

    public AppUser user(String email) {
        return users.findByEmail(email).orElseThrow(() -> new ResourceNotFoundException("Usuario no encontrado"));
    }

    public Agency agency(Long id) {
        return agencies.findById(id).orElseThrow(() -> new ResourceNotFoundException("Agencia no encontrada: " + id));
    }

    public Vehicle vehicle(Long id) {
        return vehicles.findById(id).orElseThrow(() -> new ResourceNotFoundException("Vehículo no encontrado: " + id));
    }

    public Rental rental(Long id) {
        return rentals.findById(id).orElseThrow(() -> new ResourceNotFoundException("Alquiler no encontrado: " + id));
    }

    public Payment payment(Long rentalId) {
        return payments.findByRentalId(rentalId).orElseThrow(() -> new ResourceNotFoundException("Pago no encontrado para alquiler: " + rentalId));
    }
}
