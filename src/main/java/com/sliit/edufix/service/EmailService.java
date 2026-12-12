package com.sliit.edufix.service;

// Email service: verification and password reset mails.

import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketPriority; // Import the TicketPriority enum
import com.sliit.edufix.model.User;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

import javax.mail.MessagingException;
import javax.mail.internet.MimeMessage;

@Service
public class EmailService {

    @Autowired
    private JavaMailSender mailSender;

    @org.springframework.beans.factory.annotation.Value("${app.base-url:http://localhost:8080}")
    private String baseUrl;

    /**
     * Send a simple text email
     */
    @Async
    public void sendSimpleEmail(String to, String subject, String text) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setTo(to);
            message.setSubject(subject);
            message.setText(text);
            message.setFrom("noreply@edufix.lk");
            mailSender.send(message);
        } catch (Exception e) {
            System.err.println("Failed to send simple email: " + e.getMessage());
        }
    }

    /**
     * Send HTML email
     */
    @Async
    public void sendHtmlEmail(String to, String subject, String htmlContent) {
        try {
            MimeMessage mimeMessage = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(mimeMessage, true, "UTF-8");
            helper.setTo(to);
            helper.setSubject(subject);
            helper.setText(htmlContent, true);
            helper.setFrom("noreply@edufix.lk");
            mailSender.send(mimeMessage);
        } catch (Exception e) {
            // A mail failure must never break the request that triggered it
            System.err.println("Failed to send HTML email: " + e.getMessage());
            try {
                sendSimpleEmail(to, subject, stripHtml(htmlContent));
            } catch (Exception fallbackError) {
                System.err.println("Failed to send fallback email: " + fallbackError.getMessage());
            }
        }
    }

    private String stripHtml(String html) {
        return html.replaceAll("<[^>]*>", "");
    }

    /**
     * Send notification when a ticket is created
     */
    @Async
    public void sendTicketCreatedNotification(Ticket ticket) {
        String userHtmlContent = "<html><body>"
                + "<h2>Ticket Created</h2>"
                + "<p>Your ticket has been created successfully.</p>"
                + "<p><strong>Ticket ID:</strong> " + ticket.getId() + "</p>"
                + "<p><strong>Title:</strong> " + ticket.getTitle() + "</p>"
                + "<p><strong>Status:</strong> " + ticket.getStatus() + "</p>"
                + "<p>We will notify you when there are updates.</p>"
                + "</body></html>";

        sendHtmlEmail(
                ticket.getCreatedBy().getEmail(),
                "Ticket Created: " + ticket.getTitle(),
                userHtmlContent
        );

        // Fixed: Use TicketPriority.HIGH instead of Ticket.Priority.HIGH
        if (ticket.getPriority() == TicketPriority.HIGH) {
            String supportHtml = "<html><body>"
                    + "<h2>High Priority Ticket Created</h2>"
                    + "<p><strong>Ticket ID:</strong> " + ticket.getId() + "</p>"
                    + "<p><strong>Title:</strong> " + ticket.getTitle() + "</p>"
                    + "<p><strong>Priority:</strong> HIGH</p>"
                    + "<p><strong>Created By:</strong> " + ticket.getCreatedBy().getEmail() + "</p>"
                    + "</body></html>";

            sendHtmlEmail(
                    "support@edufix.lk",
                    "High Priority Ticket: " + ticket.getTitle(),
                    supportHtml
            );
        }
    }

    /**
     * Send password reset email
     */
    @Async
    public void sendPasswordResetEmail(User user, String resetToken) {
        String htmlContent = "<html><body>"
                + "<h2>Password Reset Request</h2>"
                + "<p>Use this token to reset your password:</p>"
                + "<p><code style='font-size:18px'>" + resetToken + "</code></p>"
                + "<p>Token expires in 24 hours</p>"
                + "</body></html>";

        sendHtmlEmail(
                user.getEmail(),
                "Password Reset Request",
                htmlContent
        );
    }

    /**
     * Send ticket assignment notification
     */
    @Async
    public void sendTicketAssignmentNotification(Ticket ticket, User assignee) {
        String htmlContent = "<html><body>"
                + "<h2>Ticket Assigned</h2>"
                + "<p>You have been assigned to a ticket:</p>"
                + "<p><strong>Ticket ID:</strong> " + ticket.getId() + "</p>"
                + "<p><strong>Title:</strong> " + ticket.getTitle() + "</p>"
                + "<p><strong>Priority:</strong> " + ticket.getPriority() + "</p>"
                + "<p><strong>Status:</strong> " + ticket.getStatus() + "</p>"
                + "</body></html>";

        sendHtmlEmail(
                assignee.getEmail(),
                "Ticket Assigned: " + ticket.getTitle(),
                htmlContent
        );
    }

    /**
     * Send ticket response notification
     */
    @Async
    public void sendTicketResponseNotification(Ticket ticket, User currentUser, String note) {
        String htmlContent = "<html><body>"
                + "<h2>New Response on Ticket</h2>"
                + "<p><strong>Ticket ID:</strong> " + ticket.getId() + "</p>"
                + "<p><strong>Title:</strong> " + ticket.getTitle() + "</p>"
                + "<p><strong>Updated By:</strong> " + currentUser.getEmail() + "</p>"
                + "<p><strong>Note:</strong> " + note + "</p>"
                + "</body></html>";

        sendHtmlEmail(
                ticket.getCreatedBy().getEmail(),
                "Update on Ticket: " + ticket.getTitle(),
                htmlContent
        );
    }

    /**
     * Send the email address verification link
     */
    @Async
    public void sendVerificationEmail(User user) {
        String link = baseUrl + "/verify-email?token=" + user.getVerificationToken();
        String htmlContent = "<html><body>"
                + "<h2>Verify your EduFix email</h2>"
                + "<p>Hello " + user.getFirstName() + ",</p>"
                + "<p>Click this link to verify your email address:</p>"
                + "<p><a href='" + link + "'>" + link + "</a></p>"
                + "</body></html>";

        sendHtmlEmail(user.getEmail(), "Verify your EduFix email", htmlContent);
    }

    /**
     * Send a notification when the ticket status changes
     */
    @Async
    public void sendTicketStatusNotification(Ticket ticket, String oldStatus, String newStatus) {
        String htmlContent = "<html><body>"
                + "<h2>Ticket Status Changed</h2>"
                + "<p><strong>Ticket ID:</strong> " + ticket.getId() + "</p>"
                + "<p><strong>Title:</strong> " + ticket.getTitle() + "</p>"
                + "<p><strong>Old status:</strong> " + oldStatus + "</p>"
                + "<p><strong>New status:</strong> " + newStatus + "</p>"
                + "</body></html>";

        sendHtmlEmail(
                ticket.getCreatedBy().getEmail(),
                "Ticket status changed: " + ticket.getTitle(),
                htmlContent
        );
    }

    /**
     * Send welcome email to new user
     */
    @Async
    public void sendWelcomeEmail(User user) {
        String htmlContent = "<html><body>"
                + "<h2>Welcome to EduFix!</h2>"
                + "<p>Your account has been created successfully.</p>"
                + "<p><strong>Email:</strong> " + user.getEmail() + "</p>"
                + "</body></html>";

        sendHtmlEmail(
                user.getEmail(),
                "Welcome to EduFix",
                htmlContent
        );
    }
}