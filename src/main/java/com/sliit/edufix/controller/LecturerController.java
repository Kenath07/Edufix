package com.sliit.edufix.controller;

import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketStatus;
import com.sliit.edufix.model.User;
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
@RequestMapping("/lecturer")
public class LecturerController {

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
        dashboardService.populateLecturerDashboard(currentUser, model);

        return "dashboard/lecturer";
    }

    @GetMapping("/tickets")
    public String listAssignedTickets(Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        List<Ticket> tickets = ticketService.getAssignedTickets(currentUser);
        model.addAttribute("tickets", tickets);
        model.addAttribute("currentUser", currentUser);

        return "lecturer/tickets";
    }

    @GetMapping("/tickets/{id}")
    public String viewTicket(@PathVariable Long id, Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/lecturer/tickets";
        }

        // Check if the ticket is assigned to the current user
        if (ticket.getAssignedTo() == null || !ticket.getAssignedTo().getId().equals(currentUser.getId())) {
            return "redirect:/access-denied";
        }

        model.addAttribute("ticket", ticket);
        model.addAttribute("currentUser", currentUser);
        model.addAttribute("statuses", TicketStatus.values());

        return "lecturer/ticket-details";
    }

    @PostMapping("/tickets/{id}/update-status")
    public String updateTicketStatus(@PathVariable Long id, @RequestParam TicketStatus status,
                                     Authentication authentication, RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/lecturer/tickets";
        }

        // Check if the ticket is assigned to the current user
        if (ticket.getAssignedTo() == null || !ticket.getAssignedTo().getId().equals(currentUser.getId())) {
            return "redirect:/access-denied";
        }

        ticketService.updateTicketStatus(id, status);

        redirectAttributes.addFlashAttribute("message", "Ticket status updated successfully!");
        return "redirect:/lecturer/tickets/" + id;
    }

    @PostMapping("/tickets/{id}/add-response")
    public String addResponse(@PathVariable Long id, @RequestParam String response,
                              Authentication authentication, RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/lecturer/tickets";
        }

        // Check if the ticket is assigned to the current user
        if (ticket.getAssignedTo() == null || !ticket.getAssignedTo().getId().equals(currentUser.getId())) {
            return "redirect:/access-denied";
        }

        ticketService.addResponseToTicket(id, currentUser, response, false);

        redirectAttributes.addFlashAttribute("message", "Response added successfully!");
        return "redirect:/lecturer/tickets/" + id;
    }
}