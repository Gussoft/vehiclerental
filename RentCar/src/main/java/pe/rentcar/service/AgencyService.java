package pe.rentcar.service;

import pe.rentcar.dto.ApiDtos.AgencyResponse;
import pe.rentcar.mapper.ApiMapper;
import pe.rentcar.repository.AgencyRepository;
import org.springframework.stereotype.Service;

import java.util.*;

@Service
public class AgencyService {
    private final AgencyRepository repo;
    private final ApiMapper mapper;

    public AgencyService(AgencyRepository r, ApiMapper m) {
        repo = r;
        mapper = m;
    }

    public List<AgencyResponse> all(String department) {
        return (department == null ? repo.findByActiveTrue() : repo.findByDepartmentIgnoreCaseAndActiveTrue(department)).stream().map(mapper::toAgency).toList();
    }
}
