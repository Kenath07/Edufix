package com.sliit.edufix.controller;

// Admin controller: tickets, users, templates, API key and video health.

import com.sliit.edufix.model.ResponseTemplate;
import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketCategory;
import com.sliit.edufix.model.TicketStatus;
import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.repository.ResponseTemplateRepository;
import com.sliit.edufix.service.AppSettingsService;
import com.sliit.edufix.service.DashboardService;
import com.sliit.edufix.service.TicketService;
import com.sliit.edufix.service.UserService;
import com.sliit.edufix.service.VideoHealthService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Collections;
import java.util.Map;

import java.util.List;
import java.util.UUID;

@Controller
@RequestMapping("/admin")
public class AdminController {

    @Autowired
    private TicketService ticketService;

    @Autowired
    private UserService userService;

    @Autowired
    private DashboardService dashboardService;

    @Autowired
    private ResponseTemplateRepository responseTemplateRepository;

    @Autowired
    private AppSettingsService appSettingsService;

    @Autowired
    private VideoHealthService videoHealthService;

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
        model.addAttribute("aiApiKeySet", appSettingsService.hasGroqApiKey());
        model.addAttribute("aiApiKeyMasked", appSettingsService.getMaskedGroqApiKey());
        model.addAttribute("aiApiKeySaved", appSettingsService.isApiKeySavedInDatabase());
        dashboardService.populateAdminDashboard(model);

