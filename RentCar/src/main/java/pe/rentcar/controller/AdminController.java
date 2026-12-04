package pe.rentcar.controller;

import pe.rentcar.service.AdminService;
import pe.rentcar.service.RentalService;
import pe.rentcar.service.PaymentService;
import pe.rentcar.dto.ApiDtos.*;
import pe.rentcar.service.AdminService.RegisterAdminRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/api/admin")
public class AdminController {
    private final AdminService service;
    private final RentalService rentalService;
    private final PaymentService paymentService;

    public AdminController(AdminService s, RentalService r, PaymentService p) {
        service = s;
        rentalService = r;
        paymentService = p;
    }

    @GetMapping("/users")
    public List<UserResponse> users() {
        return service.users();
    }

    @PutMapping("/users/{id}")
    public UserResponse updateUser(@PathVariable Long id, @Valid @RequestBody UpdateUserRequest x) {
        return service.updateUser(id, x);
    }

    @PostMapping("/users/admin")
    public UserResponse createAdmin(@Valid @RequestBody RegisterAdminRequest x) {
        return service.createAdmin(x);
    }

    @GetMapping("/vehicles")
    public List<VehicleResponse> vehicles() {
        return service.vehicles();
    }

    @GetMapping("/vehicles/{id}")
    public VehicleResponse vehicle(@PathVariable Long id) {
        return service.vehicle(id);
    }

    @PostMapping("/vehicles")
    public VehicleResponse createVehicle(@Valid @RequestBody VehicleRequest x) {
        return service.createVehicle(x);
    }

    @PutMapping("/vehicles/{id}")
    public VehicleResponse updateVehicle(@PathVariable Long id, @Valid @RequestBody VehicleRequest x) {
        return service.updateVehicle(id, x);
    }

    @PatchMapping("/vehicles/{id}/rates")
    public VehicleResponse rates(@PathVariable Long id, @Valid @RequestBody RateRequest x) {
        return service.changeRates(id, x);
    }

    @DeleteMapping("/vehicles/{id}")
    public void deleteVehicle(@PathVariable Long id) {
        service.deleteVehicle(id);
    }

    @GetMapping("/agencies")
    public List<AgencyResponse> agencies() {
        return service.agencies();
    }

    @PostMapping("/agencies")
    public AgencyResponse createAgency(@Valid @RequestBody AgencyRequest x) {
        return service.createAgency(x);
    }

    @PutMapping("/agencies/{id}")
    public AgencyResponse updateAgency(@PathVariable Long id, @Valid @RequestBody AgencyRequest x) {
        return service.updateAgency(id, x);
    }

    @DeleteMapping("/agencies/{id}")
    public void deleteAgency(@PathVariable Long id) {
        service.deleteAgency(id);
    }

    @GetMapping("/rentals")
    public List<RentalResponse> rentals() {
        return rentalService.all();
    }

    @PostMapping("/rentals/{id}/cancel")
    public RentalResponse cancelRental(@PathVariable Long id) {
        return rentalService.cancel(id, null, true);
    }

    @PostMapping("/rentals/{id}/pickup")
    public RentalResponse pickup(@PathVariable Long id) {
        return rentalService.pickup(id);
    }

    @PostMapping("/rentals/{id}/return")
    public RentalResponse returnVehicle(@PathVariable Long id) {
        return rentalService.returnVehicle(id);
    }

    @GetMapping("/payments")
    public List<PaymentResponse> payments() {
        return paymentService.all();
    }

    @PostMapping("/payments/{rentalId}/confirm")
    public PaymentResponse confirmPayment(@PathVariable Long rentalId, @RequestParam(required = false) String reference) {
        return paymentService.confirm(rentalId, reference);
    }

    @PostMapping("/payments/{rentalId}/fail")
    public PaymentResponse failPayment(@PathVariable Long rentalId) {
        return paymentService.fail(rentalId);
    }
}
