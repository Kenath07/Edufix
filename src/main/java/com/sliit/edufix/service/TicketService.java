package com.sliit.edufix.service;

// Ticket service: create, assign, reply and close tickets.

import com.sliit.edufix.model.Attachment;
import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketPriority;
import com.sliit.edufix.model.TicketReply;
import com.sliit.edufix.model.TicketStatus;
import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.repository.TicketReplyRepository;
import com.sliit.edufix.repository.TicketRepository;
import com.sliit.edufix.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class TicketService {

    @Autowired
    private TicketRepository ticketRepository;

    @Autowired
    private TicketReplyRepository ticketReplyRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private EmailService emailService;

    @Autowired
    private FileStorageService fileStorageService;

    // ---------------- Basic CRUD ----------------

    public List<Ticket> getAllTickets() {
        return ticketRepository.findAllOrderByPriority();
    }

    public List<Ticket> getTicketsByUser(User user) {
        return ticketRepository.findByCreatedBy(user);
    }

    public List<Ticket> getAssignedTickets(User user) {
        return ticketRepository.findByAssignedTo(user);
    }

    public List<Ticket> getTicketsByStatus(TicketStatus status) {
        return ticketRepository.findByStatus(status);
    }

    public List<Ticket> getUnassignedTickets() {
        return ticketRepository.findUnassignedTickets();
    }

    public Ticket getTicketById(Long id) {
        return ticketRepository.findById(id).orElse(null);
    }

    public Ticket createTicket(Ticket ticket) {
        ticket.setCreatedAt(LocalDateTime.now());
        ticket.setUpdatedAt(LocalDateTime.now());
        Ticket savedTicket = ticketRepository.save(ticket);

        // Send notification email
        emailService.sendTicketCreatedNotification(savedTicket);

        return savedTicket;
    }

    public Ticket updateTicket(Ticket ticket) {
        ticket.setUpdatedAt(LocalDateTime.now());
        return ticketRepository.save(ticket);
    }

    @Transactional
    public void deleteTicket(Long id) {
        Ticket ticket = ticketRepository.findById(id).orElse(null);
        if (ticket == null) {
            return;
        }

        // Remove the stored files before the database rows go away
        for (Attachment attachment : ticket.getAttachments()) {
            if (attachment.getFilePath() == null) {
                continue;
            }
            try {
                String storedName = java.nio.file.Paths.get(attachment.getFilePath()).getFileName().toString();
                fileStorageService.deleteFile(storedName);
            } catch (RuntimeException ignored) {
                // A missing file must not stop the ticket delete
            }
        }

        ticketRepository.delete(ticket);
    }

    // ---------------- Business Logic ----------------

    public long getTicketCountByStatus(TicketStatus status) {
        return ticketRepository.countByStatus(status);
    }

    public Ticket updateTicketStatus(Long ticketId, TicketStatus status) {
        Ticket ticket = getTicketById(ticketId);
        if (ticket != null) {
            TicketStatus oldStatus = ticket.getStatus();
            ticket.setStatus(status);
            ticket.setUpdatedAt(LocalDateTime.now());
            Ticket saved = updateTicket(ticket);

            if (oldStatus != status) {
                emailService.sendTicketStatusNotification(saved, oldStatus.name(), status.name());
            }

            return saved;
        }
        return null;
    }

    public Ticket assignTicket(Long ticketId, User assignee) {
        Ticket ticket = getTicketById(ticketId);
        if (ticket != null) {
            ticket.setAssignedTo(assignee);
            ticket.setStatus(TicketStatus.IN_PROGRESS);
            ticket.setUpdatedAt(LocalDateTime.now());

            // Send assignment notification
            emailService.sendTicketAssignmentNotification(ticket, assignee);

            return updateTicket(ticket);
        }
        return null;
    }

    // ---------------- Extended Features ----------------

    public void addResponseToTicket(Long ticketId, User currentUser, String note, boolean internal) {
        Ticket ticket = getTicketById(ticketId);
        if (ticket != null) {
            // Save the reply on the ticket conversation that the ticket page reads
            TicketReply reply = new TicketReply(ticket, currentUser, note, internal);
            ticketReplyRepository.save(reply);

            ticket.setUpdatedAt(LocalDateTime.now());
            updateTicket(ticket);

            if (!internal) {
                emailService.sendTicketResponseNotification(ticket, currentUser, note);
            }
        }
    }

    public Long getTicketCountByStatusForUser(TicketStatus status, User currentUser) {
        return ticketRepository.countByStatusAndCreatedBy(status, currentUser);
    }

    public Long getUrgentTicketCountForUser(User currentUser) {
        return ticketRepository.findByCreatedBy(currentUser).stream()
                .filter(t -> t.getPriority() == TicketPriority.HIGH
                        && t.getStatus() != TicketStatus.RESOLVED
                        && t.getStatus() != TicketStatus.CLOSED)
                .count();
    }

    public List<Ticket> getRecentTicketsByUser(User currentUser, int limit) {
        return ticketRepository.findByCreatedByOrderByCreatedAtDesc(currentUser, PageRequest.of(0, limit)).getContent();
    }

    public List<Ticket> getRecentAssignedTickets(User currentUser, int limit) {
        return ticketRepository.findByAssignedToOrderByUpdatedAtDesc(currentUser, PageRequest.of(0, limit)).getContent();
    }

    public List<Ticket> getRecentTickets(int limit) {
        return ticketRepository.findAllOrderByPriority().stream()
                .sorted(Comparator.comparing(Ticket::getCreatedAt, Comparator.nullsLast(Comparator.reverseOrder())))
                .limit(limit)
                .collect(Collectors.toList());
    }

    public long getPendingAssignedTicketCount(User assignee) {
        return ticketRepository.findByAssignedTo(assignee).stream()
                .filter(t -> t.getStatus() == TicketStatus.OPEN || t.getStatus() == TicketStatus.IN_PROGRESS)
                .count();
    }

    public long getResolvedThisWeekCount(User assignee) {
        LocalDateTime weekAgo = LocalDateTime.now().minusDays(7);
        return ticketRepository.findByAssignedTo(assignee).stream()
                .filter(t -> (t.getStatus() == TicketStatus.RESOLVED || t.getStatus() == TicketStatus.CLOSED)
                        && ((t.getResolvedAt() != null && t.getResolvedAt().isAfter(weekAgo))
                        || (t.getUpdatedAt() != null && t.getUpdatedAt().isAfter(weekAgo))))
                .count();
    }

    public long getResolvedTodayCount() {
        LocalDate today = LocalDate.now();
        return ticketRepository.findAll().stream()
                .filter(t -> (t.getStatus() == TicketStatus.RESOLVED || t.getStatus() == TicketStatus.CLOSED)
                        && ((t.getResolvedAt() != null && t.getResolvedAt().toLocalDate().equals(today))
                        || (t.getUpdatedAt() != null && t.getUpdatedAt().toLocalDate().equals(today))))
                .count();
    }

    public long getActiveHighPriorityCount() {
        return ticketRepository.findActiveHighPriorityTickets().size();
    }

    public Double getAverageResolutionHoursForUser(User assignee) {
        List<Ticket> resolved = ticketRepository.findByAssignedTo(assignee).stream()
                .filter(t -> t.getResolvedAt() != null && t.getCreatedAt() != null)
                .collect(Collectors.toList());
        if (resolved.isEmpty()) {
            return 0.0;
        }
        double avgMinutes = resolved.stream()
                .mapToLong(t -> Math.max(0, Duration.between(t.getCreatedAt(), t.getResolvedAt()).toMinutes()))
                .average()
                .orElse(0.0);
        return Math.round((avgMinutes / 60.0) * 10.0) / 10.0;
    }

    public Map<String, Long> getTicketCountByCategory() {
        return ticketRepository.findAll().stream()
                .collect(Collectors.groupingBy(
                        t -> t.getCategory().getName(),
                        LinkedHashMap::new,
                        Collectors.counting()
                ));
    }

    public Map<String, Long> getTicketCategoryPercentages() {
        List<Ticket> all = ticketRepository.findAll();
        long total = all.size();
        Map<String, Long> counts = getTicketCountByCategory();
        Map<String, Long> percentages = new LinkedHashMap<>();
        for (Map.Entry<String, Long> entry : counts.entrySet()) {
            long pct = total > 0 ? Math.round((entry.getValue() * 100.0) / total) : 0L;
            percentages.put(entry.getKey(), pct);
        }
        return percentages;
    }

    public Double getAverageResolutionTime() {
        List<Ticket> resolvedTickets = ticketRepository.findAll().stream()
                .filter(t -> (t.getStatus() == TicketStatus.RESOLVED || t.getStatus() == TicketStatus.CLOSED)
                        && t.getResolvedAt() != null && t.getCreatedAt() != null)
                .collect(Collectors.toList());

        return resolvedTickets.stream()
                .mapToLong(t -> Math.max(0, Duration.between(t.getCreatedAt(), t.getResolvedAt()).toMinutes()))
                .average()
                .orElse(0.0);
    }

    public Map<String, Object> getResolutionStatsMap() {
        double avgMinutes = getAverageResolutionTime();
        double avgHours = Math.round((avgMinutes / 60.0) * 10.0) / 10.0;
        Map<String, Object> stats = new HashMap<>();
        stats.put("avgMinutes", Math.round(avgMinutes * 10.0) / 10.0);
        stats.put("avgHours", avgHours);
        return stats;
    }

    public long getResolutionRatePercentage() {
        long total = ticketRepository.count();
        if (total == 0) {
            return 0L;
        }
        long resolvedOrClosed = ticketRepository.countByStatus(TicketStatus.RESOLVED)
                + ticketRepository.countByStatus(TicketStatus.CLOSED);
        return Math.round((resolvedOrClosed * 100.0) / total);
    }

    public List<Map<String, Object>> getStaffPerformanceDetails() {
        List<User> staffMembers = userRepository.findByRoleIn(Arrays.asList(
                UserRole.SUPPORT_STAFF,
                UserRole.LECTURER,
                UserRole.ADMINISTRATIVE_STAFF
        ));

        List<Map<String, Object>> performanceList = new ArrayList<>();
        for (User staff : staffMembers) {
            List<Ticket> assigned = ticketRepository.findByAssignedTo(staff);
            long assignedCount = assigned.size();
            long resolvedCount = assigned.stream()
                    .filter(t -> t.getStatus() == TicketStatus.RESOLVED || t.getStatus() == TicketStatus.CLOSED)
                    .count();
            double avgHours = getAverageResolutionHoursForUser(staff);
            long rate = assignedCount > 0 ? Math.round((resolvedCount * 100.0) / assignedCount) : 0L;

            Map<String, Object> row = new HashMap<>();
            row.put("firstName", staff.getFirstName());
            row.put("lastName", staff.getLastName());
            row.put("role", staff.getRole().name());
            row.put("assignedTickets", assignedCount);
            row.put("resolvedTickets", resolvedCount);
            row.put("avgResolutionTime", avgHours);
            row.put("satisfactionRate", rate);
            performanceList.add(row);
        }
        return performanceList;
    }

    public Long getTotalTicketCount() {
        return ticketRepository.count();
    }

    // ---------------- Analytics from real ticket data ----------------

    private static final DateTimeFormatter MONTH_FORMAT =
            DateTimeFormatter.ofPattern("MMM yyyy", Locale.ENGLISH);

    private Map<String, Long> emptyMonthBuckets() {
        Map<String, Long> buckets = new LinkedHashMap<>();
        YearMonth now = YearMonth.now();
        for (int i = 5; i >= 0; i--) {
            buckets.put(now.minusMonths(i).format(MONTH_FORMAT), 0L);
        }
        return buckets;
    }

    public Map<String, Long> getMonthlyTicketCount() {
        Map<String, Long> counts = emptyMonthBuckets();
        for (Ticket ticket : ticketRepository.findAll()) {
            if (ticket.getCreatedAt() == null) {
                continue;
            }
            String key = YearMonth.from(ticket.getCreatedAt()).format(MONTH_FORMAT);
            if (counts.containsKey(key)) {
                counts.put(key, counts.get(key) + 1);
            }
        }
        return counts;
    }

    public Map<String, Long> getSupportStaffPerformance() {
        Map<String, Long> performance = new LinkedHashMap<>();
        List<User> staffMembers = userRepository.findByRoleIn(Arrays.asList(
                UserRole.SUPPORT_STAFF,
                UserRole.LECTURER
        ));
        for (User staff : staffMembers) {
            long resolved = ticketRepository.findByAssignedTo(staff).stream()
                    .filter(t -> t.getStatus() == TicketStatus.RESOLVED || t.getStatus() == TicketStatus.CLOSED)
                    .count();
            performance.put(staff.getFullName(), resolved);
        }
        return performance;
    }

    public List<Map<String, Object>> getTicketTrends() {
        List<Map<String, Object>> rows = new ArrayList<>();
        getMonthlyTicketCount().forEach((month, count) ->
                rows.add(Map.of("month", month, "tickets", count)));
        return rows;
    }

    public List<Map<String, Object>> getCategoryTrends() {
        List<Map<String, Object>> rows = new ArrayList<>();
        getTicketCountByCategory().forEach((category, count) ->
                rows.add(Map.of("category", category, "tickets", count)));
        return rows;
    }

    public List<Map<String, Object>> getResolutionTrends() {
        Map<String, List<Long>> minutesByMonth = new LinkedHashMap<>();
        for (String month : emptyMonthBuckets().keySet()) {
            minutesByMonth.put(month, new ArrayList<>());
        }

        for (Ticket ticket : ticketRepository.findAll()) {
            if (ticket.getResolvedAt() == null || ticket.getCreatedAt() == null) {
                continue;
            }
            String key = YearMonth.from(ticket.getResolvedAt()).format(MONTH_FORMAT);
            if (minutesByMonth.containsKey(key)) {
                minutesByMonth.get(key).add(
                        Math.max(0, Duration.between(ticket.getCreatedAt(), ticket.getResolvedAt()).toMinutes()));
            }
        }

        List<Map<String, Object>> rows = new ArrayList<>();
        minutesByMonth.forEach((month, minutes) -> {
            long average = minutes.isEmpty() ? 0L
                    : Math.round(minutes.stream().mapToLong(Long::longValue).average().orElse(0));
            rows.add(Map.of("month", month, "avgResolutionMinutes", average));
        });
        return rows;
    }

    public void closeTicket(Long id) {
        updateTicketStatus(id, TicketStatus.CLOSED);
    }
}
