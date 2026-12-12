package com.sliit.edufix.repository;

import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketCategory;
import com.sliit.edufix.model.TicketPriority;
import com.sliit.edufix.model.TicketStatus;
import com.sliit.edufix.model.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface TicketRepository extends JpaRepository<Ticket, Long> {
    List<Ticket> findByCreatedBy(User user);
    List<Ticket> findByAssignedTo(User user);
    List<Ticket> findByStatus(TicketStatus status);
    List<Ticket> findByCategory(TicketCategory category);

    // Find tickets by priority
    List<Ticket> findByPriority(TicketPriority priority);

    // Find tickets by multiple statuses
    List<Ticket> findByStatusIn(List<TicketStatus> statuses);

    // Find tickets created within a date range
    List<Ticket> findByCreatedAtBetween(LocalDateTime startDate, LocalDateTime endDate);

    // Find tickets updated within a date range
    List<Ticket> findByUpdatedAtBetween(LocalDateTime startDate, LocalDateTime endDate);

    @Query("SELECT t FROM Ticket t WHERE t.createdBy = :user ORDER BY t.createdAt DESC")
    List<Ticket> findRecentTicketsByUser(@Param("user") User user);

    @Query("SELECT t FROM Ticket t ORDER BY " +
            "CASE WHEN t.priority = 'HIGH' THEN 1 " +
            "WHEN t.priority = 'MEDIUM' THEN 2 " +
            "ELSE 3 END, t.createdAt DESC")
    List<Ticket> findAllOrderByPriority();

    @Query("SELECT COUNT(t) FROM Ticket t WHERE t.status = :status")
    Long countByStatus(@Param("status") TicketStatus status);

    // Count tickets by status and user
    Long countByStatusAndCreatedBy(TicketStatus status, User createdBy);

    // Count tickets by priority
    Long countByPriority(TicketPriority priority);

    @Query("SELECT t FROM Ticket t WHERE t.assignedTo IS NULL")
    List<Ticket> findUnassignedTickets();

    // Find tickets assigned to a specific user with a specific status
    List<Ticket> findByAssignedToAndStatus(User assignedTo, TicketStatus status);

    // Find high priority tickets
    @Query("SELECT t FROM Ticket t WHERE t.priority = 'HIGH' AND t.status != 'RESOLVED' AND t.status != 'CLOSED'")
    List<Ticket> findActiveHighPriorityTickets();

    // Fixed methods with Pageable for pagination
    Page<Ticket> findByCreatedByOrderByCreatedAtDesc(User createdBy, Pageable pageable);
    Page<Ticket> findByAssignedToOrderByUpdatedAtDesc(User assignedTo, Pageable pageable);

    // Search tickets by title or description
    @Query("SELECT t FROM Ticket t WHERE " +
            "LOWER(t.title) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(t.description) LIKE LOWER(CONCAT('%', :query, '%'))")
    List<Ticket> searchTickets(@Param("query") String query);

    // Find tickets that are overdue (created before a certain date and not closed/resolved)
    @Query("SELECT t FROM Ticket t WHERE t.createdAt < :cutoffDate AND t.status NOT IN ('RESOLVED', 'CLOSED')")
    List<Ticket> findOverdueTickets(@Param("cutoffDate") LocalDateTime cutoffDate);

    // Get statistics for dashboard
    @Query("SELECT t.status, COUNT(t) FROM Ticket t GROUP BY t.status")
    List<Object[]> getTicketStatusStatistics();

    @Query("SELECT t.priority, COUNT(t) FROM Ticket t GROUP BY t.priority")
    List<Object[]> getTicketPriorityStatistics();

    @Query("SELECT t.category, COUNT(t) FROM Ticket t GROUP BY t.category")
    List<Object[]> getTicketCategoryStatistics();

    // Fixed methods to get top N tickets using native queries
    @Query(value = "SELECT * FROM tickets WHERE created_by = :userId ORDER BY created_at DESC LIMIT :limit", nativeQuery = true)
    List<Ticket> findTopByCreatedByOrderByCreatedAtDesc(@Param("userId") Long userId, @Param("limit") int limit);

    @Query(value = "SELECT * FROM tickets WHERE assigned_to = :userId ORDER BY updated_at DESC LIMIT :limit", nativeQuery = true)
    List<Ticket> findTopByAssignedToOrderByUpdatedAtDesc(@Param("userId") Long userId, @Param("limit") int limit);

    // Additional useful methods
    @Query("SELECT t FROM Ticket t WHERE t.assignedTo = :user AND t.status = 'IN_PROGRESS'")
    List<Ticket> findInProgressTicketsByUser(@Param("user") User user);

    @Query("SELECT COUNT(t) FROM Ticket t WHERE t.assignedTo = :user AND t.status = 'OPEN'")
    Long countOpenTicketsByUser(@Param("user") User user);

    @Query("SELECT t FROM Ticket t WHERE t.status = 'OPEN' OR t.status = 'IN_PROGRESS' ORDER BY t.priority, t.createdAt")
    List<Ticket> findActiveTickets();

    @Query("SELECT t FROM Ticket t WHERE t.resolvedAt IS NOT NULL AND t.resolvedAt BETWEEN :startDate AND :endDate")
    List<Ticket> findResolvedTicketsInDateRange(@Param("startDate") LocalDateTime startDate, @Param("endDate") LocalDateTime endDate);

    // Fixed: Use native query for TIMESTAMPDIFF function
    @Query(value = "SELECT AVG(TIMESTAMPDIFF(MINUTE, created_at, updated_at)) FROM tickets WHERE updated_at IS NOT NULL", nativeQuery = true)
    Double findAverageResolutionTime();

    // Fixed: Now the User entity has a department field
    @Query("SELECT t FROM Ticket t WHERE t.createdBy.department = :departmentName")
    List<Ticket> findByDepartment(@Param("departmentName") String departmentName);

    @Query("SELECT t FROM Ticket t WHERE t.assignedTo IS NULL AND t.priority = 'HIGH'")
    List<Ticket> findUnassignedHighPriorityTickets();

    @Query("SELECT t FROM Ticket t WHERE t.updatedAt < :dateThreshold AND t.status NOT IN ('RESOLVED', 'CLOSED')")
    List<Ticket> findStaleTickets(@Param("dateThreshold") LocalDateTime dateThreshold);
}