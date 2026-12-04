package pe.rentcar.controller;

import pe.rentcar.service.VehicleService;
import pe.rentcar.dto.ApiDtos.VehicleResponse;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/vehicles")
public class VehicleController {
    private final VehicleService service;

    public VehicleController(VehicleService s) {
        service = s;
    }

    @GetMapping("/available")
    public List<VehicleResponse> available(@RequestParam String department, @RequestParam LocalDateTime startAt, @RequestParam LocalDateTime endAt) {
        return service.available(department, startAt, endAt);
    }
}
