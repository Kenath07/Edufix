package com.sliit.edufix.controller;

// Dashboard controller: one dashboard per role.

import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.service.AppSettingsService;
import com.sliit.edufix.service.DashboardService;
import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class DashboardController {

    @Autowired
    private UserService userService;

    @Autowired
    private DashboardService dashboardService;

    @Autowired(required = false)
    private AppSettingsService appSettingsService;

    public DashboardController() {
    }

    public DashboardController(AppSettingsService appSettingsService) {
        this.appSettingsService = appSettingsService;
    }

    @GetMapping("/dashboard")
    public String showDashboard(Authentication authentication, Model model) {
        if (authentication == null) {
            return "redirect:/login";
        }

        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        if (currentUser.getRole().canSetupApp() && appSettingsService != null) {
            model.addAttribute("aiApiKeySet", appSettingsService.hasGroqApiKey());
            model.addAttribute("aiApiKeyMasked", appSettingsService.getMaskedGroqApiKey());
            model.addAttribute("aiApiKeySaved", appSettingsService.isApiKeySavedInDatabase());
        }

        return dashboardService.populateDashboardModel(currentUser, model);
    }
}
