package com.mosqueflow.auth.controller;

import com.mosqueflow.auth.model.User;
import com.mosqueflow.auth.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AuthController {

    private final UserRepository userRepository;

    public AuthController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    // Register a new user
    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody User request) {
        if (request.getEmail() == null || request.getPassword() == null || request.getFullName() == null) {
            return ResponseEntity.badRequest().body(Map.of("error", "Full name, email, and password are required."));
        }
        if (userRepository.existsByEmail(request.getEmail())) {
            return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of("error", "Email is already registered."));
        }

        if (request.getRole() == null || request.getRole().isBlank()) {
            request.setRole("MEMBER");
        } else {
            request.setRole(request.getRole().toUpperCase());
        }

        User saved = userRepository.save(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(toSafeUserMap(saved));
    }

    // Login with email and password (beginner-friendly, no complex Spring Security setup)
    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> credentials) {
        String email = credentials.get("email");
        String password = credentials.get("password");

        Optional<User> userOpt = userRepository.findByEmail(email);
        if (userOpt.isEmpty() || !userOpt.get().getPassword().equals(password)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "Invalid email or password."));
        }

        User user = userOpt.get();
        Map<String, Object> response = toSafeUserMap(user);
        response.put("message", "Login successful");
        return ResponseEntity.ok(response);
    }

    // List all registered users (without exposing passwords)
    @GetMapping("/users")
    public List<Map<String, Object>> getAllUsers() {
        return userRepository.findAll().stream().map(this::toSafeUserMap).toList();
    }

    private Map<String, Object> toSafeUserMap(User user) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", user.getId());
        map.put("fullName", user.getFullName());
        map.put("email", user.getEmail());
        map.put("role", user.getRole());
        map.put("createdAt", user.getCreatedAt());
        return map;
    }
}
