package com.sliit.edufix.model;

import javax.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "ticket_replies")
public class TicketReply {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ticket_id", nullable = false)
    private Ticket ticket;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String message;

    @Column(name = "is_internal_note", nullable = false)
    private Boolean isInternalNote = false;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    // Constructors
    public TicketReply() {
        this.createdAt = LocalDateTime.now();
    }

    public TicketReply(Ticket ticket, User user, String message, Boolean isInternalNote) {
        this();
        this.ticket = ticket;
        this.user = user;
        this.message = message;
        this.isInternalNote = isInternalNote;
    }

    // Getters and setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Ticket getTicket() { return ticket; }
    public void setTicket(Ticket ticket) { this.ticket = ticket; }

    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }

    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }

    public Boolean getIsInternalNote() { return isInternalNote; }
    public void setIsInternalNote(Boolean isInternalNote) { this.isInternalNote = isInternalNote; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    // Helper methods
    public String getAuthorName() {
        return user != null ? user.getFullName() : "Unknown";
    }

    public String getAuthorRole() {
        return user != null ? user.getRole().toString() : "Unknown";
    }

    public boolean isFromSupport() {
        return user != null && (
                user.getRole() == UserRole.SUPPORT_STAFF ||
                        user.getRole() == UserRole.ADMINISTRATIVE_STAFF ||
                        user.getRole() == UserRole.SYSTEM_ADMINISTRATOR
        );
    }

    @Override
    public String toString() {
        return "TicketReply{" +
                "id=" + id +
                ", ticketId=" + (ticket != null ? ticket.getId() : "null") +
                ", userId=" + (user != null ? user.getId() : "null") +
                ", message='" + message + '\'' +
                ", isInternalNote=" + isInternalNote +
                ", createdAt=" + createdAt +
                '}';
    }
}