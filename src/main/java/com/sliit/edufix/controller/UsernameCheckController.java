package com.sliit.edufix.controller;

import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import javax.servlet.http.HttpServletRequest;
import java.util.Collections;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Small helper for the sign-in page. It answers only "this username exists"
 * or "it does not". It never checks passwords and never returns user details.
 */
@RestController
public class UsernameCheckController {

    /** Smallest gap between two checks from one client, in milliseconds. */
    private static final long MIN_GAP_MS = 400;

    private final Map<String, Long> lastCall = new ConcurrentHashMap<String, Long>();

    @Autowired
    private UserService userService;

    @GetMapping("/api/username-check")
    public ResponseEntity<Map<String, String>> checkUsername(
            @RequestParam(value = "username", required = false) String username,
            HttpServletRequest request) {

        long now = System.currentTimeMillis();
        Long previous = lastCall.put(request.getRemoteAddr(), now);
        if (previous != null && now - previous < MIN_GAP_MS) {
            return ResponseEntity.status(HttpStatus.TOO_MANY_REQUESTS)
                    .body(Collections.singletonMap("status", "SLOW_DOWN"));
        }

        String name = username == null ? "" : username.trim();
        if (name.length() < 3 || name.length() > 30 || !name.matches("[A-Za-z0-9._-]+")) {
            return ResponseEntity.ok(Collections.singletonMap("status", "INVALID"));
        }

        boolean exists = userService.usernameExists(name);
        return ResponseEntity.ok(Collections.singletonMap("status", exists ? "FOUND" : "NOT_FOUND"));
    }
}
