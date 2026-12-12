package com.sliit.edufix.dto;

import com.sliit.edufix.model.LectureMaterialType;

import javax.validation.constraints.NotBlank;
import javax.validation.constraints.NotNull;
import javax.validation.constraints.Size;

public class LectureMaterialFormDto {

    private Long id;

    @NotBlank(message = "Title is required.")
    @Size(max = 200, message = "Title must be 200 characters or less.")
    private String title;

    @NotBlank(message = "Description is required.")
    @Size(max = 5000, message = "Description is too long (5000 characters max).")
    private String description;

    @Size(max = 120, message = "Subject must be 120 characters or less.")
    private String subject;

    @Size(max = 500, message = "Keywords are too long.")
    private String keywords;

    @NotNull(message = "Please choose a type: video, PDF, article or blog.")
    private LectureMaterialType materialType;

    @Size(max = 1000, message = "Link is too long.")
    private String contentUrl;

    public LectureMaterialFormDto() {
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
}
