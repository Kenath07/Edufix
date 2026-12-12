package com.sliit.edufix.service;

// Video health service: scans saved YouTube videos for dead links.

import com.sliit.edufix.dto.VideoHealthReport;
import com.sliit.edufix.model.LectureMaterial;
import com.sliit.edufix.model.LectureMaterialType;
import com.sliit.edufix.model.User;
import com.sliit.edufix.repository.LectureMaterialRepository;
import com.sliit.edufix.util.YouTubeLinks;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * Scans saved VIDEO materials for dead YouTube links.
 *
 * A video is DEAD only on a definite answer (oEmbed 404/403).
 * A broken saved link (YouTube host, no readable id) is also an
 * issue. A temporary check failure (UNKNOWN) is counted as
 * skipped, never reported as dead. Non-YouTube video links are
 * skipped: there is no reliable way to check them here.
 *
 * Checks run one by one. For a lecturer's own videos this is
 * fast; the admin page scans every saved video, so a very large
 * library takes a few seconds to load.
 */
@Service
public class VideoHealthService {

    @Autowired
    private LectureMaterialRepository materialRepository;

    @Autowired
    private YouTubeVideoValidator youTubeVideoValidator;

    /** Scan one lecturer's saved videos (lecturer page). */
    public VideoHealthReport scanLecturerVideos(User lecturer) {
        return scan(materialRepository.findByLecturerAndMaterialTypeOrderByTitleAsc(
                lecturer, LectureMaterialType.VIDEO));
    }

    /** Scan every lecturer's saved videos (admin page). */
    public VideoHealthReport scanAllVideos() {
        return scan(materialRepository.findByMaterialTypeOrderByTitleAsc(LectureMaterialType.VIDEO));
    }

    private VideoHealthReport scan(List<LectureMaterial> videos) {
        VideoHealthReport report = new VideoHealthReport();
        for (LectureMaterial material : videos) {
            String url = material.getContentUrl();
            if (url == null || url.trim().isEmpty()
                    || !YouTubeLinks.isYouTubeUrl(url.trim())) {
                report.addSkipped();
                continue;
            }
            report.addChecked();
            String videoId = YouTubeLinks.extractVideoId(url.trim());
            if (videoId == null) {
                report.addIssue(material,
                        "Saved link is not a readable YouTube video link.", null);
                continue;
            }
            switch (youTubeVideoValidator.checkVideo(videoId)) {
                case LIVE:
                    report.addLive();
                    break;
                case DEAD:
                    report.addIssue(material,
                            "This YouTube video is not available. It may be deleted or private.",
                            videoId);
                    break;
                case UNKNOWN:
                    // Temporary problem: say nothing is wrong with
                    // the video itself. It stays out of the issue
                    // list and the page shows the skipped count.
                    break;
            }
        }
        return report;
    }
}
