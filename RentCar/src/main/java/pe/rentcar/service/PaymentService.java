package pe.rentcar.service;

import pe.rentcar.model.*;
import pe.rentcar.domain.*;
import pe.rentcar.dto.ApiDtos.*;
import pe.rentcar.mapper.ApiMapper;
import pe.rentcar.repository.*;
import pe.rentcar.exception.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;

import org.springframework.http.HttpStatus;

@Service
@Transactional
public class PaymentService {
    private final PaymentRepository payments;
    private final RentalRepository rentals;
    private final LookupService lookup;
    private final ApiMapper mapper;

    public PaymentService(PaymentRepository p, RentalRepository r, LookupService l, ApiMapper m) {
        payments = p;
        rentals = r;
        lookup = l;
        mapper = m;
    }

    public PaymentResponse pay(Long rentalId, String email, PaymentRequest x, boolean admin) {
        Rental r = lookup.rental(rentalId);
        if (!admin && !r.getUser().getEmail().equals(email))
            throw new BusinessException("No puede operar sobre este alquiler", HttpStatus.FORBIDDEN);
        if (r.getStatus() != RentalStatus.PENDING_PAYMENT)
            throw new BusinessException("El alquiler no está pendiente de pago", HttpStatus.CONFLICT);
        Payment p = lookup.payment(rentalId);
        if (p.getStatus() == PaymentStatus.PAID)
            throw new BusinessException("El pago ya fue confirmado", HttpStatus.CONFLICT);
        p.setMethod(x.method());
        p.setOperationReference(x.operationReference());
        p.setStatus(PaymentStatus.PENDING);
        return mapper.toPayment(p);
    }

    public PaymentResponse confirm(Long rentalId, String reference) {
        Rental r = lookup.rental(rentalId);
        Payment p = lookup.payment(rentalId);
        if (r.getStatus() != RentalStatus.PENDING_PAYMENT || p.getStatus() != PaymentStatus.PENDING)
            throw new BusinessException("No se puede confirmar este pago", HttpStatus.CONFLICT);
        p.setStatus(PaymentStatus.PAID);
        p.setPaidAt(LocalDateTime.now());
        p.setOperationReference(reference);
        r.setStatus(RentalStatus.CONFIRMED);
        return mapper.toPayment(p);
    }

    public PaymentResponse fail(Long rentalId) {
        Rental r = lookup.rental(rentalId);
        Payment p = lookup.payment(rentalId);
        if (p.getStatus() == PaymentStatus.PAID)
            throw new BusinessException("Un pago confirmado no puede marcarse como fallido", HttpStatus.CONFLICT);
        p.setStatus(PaymentStatus.FAILED);
        r.setStatus(RentalStatus.CANCELLED);
        return mapper.toPayment(p);
    }

    public List<PaymentResponse> all() {
        return payments.findAllByOrderByIdDesc().stream().map(mapper::toPayment).toList();
    }
}
