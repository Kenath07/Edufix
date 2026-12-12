package com.sliit.edufix.controller;

// Ticket controller: ticket pages and actions for all roles.

import com.sliit.edufix.dto.TicketCreateDto;
import com.sliit.edufix.model.*;
import com.sliit.edufix.repository.AttachmentRepository;
import com.sliit.edufix.repository.ResponseTemplateRepository;
import com.sliit.edufix.service.FileStorageService;
import com.sliit.edufix.service.TicketService;
import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.validation.Valid;
import java.util.List;
import java.util.Optional;

@Controller
@RequestMapping("/tickets")
public class TicketController {

    @Autowired
    private TicketService ticketService;

    @Autowired
    private UserService userService;

    @Autowired
    private AttachmentRepository attachmentRepository;

    @Autowired
    private ResponseTemplateRepository responseTemplateRepository;

    @Autowired
    private FileStorageService fileStorageService;

    private static final int PAGE_SIZE = 10;

    @GetMapping
    public String listTickets(@RequestParam(required = false) String q,
                              @RequestParam(required = false) String status,
                              @RequestParam(required = false) String category,
                              @RequestParam(required = false) String priority,
                              @RequestParam(required = false)
                              @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE)
                              java.time.LocalDate from,
                              @RequestParam(required = false)
                              @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE)
                              java.time.LocalDate to,
                              @RequestParam(defaultValue = "0") int page,
                              Model model, Authentication authentication) {
        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        List<Ticket> tickets;

        switch (currentUser.getRole()) {
            case STUDENT:
                tickets = ticketService.getTicketsByUser(currentUser);
                break;
            case LECTURER:
            case SUPPORT_STAFF:
            case ADMINISTRATIVE_STAFF:
                tickets = ticketService.getAssignedTickets(currentUser);
                // For staff, also show unassigned tickets
                if (currentUser.getRole() == UserRole.SUPPORT_STAFF ||
                        currentUser.getRole() == UserRole.ADMINISTRATIVE_STAFF) {
                    tickets.addAll(ticketService.getUnassignedTickets());
                }
                break;
            case SYSTEM_ADMINISTRATOR:
            case MANAGEMENT:
                tickets = ticketService.getAllTickets();
                break;
            default:
                tickets = List.of();
        }

        if (q != null && !q.trim().isEmpty()) {
            String needle = q.trim().toLowerCase();
            tickets = tickets.stream()
                    .filter(t -> (t.getTitle() != null && t.getTitle().toLowerCase().contains(needle))
                            || (t.getDescription() != null && t.getDescription().toLowerCase().contains(needle))
                            || String.valueOf(t.getId()).equals(needle))
                    .collect(java.util.stream.Collectors.toList());
        }

        TicketStatus statusFilter = parseEnum(TicketStatus.class, status);
        TicketCategory categoryFilter = parseEnum(TicketCategory.class, category);
        TicketPriority priorityFilter = parseEnum(TicketPriority.class, priority);

        if (statusFilter != null) {
            tickets = tickets.stream()
                    .filter(t -> t.getStatus() == statusFilter)
                    .collect(java.util.stream.Collectors.toList());
        }
        if (categoryFilter != null) {
            tickets = tickets.stream()
                    .filter(t -> t.getCategory() == categoryFilter)
                    .collect(java.util.stream.Collectors.toList());
        }
        if (priorityFilter != null) {
            tickets = tickets.stream()
                    .filter(t -> t.getPriority() == priorityFilter)
                    .collect(java.util.stream.Collectors.toList());
        }
        if (from != null) {
            tickets = tickets.stream()
                    .filter(t -> t.getCreatedAt() != null && !t.getCreatedAt().toLocalDate().isBefore(from))
                    .collect(java.util.stream.Collectors.toList());
        }
        if (to != null) {
            tickets = tickets.stream()
                    .filter(t -> t.getCreatedAt() != null && !t.getCreatedAt().toLocalDate().isAfter(to))
                    .collect(java.util.stream.Collectors.toList());
        }

        // Paging
        int totalTickets = tickets.size();
        int totalPages = Math.max(1, (int) Math.ceil(totalTickets / (double) PAGE_SIZE));
        int currentPage = Math.max(0, Math.min(page, totalPages - 1));
        int fromIndex = Math.min(currentPage * PAGE_SIZE, totalTickets);
        int toIndex = Math.min(fromIndex + PAGE_SIZE, totalTickets);
        List<Ticket> pageTickets = tickets.subList(fromIndex, toIndex);

        model.addAttribute("tickets", pageTickets);
        model.addAttribute("searchQuery", q);
        model.addAttribute("statusFilter", statusFilter);
        model.addAttribute("categoryFilter", categoryFilter);
        model.addAttribute("priorityFilter", priorityFilter);
        model.addAttribute("fromDate", from);
        model.addAttribute("toDate", to);
        model.addAttribute("statuses", TicketStatus.values());
        model.addAttribute("categories", TicketCategory.values());
        model.addAttribute("priorities", TicketPriority.values());
        model.addAttribute("page", currentPage);
        model.addAttribute("totalPages", totalPages);
        model.addAttribute("totalTickets", totalTickets);
        model.addAttribute("firstResult", totalTickets == 0 ? 0 : fromIndex + 1);
        model.addAttribute("lastResult", toIndex);
        model.addAttribute("hasFilters", statusFilter != null || categoryFilter != null
                || priorityFilter != null || from != null || to != null
                || (q != null && !q.trim().isEmpty()));
        model.addAttribute("currentUser", currentUser);
        return "tickets/list";
    }

    private static <E extends Enum<E>> E parseEnum(Class<E> type, String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        try {
            return Enum.valueOf(type, value.trim().toUpperCase());
        } catch (IllegalArgumentException ex) {
            return null;
        }
    }

    @GetMapping("/create")
    public String showCreateForm(Model model, Authentication authentication) {
        model.addAttribute("currentUser", userService.findByUsername(authentication.getName()));
        model.addAttribute("ticketDto", new TicketCreateDto());
        model.addAttribute("categories", TicketCategory.values());
        model.addAttribute("priorities", TicketPriority.values());
        return "tickets/create";
    }

    @PostMapping("/create")
    public String createTicket(@Valid @ModelAttribute("ticketDto") TicketCreateDto ticketDto,
                               BindingResult bindingResult,
                               @RequestParam(value = "file", required = false) MultipartFile file,
                               Authentication authentication,
                               Model model,
                               RedirectAttributes redirectAttributes) {

        // Check for validation errors
        if (bindingResult.hasErrors()) {
            model.addAttribute("categories", TicketCategory.values());
            model.addAttribute("priorities", TicketPriority.values());
            return "tickets/create";
        }

        User currentUser = userService.findByUsername(authentication.getName());

        if (currentUser == null) {
            return "redirect:/login";
        }

        // Create a new Ticket entity from the DTO
        Ticket ticket = new Ticket();
        ticket.setTitle(ticketDto.getTitle());
        ticket.setDescription(ticketDto.getDescription());
        ticket.setCategory(ticketDto.getCategory());
        ticket.setPriority(ticketDto.getPriority());
        ticket.setCreatedBy(currentUser);

        Ticket savedTicket = ticketService.createTicket(ticket);

        if (file != null && !file.isEmpty()) {
            try {
                Attachment attachment = fileStorageService.storeFile(file, savedTicket, currentUser);
                attachmentRepository.save(attachment);
            } catch (RuntimeException ex) {
                redirectAttributes.addFlashAttribute("error", "Ticket created, but the file was not saved: " + ex.getMessage());
            }
        }

        redirectAttributes.addFlashAttribute("message", "Ticket created successfully!");
        return "redirect:/tickets/" + savedTicket.getId() + "?created";
    }

    @GetMapping("/{id}")
    public String viewTicket(@PathVariable Long id, Model model, Authentication authentication) {
        User currentUser = userService.findByUsername(authentication.getName());
        Optional<Ticket> ticketOptional = Optional.ofNullable(ticketService.getTicketById(id));

        if (ticketOptional.isEmpty() || currentUser == null) {
            return "redirect:/tickets?notFound";
        }

        Ticket ticket = ticketOptional.get();

        // Check if user has access to this ticket
        if (!hasAccessToTicket(currentUser, ticket)) {
            return "redirect:/tickets?accessDenied";
        }

        model.addAttribute("ticket", ticket);
        model.addAttribute("currentUser", currentUser);
        model.addAttribute("statuses", TicketStatus.values());
        model.addAttribute("priorities", TicketPriority.values());

        // For staff users, add list of support staff and reply templates
        if (currentUser.getRole() != UserRole.STUDENT) {
            List<User> supportStaff = userService.findByRoles(
                    java.util.Arrays.asList(UserRole.SUPPORT_STAFF, UserRole.LECTURER));
            model.addAttribute("supportStaff", supportStaff);
            model.addAttribute("templates", responseTemplateRepository.findAll());
        }

        return "tickets/view";
    }

    @PostMapping("/{id}/reply")
    public String addReply(@PathVariable Long id,
                           @RequestParam String note,
                           @RequestParam(defaultValue = "false") boolean internal,
                           Authentication authentication,
                           RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (ticket == null || currentUser == null) {
            return "redirect:/tickets?notFound";
        }

        if (!hasAccessToTicket(currentUser, ticket)) {
            return "redirect:/tickets?accessDenied";
        }

        if (note == null || note.trim().isEmpty()) {
            redirectAttributes.addFlashAttribute("error", "Response cannot be empty!");
            return "redirect:/tickets/" + id;
        }

        // A closed ticket takes no new replies from the student who opened it
        if (currentUser.getRole() == UserRole.STUDENT && ticket.getStatus() == TicketStatus.CLOSED) {
            redirectAttributes.addFlashAttribute("error", "This ticket is closed. You cannot add a reply.");
            return "redirect:/tickets/" + id;
        }

        // Students cannot write internal notes
        boolean internalNote = internal && currentUser.getRole() != UserRole.STUDENT;
        ticketService.addResponseToTicket(id, currentUser, note.trim(), internalNote);

        redirectAttributes.addFlashAttribute("message", "Response added successfully!");
        return "redirect:/tickets/" + id;
    }

    @GetMapping("/{id}/attachments/{attachmentId}")
    public ResponseEntity<Resource> downloadAttachment(@PathVariable Long id,
                                                       @PathVariable Long attachmentId,
                                                       Authentication authentication) {
        User currentUser = userService.findByUsername(authentication.getName());
        Ticket ticket = ticketService.getTicketById(id);

        if (currentUser == null || ticket == null || !hasAccessToTicket(currentUser, ticket)) {
            return ResponseEntity.status(403).build();
        }

        Attachment attachment = attachmentRepository.findById(attachmentId).orElse(null);
        if (attachment == null || !attachment.getTicket().getId().equals(id)) {
            return ResponseEntity.notFound().build();
        }

        try {
            java.nio.file.Path path = java.nio.file.Paths.get(attachment.getFilePath());
            Resource resource = fileStorageService.loadFileAsResource(path.getFileName().toString());

            return ResponseEntity.ok()
                    .contentType(MediaType.parseMediaType(attachment.getFileType() != null
                            ? attachment.getFileType() : "application/octet-stream"))
                    .header(HttpHeaders.CONTENT_DISPOSITION,
                            "attachment; filename=\"" + attachment.getFileName().replace("\"", "") + "\"")
                    .body(resource);
        } catch (RuntimeException ex) {
            return ResponseEntity.notFound().build();
        }
    }

    @GetMapping("/{id}/edit")
    public String showEditForm(@PathVariable Long id, Model model, Authentication authentication) {
        User currentUser = userService.findByUsername(authentication.getName());
        Optional<Ticket> ticketOptional = Optional.ofNullable(ticketService.getTicketById(id));

        if (ticketOptional.isEmpty() || currentUser == null) {
            return "redirect:/tickets?notFound";
        }

        Ticket ticket = ticketOptional.get();

        // Check if user has permission to edit this ticket
        if (!canEditTicket(currentUser, ticket)) {
            return "redirect:/tickets/" + id + "?accessDenied";
        }

        model.addAttribute("currentUser", currentUser);
        model.addAttribute("ticket", ticket);
        model.addAttribute("categories", TicketCategory.values());
        model.addAttribute("priorities", TicketPriority.values());
        model.addAttribute("statuses", TicketStatus.values());

        return "tickets/edit";
    }

    @PostMapping("/{id}/edit")
    public String updateTicket(@PathVariable Long id,
                               @ModelAttribute Ticket ticket,
                               @RequestParam(value = "status", required = false) TicketStatus requestedStatus,
                               Authentication authentication,
                               RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Optional<Ticket> existingTicketOptional = Optional.ofNullable(ticketService.getTicketById(id));

        if (existingTicketOptional.isEmpty() || currentUser == null) {
            return "redirect:/tickets?notFound";
        }

        Ticket existingTicket = existingTicketOptional.get();

        // Check if user has permission to edit this ticket
        if (!canEditTicket(currentUser, existingTicket)) {
            return "redirect:/tickets/" + id + "?accessDenied";
        }

        // Update the existing ticket with new values
        if (ticket.getTitle() != null && !ticket.getTitle().trim().isEmpty()) {
            existingTicket.setTitle(ticket.getTitle().trim());
        }
        if (ticket.getDescription() != null && !ticket.getDescription().trim().isEmpty()) {
            existingTicket.setDescription(ticket.getDescription().trim());
        }
        if (ticket.getCategory() != null) {
            existingTicket.setCategory(ticket.getCategory());
        }
        if (ticket.getPriority() != null) {
            existingTicket.setPriority(ticket.getPriority());
        }

        // Only allow status changes for staff users, and only when the form sent one
        if (currentUser.getRole() != UserRole.STUDENT && requestedStatus != null) {
            existingTicket.setStatus(requestedStatus);
        }

        ticketService.updateTicket(existingTicket);

        redirectAttributes.addFlashAttribute("message", "Ticket updated successfully!");
        return "redirect:/tickets/" + id + "?updated";
    }

    @PostMapping("/{id}/update-status")
    public String updateStatus(@PathVariable Long id,
                               @RequestParam TicketStatus status,
                               Authentication authentication,
                               RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Optional<Ticket> ticketOptional = Optional.ofNullable(ticketService.getTicketById(id));

        if (ticketOptional.isEmpty() || currentUser == null) {
            return "redirect:/tickets?notFound";
        }

        Ticket ticket = ticketOptional.get();

        // Check if user has permission to update status
        if (!canUpdateStatus(currentUser, ticket, status)) {
            return "redirect:/tickets/" + id + "?accessDenied";
        }

        ticketService.updateTicketStatus(id, status);

        redirectAttributes.addFlashAttribute("message", "Ticket status updated successfully!");
        return "redirect:/tickets/" + id + "?statusUpdated";
    }

    @PostMapping("/{id}/assign")
    public String assignTicket(@PathVariable Long id,
                               @RequestParam Long assigneeId,
                               Authentication authentication,
                               RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Optional<Ticket> ticketOptional = Optional.ofNullable(ticketService.getTicketById(id));

        if (ticketOptional.isEmpty() || currentUser == null) {
            return "redirect:/tickets?notFound";
        }

        Ticket ticket = ticketOptional.get();

        // Check if user has permission to assign tickets
        if (!canAssignTicket(currentUser)) {
            return "redirect:/tickets/" + id + "?accessDenied";
        }

        Optional<User> assigneeOptional = Optional.ofNullable(userService.findById(assigneeId));
        if (assigneeOptional.isPresent()) {
            ticketService.assignTicket(id, assigneeOptional.get());
            redirectAttributes.addFlashAttribute("message", "Ticket assigned successfully!");
        } else {
            redirectAttributes.addFlashAttribute("error", "Assignee not found!");
        }

        return "redirect:/tickets/" + id;
    }

    @PostMapping("/{id}/delete")
    public String deleteTicket(@PathVariable Long id,
                               Authentication authentication,
                               RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        Optional<Ticket> ticketOptional = Optional.ofNullable(ticketService.getTicketById(id));

        if (ticketOptional.isEmpty() || currentUser == null) {
            return "redirect:/tickets?notFound";
        }

        Ticket ticket = ticketOptional.get();

        // Check if user has permission to delete this ticket
        if (!canDeleteTicket(currentUser, ticket)) {
            return "redirect:/tickets/" + id + "?accessDenied";
        }

        ticketService.deleteTicket(id);

        redirectAttributes.addFlashAttribute("message", "Ticket deleted successfully!");
        return "redirect:/tickets?deleted";
    }

    private boolean hasAccessToTicket(User user, Ticket ticket) {
        // Admin staff, system admins and management can view any ticket
        if (user.getRole() == UserRole.ADMINISTRATIVE_STAFF ||
                user.getRole() == UserRole.SYSTEM_ADMINISTRATOR ||
                user.getRole() == UserRole.MANAGEMENT) {
            return true;
        }

        // Students can only access their own tickets
        if (user.getRole() == UserRole.STUDENT) {
            return ticket.getCreatedBy().getId().equals(user.getId());
        }

        // Staff can access assigned tickets, unassigned tickets, or all tickets based on role
        if (user.getRole() == UserRole.LECTURER) {
            return ticket.getAssignedTo() != null &&
                    ticket.getAssignedTo().getId().equals(user.getId());
        }

        if (user.getRole() == UserRole.SUPPORT_STAFF) {
            return ticket.getAssignedTo() == null ||
                    ticket.getAssignedTo().getId().equals(user.getId());
        }

        return false;
    }

    private boolean canEditTicket(User user, Ticket ticket) {
        // Students can only edit their own open tickets
        if (user.getRole() == UserRole.STUDENT) {
            return ticket.getCreatedBy().getId().equals(user.getId()) &&
                    ticket.getStatus() == TicketStatus.OPEN;
        }

        // Staff can edit tickets assigned to them
        if (user.getRole() == UserRole.LECTURER ||
                user.getRole() == UserRole.SUPPORT_STAFF) {
            return ticket.getAssignedTo() != null &&
                    ticket.getAssignedTo().getId().equals(user.getId());
        }

        // Admin staff can edit any ticket
        if (user.getRole() == UserRole.ADMINISTRATIVE_STAFF) {
            return true;
        }

        // System admins and management can edit any ticket
        return user.getRole() == UserRole.SYSTEM_ADMINISTRATOR ||
                user.getRole() == UserRole.MANAGEMENT;
    }

    private boolean canUpdateStatus(User user, Ticket ticket, TicketStatus newStatus) {
        // Students can only close their own tickets, and cannot reopen them
        if (user.getRole() == UserRole.STUDENT) {
            return ticket.getCreatedBy().getId().equals(user.getId())
                    && newStatus == TicketStatus.CLOSED;
        }

        // Staff can update status of tickets assigned to them
        if (user.getRole() == UserRole.LECTURER ||
                user.getRole() == UserRole.SUPPORT_STAFF) {
            return ticket.getAssignedTo() != null &&
                    ticket.getAssignedTo().getId().equals(user.getId());
        }

        // Admin staff, system admins and management can update any ticket status
        return user.getRole() == UserRole.ADMINISTRATIVE_STAFF ||
                user.getRole() == UserRole.SYSTEM_ADMINISTRATOR ||
                user.getRole() == UserRole.MANAGEMENT;
    }

    private boolean canAssignTicket(User user) {
        // Only staff roles can assign tickets
        return user.getRole() == UserRole.SUPPORT_STAFF ||
                user.getRole() == UserRole.ADMINISTRATIVE_STAFF ||
                user.getRole() == UserRole.SYSTEM_ADMINISTRATOR;
    }

    private boolean canDeleteTicket(User user, Ticket ticket) {
        // Students can only delete their own open tickets
        if (user.getRole() == UserRole.STUDENT) {
            return ticket.getCreatedBy().getId().equals(user.getId()) &&
                    ticket.getStatus() == TicketStatus.OPEN;
        }

        // Staff can delete tickets assigned to them
        if (user.getRole() == UserRole.LECTURER ||
                user.getRole() == UserRole.SUPPORT_STAFF) {
            return ticket.getAssignedTo() != null &&
                    ticket.getAssignedTo().getId().equals(user.getId());
        }

        // Admin staff, system admins and management can delete any ticket
        return user.getRole() == UserRole.ADMINISTRATIVE_STAFF ||
                user.getRole() == UserRole.SYSTEM_ADMINISTRATOR ||
                user.getRole() == UserRole.MANAGEMENT;
    }
}