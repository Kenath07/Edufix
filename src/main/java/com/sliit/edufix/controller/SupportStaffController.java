package com.sliit.edufix.controller;

// Support controller: queue, take and resolve tickets.

import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketStatus;
import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.service.DashboardService;
import com.sliit.edufix.service.TicketService;
import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;

@Controller
@RequestMapping("/support")
public class SupportStaffController {

    @Autowired
    private TicketService ticketService;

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
        dashboardService.populateSupportDashboard(currentUser, model);

        return "dashboard/support";
    }

    @GetMapping("/tickets")
    public String listTickets(Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        List<Ticket> assignedTickets = ticketService.getAssignedTickets(currentUser);
        List<Ticket> unassignedTickets = ticketService.getUnassignedTickets();

        model.addAttribute("currentUser", currentUser);
        model.addAttribute("assignedTickets", assignedTickets);
        model.addAttribute("unassignedTickets", unassignedTickets);

        return "support/tickets";
    }

    @GetMapping("/tickets/{id}")
    public String viewTicket(@PathVariable Long id, Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/support/tickets";
        }

        // Check if the ticket is assigned to the current user or is unassigned
        if (ticket.getAssignedTo() != null && !ticket.getAssignedTo().getId().equals(currentUser.getId())) {
            return "redirect:/access-denied";
        }

        List<User> supportStaff = userService.findByRole(UserRole.SUPPORT_STAFF);

        model.addAttribute("ticket", ticket);
        model.addAttribute("currentUser", currentUser);
        model.addAttribute("supportStaff", supportStaff);
        model.addAttribute("statuses", TicketStatus.values());

        return "support/ticket-details";
    }

    @PostMapping("/tickets/{id}/assign")
    public String assignTicket(@PathVariable Long id, @RequestParam(required = false) Long assigneeId,
                               Authentication authentication, RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/support/tickets";
        }

        if (assigneeId != null) {
            User assignee = userService.findById(assigneeId);
            if (assignee != null) {
                ticketService.assignTicket(id, assignee);
                redirectAttributes.addFlashAttribute("message", "Ticket assigned to " + assignee.getFirstName() + " " + assignee.getLastName());
            }
        } else {
            // Assign to current user
            ticketService.assignTicket(id, currentUser);
            redirectAttributes.addFlashAttribute("message", "Ticket assigned to you");
        }

        return "redirect:/support/tickets/" + id;
    }

    @PostMapping("/tickets/{id}/update-status")
    public String updateTicketStatus(@PathVariable Long id, @RequestParam TicketStatus status,
                                     Authentication authentication, RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/support/tickets";
        }

        // Check if the ticket is assigned to the current user
        if (ticket.getAssignedTo() == null || !ticket.getAssignedTo().getId().equals(currentUser.getId())) {
            return "redirect:/access-denied";
        }

        ticketService.updateTicketStatus(id, status);

        redirectAttributes.addFlashAttribute("message", "Ticket status updated successfully!");
        return "redirect:/support/tickets/" + id;
    }

    @PostMapping("/tickets/{id}/add-response")
    public String addResponse(@PathVariable Long id, @RequestParam String response,
                              @RequestParam(defaultValue = "false") boolean internal,
                              Authentication authentication, RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/support/tickets";
        }

        // Check if the ticket is assigned to the current user
        if (ticket.getAssignedTo() == null || !ticket.getAssignedTo().getId().equals(currentUser.getId())) {
            return "redirect:/access-denied";
        }

        ticketService.addResponseToTicket(id, currentUser, response, internal);

        redirectAttributes.addFlashAttribute("message", "Response added successfully!");
        return "redirect:/support/tickets/" + id;
    }
}