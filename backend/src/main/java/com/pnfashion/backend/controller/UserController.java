package com.pnfashion.backend.controller;

import com.pnfashion.backend.entity.User;
import com.pnfashion.backend.exception.BadRequestException;
import com.pnfashion.backend.exception.ResourceNotFoundException;
import com.pnfashion.backend.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class UserController {

    private final UserRepository userRepository;

    public UserController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public record UserDto(Long id, String fullName, String phone, String email, String address, String role) {
        public static UserDto from(User u) {
            return new UserDto(u.getId(), u.getFullName(), u.getPhone(), u.getEmail(), u.getAddress(), u.getRole());
        }
    }

    public record LoginRequest(String email, String password) {}
    public record RegisterRequest(String fullName, String email, String password, String phone, String address) {}
    public record AddressUpdateRequest(String fullName, String phone, String address) {}
    public record ProfileUpdateRequest(String fullName, String phone) {}
    public record PasswordChangeRequest(String oldPassword, String newPassword) {}
    public record PasswordResetRequest(String email, String newPassword) {}

    @PostMapping("/auth/login")
    public UserDto login(@RequestBody LoginRequest req) {
        User user = userRepository.findByEmail(req.email())
            .orElseThrow(() -> new BadRequestException("Invalid email or password"));
        if (!user.getPassword().equals(req.password())) {
            throw new BadRequestException("Invalid email or password");
        }
        return UserDto.from(user);
    }

    @PostMapping("/auth/register")
    public ResponseEntity<UserDto> register(@RequestBody RegisterRequest req) {
        if (req.email() == null || req.email().isBlank()) {
            throw new BadRequestException("Email is required");
        }
        if (userRepository.findByEmail(req.email()).isPresent()) {
            throw new BadRequestException("Email already exists");
        }
        User u = new User(
            req.fullName() != null ? req.fullName() : "PN Customer",
            req.phone() != null ? req.phone() : "+855 12 345 678",
            req.email(),
            req.password() != null ? req.password() : "123456",
            req.address() != null ? req.address() : "Phnom Penh, Cambodia"
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(UserDto.from(userRepository.save(u)));
    }

    @PostMapping("/auth/forgot-password")
    public Map<String, String> forgotPassword(@RequestBody Map<String, String> body) {
        String email = body.get("email");
        if (email == null || email.isBlank() || userRepository.findByEmail(email.trim()).isEmpty()) {
            throw new BadRequestException("No account found with that email address.");
        }
        return Map.of("message", "Verification code sent to " + email.trim());
    }

    @PostMapping("/auth/reset-password")
    public Map<String, String> resetPassword(@RequestBody PasswordResetRequest req) {
        if (req.email() == null || req.email().isBlank() || req.newPassword() == null || req.newPassword().length() < 6) {
            throw new BadRequestException("Valid email and new password (min 6 characters) are required.");
        }
        User user = userRepository.findByEmail(req.email().trim())
            .orElseThrow(() -> new BadRequestException("No account found with that email address."));
        user.setPassword(req.newPassword());
        userRepository.save(user);
        return Map.of("message", "Password has been reset successfully.");
    }

    @PutMapping("/users/{id}/profile")
    public UserDto updateProfile(@PathVariable Long id, @RequestBody ProfileUpdateRequest req) {
        User user = userRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        if (req.fullName() != null && !req.fullName().isBlank()) {
            user.setFullName(req.fullName().trim());
        }
        if (req.phone() != null && !req.phone().isBlank()) {
            user.setPhone(req.phone().trim());
        }
        return UserDto.from(userRepository.save(user));
    }

    @PutMapping("/users/{id}/password")
    public Map<String, String> changePassword(@PathVariable Long id, @RequestBody PasswordChangeRequest req) {
        User user = userRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        if (req.oldPassword() == null || !user.getPassword().equals(req.oldPassword())) {
            throw new BadRequestException("Current password is incorrect.");
        }
        if (req.newPassword() == null || req.newPassword().length() < 6) {
            throw new BadRequestException("New password must be at least 6 characters.");
        }
        user.setPassword(req.newPassword());
        userRepository.save(user);
        return Map.of("message", "Password changed successfully.");
    }

    @GetMapping("/users")
    public List<UserDto> listUsers() {
        return userRepository.findAll().stream().map(UserDto::from).toList();
    }

    @GetMapping("/users/{id}")
    public UserDto getUser(@PathVariable Long id) {
        User user = userRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        return UserDto.from(user);
    }

    @PutMapping("/users/{id}/address")
    public UserDto updateAddress(@PathVariable Long id, @RequestBody AddressUpdateRequest req) {
        User user = userRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        if (req.fullName() != null && !req.fullName().isBlank()) {
            user.setFullName(req.fullName());
        }
        if (req.phone() != null && !req.phone().isBlank()) {
            user.setPhone(req.phone());
        }
        if (req.address() != null && !req.address().isBlank()) {
            user.setAddress(req.address());
        }
        return UserDto.from(userRepository.save(user));
    }
}
