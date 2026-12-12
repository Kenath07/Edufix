package com.sliit.edufix.repository;

import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketReply;
import com.sliit.edufix.model.User;
import org.springframework.stereotype.Repository;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class TicketReplyRepositoryCustomImpl implements TicketReplyRepositoryCustom {

    @PersistenceContext
    private EntityManager entityManager;

    @Override
    public Map<String, Object> getUserReplyStatistics(User user) {
        Map<String, Object> statistics = new HashMap<>();

        String totalRepliesQuery = "SELECT COUNT(tr) FROM TicketReply tr WHERE tr.user = :user";
        Long totalReplies = entityManager.createQuery(totalRepliesQuery, Long.class)
                .setParameter("user", user)
                .getSingleResult();
        statistics.put("totalReplies", totalReplies);

        String publicRepliesQuery = "SELECT COUNT(tr) FROM TicketReply tr WHERE tr.user = :user AND tr.isInternalNote = false";
        Long publicReplies = entityManager.createQuery(publicRepliesQuery, Long.class)
                .setParameter("user", user)
                .getSingleResult();
        statistics.put("publicReplies", publicReplies);

        String internalNotesQuery = "SELECT COUNT(tr) FROM TicketReply tr WHERE tr.user = :user AND tr.isInternalNote = true";
        Long internalNotes = entityManager.createQuery(internalNotesQuery, Long.class)
                .setParameter("user", user)
                .getSingleResult();
        statistics.put("internalNotes", internalNotes);

        return statistics;
    }

    @Override
    public Double getAverageResponseTime(LocalDateTime startDate, LocalDateTime endDate) {
        // Use native query for database-specific functions
        String query = "SELECT AVG(TIMESTAMPDIFF(MINUTE, t.created_at, tr.created_at)) " +
                "FROM tickets t JOIN ticket_replies tr ON t.id = tr.ticket_id " +
                "WHERE tr.created_at BETWEEN :startDate AND :endDate " +
                "AND tr.user_id IN (SELECT u.id FROM users u WHERE u.role IN ('SUPPORT_STAFF', 'ADMINISTRATIVE_STAFF', 'SYSTEM_ADMINISTRATOR'))";

        // Use native query instead of JPQL
        Object result = entityManager.createNativeQuery(query)
                .setParameter("startDate", startDate)
                .setParameter("endDate", endDate)
                .getSingleResult();

        return result != null ? ((Number) result).doubleValue() : 0.0;
    }

    @Override
    public List<Ticket> findTicketsWithNoRepliesWithinHours(int hours) {
        String query = "SELECT t FROM Ticket t WHERE t.status = 'OPEN' " +
                "AND t.createdAt < :threshold " +
                "AND NOT EXISTS (SELECT tr FROM TicketReply tr WHERE tr.ticket = t)";

        LocalDateTime threshold = LocalDateTime.now().minusHours(hours);

        return entityManager.createQuery(query, Ticket.class)
                .setParameter("threshold", threshold)
                .getResultList();
    }

    @Override
    public Map<Integer, Long> getBusiestResponseTimes(int days) {
        // Use native query for HOUR function
        String query = "SELECT EXTRACT(HOUR FROM tr.created_at) as hour, COUNT(tr.id) as count " +
                "FROM ticket_replies tr " +
                "WHERE tr.created_at >= :startDate " +
                "GROUP BY EXTRACT(HOUR FROM tr.created_at) " +
                "ORDER BY count DESC";

        LocalDateTime startDate = LocalDateTime.now().minusDays(days);

        // Use native query
        List<Object[]> results = entityManager.createNativeQuery(query)
                .setParameter("startDate", startDate)
                .getResultList();

        Map<Integer, Long> busiestTimes = new HashMap<>();
        for (Object[] result : results) {
            // Different databases might return different types, so we need to handle both
            Number hourNumber = (Number) result[0];
            Number countNumber = (Number) result[1];
            busiestTimes.put(hourNumber.intValue(), countNumber.longValue());
        }

        return busiestTimes;
    }

    // Alternative implementation using Java for calculating average response time
    public Double getAverageResponseTimeAlternative(LocalDateTime startDate, LocalDateTime endDate) {
        String query = "SELECT t.createdAt, tr.createdAt " +
                "FROM Ticket t JOIN t.replies tr " +
                "WHERE tr.createdAt BETWEEN :startDate AND :endDate " +
                "AND tr.user.role IN ('SUPPORT_STAFF', 'ADMINISTRATIVE_STAFF', 'SYSTEM_ADMINISTRATOR')";

        List<Object[]> results = entityManager.createQuery(query, Object[].class)
                .setParameter("startDate", startDate)
                .setParameter("endDate", endDate)
                .getResultList();

        if (results.isEmpty()) {
            return 0.0;
        }

        long totalMinutes = 0;
        for (Object[] result : results) {
            LocalDateTime ticketCreated = (LocalDateTime) result[0];
            LocalDateTime replyCreated = (LocalDateTime) result[1];
            totalMinutes += ChronoUnit.MINUTES.between(ticketCreated, replyCreated);
        }

        return (double) totalMinutes / results.size();
    }
}