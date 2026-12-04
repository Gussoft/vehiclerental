package pe.rentcar.service;

import pe.rentcar.dto.ApiDtos.VehicleResponse;
import pe.rentcar.domain.VehicleStatus;
import pe.rentcar.mapper.ApiMapper;
import pe.rentcar.repository.VehicleRepository;
import org.springframework.stereotype.Service;

import java.time.*;
import java.util.*;

import pe.rentcar.exception.BusinessException;
import org.springframework.http.HttpStatus;

@Service
public class VehicleService {
    private final VehicleRepository repo;
    private final ApiMapper mapper;

    public VehicleService(VehicleRepository r, ApiMapper m) {
        repo = r;
        mapper = m;
    }

    public List<VehicleResponse> available(String department, LocalDateTime start, LocalDateTime end) {
        if (!end.isAfter(start) || start.isBefore(LocalDateTime.now()))
            throw new BusinessException("El rango de fechas no es válido", HttpStatus.BAD_REQUEST);
        return repo.available(VehicleStatus.AVAILABLE, department, start, end).stream().map(mapper::toVehicle).toList();
    }
}
