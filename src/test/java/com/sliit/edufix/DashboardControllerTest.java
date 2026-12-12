package com.sliit.edufix;

import com.sliit.edufix.config.SecurityConfig;
import com.sliit.edufix.controller.*;
import com.sliit.edufix.model.*;
import com.sliit.edufix.repository.AppSettingRepository;
import com.sliit.edufix.repository.TicketReplyRepository;
import com.sliit.edufix.repository.TicketRepository;
import com.sliit.edufix.repository.UserRepository;
import com.sliit.edufix.service.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;

import java.time.LocalDateTime;
import java.util.Collections;
import java.util.List;
import java.util.Optional;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(controllers = {
        DashboardController.class,
        StudentController.class,
        LecturerController.class,
        SupportStaffController.class,
        AdminController.class,
        SystemAdminController.class,
        ManagementController.class
})
@Import({SecurityConfig.class, DashboardService.class, TicketService.class, UserService.class,
        com.sliit.edufix.service.PdfReportService.class})
public class DashboardControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockBean
    private UserRepository userRepository;

    @MockBean
    private TicketRepository ticketRepository;

    @MockBean
    private TicketReplyRepository ticketReplyRepository;

    @MockBean
    private EmailService emailService;

    @MockBean
    private com.sliit.edufix.service.FileStorageService fileStorageService;

    @MockBean
    private com.sliit.edufix.repository.ResponseTemplateRepository responseTemplateRepository;

    @MockBean
    private CustomUserDetailsService customUserDetailsService;

    @MockBean
    private AppSettingRepository appSettingRepository;

    @MockBean
    private AppSettingsService appSettingsService;

    @MockBean
    private VideoHealthService videoHealthService;

    private User makeUser(Long id, String username, UserRole role) {
        User user = new User(username, "encoded", username + "@university.edu", "Test", "User", role, "IT");
        user.setId(id);
        user.setEnabled(true);
        return user;
    }

    private Ticket makeTicket(Long id, User creator, User assignee, TicketStatus status, TicketPriority priority) {
        Ticket ticket = new Ticket("Sample Ticket " + id, "Description", TicketCategory.TECHNICAL, creator);
        ticket.setId(id);
        ticket.setAssignedTo(assignee);
        ticket.setStatus(status);
        ticket.setPriority(priority);
        ticket.setCreatedAt(LocalDateTime.now().minusHours(5));
        ticket.setUpdatedAt(LocalDateTime.now().minusHours(1));
        if (status == TicketStatus.RESOLVED || status == TicketStatus.CLOSED) {
            ticket.setResolvedAt(LocalDateTime.now().minusHours(1));
        }
        return ticket;
    }

    @BeforeEach
    void setupDefaults() {
        when(ticketRepository.count()).thenReturn(3L);
        when(ticketRepository.countByStatus(any())).thenReturn(1L);
        when(ticketRepository.findAll()).thenReturn(Collections.emptyList());
        when(ticketRepository.findAllOrderByPriority()).thenReturn(Collections.emptyList());
        when(ticketRepository.findUnassignedTickets()).thenReturn(Collections.emptyList());
        when(ticketRepository.findActiveHighPriorityTickets()).thenReturn(Collections.emptyList());
        when(userRepository.findAll()).thenReturn(Collections.emptyList());
        when(userRepository.count()).thenReturn(6L);
        when(userRepository.countActiveUsers()).thenReturn(6L);
        when(userRepository.findByRoleIn(any())).thenReturn(Collections.emptyList());
        when(appSettingsService.hasGroqApiKey()).thenReturn(true);
        when(appSettingsService.getMaskedGroqApiKey()).thenReturn("gsk_••••••••••••last");
        when(appSettingsService.isApiKeySavedInDatabase()).thenReturn(false);
        when(appSettingRepository.findBySettingKey(any())).thenReturn(Optional.empty());
    }

    @Test
    void unauthenticatedDashboardRedirectsToLogin() throws Exception {
        mockMvc.perform(get("/dashboard"))
                .andExpect(status().is3xxRedirection())
                .andExpect(redirectedUrlPattern("**/login"));
    }

    @Test
    @WithMockUser(username = "student1", authorities = "STUDENT")
    void studentDashboardRoutesCorrectly() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        Ticket t1 = makeTicket(10L, student, null, TicketStatus.OPEN, TicketPriority.HIGH);

        when(userRepository.findByUsername("student1")).thenReturn(Optional.of(student));
        when(ticketRepository.countByStatusAndCreatedBy(eq(TicketStatus.OPEN), eq(student))).thenReturn(1L);
        when(ticketRepository.countByStatusAndCreatedBy(eq(TicketStatus.IN_PROGRESS), eq(student))).thenReturn(0L);
        when(ticketRepository.countByStatusAndCreatedBy(eq(TicketStatus.RESOLVED), eq(student))).thenReturn(0L);
        when(ticketRepository.countByStatusAndCreatedBy(eq(TicketStatus.CLOSED), eq(student))).thenReturn(0L);
        when(ticketRepository.findByCreatedBy(student)).thenReturn(List.of(t1));
        when(ticketRepository.findByCreatedByOrderByCreatedAtDesc(eq(student), any(Pageable.class)))
                .thenReturn(new PageImpl<>(List.of(t1)));

        mockMvc.perform(get("/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/student"))
                .andExpect(model().attributeExists("currentUser", "ticketCounts", "recentTickets"));

        mockMvc.perform(get("/student/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/student"));
    }

    @Test
    @WithMockUser(username = "lecturer1", authorities = "LECTURER")
    void lecturerDashboardRoutesCorrectly() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User lecturer = makeUser(2L, "lecturer1", UserRole.LECTURER);
        Ticket t1 = makeTicket(11L, student, lecturer, TicketStatus.IN_PROGRESS, TicketPriority.MEDIUM);

        when(userRepository.findByUsername("lecturer1")).thenReturn(Optional.of(lecturer));
        when(ticketRepository.findByAssignedTo(lecturer)).thenReturn(List.of(t1));
        when(ticketRepository.findByAssignedToOrderByUpdatedAtDesc(eq(lecturer), any(Pageable.class)))
                .thenReturn(new PageImpl<>(List.of(t1)));

        mockMvc.perform(get("/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/lecturer"))
                .andExpect(model().attributeExists("currentUser", "assignedTickets", "recentTickets",
                        "pendingTicketsCount", "resolvedThisWeek", "avgResponseTime"));

        mockMvc.perform(get("/lecturer/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/lecturer"));
    }

    @Test
    @WithMockUser(username = "support1", authorities = "SUPPORT_STAFF")
    void supportDashboardRoutesCorrectly() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        Ticket assigned = makeTicket(12L, student, support, TicketStatus.IN_PROGRESS, TicketPriority.HIGH);
        Ticket unassigned = makeTicket(13L, student, null, TicketStatus.OPEN, TicketPriority.MEDIUM);

        when(userRepository.findByUsername("support1")).thenReturn(Optional.of(support));
        when(ticketRepository.findByAssignedTo(support)).thenReturn(List.of(assigned));
        when(ticketRepository.findUnassignedTickets()).thenReturn(List.of(unassigned));

        mockMvc.perform(get("/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/support"))
                .andExpect(model().attributeExists("currentUser", "assignedTickets", "unassignedTickets",
                        "ticketCounts", "avgResponseTime", "resolvedToday", "highPriorityCount"));

        mockMvc.perform(get("/support/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/support"));
    }

    @Test
    @WithMockUser(username = "admin1", authorities = "ADMINISTRATIVE_STAFF")
    void adminDashboardRoutesCorrectly() throws Exception {
        User admin = makeUser(4L, "admin1", UserRole.ADMINISTRATIVE_STAFF);
        when(userRepository.findByUsername("admin1")).thenReturn(Optional.of(admin));

        mockMvc.perform(get("/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/admin"))
                .andExpect(model().attributeExists("currentUser", "allTickets", "recentTickets", "ticketCounts", "userCount", "aiApiKeySet", "aiApiKeyMasked"));

        mockMvc.perform(get("/admin/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/admin"));
    }

    @Test
    @WithMockUser(username = "sysadmin1", authorities = "SYSTEM_ADMINISTRATOR")
    void systemAdminDashboardRoutesCorrectly() throws Exception {
        User sysadmin = makeUser(5L, "sysadmin1", UserRole.SYSTEM_ADMINISTRATOR);
        when(userRepository.findByUsername("sysadmin1")).thenReturn(Optional.of(sysadmin));
        when(userRepository.findAll()).thenReturn(List.of(sysadmin));

        mockMvc.perform(get("/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/system-admin"))
                .andExpect(model().attributeExists("currentUser", "allTickets", "ticketCounts", "users", "userCounts"));

        mockMvc.perform(get("/system-admin/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/system-admin"));
    }

    @Test
    @WithMockUser(username = "management1", authorities = "MANAGEMENT")
    void managementDashboardRoutesCorrectly() throws Exception {
        User student = makeUser(1L, "student1", UserRole.STUDENT);
        User support = makeUser(3L, "support1", UserRole.SUPPORT_STAFF);
        User management = makeUser(6L, "management1", UserRole.MANAGEMENT);
        Ticket resolved = makeTicket(14L, student, support, TicketStatus.RESOLVED, TicketPriority.MEDIUM);

        when(userRepository.findByUsername("management1")).thenReturn(Optional.of(management));
        when(ticketRepository.findAll()).thenReturn(List.of(resolved));
        when(userRepository.findByRoleIn(any())).thenReturn(List.of(support));
        when(ticketRepository.findByAssignedTo(support)).thenReturn(List.of(resolved));

        mockMvc.perform(get("/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/management"))
                .andExpect(model().attributeExists("currentUser", "ticketCounts", "categoryStats",
                        "categoryCounts", "resolutionStats", "satisfactionRate", "activeStaffCount",
                        "activeTicketsCount", "supportPerformance"));

        mockMvc.perform(get("/management/dashboard"))
                .andExpect(status().isOk())
                .andExpect(view().name("dashboard/management"));
    }

    @Test
    @WithMockUser(username = "student1", authorities = "STUDENT")
    void studentCannotAccessAdminOrSystemAdminDashboard() throws Exception {
        mockMvc.perform(get("/admin/dashboard"))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/system-admin/dashboard"))
                .andExpect(status().isForbidden());
    }
}
