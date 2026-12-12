package com.sliit.edufix.controller;

import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.service.AppSettingsService;
import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;

import java.util.Set;

/**
 * Public information pages and the account settings page.
 */
@Controller
public class InfoController {

    private static final Set<String> INFO_PAGES = Set.of("about", "faq", "contact", "privacy", "terms");

    @Autowired
    private UserService userService;

    @Autowired
    private AppSettingsService appSettingsService;

    @GetMapping({"/about", "/faq", "/contact", "/privacy", "/terms"})
    public String showInfoPage(HttpServletRequest request, Authentication authentication, Model model) {
        String path = request.getServletPath().replace("/", "");
        if (!INFO_PAGES.contains(path)) {
            return "redirect:/";
        }

        if (authentication != null && !authentication.getName().equals("anonymousUser")) {
            User currentUser = userService.findByUsername(authentication.getName());
            model.addAttribute("currentUser", currentUser);
            if (currentUser == null) {
                model.addAttribute("currentUser", anonymousUser());
            }
        } else {
            model.addAttribute("currentUser", anonymousUser());
        }

        model.addAttribute("infoPage", path);
        return "info/info";
    }

    private User anonymousUser() {
        User user = new User();
        user.setFirstName("Guest");
        user.setLastName("");
        user.setUsername("guest");
        user.setRole(UserRole.STUDENT);
        return user;
    }

    @GetMapping("/settings")
    public String showSettings(Authentication authentication, Model model) {
        if (authentication == null) {
            return "redirect:/login";
        }

        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        model.addAttribute("currentUser", currentUser);
        if (currentUser.getRole().canSetupApp()) {
            model.addAttribute("aiApiKeySet", appSettingsService.hasGroqApiKey());
            model.addAttribute("aiApiKeyMasked", appSettingsService.getMaskedGroqApiKey());
            model.addAttribute("aiApiKeySaved", appSettingsService.isApiKeySavedInDatabase());
        }
        return "settings/settings";
    }

    @PostMapping("/settings/password")
    public String changePassword(@RequestParam String currentPassword,
                                 @RequestParam String newPassword,
                                 @RequestParam String confirmPassword,
                                 Authentication authentication,
                                 RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        if (newPassword == null || newPassword.length() < 6) {
            redirectAttributes.addFlashAttribute("error", "New password must have at least 6 characters.");
            return "redirect:/settings";
        }

        if (!newPassword.equals(confirmPassword)) {
            redirectAttributes.addFlashAttribute("error", "New passwords do not match.");
            return "redirect:/settings";
        }

        if (!userService.changePassword(currentUser.getId(), currentPassword, newPassword)) {
            redirectAttributes.addFlashAttribute("error", "Current password is not correct.");
            return "redirect:/settings";
        }

        redirectAttributes.addFlashAttribute("message", "Password changed successfully!");
        return "redirect:/settings";
    }

    @PostMapping("/settings/api-key")
    public String saveApiKey(@RequestParam(required = false) String apiKey,
                             @RequestParam(required = false) String groqApiKey,
                             Authentication authentication,
                             RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }
        if (!currentUser.getRole().canSetupApp()) {
            redirectAttributes.addFlashAttribute("error", "Only an admin can change the API key.");
            return "redirect:/settings";
        }

        String newKey = apiKey != null && !apiKey.trim().isEmpty() ? apiKey.trim()
                : (groqApiKey == null ? "" : groqApiKey.trim());
        if (newKey.isEmpty()) {
            redirectAttributes.addFlashAttribute("apiKeyError", "Please enter the new API key.");
            return "redirect:/settings";
        }
        if (newKey.length() < 10 || newKey.contains(" ")) {
            redirectAttributes.addFlashAttribute("apiKeyError",
                    "The API key looks invalid. Check the key and try again.");
            return "redirect:/settings";
        }

        appSettingsService.saveGroqApiKey(newKey);
        redirectAttributes.addFlashAttribute("message",
                "API key saved. Fixy will use the new key now. No restart is needed.");
        return "redirect:/settings";
    }
}
