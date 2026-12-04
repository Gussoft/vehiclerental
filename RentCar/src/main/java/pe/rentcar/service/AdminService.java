package pe.rentcar.service;

import pe.rentcar.model.*;
import pe.rentcar.domain.*;
import pe.rentcar.dto.ApiDtos.*;
import pe.rentcar.mapper.ApiMapper;
import pe.rentcar.repository.*;
import pe.rentcar.exception.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.Instant;
import java.util.*;

@Service
@Transactional
public class AdminService {
    private final UserRepository users;
    private final VehicleRepository vehicles;
    private final AgencyRepository agencies;
    private final RentalRepository rentals;
    private final PaymentRepository payments;
    private final LookupService lookup;
    private final ApiMapper mapper;
    private final PasswordEncoder encoder;

    public AdminService(UserRepository u, VehicleRepository v, AgencyRepository a, RentalRepository r, PaymentRepository p, LookupService l, ApiMapper m, PasswordEncoder e) {
        users = u;
        vehicles = v;
        agencies = a;
        rentals = r;
        payments = p;
        lookup = l;
        mapper = m;
        encoder = e;
    }

    public List<UserResponse> users() {
        return users.findAll().stream().map(mapper::toUser).toList();
    }

    public UserResponse updateUser(Long id, UpdateUserRequest x) {
        AppUser u = lookup.user(id);
        if (x.email() != null && !x.email().equalsIgnoreCase(u.getEmail()) && users.existsByEmail(x.email()))
            throw new BusinessException("Correo ya registrado", org.springframework.http.HttpStatus.CONFLICT);
        if (x.email() != null) u.setEmail(x.email().toLowerCase());
        u.setFirstName(x.firstName());
        u.setLastName(x.lastName());
        u.setPhone(x.phone());
        u.setAddress(x.address());
        if (x.enabled() != null) u.setEnabled(x.enabled());
        return mapper.toUser(u);
    }

    public UserResponse createAdmin(RegisterAdminRequest x) {
        if (users.existsByEmail(x.email()) || users.existsByDocumentNumber(x.documentNumber()))
            throw new BusinessException("Correo o documento ya registrado", org.springframework.http.HttpStatus.CONFLICT);
        AppUser u = new AppUser();
        u.setEmail(x.email().toLowerCase());
        u.setPassword(encoder.encode(x.password()));
        u.setRole(Role.ROLE_ADMIN);
        u.setDocumentType(x.documentType());
        u.setDocumentNumber(x.documentNumber());
        u.setFirstName(x.firstName());
        u.setLastName(x.lastName());
        u.setPhone(x.phone());
        u.setAddress(x.address());
        u.setEnabled(true);
        u.setCreatedAt(Instant.now());
        return mapper.toUser(users.save(u));
    }

    public List<VehicleResponse> vehicles() {
        return vehicles.findAll().stream().map(mapper::toVehicle).toList();
    }

    public VehicleResponse vehicle(Long id) {
        return mapper.toVehicle(lookup.vehicle(id));
    }

    public VehicleResponse createVehicle(VehicleRequest x) {
        if (vehicles.existsByPlateIgnoreCase(x.plate()))
            throw new BusinessException("Placa ya registrada", org.springframework.http.HttpStatus.CONFLICT);
        Vehicle v = new Vehicle();
        apply(v, x, true);
        return mapper.toVehicle(vehicles.save(v));
    }

    public VehicleResponse updateVehicle(Long id, VehicleRequest x) {
        Vehicle v = lookup.vehicle(id);
        apply(v, x, false);
        return mapper.toVehicle(v);
    }

    private void apply(Vehicle v, VehicleRequest x, boolean create) {
        v.setPlate(x.plate().toUpperCase());
        v.setBrand(x.brand());
        v.setModel(x.model());
        v.setYear(x.year());
        v.setCategory(x.category());
        v.setSeats(x.seats());
        v.setHourlyRate(x.hourlyRate());
        v.setDailyRate(x.dailyRate());
        v.setCurrentAgency(lookup.agency(x.currentAgencyId()));
        v.setDescription(x.description());
        if (x.status() != null) v.setStatus(x.status());
        else if (create) v.setStatus(VehicleStatus.AVAILABLE);
    }

    public void deleteVehicle(Long id) {
        Vehicle v = lookup.vehicle(id);
        if (v.getStatus() == VehicleStatus.RENTED)
            throw new BusinessException("No se puede desactivar un vehículo alquilado", org.springframework.http.HttpStatus.CONFLICT);
        v.setStatus(VehicleStatus.INACTIVE);
    }

    public VehicleResponse changeRates(Long id, RateRequest x) {
        Vehicle v = lookup.vehicle(id);
        v.setHourlyRate(x.hourlyRate());
        v.setDailyRate(x.dailyRate());
        return mapper.toVehicle(v);
    }

    public List<AgencyResponse> agencies() {
        return agencies.findAll().stream().map(mapper::toAgency).toList();
    }

    public AgencyResponse createAgency(AgencyRequest x) {
        Agency a = new Agency();
        a.setName(x.name());
        a.setDepartment(x.department());
        a.setProvince(x.province());
        a.setAddress(x.address());
        a.setPhone(x.phone());
        a.setActive(x.active() == null || x.active());
        return mapper.toAgency(agencies.save(a));
    }

    public AgencyResponse updateAgency(Long id, AgencyRequest x) {
        Agency a = lookup.agency(id);
        a.setName(x.name());
        a.setDepartment(x.department());
        a.setProvince(x.province());
        a.setAddress(x.address());
        a.setPhone(x.phone());
        if (x.active() != null) a.setActive(x.active());
        return mapper.toAgency(a);
    }

    public void deleteAgency(Long id) {
        Agency a = lookup.agency(id);
        if (vehicles.existsByCurrentAgencyId(id))
            throw new BusinessException("No se puede desactivar una agencia que tiene vehículos asignados", org.springframework.http.HttpStatus.CONFLICT);
        a.setActive(false);
    }

    public List<RentalResponse> rentals() {
        return rentals.findAllByOrderByCreatedAtDesc().stream().map(mapper::toRental).toList();
    }

    public List<PaymentResponse> payments() {
        return payments.findAllByOrderByIdDesc().stream().map(mapper::toPayment).toList();
    }

    public record RegisterAdminRequest(
            @jakarta.validation.constraints.NotBlank @jakarta.validation.constraints.Email String email,
            @jakarta.validation.constraints.NotBlank @jakarta.validation.constraints.Size(min = 12) String password,
            @jakarta.validation.constraints.NotNull DocumentType documentType,
            @jakarta.validation.constraints.NotBlank String documentNumber,
            @jakarta.validation.constraints.NotBlank String firstName,
            @jakarta.validation.constraints.NotBlank String lastName, String phone, String address) {
    }
}
