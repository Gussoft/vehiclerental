package pe.rentcar.service;

import pe.rentcar.model.AppUser;
import pe.rentcar.dto.ApiDtos.*;
import pe.rentcar.mapper.ApiMapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class UserProfileService {
    private final LookupService lookup;
    private final ApiMapper mapper;

    public UserProfileService(LookupService l, ApiMapper m) {
        lookup = l;
        mapper = m;
    }

    public UserResponse me(String email) {
        return mapper.toUser(lookup.user(email));
    }

    public UserResponse update(String email, UpdateUserRequest x) {
        AppUser u = lookup.user(email);
        u.setFirstName(x.firstName());
        u.setLastName(x.lastName());
        u.setPhone(x.phone());
        u.setAddress(x.address());
        return mapper.toUser(u);
    }
}
