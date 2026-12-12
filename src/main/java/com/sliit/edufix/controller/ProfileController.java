package com.sliit.edufix.controller;

import com.sliit.edufix.model.User;
import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/profile")
public class ProfileController {

    @Autowired
    private UserService userService;

    @GetMapping
    public String showProfile(Model model, Authentication authentication) {
        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        model.addAttribute("currentUser", currentUser);
        return "profile/edit";
    }

    @PostMapping
    public String updateProfile(@RequestParam String firstName,
                                @RequestParam String lastName,
                                @RequestParam String email,
                                Model model,
                                Authentication authentication,
                                RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        String trimmedFirst = firstName == null ? "" : firstName.trim();
        String trimmedLast = lastName == null ? "" : lastName.trim();
        String trimmedEmail = email == null ? "" : email.trim();

        if (trimmedFirst.isEmpty() || trimmedLast.isEmpty() || trimmedEmail.isEmpty()) {
            return showError(model, currentUser, "All fields are required.");
        }

        if (!trimmedEmail.contains("@") || !trimmedEmail.contains(".")) {
            return showError(model, currentUser, "Please provide a valid email address.");
        }

        User emailOwner = userService.findByEmail(trimmedEmail);
        if (emailOwner != null && !emailOwner.getId().equals(currentUser.getId())) {
            return showError(model, currentUser, "Email already registered!");
        }

        userService.updateUserProfile(currentUser.getId(), trimmedFirst, trimmedLast, trimmedEmail);

        redirectAttributes.addFlashAttribute("message", "Profile updated successfully!");
        return "redirect:/profile";
    }

    private String showError(Model model, User currentUser, String error) {
        model.addAttribute("error", error);
        model.addAttribute("currentUser", userService.findById(currentUser.getId()));
        return "profile/edit";
    }
}
