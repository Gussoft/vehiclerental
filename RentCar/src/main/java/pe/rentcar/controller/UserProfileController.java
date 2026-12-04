package pe.rentcar.controller;

import pe.rentcar.service.UserProfileService;
import pe.rentcar.dto.ApiDtos.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/users/me")
public class UserProfileController {
    private final UserProfileService service;

    public UserProfileController(UserProfileService s) {
        service = s;
    }

    @GetMapping
    public UserResponse me(Authentication a) {
        return service.me(a.getName());
    }

    @PutMapping
    public UserResponse update(Authentication a, @Valid @RequestBody UpdateUserRequest x) {
        return service.update(a.getName(), x);
    }
}
