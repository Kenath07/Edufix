package com.sliit.edufix.dto;

import com.sliit.edufix.model.LectureMaterial;

import java.util.ArrayList;
import java.util.List;

/**
 * Result of scanning saved YouTube lecture videos for dead links.
 * Shown on the lecturer materials page and the admin video
 * health page, so already-saved dead videos can be found and
 * fixed through their edit pages.
 */
public class VideoHealthReport {

    /** One dead video: the material, why it is dead, and the saved link. */
    public static class Issue {
        private final LectureMaterial material;
        private final String reason;
        private final String videoId;

        public Issue(LectureMaterial material, String reason, String videoId) {
            this.material = material;
            this.reason = reason;
            this.videoId = videoId;
        }

        public LectureMaterial getMaterial() {
            return material;
        }

        public String getReason() {
            return reason;
        }

        public String getVideoId() {
            return videoId;
        }
    }

    private int totalChecked;
    private int liveCount;
    private int skippedCount;
    private final List<Issue> issues = new ArrayList<>();

    public void addChecked() {
        totalChecked++;
    }

    public void addLive() {
        liveCount++;
    }

    public void addSkipped() {
        skippedCount++;
    }

    public void addIssue(LectureMaterial material, String reason, String videoId) {
        issues.add(new Issue(material, reason, videoId));
    }

    public int getTotalChecked() {
        return totalChecked;
    }

    public int getLiveCount() {
        return liveCount;
    }

    public int getSkippedCount() {
        return skippedCount;
    }

    public List<Issue> getIssues() {
        return issues;
    }

    // EL needs isX for boolean properties, not hasX.
    public boolean isHasIssues() {
        return !issues.isEmpty();
    }
}
