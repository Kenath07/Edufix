package com.sliit.edufix.model;

// Support ticket: title, category, priority, status and conversation.

import javax.persistence.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "tickets")
public class Ticket {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String description;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TicketStatus status = TicketStatus.OPEN;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TicketPriority priority = TicketPriority.MEDIUM;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TicketCategory category;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "created_by", nullable = false)
    private User createdBy;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "assigned_to")
    private User assignedTo;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @Column(name = "resolved_at")
    private LocalDateTime resolvedAt;

    @OneToMany(mappedBy = "ticket", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<TicketReply> replies = new ArrayList<>();

    @OneToMany(mappedBy = "ticket", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<Attachment> attachments = new ArrayList<>();

    // Constructors
    public Ticket() {
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    public Ticket(String title, String description, TicketCategory category, User createdBy) {
        this();
        this.title = title;
        this.description = description;
        this.category = category;
        this.createdBy = createdBy;
    }

    // Getters and setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getTitle() { return title; }
    public String getSubject() { return title; }
    public void setTitle(String title) {
        this.title = title;
        this.updatedAt = LocalDateTime.now();
    }

    public String getDescription() { return description; }
    public void setDescription(String description) {
        this.description = description;
        this.updatedAt = LocalDateTime.now();
    }

    public TicketStatus getStatus() { return status; }
    public void setStatus(TicketStatus status) {
        // Set resolvedAt when ticket is resolved or closed
        if ((this.status != TicketStatus.RESOLVED && this.status != TicketStatus.CLOSED) &&
                (status == TicketStatus.RESOLVED || status == TicketStatus.CLOSED)) {
            this.resolvedAt = LocalDateTime.now();
        }
        // Clear resolvedAt if reopening a resolved/closed ticket
        else if ((this.status == TicketStatus.RESOLVED || this.status == TicketStatus.CLOSED) &&
                (status == TicketStatus.OPEN || status == TicketStatus.IN_PROGRESS)) {
            this.resolvedAt = null;
        }

        this.status = status;
        this.updatedAt = LocalDateTime.now();
    }

    public TicketPriority getPriority() { return priority; }
    public void setPriority(TicketPriority priority) {
        this.priority = priority;
        this.updatedAt = LocalDateTime.now();
    }

    public TicketCategory getCategory() { return category; }
    public void setCategory(TicketCategory category) {
        this.category = category;
        this.updatedAt = LocalDateTime.now();
    }

    public User getCreatedBy() { return createdBy; }
    public void setCreatedBy(User createdBy) {
        this.createdBy = createdBy;
        this.updatedAt = LocalDateTime.now();
    }

    public User getAssignedTo() { return assignedTo; }
    public void setAssignedTo(User assignedTo) {
        this.assignedTo = assignedTo;
        this.updatedAt = LocalDateTime.now();
    }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    public LocalDateTime getResolvedAt() { return resolvedAt; }
    public void setResolvedAt(LocalDateTime resolvedAt) { this.resolvedAt = resolvedAt; }

    public List<TicketReply> getReplies() { return replies; }
    public void setReplies(List<TicketReply> replies) { this.replies = replies; }

    public List<Attachment> getAttachments() { return attachments; }
    public void setAttachments(List<Attachment> attachments) { this.attachments = attachments; }

    // Helper methods
    public void addReply(TicketReply reply) {
        replies.add(reply);
        reply.setTicket(this);
        this.updatedAt = LocalDateTime.now();
    }

    public void addAttachment(Attachment attachment) {
        attachments.add(attachment);
        attachment.setTicket(this);
        this.updatedAt = LocalDateTime.now();
    }

    public boolean isOpen() {
        return status == TicketStatus.OPEN;
    }

    public boolean isAssigned() {
        return assignedTo != null;
    }

    public String getStatusColor() {
        switch (status) {
            case OPEN: return "yellow";
            case IN_PROGRESS: return "blue";
            case RESOLVED: return "green";
            case CLOSED: return "gray";
            default: return "gray";
        }
    }

    public String getPriorityColor() {
        switch (priority) {
            case LOW: return "green";
            case MEDIUM: return "yellow";
            case HIGH: return "red";
            default: return "gray";
        }
    }

    @Override
    public String toString() {
        return "Ticket{" +
                "id=" + id +
                ", title='" + title + '\'' +
                ", status=" + status +
                ", priority=" + priority +
                ", category=" + category +
                ", createdBy=" + (createdBy != null ? createdBy.getUsername() : "null") +
                ", assignedTo=" + (assignedTo != null ? assignedTo.getUsername() : "null") +
                ", createdAt=" + createdAt +
                ", updatedAt=" + updatedAt +
                ", resolvedAt=" + resolvedAt +
                '}';
    }

    // Pre-update callback
    @PreUpdate
    public void preUpdate() {
        this.updatedAt = LocalDateTime.now();
    }
}