        return "dashboard/admin";
    }

    private static final int PAGE_SIZE = 10;

    @GetMapping("/tickets")
    public String listAllTickets(@RequestParam(defaultValue = "0") int page,
                                 Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        List<Ticket> tickets = ticketService.getAllTickets();
        int totalTickets = tickets.size();
        int totalPages = Math.max(1, (int) Math.ceil(totalTickets / (double) PAGE_SIZE));
        int currentPage = Math.max(0, Math.min(page, totalPages - 1));
        int fromIndex = Math.min(currentPage * PAGE_SIZE, totalTickets);
        int toIndex = Math.min(fromIndex + PAGE_SIZE, totalTickets);

        model.addAttribute("tickets", tickets.subList(fromIndex, toIndex));
        model.addAttribute("page", currentPage);
        model.addAttribute("totalPages", totalPages);
        model.addAttribute("totalTickets", totalTickets);
        model.addAttribute("firstResult", totalTickets == 0 ? 0 : fromIndex + 1);
        model.addAttribute("lastResult", toIndex);
        model.addAttribute("currentUser", currentUser);

        return "admin/tickets";
    }

    @GetMapping("/tickets/{id}")
    public String viewTicket(@PathVariable Long id, Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/admin/tickets";
        }

        List<User> supportStaff = userService.findByRoles(
                java.util.Arrays.asList(UserRole.SUPPORT_STAFF, UserRole.LECTURER));

        model.addAttribute("ticket", ticket);
        model.addAttribute("currentUser", currentUser);
        model.addAttribute("supportStaff", supportStaff);
        model.addAttribute("statuses", TicketStatus.values());

        return "admin/ticket-details";
    }

    @PostMapping("/tickets/{id}/assign")
    public String assignTicket(@PathVariable Long id, @RequestParam Long assigneeId,
                               Authentication authentication, RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/admin/tickets";
        }

        User assignee = userService.findById(assigneeId);
        if (assignee != null) {
            ticketService.assignTicket(id, assignee);
            redirectAttributes.addFlashAttribute("message", "Ticket assigned to " + assignee.getFirstName() + " " + assignee.getLastName());
        }

        return "redirect:/admin/tickets/" + id;
    }

    @PostMapping("/tickets/{id}/update-status")
    public String updateTicketStatus(@PathVariable Long id, @RequestParam TicketStatus status,
                                     Authentication authentication, RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/admin/tickets";
        }

        ticketService.updateTicketStatus(id, status);

        redirectAttributes.addFlashAttribute("message", "Ticket status updated successfully!");
        return "redirect:/admin/tickets/" + id;
    }

    @PostMapping("/tickets/{id}/add-note")
    public String addInternalNote(@PathVariable Long id, @RequestParam String note,
                                  Authentication authentication, RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/admin/tickets";
        }

        ticketService.addResponseToTicket(id, currentUser, note, true);

        redirectAttributes.addFlashAttribute("message", "Internal note added successfully!");
        return "redirect:/admin/tickets/" + id;
    }

    @GetMapping("/users")
    public String listUsers(Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        List<User> users = userService.getAllUsers();
        model.addAttribute("users", users);
        model.addAttribute("currentUser", currentUser);
        model.addAttribute("roles", UserRole.values());

        return "admin/users";
    }

    @PostMapping("/users/{id}/update-role")
    public String updateUserRole(@PathVariable Long id, @RequestParam UserRole role,
                                 Authentication authentication, RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        User user = userService.findById(id);
        if (user != null) {
            user.setRole(role);
            userService.saveUser(user);
            redirectAttributes.addFlashAttribute("message", "User role updated successfully!");
        }

        return "redirect:/admin/users";
    }

    @PostMapping("/users/{id}/delete")
    public String deleteUser(@PathVariable Long id, Authentication authentication,
                             RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        if (currentUser.getId().equals(id)) {
            redirectAttributes.addFlashAttribute("error", "You cannot delete your own account.");
            return "redirect:/admin/users";
        }

        User user = userService.findById(id);
        if (user == null) {
            redirectAttributes.addFlashAttribute("error", "User not found.");
            return "redirect:/admin/users";
        }

        if (!ticketService.getTicketsByUser(user).isEmpty()) {
            redirectAttributes.addFlashAttribute("error",
                    "This user has tickets. Disable the account instead of deleting it.");
            return "redirect:/admin/users";
        }

        userService.deleteUser(id);
        redirectAttributes.addFlashAttribute("message", "User deleted successfully!");
        return "redirect:/admin/users";
    }

    @PostMapping("/users/{id}/verify-email")
    public String verifyUserEmail(@PathVariable Long id, Authentication authentication,
                                  RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        User user = userService.findById(id);
        if (user == null) {
            redirectAttributes.addFlashAttribute("error", "User not found.");
            return "redirect:/admin/users";
        }

        user.setEmailVerificationStatus(com.sliit.edufix.model.EmailVerificationStatus.VERIFIED);
        user.setVerificationToken(null);
        userService.saveUser(user);

        redirectAttributes.addFlashAttribute("message",
                "Email address of " + user.getUsername() + " is now verified.");
        return "redirect:/admin/users";
    }

    @PostMapping("/users/{id}/reset-password")
    public String resetPassword(@PathVariable Long id, Authentication authentication,
                                RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        User user = userService.findById(id);
        if (user == null) {
            redirectAttributes.addFlashAttribute("error", "User not found.");
            return "redirect:/admin/users";
        }

        String temporaryPassword = "Edufix" + UUID.randomUUID().toString().substring(0, 6);
        userService.resetPassword(id, temporaryPassword);

        redirectAttributes.addFlashAttribute("message",
                "Password for " + user.getUsername() + " reset. Temporary password: " + temporaryPassword);
        return "redirect:/admin/users";
    }

    @GetMapping("/video-health")
    public String showVideoHealth(Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }
        model.addAttribute("currentUser", currentUser);
        model.addAttribute("videoHealth", videoHealthService.scanAllVideos());
        return "admin/video-health";
    }

    @GetMapping("/templates")
    public String listTemplates(Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        model.addAttribute("currentUser", currentUser);
        model.addAttribute("templates", responseTemplateRepository.findAll());
        model.addAttribute("categories", TicketCategory.values());
        return "admin/templates";
    }

    @PostMapping("/templates")
    public String createTemplate(@RequestParam String title,
                                 @RequestParam String content,
                                 @RequestParam TicketCategory category,
                                 Authentication authentication,
                                 RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        if (title == null || title.trim().isEmpty() || content == null || content.trim().isEmpty()) {
            redirectAttributes.addFlashAttribute("error", "Title and content are required.");
            return "redirect:/admin/templates";
        }

        ResponseTemplate template = new ResponseTemplate(title.trim(), content.trim(), category, currentUser);
        responseTemplateRepository.save(template);

        redirectAttributes.addFlashAttribute("message", "Response template added successfully!");
        return "redirect:/admin/templates";
    }

    @PostMapping("/settings/api-key/reveal")
    @ResponseBody
    public Map<String, String> revealApiKey(Authentication authentication) {
        if (authentication == null) {
            return Collections.singletonMap("apiKey", "");
        }
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null || !currentUser.getRole().canSetupApp()) {
            return Collections.singletonMap("apiKey", "");
        }
        return Collections.singletonMap("apiKey", appSettingsService.getGroqApiKey());
    }

    @PostMapping("/settings/api-key")
    public String saveApiKey(@RequestParam(required = false) String apiKey,
                             @RequestParam(required = false) String groqApiKey,
                             Authentication authentication,
                             RedirectAttributes redirectAttributes) {
        if (authentication == null) {
            return "redirect:/login";
        }
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null || !currentUser.getRole().canSetupApp()) {
            redirectAttributes.addFlashAttribute("error", "Only an admin can change the API key.");
            return "redirect:/admin/dashboard";
        }

        String newKey = apiKey != null && !apiKey.trim().isEmpty() ? apiKey.trim()
                : (groqApiKey == null ? "" : groqApiKey.trim());
        if (newKey.isEmpty()) {
            redirectAttributes.addFlashAttribute("apiKeyError", "Please enter the new API key.");
            return "redirect:/admin/dashboard";
        }
        if (newKey.length() < 10 || newKey.contains(" ")) {
            redirectAttributes.addFlashAttribute("apiKeyError",
                    "The API key looks invalid. Check the key and try again.");
            return "redirect:/admin/dashboard";
        }

        appSettingsService.saveGroqApiKey(newKey);
        redirectAttributes.addFlashAttribute("message",
                "API key saved. Fixy will use the new key now. No restart is needed.");
        return "redirect:/admin/dashboard";
    }

    @PostMapping("/templates/{id}/delete")
    public String deleteTemplate(@PathVariable Long id, Authentication authentication,
                                 RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        responseTemplateRepository.deleteById(id);
        redirectAttributes.addFlashAttribute("message", "Response template deleted successfully!");
        return "redirect:/admin/templates";
    }
}