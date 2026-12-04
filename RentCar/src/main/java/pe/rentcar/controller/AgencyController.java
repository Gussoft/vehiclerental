package pe.rentcar.controller;

import pe.rentcar.service.AgencyService;
import pe.rentcar.dto.ApiDtos.AgencyResponse;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/agencies")
public class AgencyController {
    private final AgencyService service;

    public AgencyController(AgencyService s) {
        service = s;
    }

    @GetMapping
    public List<AgencyResponse> all(@RequestParam(required = false) String department) {
        return service.all(department);
    }
}
