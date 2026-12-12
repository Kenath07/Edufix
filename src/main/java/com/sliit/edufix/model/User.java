package com.sliit.edufix.model;

// User account: username, password hash, email, role and verification status.

import javax.persistence.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true, nullable = false, length = 50)
    private String username;

    @Column(nullable = false, length = 100)
    private String password;

    @Column(unique = true, nullable = false, length = 100)
    private String email;

    @Column(name = "first_name", nullable = false, length = 50)
    private String firstName;

    @Column(name = "last_name", nullable = false, length = 50)
    private String lastName;

    // 30, not 20: ADMINISTRATIVE_STAFF is 21 characters. The V2 Flyway
    // migration widens the column to varchar(30) on existing databases.
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private UserRole role;

    // Added department field
    @Column(length = 50)
    private String department;

    @Column(nullable = false)
    private Boolean enabled = true;

    // Add email verification status field
    @Enumerated(EnumType.STRING)
    @Column(name = "email_verification_status", length = 20)
    private EmailVerificationStatus emailVerificationStatus = EmailVerificationStatus.PENDING;

    @Column(name = "verification_token", length = 64)
    private String verificationToken;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @OneToMany(mappedBy = "createdBy", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<Ticket> createdTickets = new ArrayList<>();

    @OneToMany(mappedBy = "assignedTo", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<Ticket> assignedTickets = new ArrayList<>();

    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<TicketReply> ticketReplies = new ArrayList<>();

    @OneToMany(mappedBy = "createdBy", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<ResponseTemplate> responseTemplates = new ArrayList<>();

    @OneToMany(mappedBy = "uploadedBy", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<Attachment> attachments = new ArrayList<>();

    // Constructors
    public User() {
        this.createdAt = LocalDateTime.now();
        this.emailVerificationStatus = EmailVerificationStatus.PENDING;
    }

    public User(String username, String password, String email, String firstName, String lastName, UserRole role, String department) {
        this();
        this.username = username;
        this.password = password;
        this.email = email;
        this.firstName = firstName;
        this.lastName = lastName;
        this.role = role;
        this.department = department;
    }

    // Getters and setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public UserRole getRole() { return role; }
    public void setRole(UserRole role) { this.role = role; }

    public String getDepartment() { return department; }
    public void setDepartment(String department) { this.department = department; }

    public Boolean getEnabled() { return enabled; }
    public void setEnabled(Boolean enabled) { this.enabled = enabled; }

    public EmailVerificationStatus getEmailVerificationStatus() { return emailVerificationStatus; }
    public void setEmailVerificationStatus(EmailVerificationStatus emailVerificationStatus) { this.emailVerificationStatus = emailVerificationStatus; }

    public String getVerificationToken() { return verificationToken; }
    public void setVerificationToken(String verificationToken) { this.verificationToken = verificationToken; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public List<Ticket> getCreatedTickets() { return createdTickets; }
    public void setCreatedTickets(List<Ticket> createdTickets) { this.createdTickets = createdTickets; }

    public List<Ticket> getAssignedTickets() { return assignedTickets; }
    public void setAssignedTickets(List<Ticket> assignedTickets) { this.assignedTickets = assignedTickets; }

    public List<TicketReply> getTicketReplies() { return ticketReplies; }
    public void setTicketReplies(List<TicketReply> ticketReplies) { this.ticketReplies = ticketReplies; }

    public List<ResponseTemplate> getResponseTemplates() { return responseTemplates; }
    public void setResponseTemplates(List<ResponseTemplate> responseTemplates) { this.responseTemplates = responseTemplates; }

    public List<Attachment> getAttachments() { return attachments; }
    public void setAttachments(List<Attachment> attachments) { this.attachments = attachments; }

    // Helper methods
    public String getFullName() {
        return firstName + " " + lastName;
    }

    public void addCreatedTicket(Ticket ticket) {
        createdTickets.add(ticket);
        ticket.setCreatedBy(this);
    }

    public void addAssignedTicket(Ticket ticket) {
        assignedTickets.add(ticket);
        ticket.setAssignedTo(this);
    }

    public void addTicketReply(TicketReply reply) {
        ticketReplies.add(reply);
        reply.setUser(this);
    }

    public void addResponseTemplate(ResponseTemplate template) {
        responseTemplates.add(template);
        template.setCreatedBy(this);
    }

    public void addAttachment(Attachment attachment) {
        attachments.add(attachment);
        attachment.setUploadedBy(this);
    }

    @Override
    public String toString() {
        return "User{" +
                "id=" + id +
                ", username='" + username + '\'' +
                ", email='" + email + '\'' +
                ", firstName='" + firstName + '\'' +
                ", lastName='" + lastName + '\'' +
                ", role=" + role +
                ", department='" + department + '\'' +
                ", enabled=" + enabled +
                ", emailVerificationStatus=" + emailVerificationStatus +
                ", createdAt=" + createdAt +
                '}';
    }
}