package pe.rentcar.mapper;

import pe.rentcar.model.*;
import pe.rentcar.dto.ApiDtos.*;
import org.springframework.stereotype.Component;

@Component
public class ApiMapper {
    public UserResponse toUser(AppUser u) {
        return new UserResponse(u.getId(), u.getEmail(), u.getRole(), u.getDocumentType(), u.getDocumentNumber(), u.getFirstName(), u.getLastName(), u.getPhone(), u.getAddress(), u.isEnabled(), u.getCreatedAt());
    }

    public VehicleResponse toVehicle(Vehicle v) {
        return new VehicleResponse(v.getId(), v.getPlate(), v.getBrand(), v.getModel(), v.getYear(), v.getCategory(), v.getSeats(), v.getHourlyRate(), v.getDailyRate(), v.getStatus(), v.getCurrentAgency().getId(), v.getCurrentAgency().getName(), v.getCurrentAgency().getDepartment(), v.getDescription());
    }

    public AgencyResponse toAgency(Agency a) {
        return new AgencyResponse(a.getId(), a.getName(), a.getDepartment(), a.getProvince(), a.getAddress(), a.getPhone(), a.isActive());
    }

    public RentalResponse toRental(Rental r) {
        return new RentalResponse(r.getId(), r.getVehicle().getId(), r.getVehicle().getBrand() + " " + r.getVehicle().getModel(), r.getVehicle().getPlate(), r.getUser().getId(), r.getUser().getFirstName() + " " + r.getUser().getLastName(), r.getPickupAgency().getId(), r.getPickupAgency().getName(), r.getReturnAgency().getId(), r.getReturnAgency().getName(), r.getStartAt(), r.getEndAt(), r.getTotal(), r.getStatus().name(), r.getCreatedAt(), r.getReturnedAt());
    }

    public PaymentResponse toPayment(Payment p) {
        return new PaymentResponse(p.getId(), p.getRental().getId(), p.getMethod(), p.getStatus(), p.getAmount(), p.getOperationReference(), p.getPaidAt());
    }
}
