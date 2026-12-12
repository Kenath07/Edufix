package com.sliit.edufix.service;

// Dashboard service: counts and numbers for each role dashboard.

import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketStatus;
import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;

import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class DashboardService {

    @Autowired
    private TicketService ticketService;

    @Autowired
    private UserService userService;

    public String populateDashboardModel(User currentUser, Model model) {
        model.addAttribute("currentUser", currentUser);

        switch (currentUser.getRole()) {
            case STUDENT:
                populateStudentDashboard(currentUser, model);
                return "dashboard/student";

            case LECTURER:
                populateLecturerDashboard(currentUser, model);
                return "dashboard/lecturer";

            case SUPPORT_STAFF:
                populateSupportDashboard(currentUser, model);
                return "dashboard/support";

            case ADMINISTRATIVE_STAFF:
                populateAdminDashboard(model);
                return "dashboard/admin";

            case SYSTEM_ADMINISTRATOR:
                populateSystemAdminDashboard(model);
                return "dashboard/system-admin";

            case MANAGEMENT:
                populateManagementDashboard(model);
                return "dashboard/management";

            default:
                return "redirect:/access-denied";
        }
    }

    public void populateStudentDashboard(User currentUser, Model model) {
        long open = ticketService.getTicketCountByStatusForUser(TicketStatus.OPEN, currentUser);
        long inProgress = ticketService.getTicketCountByStatusForUser(TicketStatus.IN_PROGRESS, currentUser);
        long resolved = ticketService.getTicketCountByStatusForUser(TicketStatus.RESOLVED, currentUser);
        long closed = ticketService.getTicketCountByStatusForUser(TicketStatus.CLOSED, currentUser);
        long urgent = ticketService.getUrgentTicketCountForUser(currentUser);

        Map<String, Long> ticketCounts = new HashMap<>();
        ticketCounts.put("total", open + inProgress + resolved + closed);
        ticketCounts.put("open", open);
        ticketCounts.put("inProgress", inProgress);
        ticketCounts.put("resolved", resolved);
        ticketCounts.put("closed", closed);
        ticketCounts.put("urgent", urgent);

        model.addAttribute("ticketCounts", ticketCounts);
        model.addAttribute("recentTickets", ticketService.getRecentTicketsByUser(currentUser, 5));
    }

    public void populateLecturerDashboard(User currentUser, Model model) {
        List<Ticket> assignedTickets = ticketService.getAssignedTickets(currentUser);
        List<Ticket> recentTickets = ticketService.getRecentAssignedTickets(currentUser, 5);
        List<Ticket> pendingTickets = assignedTickets.stream()
                .filter(t -> t.getStatus() == TicketStatus.OPEN || t.getStatus() == TicketStatus.IN_PROGRESS)
                .collect(Collectors.toList());

        model.addAttribute("assignedTickets", assignedTickets);
        model.addAttribute("recentTickets", recentTickets);
        model.addAttribute("pendingTicketsCount", ticketService.getPendingAssignedTicketCount(currentUser));
        model.addAttribute("resolvedThisWeek", ticketService.getResolvedThisWeekCount(currentUser));
        model.addAttribute("avgResponseTime", ticketService.getAverageResolutionHoursForUser(currentUser));
        model.addAttribute("upcomingDeadlines", pendingTickets);
    }

    public void populateSupportDashboard(User currentUser, Model model) {
        model.addAttribute("assignedTickets", ticketService.getAssignedTickets(currentUser));
        model.addAttribute("unassignedTickets", ticketService.getUnassignedTickets());
        model.addAttribute("ticketCounts", getSupportTicketCounts());
        model.addAttribute("avgResponseTime", ticketService.getAverageResolutionHoursForUser(currentUser));
        model.addAttribute("resolvedToday", ticketService.getResolvedTodayCount());
        model.addAttribute("highPriorityCount", ticketService.getActiveHighPriorityCount());
    }

    public void populateAdminDashboard(Model model) {
        model.addAttribute("allTickets", ticketService.getAllTickets());
        model.addAttribute("recentTickets", ticketService.getRecentTickets(10));
        model.addAttribute("ticketCounts", getAllTicketCounts());
        model.addAttribute("userCount", userService.countAllUsers());
    }

    public void populateSystemAdminDashboard(Model model) {
        List<User> allUsers = userService.getAllUsers();
        long activeUsers = userService.countActiveUsers();
        Map<String, Long> userCounts = new HashMap<>();
        userCounts.put("total", (long) allUsers.size());
        userCounts.put("active", activeUsers);
        userCounts.put("inactive", Math.max(0L, allUsers.size() - activeUsers));

        model.addAttribute("allTickets", ticketService.getAllTickets());
        model.addAttribute("ticketCounts", getAllTicketCounts());
        model.addAttribute("users", allUsers);
        model.addAttribute("userCounts", userCounts);
        model.addAttribute("roles", UserRole.values());
    }

    public void populateManagementDashboard(Model model) {
        Map<String, Long> ticketCounts = getAllTicketCounts();
        long activeTicketsCount = ticketCounts.getOrDefault("open", 0L) + ticketCounts.getOrDefault("inProgress", 0L);

        long activeStaffCount = userService.findByRoles(Arrays.asList(
                UserRole.SUPPORT_STAFF,
                UserRole.LECTURER,
                UserRole.ADMINISTRATIVE_STAFF
        )).stream().filter(u -> Boolean.TRUE.equals(u.getEnabled())).count();

        model.addAttribute("ticketCounts", ticketCounts);
        model.addAttribute("categoryStats", ticketService.getTicketCategoryPercentages());
        model.addAttribute("categoryCounts", ticketService.getTicketCountByCategory());
        model.addAttribute("resolutionStats", ticketService.getResolutionStatsMap());
        model.addAttribute("satisfactionRate", ticketService.getResolutionRatePercentage());
        model.addAttribute("activeStaffCount", activeStaffCount);
        model.addAttribute("activeTicketsCount", activeTicketsCount);
        model.addAttribute("supportPerformance", ticketService.getStaffPerformanceDetails());

        // Default date range for the PDF report: the current month so far
        model.addAttribute("reportFrom", java.time.LocalDate.now().withDayOfMonth(1).toString());
        model.addAttribute("reportTo", java.time.LocalDate.now().toString());
    }

    public Map<String, Long> getSupportTicketCounts() {
        Map<String, Long> counts = new HashMap<>();
        counts.put("open", ticketService.getTicketCountByStatus(TicketStatus.OPEN));
        counts.put("inProgress", ticketService.getTicketCountByStatus(TicketStatus.IN_PROGRESS));
        counts.put("resolved", ticketService.getTicketCountByStatus(TicketStatus.RESOLVED));
        counts.put("unassigned", (long) ticketService.getUnassignedTickets().size());
        return counts;
    }

    public Map<String, Long> getAllTicketCounts() {
        Map<String, Long> counts = new HashMap<>();
        counts.put("total", ticketService.getTotalTicketCount());
        counts.put("open", ticketService.getTicketCountByStatus(TicketStatus.OPEN));
        counts.put("inProgress", ticketService.getTicketCountByStatus(TicketStatus.IN_PROGRESS));
        counts.put("resolved", ticketService.getTicketCountByStatus(TicketStatus.RESOLVED));
        counts.put("closed", ticketService.getTicketCountByStatus(TicketStatus.CLOSED));
        return counts;
    }
}
