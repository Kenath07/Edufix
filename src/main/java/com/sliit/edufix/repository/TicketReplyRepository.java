package com.sliit.edufix.repository;

import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketReply;
import com.sliit.edufix.model.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface TicketReplyRepository extends JpaRepository<TicketReply, Long> {

    /**
     * Find all replies for a specific ticket
     * @param ticket the ticket to find replies for
     * @return list of replies for the ticket
     */
    List<TicketReply> findByTicket(Ticket ticket);

    /**
     * Find all replies for a specific ticket with pagination
     *
     * @param ticket   the ticket to find replies for
     * @param pageable pagination information
     * @return page of replies for the ticket
     */
    Page<TicketReply> findByTicket(Ticket ticket, Pageable pageable);

    /**
     * Find all replies by a specific user
     * @param user the user who created the replies
     * @return list of replies by the user
     */
    List<TicketReply> findByUser(User user);

    /**
     * Find all internal notes for a specific ticket
     * @param ticket the ticket to find internal notes for
     * @return list of internal notes for the ticket
     */
    List<TicketReply> findByTicketAndIsInternalNoteTrue(Ticket ticket);

    /**
     * Find all public replies for a specific ticket
     * @param ticket the ticket to find public replies for
     * @return list of public replies for the ticket
     */
    List<TicketReply> findByTicketAndIsInternalNoteFalse(Ticket ticket);

    /**
     * Find replies by ticket and user
     * @param ticket the ticket to find replies for
     * @param user the user who created the replies
     * @return list of replies matching both criteria
     */
    List<TicketReply> findByTicketAndUser(Ticket ticket, User user);

    /**
     * Find the most recent reply for a ticket
     * @param ticket the ticket to find the most recent reply for
     * @return optional containing the most recent reply if found
     */
    @Query("SELECT tr FROM TicketReply tr WHERE tr.ticket = :ticket ORDER BY tr.createdAt DESC")
    Optional<TicketReply> findTopByTicketOrderByCreatedAtDesc(@Param("ticket") Ticket ticket);

    /**
     * Find replies created within a specific time period
     * @param startDate the start date of the period
     * @param endDate the end date of the period
     * @return list of replies created within the period
     */
    List<TicketReply> findByCreatedAtBetween(LocalDateTime startDate, LocalDateTime endDate);

    /**
     * Find replies for a ticket created after a specific date
     * @param ticket the ticket to find replies for
     * @param afterDate the date after which replies were created
     * @return list of replies matching the criteria
     */
    List<TicketReply> findByTicketAndCreatedAtAfter(Ticket ticket, LocalDateTime afterDate);

    /**
     * Count replies for a specific ticket
     * @param ticket the ticket to count replies for
     * @return number of replies for the ticket
     */
    Long countByTicket(Ticket ticket);

    /**
     * Count public replies for a specific ticket
     * @param ticket the ticket to count public replies for
     * @return number of public replies for the ticket
     */
    Long countByTicketAndIsInternalNoteFalse(Ticket ticket);

    /**
     * Count internal notes for a specific ticket
     * @param ticket the ticket to count internal notes for
     * @return number of internal notes for the ticket
     */
    Long countByTicketAndIsInternalNoteTrue(Ticket ticket);

    /**
     * Count replies by a specific user
     * @param user the user to count replies for
     * @return number of replies by the user
     */
    Long countByUser(User user);

    /**
     * Find replies containing specific text in the message
     * @param searchText the text to search for
     * @return list of replies containing the search text
     */
    @Query("SELECT tr FROM TicketReply tr WHERE LOWER(tr.message) LIKE LOWER(CONCAT('%', :searchText, '%'))")
    List<TicketReply> findByMessageContainingIgnoreCase(@Param("searchText") String searchText);

    /**
     * Find replies for multiple tickets
     * @param tickets the list of tickets to find replies for
     * @return list of replies for the specified tickets
     */
    List<TicketReply> findByTicketIn(List<Ticket> tickets);

    /**
     * Find the first reply for a ticket
     * @param ticket the ticket to find the first reply for
     * @return optional containing the first reply if found
     */
    @Query("SELECT tr FROM TicketReply tr WHERE tr.ticket = :ticket ORDER BY tr.createdAt ASC")
    Optional<TicketReply> findFirstByTicketOrderByCreatedAtAsc(@Param("ticket") Ticket ticket);

    /**
     * Find replies by multiple users
     * @param users the list of users to find replies for
     * @return list of replies by the specified users
     */
    List<TicketReply> findByUserIn(List<User> users);

    /**
     * Find replies with pagination and sorting
     * @param pageable pagination and sorting information
     * @return page of replies
     */
    Page<TicketReply> findAll(Pageable pageable);

    /**
     * Check if a ticket has any replies
     * @param ticket the ticket to check
     * @return true if the ticket has replies, false otherwise
     */
    Boolean existsByTicket(Ticket ticket);

    /**
     * Check if a user has replied to a ticket
     * @param ticket the ticket to check
     * @param user the user to check
     * @return true if the user has replied to the ticket, false otherwise
     */
    Boolean existsByTicketAndUser(Ticket ticket, User user);

    /**
     * Find replies by user with pagination
     * @param user the user who created the replies
     * @param pageable pagination information
     * @return page of replies by the user
     */
    Page<TicketReply> findByUser(User user, Pageable pageable);

    /**
     * Find replies by ticket and whether they are internal notes with pagination
     * @param ticket the ticket to find replies for
     * @param isInternalNote whether to find internal notes or public replies
     * @param pageable pagination information
     * @return page of replies matching the criteria
     */
    Page<TicketReply> findByTicketAndIsInternalNote(Ticket ticket, Boolean isInternalNote, Pageable pageable);
}