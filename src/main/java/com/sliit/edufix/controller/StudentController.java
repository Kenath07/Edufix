package com.sliit.edufix.controller;

// Student controller: own tickets.

import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketCategory;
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
@RequestMapping("/student")
public class StudentController {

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
        dashboardService.populateStudentDashboard(currentUser, model);
        return "dashboard/student";
    }

    @GetMapping("/tickets")
    public String listTickets(Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        List<Ticket> tickets = ticketService.getTicketsByUser(currentUser);
        model.addAttribute("tickets", tickets);
        model.addAttribute("currentUser", currentUser);

        return "student/tickets";
    }

    @GetMapping("/tickets/create")
    public String showCreateForm(Model model, Authentication authentication) {
        model.addAttribute("currentUser", userService.findByUsername(authentication.getName()));
        model.addAttribute("ticket", new Ticket());
        model.addAttribute("categories", TicketCategory.values());
        return "student/create-ticket";
    }

    @PostMapping("/tickets/create")
    public String createTicket(@ModelAttribute Ticket ticket, Authentication authentication,
                               RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        ticket.setCreatedBy(currentUser);
        Ticket savedTicket = ticketService.createTicket(ticket);

        redirectAttributes.addFlashAttribute("message", "Ticket created successfully!");
        return "redirect:/student/tickets/" + savedTicket.getId();
    }

    @GetMapping("/tickets/{id}")
    public String viewTicket(@PathVariable Long id, Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/student/tickets";
        }

        // Check if the ticket belongs to the current user
        if (!ticket.getCreatedBy().getId().equals(currentUser.getId())) {
            return "redirect:/access-denied";
        }

        model.addAttribute("ticket", ticket);
        model.addAttribute("currentUser", currentUser);

        return "student/ticket-details";
    }

    @PostMapping("/tickets/{id}/close")
    public String closeTicket(@PathVariable Long id, Authentication authentication,
                              RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return "redirect:/student/tickets";
        }

        // Check if the ticket belongs to the current user
        if (!ticket.getCreatedBy().getId().equals(currentUser.getId())) {
            return "redirect:/access-denied";
        }

        ticketService.closeTicket(id);

        redirectAttributes.addFlashAttribute("message", "Ticket closed successfully!");
        return "redirect:/student/tickets/" + id;
    }
}