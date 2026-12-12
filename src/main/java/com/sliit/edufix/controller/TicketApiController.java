package com.sliit.edufix.controller;

import com.sliit.edufix.model.*;
import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Small read-only JSON API for tickets.
 * Users only see the tickets that the web pages allow them to see.
 */
@RestController
@RequestMapping("/api/tickets")
public class TicketApiController {

    @Autowired
    private com.sliit.edufix.service.TicketService ticketService;

    @Autowired
    private UserService userService;

    @GetMapping
    public List<Map<String, Object>> listTickets(Authentication authentication) {
        User currentUser = userService.findByUsername(authentication.getName());
        List<Ticket> tickets = new ArrayList<>();

        if (currentUser != null) {
            List<Ticket> visible = visibleTickets(currentUser);
            if (visible != null) {
                tickets = visible;
            }
        }

        List<Map<String, Object>> result = new ArrayList<>();
        for (Ticket ticket : tickets) {
            result.add(toMap(ticket));
        }
        return result;
    }

    @GetMapping("/{id}")
    public Object getTicket(@PathVariable Long id, Authentication authentication) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null) {
            return Map.of("error", "Ticket not found");
        }

        List<Ticket> visible = visibleTickets(currentUser);
        if (visible == null || !visible.stream().anyMatch(t -> t.getId().equals(id))) {
            return Map.of("error", "Access denied");
        }

        Map<String, Object> result = toMap(ticket);
        result.put("description", ticket.getDescription());
        return result;
    }

    private List<Ticket> visibleTickets(User user) {
        switch (user.getRole()) {
            case STUDENT:
                return ticketService.getTicketsByUser(user);
            case LECTURER:
                return ticketService.getAssignedTickets(user);
            case SUPPORT_STAFF:
            case ADMINISTRATIVE_STAFF: {
                List<Ticket> list = ticketService.getAssignedTickets(user);
                list.addAll(ticketService.getUnassignedTickets());
                return list;
            }
            case SYSTEM_ADMINISTRATOR:
            case MANAGEMENT:
                return ticketService.getAllTickets();
            default:
                return List.of();
        }
    }

    private Map<String, Object> toMap(Ticket ticket) {
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("id", ticket.getId());
        map.put("title", ticket.getTitle());
        map.put("status", ticket.getStatus().name());
        map.put("priority", ticket.getPriority().name());
        map.put("category", ticket.getCategory().name());
        map.put("createdBy", ticket.getCreatedBy() != null ? ticket.getCreatedBy().getUsername() : null);
        map.put("assignedTo", ticket.getAssignedTo() != null ? ticket.getAssignedTo().getUsername() : null);
        map.put("createdAt", ticket.getCreatedAt() != null ? ticket.getCreatedAt().toString() : null);
        map.put("updatedAt", ticket.getUpdatedAt() != null ? ticket.getUpdatedAt().toString() : null);
        return map;
    }
}
