package com.sliit.edufix.model;

/**
 * The kind of content a lecturer publishes as a lecture material.
 */
public enum LectureMaterialType {
    VIDEO("Video"),
    PDF("PDF"),
    ARTICLE("Article"),
    BLOG("Blog");

    private final String label;

    LectureMaterialType(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }
}
