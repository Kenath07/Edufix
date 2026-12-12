package com.sliit.edufix;

import com.sliit.edufix.config.SecurityConfig;
import com.sliit.edufix.controller.TicketController;
import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketCategory;
import com.sliit.edufix.model.TicketPriority;
import com.sliit.edufix.model.TicketStatus;
import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.service.CustomUserDetailsService;
import com.sliit.edufix.service.TicketService;
import com.sliit.edufix.service.UserService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;

import java.util.Collections;
import java.util.Optional;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.view;

@WebMvcTest(controllers = TicketController.class)
@Import(SecurityConfig.class)
public class TicketControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private TicketService ticketService;

    @MockBean
    private UserService userService;

    @MockBean
    private CustomUserDetailsService customUserDetailsService;

    @MockBean
    private com.sliit.edufix.repository.AttachmentRepository attachmentRepository;

    @MockBean
    private com.sliit.edufix.repository.ResponseTemplateRepository responseTemplateRepository;

    @MockBean
    private com.sliit.edufix.service.FileStorageService fileStorageService;

    private User makeUser(Long id, String username, UserRole role) {
        User user = new User(username, "encoded", username + "@university.edu", "Test", "User", role, "IT");
        user.setId(id);
        user.setEnabled(true);
        return user;
    }

    @Test
    @WithMockUser(username = "student1", authorities = "STUDENT")
    void validReplySavesAndRedirects() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        Ticket ticket = makeTicket(20L, student, null);

        when(userService.findByUsername("student1")).thenReturn(student);
        when(ticketService.getTicketById(20L)).thenReturn(ticket);

        mockMvc.perform(post("/tickets/20/reply")
                        .with(csrf())
                        .param("note", "This is my reply"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets/20"));

        verify(ticketService).addResponseToTicket(20L, student, "This is my reply", false);
    }

    @Test
    @WithMockUser(username = "student1", authorities = "STUDENT")
    void emptyReplyDoesNotSave() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        Ticket ticket = makeTicket(21L, student, null);

        when(userService.findByUsername("student1")).thenReturn(student);
        when(ticketService.getTicketById(21L)).thenReturn(ticket);

        mockMvc.perform(post("/tickets/21/reply")
                        .with(csrf())
                        .param("note", "   "))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets/21"));

        verify(ticketService, never()).addResponseToTicket(anyLong(), any(), anyString(), anyBoolean());
    }

    @Test
    @WithMockUser(username = "student1", authorities = "STUDENT")
    void studentCannotCreateInternalNote() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        Ticket ticket = makeTicket(22L, student, null);

        when(userService.findByUsername("student1")).thenReturn(student);
        when(ticketService.getTicketById(22L)).thenReturn(ticket);

        mockMvc.perform(post("/tickets/22/reply")
                        .with(csrf())
                        .param("note", "Trying an internal note")
                        .param("internal", "true"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets/22"));

        verify(ticketService).addResponseToTicket(eq(22L), eq(student), eq("Trying an internal note"), eq(false));
    }

    @Test
    @WithMockUser(username = "support1", authorities = "SUPPORT_STAFF")
    void assignedSupportUserCanUpdateStatus() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        Ticket ticket = makeTicket(30L, student, support);

        when(userService.findByUsername("support1")).thenReturn(support);
        when(ticketService.getTicketById(30L)).thenReturn(ticket);

        mockMvc.perform(post("/tickets/30/update-status")
                        .with(csrf())
                        .param("status", "RESOLVED"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets/30?statusUpdated"));

        verify(ticketService).updateTicketStatus(30L, TicketStatus.RESOLVED);
    }

    @Test
    @WithMockUser(username = "support1", authorities = "SUPPORT_STAFF")
    void supportUserCannotUpdateStatusOfTicketAssignedToSomeoneElse() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User lecturer = makeUser(2L, "lecturer1", UserRole.LECTURER);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        Ticket ticket = makeTicket(31L, student, lecturer);

        when(userService.findByUsername("support1")).thenReturn(support);
        when(ticketService.getTicketById(31L)).thenReturn(ticket);

        mockMvc.perform(post("/tickets/31/update-status")
                        .with(csrf())
                        .param("status", "CLOSED"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets/31?accessDenied"));

        verify(ticketService, never()).updateTicketStatus(anyLong(), any());
    }

    @Test
    @WithMockUser(username = "support1", authorities = "SUPPORT_STAFF")
    void supportUserCanAssignTicket() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        Ticket ticket = makeTicket(32L, student, null);

        when(userService.findByUsername("support1")).thenReturn(support);
        when(ticketService.getTicketById(32L)).thenReturn(ticket);
        when(userService.findById(3L)).thenReturn(support);

        mockMvc.perform(post("/tickets/32/assign")
                        .with(csrf())
                        .param("assigneeId", "3"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets/32"));

        verify(ticketService).assignTicket(32L, support);
    }

    @Test
    @WithMockUser(username = "lecturer1", authorities = "LECTURER")
    void lecturerCannotAssignTicket() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User lecturer = makeUser(2L, "lecturer1", UserRole.LECTURER);
        Ticket ticket = makeTicket(33L, student, null);

        when(userService.findByUsername("lecturer1")).thenReturn(lecturer);
        when(ticketService.getTicketById(33L)).thenReturn(ticket);

        mockMvc.perform(post("/tickets/33/assign")
                        .with(csrf())
                        .param("assigneeId", "2"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets/33?accessDenied"));

        verify(ticketService, never()).assignTicket(anyLong(), any());
    }

    @Test
    @WithMockUser(username = "admin1", authorities = "ADMINISTRATIVE_STAFF")
    void adminCanDeleteAnyTicket() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        User admin = makeUser(4L, "admin1", UserRole.ADMINISTRATIVE_STAFF);
        Ticket ticket = makeTicket(34L, student, support);

        when(userService.findByUsername("admin1")).thenReturn(admin);
        when(ticketService.getTicketById(34L)).thenReturn(ticket);

        mockMvc.perform(post("/tickets/34/delete").with(csrf()))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets?deleted"));

        verify(ticketService).deleteTicket(34L);
    }

    @Test
    @WithMockUser(username = "student1", authorities = "STUDENT")
    void studentCannotDeleteNonOpenTicket() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        Ticket ticket = makeTicket(35L, student, null);
        ticket.setStatus(TicketStatus.RESOLVED);

        when(userService.findByUsername("student1")).thenReturn(student);
        when(ticketService.getTicketById(35L)).thenReturn(ticket);

        mockMvc.perform(post("/tickets/35/delete").with(csrf()))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets/35?accessDenied"));

        verify(ticketService, never()).deleteTicket(anyLong());
    }

    @Test
    @WithMockUser(username = "support1", authorities = "SUPPORT_STAFF")
    void supportUserCannotDeleteTicketAssignedToSomeoneElse() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User lecturer = makeUser(2L, "lecturer1", UserRole.LECTURER);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        Ticket ticket = makeTicket(36L, student, lecturer);

        when(userService.findByUsername("support1")).thenReturn(support);
        when(ticketService.getTicketById(36L)).thenReturn(ticket);

        mockMvc.perform(post("/tickets/36/delete").with(csrf()))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets/36?accessDenied"));

        verify(ticketService, never()).deleteTicket(anyLong());
    }

    private Ticket makeTicket(Long id, User creator, User assignee) {
        Ticket ticket = new Ticket("Sample Ticket " + id, "Description", TicketCategory.TECHNICAL, creator);
        ticket.setId(id);
        ticket.setAssignedTo(assignee);
        ticket.setStatus(TicketStatus.IN_PROGRESS);
        ticket.setPriority(TicketPriority.MEDIUM);
        return ticket;
    }

    @BeforeEach
    void setupDefaults() {
        when(userService.findByRole(UserRole.SUPPORT_STAFF)).thenReturn(Collections.emptyList());
    }

    @Test
    @WithMockUser(username = "admin1", authorities = "ADMINISTRATIVE_STAFF")
    void adminCanViewTicketAssignedToSomeoneElse() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        User admin = makeUser(4L, "admin1", UserRole.ADMINISTRATIVE_STAFF);
        Ticket ticket = makeTicket(10L, student, support);

        when(userService.findByUsername("admin1")).thenReturn(admin);
        when(ticketService.getTicketById(10L)).thenReturn(ticket);

        mockMvc.perform(get("/tickets/10"))
                .andExpect(status().isOk())
                .andExpect(view().name("tickets/view"))
                .andExpect(model().attributeExists("ticket", "currentUser"));
    }

    @Test
    @WithMockUser(username = "management1", authorities = "MANAGEMENT")
    void managementCanViewTicketAssignedToSomeoneElse() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        User management = makeUser(6L, "management1", UserRole.MANAGEMENT);
        Ticket ticket = makeTicket(11L, student, support);

        when(userService.findByUsername("management1")).thenReturn(management);
        when(ticketService.getTicketById(11L)).thenReturn(ticket);

        mockMvc.perform(get("/tickets/11"))
                .andExpect(status().isOk())
                .andExpect(view().name("tickets/view"))
                .andExpect(model().attributeExists("ticket", "currentUser"));
    }

    @Test
    @WithMockUser(username = "sysadmin1", authorities = "SYSTEM_ADMINISTRATOR")
    void systemAdminCanViewTicketAssignedToSomeoneElse() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        User sysadmin = makeUser(5L, "sysadmin1", UserRole.SYSTEM_ADMINISTRATOR);
        Ticket ticket = makeTicket(16L, student, support);

        when(userService.findByUsername("sysadmin1")).thenReturn(sysadmin);
        when(ticketService.getTicketById(16L)).thenReturn(ticket);

        mockMvc.perform(get("/tickets/16"))
                .andExpect(status().isOk())
                .andExpect(view().name("tickets/view"))
                .andExpect(model().attributeExists("ticket", "currentUser"));
    }

    @Test
    @WithMockUser(username = "student1", authorities = "STUDENT")
    void studentCannotViewSomeoneElsesTicket() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User otherStudent = makeUser(7L, "student2", UserRole.STUDENT);
        Ticket ticket = makeTicket(12L, otherStudent, null);

        when(userService.findByUsername("student1")).thenReturn(student);
        when(ticketService.getTicketById(12L)).thenReturn(ticket);

        mockMvc.perform(get("/tickets/12"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets?accessDenied"));
    }

    @Test
    @WithMockUser(username = "student1", authorities = "STUDENT")
    void unknownTicketIdRedirectsToNotFound() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);

        when(userService.findByUsername("student1")).thenReturn(student);
        when(ticketService.getTicketById(99L)).thenReturn(null);

        mockMvc.perform(get("/tickets/99"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets?notFound"));
    }

    @Test
    @WithMockUser(username = "lecturer1", authorities = "LECTURER")
    void lecturerCannotViewTicketAssignedToSomeoneElse() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        User lecturer = makeUser(2L, "lecturer1", UserRole.LECTURER);
        Ticket ticket = makeTicket(14L, student, support);

        when(userService.findByUsername("lecturer1")).thenReturn(lecturer);
        when(ticketService.getTicketById(14L)).thenReturn(ticket);

        mockMvc.perform(get("/tickets/14"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets?accessDenied"));
    }

    @Test
    @WithMockUser(username = "support1", authorities = "SUPPORT_STAFF")
    void supportUserCannotViewTicketAssignedToSomeoneElse() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User lecturer = makeUser(2L, "lecturer1", UserRole.LECTURER);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        Ticket ticket = makeTicket(15L, student, lecturer);

        when(userService.findByUsername("support1")).thenReturn(support);
        when(ticketService.getTicketById(15L)).thenReturn(ticket);

        mockMvc.perform(get("/tickets/15"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrl("/tickets?accessDenied"));
    }

    @Test
    @WithMockUser(username = "support1", authorities = "SUPPORT_STAFF")
    void supportUserCanViewUnassignedTicket() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        Ticket ticket = makeTicket(13L, student, null);

        when(userService.findByUsername("support1")).thenReturn(support);
        when(ticketService.getTicketById(13L)).thenReturn(ticket);

        mockMvc.perform(get("/tickets/13"))
                .andExpect(status().isOk())
                .andExpect(view().name("tickets/view"))
                .andExpect(model().attributeExists("ticket", "currentUser"));
    }
}
