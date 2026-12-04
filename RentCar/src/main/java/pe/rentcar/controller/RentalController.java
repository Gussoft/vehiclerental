package pe.rentcar.controller;

import pe.rentcar.dto.RentalDtos.*;
import pe.rentcar.dto.ApiDtos.*;
import pe.rentcar.service.*;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;
import org.springframework.http.*;

import java.util.*;

@RestController
@RequestMapping("/api/rentals")
public class RentalController {
    private final RentalService service;
    private final PaymentService paymentService;

    public RentalController(RentalService s, PaymentService p) {
        service = s;
        paymentService = p;
    }

    @PostMapping
    public RentalResponse create(Authentication a, @Valid @RequestBody CreateRentalRequest x) {
        return service.create(a.getName(), x);
    }

    @GetMapping("/mine")
    public List<RentalResponse> mine(Authentication a) {
        return service.mine(a.getName());
    }

    @GetMapping("/{id}")
    public RentalResponse get(Authentication a, @PathVariable Long id) {
        return service.get(id, a.getName(), false);
    }

    @PostMapping("/{id}/cancel")
    public RentalResponse cancel(Authentication a, @PathVariable Long id) {
        return service.cancel(id, a.getName(), false);
    }

    @PostMapping("/{id}/payment")
    public PaymentResponse pay(Authentication a, @PathVariable Long id, @Valid @RequestBody PaymentRequest x) {
        return paymentService.pay(id, a.getName(), x, false);
    }

    @GetMapping("/{id}/voucher")
    public ResponseEntity<byte[]> voucher(Authentication a, @PathVariable Long id) {
        return ResponseEntity.ok().contentType(MediaType.APPLICATION_PDF).header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=voucher-" + id + ".pdf").body(service.voucher(id, a.getName(), false));
    }
}
