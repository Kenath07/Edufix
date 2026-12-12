package com.sliit.edufix.controller;

// Auth controller: sign in, register and verify email.

import com.sliit.edufix.dto.UserRegistrationDto;
import com.sliit.edufix.model.EmailVerificationStatus;
import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.service.EmailService;
import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.validation.Valid;
import java.util.UUID;

@Controller
public class AuthController {

    @Autowired
    private UserService userService;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private EmailService emailService;

    @GetMapping("/login")
    public String showLoginForm(@RequestParam(value = "error", required = false) String error,
                                @RequestParam(value = "logout", required = false) String logout,
                                @RequestParam(value = "registered", required = false) String registered,
                                Model model) {
        if (error != null) {
            model.addAttribute("error", "Invalid username or password, or your email address is not verified yet.");
        }
        if (logout != null) {
            model.addAttribute("message", "You have been logged out successfully.");
        }
        if (registered != null) {
            model.addAttribute("message", "Registration successful! Open the link we sent to your email, then sign in.");
        }
        return "auth/login";
    }

    @GetMapping("/register")
    public String showRegistrationForm(Model model) {
        model.addAttribute("user", new UserRegistrationDto());
        return "auth/register";
    }

    @PostMapping("/register")
    public String registerUser(@Valid @ModelAttribute("user") UserRegistrationDto userDto,
                               BindingResult bindingResult, Model model) {

        // Check for validation errors
        if (bindingResult.hasErrors()) {
            return "auth/register";
        }

        // Check if passwords match
        if (!userDto.getPassword().equals(userDto.getConfirmPassword())) {
            model.addAttribute("error", "Passwords do not match!");
            return "auth/register";
        }

        // Check if username already exists
        if (userService.usernameExists(userDto.getUsername())) {
            model.addAttribute("error", "Username already exists!");
            return "auth/register";
        }

        // Check if email already exists
        if (userService.emailExists(userDto.getEmail())) {
            model.addAttribute("error", "Email already registered!");
            return "auth/register";
        }

        // Create a new User entity from the DTO (UserService.saveUser encodes password for new users)
        User user = new User();
        user.setUsername(userDto.getUsername());
        user.setPassword(userDto.getPassword());
        user.setEmail(userDto.getEmail());
        user.setFirstName(userDto.getFirstName());
        user.setLastName(userDto.getLastName());
        user.setRole(UserRole.STUDENT); // Default role for registration
        user.setVerificationToken(UUID.randomUUID().toString());

        // Save user
        userService.saveUser(user);
        emailService.sendVerificationEmail(user);

        return "redirect:/login?registered";
    }

    @GetMapping("/verify-email")
    public String verifyEmail(@RequestParam(required = false) String token,
                              RedirectAttributes redirectAttributes) {
        if (token == null || token.isEmpty()) {
            redirectAttributes.addFlashAttribute("error", "Verification link is not valid.");
            return "redirect:/login";
        }

        User user = userService.findByVerificationToken(token);
        if (user == null) {
            redirectAttributes.addFlashAttribute("error", "This verification link is not valid or was already used.");
            return "redirect:/login";
        }

        user.setEmailVerificationStatus(EmailVerificationStatus.VERIFIED);
        user.setVerificationToken(null);
        userService.saveUser(user);

        redirectAttributes.addFlashAttribute("message", "Email verified successfully! You can now log in.");
        return "redirect:/login";
    }
}