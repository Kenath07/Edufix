package com.sliit.edufix.model;

import javax.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "attachments")
public class Attachment {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ticket_id", nullable = false)
    private Ticket ticket;

    @Column(name = "file_name", nullable = false, length = 255)
    private String fileName;

    @Column(name = "file_path", nullable = false, length = 500)
    private String filePath;

    @Column(name = "file_size")
    private Long fileSize;

    @Column(name = "file_type", length = 100)
    private String fileType;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "uploaded_by", nullable = false)
    private User uploadedBy;

    @Column(name = "uploaded_at")
    private LocalDateTime uploadedAt;

    // Constructors
    public Attachment() {
        this.uploadedAt = LocalDateTime.now();
    }

    public Attachment(Ticket ticket, String fileName, String filePath, Long fileSize, String fileType, User uploadedBy) {
        this();
        this.ticket = ticket;
        this.fileName = fileName;
        this.filePath = filePath;
        this.fileSize = fileSize;
        this.fileType = fileType;
        this.uploadedBy = uploadedBy;
    }

    // Getters and setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Ticket getTicket() { return ticket; }
    public void setTicket(Ticket ticket) { this.ticket = ticket; }

    public String getFileName() { return fileName; }
    public void setFileName(String fileName) { this.fileName = fileName; }

    public String getFilePath() { return filePath; }
    public void setFilePath(String filePath) { this.filePath = filePath; }

    public Long getFileSize() { return fileSize; }
    public void setFileSize(Long fileSize) { this.fileSize = fileSize; }

    public String getFileType() { return fileType; }
    public void setFileType(String fileType) { this.fileType = fileType; }

    public User getUploadedBy() { return uploadedBy; }
    public void setUploadedBy(User uploadedBy) { this.uploadedBy = uploadedBy; }

    public LocalDateTime getUploadedAt() { return uploadedAt; }
    public void setUploadedAt(LocalDateTime uploadedAt) { this.uploadedAt = uploadedAt; }

    // Helper methods
    public String getFormattedFileSize() {
        if (fileSize == null) return "Unknown";

        if (fileSize < 1024) {
            return fileSize + " B";
        } else if (fileSize < 1024 * 1024) {
            return String.format("%.1f KB", fileSize / 1024.0);
        } else {
            return String.format("%.1f MB", fileSize / (1024.0 * 1024.0));
        }
    }

    public String getFileIcon() {
        if (fileType == null) return "fas fa-file";

        if (fileType.startsWith("image/")) {
            return "fas fa-file-image";
        } else if (fileType.startsWith("audio/")) {
            return "fas fa-file-audio";
        } else if (fileType.startsWith("video/")) {
            return "fas fa-file-video";
        } else if (fileType.equals("application/pdf")) {
            return "fas fa-file-pdf";
        } else if (fileType.equals("application/zip") || fileType.equals("application/x-zip-compressed")) {
            return "fas fa-file-archive";
        } else if (fileType.startsWith("text/")) {
            return "fas fa-file-alt";
        } else if (fileType.equals("application/msword") ||
                fileType.equals("application/vnd.openxmlformats-officedocument.wordprocessingml.document")) {
            return "fas fa-file-word";
        } else if (fileType.equals("application/vnd.ms-excel") ||
                fileType.equals("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")) {
            return "fas fa-file-excel";
        } else if (fileType.equals("application/vnd.ms-powerpoint") ||
                fileType.equals("application/vnd.openxmlformats-officedocument.presentationml.presentation")) {
            return "fas fa-file-powerpoint";
        } else {
            return "fas fa-file";
        }
    }

    @Override
    public String toString() {
        return "Attachment{" +
                "id=" + id +
                ", ticketId=" + (ticket != null ? ticket.getId() : "null") +
                ", fileName='" + fileName + '\'' +
                ", filePath='" + filePath + '\'' +
                ", fileSize=" + fileSize +
                ", fileType='" + fileType + '\'' +
                ", uploadedById=" + (uploadedBy != null ? uploadedBy.getId() : "null") +
                ", uploadedAt=" + uploadedAt +
                '}';
    }
}