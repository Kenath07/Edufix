package com.sliit.edufix.controller;

// System admin controller: accounts and roles.

import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.service.DashboardService;
import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/system-admin")
public class SystemAdminController {

    @Autowired
    private UserService userService;

    @Autowired
    private DashboardService dashboardService;

    @GetMapping("/dashboard")
    public String showDashboard(Authentication authentication, Model model) {
        if (authentication == null) {
            return "redirect:/login";
        }
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }
        model.addAttribute("currentUser", currentUser);
        dashboardService.populateSystemAdminDashboard(model);
        return "dashboard/system-admin";
    }

    @PostMapping("/users/{id}/toggle-status")
    public String toggleUserStatus(@PathVariable Long id,
                                   Authentication authentication,
                                   RedirectAttributes redirectAttributes) {
        if (authentication == null) {
            return "redirect:/login";
        }
        User targetUser = userService.findById(id);
        if (targetUser != null) {
            boolean newStatus = !Boolean.TRUE.equals(targetUser.getEnabled());
            userService.setUserEnabled(id, newStatus);
            redirectAttributes.addFlashAttribute("message",
                    "User " + targetUser.getUsername() + " is now " + (newStatus ? "enabled" : "disabled") + ".");
        }
        return "redirect:/system-admin/dashboard";
    }

    @PostMapping("/users/{id}/update-role")
    public String updateUserRole(@PathVariable Long id,
                                 @RequestParam UserRole role,
                                 Authentication authentication,
                                 RedirectAttributes redirectAttributes) {
        if (authentication == null) {
            return "redirect:/login";
        }
        if (userService.changeUserRole(id, role)) {
            redirectAttributes.addFlashAttribute("message", "User role updated successfully!");
        }
        return "redirect:/system-admin/dashboard";
    }
}
