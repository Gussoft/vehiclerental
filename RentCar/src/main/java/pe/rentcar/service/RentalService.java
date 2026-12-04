package pe.rentcar.service;

import pe.rentcar.dto.RentalDtos.*;
import pe.rentcar.dto.ApiDtos.*;
import pe.rentcar.model.*;
import pe.rentcar.domain.*;
import pe.rentcar.repository.*;
import pe.rentcar.mapper.ApiMapper;
import pe.rentcar.exception.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.http.HttpStatus;

import java.time.*;
import java.math.*;
import java.util.*;

@Service
@Transactional
public class RentalService {
    private final UserRepository users;
    private final VehicleRepository vehicles;
    private final AgencyRepository agencies;
    private final RentalRepository rentals;
    private final PaymentRepository payments;
    private final LookupService lookup;
    private final ApiMapper mapper;
    private final VoucherService vouchers;

    public RentalService(UserRepository u, VehicleRepository v, AgencyRepository a, RentalRepository r, PaymentRepository p, LookupService l, ApiMapper m, VoucherService vs) {
        users = u;
        vehicles = v;
        agencies = a;
        rentals = r;
        payments = p;
        lookup = l;
        mapper = m;
        vouchers = vs;
    }

    public RentalResponse create(String email, CreateRentalRequest x) {
        AppUser user = lookup.user(email);
        Vehicle vehicle = vehicles.findByIdForUpdate(x.vehicleId()).orElseThrow(() -> new ResourceNotFoundException("Vehículo no encontrado: " + x.vehicleId()));
        Agency pickup = lookup.agency(x.pickupAgencyId());
        Agency ret = lookup.agency(x.returnAgencyId());
        if (!pickup.isActive() || !ret.isActive())
            throw new BusinessException("Agencia inactiva", HttpStatus.BAD_REQUEST);
        if (x.startAt().isBefore(LocalDateTime.now()) || !x.endAt().isAfter(x.startAt()))
            throw new BusinessException("Rango de alquiler inválido", HttpStatus.BAD_REQUEST);
        if (vehicle.getStatus() != VehicleStatus.AVAILABLE)
            throw new BusinessException("Vehículo no disponible", HttpStatus.CONFLICT);
        if (!vehicle.getCurrentAgency().getId().equals(pickup.getId()))
            throw new BusinessException("El vehículo no está en la agencia de recojo", HttpStatus.BAD_REQUEST);
        if (rentals.existsOverlap(vehicle.getId(), List.of(RentalStatus.PENDING_PAYMENT, RentalStatus.CONFIRMED, RentalStatus.ACTIVE), x.startAt(), x.endAt()))
            throw new BusinessException("Vehículo ocupado en ese horario", HttpStatus.CONFLICT);
        long minutes = Duration.between(x.startAt(), x.endAt()).toMinutes();
        long days = minutes / (24 * 60);
        long remainingMinutes = minutes % (24 * 60);
        long hours = (remainingMinutes + 59) / 60;
        BigDecimal total = vehicle.getDailyRate().multiply(BigDecimal.valueOf(days)).add(vehicle.getHourlyRate().multiply(BigDecimal.valueOf(hours)));
        if (total.signum() <= 0) throw new BusinessException("Tarifa inválida", HttpStatus.BAD_REQUEST);
        Rental r = new Rental();
        r.setUser(user);
        r.setVehicle(vehicle);
        r.setPickupAgency(pickup);
        r.setReturnAgency(ret);
        r.setStartAt(x.startAt());
        r.setEndAt(x.endAt());
        r.setTotal(total);
        r.setStatus(RentalStatus.PENDING_PAYMENT);
        r.setCreatedAt(LocalDateTime.now());
        rentals.save(r);
        Payment p = new Payment();
        p.setRental(r);
        p.setMethod(x.paymentMethod());
        p.setAmount(total);
        p.setStatus(PaymentStatus.PENDING);
        payments.save(p);
        return mapper.toRental(r);
    }

    public List<RentalResponse> mine(String email) {
        AppUser u = lookup.user(email);
        return rentals.findByUserIdOrderByIdDesc(u.getId()).stream().map(mapper::toRental).toList();
    }

    public RentalResponse get(Long id, String email, boolean admin) {
        Rental r = lookup.rental(id);
        if (!admin && !r.getUser().getEmail().equals(email))
            throw new BusinessException("No puede consultar este alquiler", HttpStatus.FORBIDDEN);
        return mapper.toRental(r);
    }

    public RentalResponse cancel(Long id, String email, boolean admin) {
        Rental r = lookup.rental(id);
        if (!admin && !r.getUser().getEmail().equals(email))
            throw new BusinessException("No puede cancelar este alquiler", HttpStatus.FORBIDDEN);
        if (r.getStatus() != RentalStatus.PENDING_PAYMENT && r.getStatus() != RentalStatus.CONFIRMED)
            throw new BusinessException("El alquiler ya no se puede cancelar", HttpStatus.CONFLICT);
        Payment p = lookup.payment(id);
        if (p.getStatus() == PaymentStatus.PAID)
            throw new BusinessException("El pago ya fue confirmado; debe gestionarse el reembolso antes de cancelar", HttpStatus.CONFLICT);
        r.setStatus(RentalStatus.CANCELLED);
        return mapper.toRental(r);
    }

    public RentalResponse pickup(Long id) {
        Rental r = lookup.rental(id);
        if (r.getStatus() != RentalStatus.CONFIRMED)
            throw new BusinessException("El alquiler debe estar confirmado y pagado", HttpStatus.CONFLICT);
        if (LocalDateTime.now().isBefore(r.getStartAt().minusHours(2)))
            throw new BusinessException("Aún no está dentro del horario de recojo", HttpStatus.BAD_REQUEST);
        r.setStatus(RentalStatus.ACTIVE);
        r.getVehicle().setStatus(VehicleStatus.RENTED);
        return mapper.toRental(r);
    }

    public RentalResponse returnVehicle(Long id) {
        Rental r = lookup.rental(id);
        if (r.getStatus() != RentalStatus.ACTIVE)
            throw new BusinessException("El vehículo no tiene un alquiler activo", HttpStatus.CONFLICT);
        r.setStatus(RentalStatus.COMPLETED);
        r.setReturnedAt(LocalDateTime.now());
        r.getVehicle().setStatus(VehicleStatus.AVAILABLE);
        r.getVehicle().setCurrentAgency(r.getReturnAgency());
        return mapper.toRental(r);
    }

    public byte[] voucher(Long id, String email, boolean admin) {
        Rental r = lookup.rental(id);
        if (!admin && !r.getUser().getEmail().equals(email))
            throw new BusinessException("No puede descargar este voucher", HttpStatus.FORBIDDEN);
        return vouchers.generate(r, lookup.payment(id));
    }

    public List<RentalResponse> all() {
        return rentals.findAllByOrderByCreatedAtDesc().stream().map(mapper::toRental).toList();
    }
}
