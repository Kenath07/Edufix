package com.sliit.edufix.service;

// YouTube validator: checks a video link with the oEmbed endpoint.

import com.sliit.edufix.util.YouTubeLinks;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;

/**
 * Checks a lecturer's VIDEO link before the material is saved.
 *
 * A YouTube link is verified through YouTube's public oEmbed
 * endpoint: a live, public, embeddable video answers 200, while a
 * deleted, private or never-existing video answers 404/403.
 * Dead links are blocked so students never see a
 * "Video unavailable" player.
 *
 * Non-YouTube links are left alone (the detail page shows a
 * "Watch the video" button for them). Link-shape rules live in
 * {@link YouTubeLinks}. If YouTube itself cannot be reached
 * (network problem, timeout, rate limit), the save is allowed
 * instead of blocking a good video because of a temporary outage.
 */
@Service
public class YouTubeVideoValidator {

    private static final Logger log = LoggerFactory.getLogger(YouTubeVideoValidator.class);

    public static final String DEAD_LINK_MESSAGE =
            "This YouTube video is not available. It may be deleted or private. "
                    + "Please paste a working video link.";

    public static final String INVALID_LINK_MESSAGE =
            "That YouTube link does not look valid. Paste the full link, "
                    + "for example https://www.youtube.com/watch?v=...";

    private static final String OEMBED_URL =
            "https://www.youtube.com/oembed?url=https://www.youtube.com/watch?v=";

    private static final Duration TIMEOUT = Duration.ofSeconds(5);

    private final HttpClient httpClient;

    public YouTubeVideoValidator() {
        this.httpClient = HttpClient.newBuilder()
                .connectTimeout(TIMEOUT)
                .followRedirects(HttpClient.Redirect.NORMAL)
                .build();
    }

    /**
     * One oEmbed request. 200 means the video exists and can be
     * played. 404/403 means dead or private. Any other outcome
     * (network problem, timeout, rate limit, server error) is
     * UNKNOWN, not "available": callers decide what to do. The
     * save check treats unknown as allowed; the health scan
     * reports it without calling the video dead.
     */
    public enum Status {
        LIVE,
        DEAD,
        UNKNOWN
    }

    /** Definite availability of one video id. See {@link Status}. */
    public Status checkVideo(String videoId) {
        String target = OEMBED_URL
                + URLEncoder.encode(videoId, StandardCharsets.UTF_8)
                + "&format=json";
        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(target))
                .timeout(TIMEOUT)
                .header("User-Agent", "EduFix lecture check")
                .GET()
                .build();
        try {
            int status = httpClient.send(request,
                    HttpResponse.BodyHandlers.discarding()).statusCode();
            if (status == 200) {
                return Status.LIVE;
            }
            if (status == 404 || status == 403) {
                log.info("Dead YouTube video id={} (oEmbed {})", videoId, status);
                return Status.DEAD;
            }
            log.warn("YouTube check returned {} for id={}, result unknown", status, videoId);
            return Status.UNKNOWN;
        } catch (Exception ex) {
            log.warn("YouTube check failed for id={} ({}), result unknown", videoId, ex.getMessage());
            return Status.UNKNOWN;
        }
    }

    /**
     * @return an error message to show the lecturer, or null when
     *         the link may be saved.
     */
    public String validateVideoLink(String url) {
        if (url == null || url.trim().isEmpty()) {
            return null; // The "link is required" rule reports this.
        }
        String trimmed = url.trim();
        if (!YouTubeLinks.isYouTubeUrl(trimmed)) {
            return null; // Other video hosts: no YouTube check applies.
        }
        String videoId = YouTubeLinks.extractVideoId(trimmed);
        if (videoId == null) {
            return INVALID_LINK_MESSAGE;
        }
        // Only a definite dead answer blocks the save. UNKNOWN
        // (network problem, timeout, rate limit) never blocks a
        // good video because of a temporary outage.
        return checkVideo(videoId) == Status.DEAD ? DEAD_LINK_MESSAGE : null;
    }
}
