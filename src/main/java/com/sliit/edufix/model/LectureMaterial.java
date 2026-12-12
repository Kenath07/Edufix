package com.sliit.edufix.model;

// Lecture material: video, PDF, article or blog shared by a lecturer.

import com.sliit.edufix.util.YouTubeLinks;
import javax.persistence.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * One lecture material published by a lecturer: a video, a PDF,
 * an article or a blog post. Students (and guests) read these
 * from the public Lectures page. Only the owning lecturer can
 * change or delete a material.
 */
@Entity
@Table(name = "lecture_materials")
public class LectureMaterial {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String description;

    @Column(length = 120)
    private String subject;

    /**
     * Comma-separated keywords typed by the lecturer,
     * e.g. "calculus, integration, exam tips".
     */
    @Column(length = 500)
    private String keywords;

    @Enumerated(EnumType.STRING)
    @Column(name = "material_type", nullable = false, length = 20)
    private LectureMaterialType materialType;

    /**
     * VIDEO: link to the video (YouTube etc.).
     * BLOG: canonical link to the blog post.
     * PDF: link to the uploaded file, served by the app.
     * ARTICLE: left empty, the Description text is the article.
     */
    @Column(name = "content_url", length = 1000)
    private String contentUrl;

    /** Original name of an uploaded PDF (PDF type only). */
    @Column(name = "file_name", length = 255)
    private String fileName;

    /** Stored file name on disk (PDF type only). */
    @Column(name = "file_path", length = 500)
    private String filePath;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "lecturer_id", nullable = false)
    private User lecturer;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    public LectureMaterial() {
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    public void preUpdate() {
        this.updatedAt = LocalDateTime.now();
    }

    /** Keywords as a list, for display chips on the public page. */
    public List<String> getKeywordList() {
        List<String> result = new ArrayList<>();
        if (keywords == null || keywords.trim().isEmpty()) {
            return result;
        }
        for (String part : keywords.split(",")) {
            String word = part.trim();
            if (!word.isEmpty()) {
                result.add(word);
            }
        }
        return result;
    }

    /** YouTube embed URL when this VIDEO material links a YouTube video. */
    public String getYoutubeEmbedUrl() {
        if (materialType != LectureMaterialType.VIDEO || contentUrl == null) {
            return null;
        }
        return YouTubeLinks.embedUrl(contentUrl);
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getSubject() {
        return subject;
    }

    public void setSubject(String subject) {
        this.subject = subject;
    }

    public String getKeywords() {
        return keywords;
    }

    public void setKeywords(String keywords) {
        this.keywords = keywords;
    }

    public LectureMaterialType getMaterialType() {
        return materialType;
    }

    public void setMaterialType(LectureMaterialType materialType) {
        this.materialType = materialType;
    }

    public String getContentUrl() {
        return contentUrl;
    }

    public void setContentUrl(String contentUrl) {
        this.contentUrl = contentUrl;
    }

    public String getFileName() {
        return fileName;
    }

    public void setFileName(String fileName) {
        this.fileName = fileName;
    }

    public String getFilePath() {
        return filePath;
    }

    public void setFilePath(String filePath) {
        this.filePath = filePath;
    }

    public User getLecturer() {
        return lecturer;
    }

    public void setLecturer(User lecturer) {
        this.lecturer = lecturer;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }
}
