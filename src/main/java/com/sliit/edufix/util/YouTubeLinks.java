package com.sliit.edufix.util;

// YouTube link helper: one place for link shapes and video ids.

import java.net.URI;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

/**
 * The one place that knows YouTube link shapes. Used both to
 * build an embed URL for a saved video and to check a new
 * lecturer link before it is saved. No network calls here.
 */
public final class YouTubeLinks {

    private static final Set<String> YOUTUBE_HOSTS = new HashSet<>(Arrays.asList(
            "youtube.com", "www.youtube.com", "m.youtube.com", "music.youtube.com",
            "youtube-nocookie.com", "www.youtube-nocookie.com",
            "youtu.be"));

    private static final String[] FIRST_SEGMENT_PREFIXES = {"/embed/", "/shorts/", "/live/", "/v/"};

    private YouTubeLinks() {
    }

    /** True for youtube.com / youtu.be links, whatever the shape. */
    public static boolean isYouTubeUrl(String url) {
        if (url == null || url.trim().isEmpty()) {
            return false;
        }
        try {
            String host = URI.create(url.trim()).getHost();
            if (host == null) {
                return false;
            }
            return YOUTUBE_HOSTS.contains(host.toLowerCase());
        } catch (Exception ex) {
            return false;
        }
    }

    /**
     * Video id from a YouTube link, or null when none can be read:
     * watch?v=..., youtu.be/..., embed/..., shorts/..., live/..., /v/...
     * For non-YouTube links this returns null too, because only
     * YouTube hosts are checked here.
     */
    public static String extractVideoId(String url) {
        if (!isYouTubeUrl(url)) {
            return null;
        }
        URI uri = URI.create(url.trim());
        String path = uri.getPath() == null ? "" : uri.getPath();

        // /watch?v=ID — also the /embed/ID? form for a watch page.
        if (path.endsWith("/watch")) {
            String id = firstQueryValue(uri.getRawQuery(), "v");
            return isEmpty(id) ? null : id;
        }
        // youtu.be/ID and /embed/ID, /shorts/ID, /live/ID, /v/ID
        if (uri.getHost() != null && uri.getHost().equalsIgnoreCase("youtu.be")) {
            return firstSegment(path);
        }
        for (String prefix : FIRST_SEGMENT_PREFIXES) {
            if (path.startsWith(prefix)) {
                return firstSegment(path.substring(prefix.length() - 1));
            }
        }
        return null;
    }

    /** Embed URL for a playable video, or null when there is no video id. */
    public static String embedUrl(String url) {
        String id = extractVideoId(url);
        return id == null ? null : "https://www.youtube.com/embed/" + id;
    }

    private static String firstSegment(String path) {
        if (path == null || path.isEmpty()) {
            return null;
        }
        String segment = path.startsWith("/") ? path.substring(1) : path;
        int slash = segment.indexOf('/');
        if (slash >= 0) {
            segment = segment.substring(0, slash);
        }
        segment = segment.trim();
        return segment.isEmpty() ? null : segment;
    }

    private static String firstQueryValue(String query, String name) {
        if (query == null) {
            return null;
        }
        for (String pair : query.split("&")) {
            int eq = pair.indexOf('=');
            if (eq > 0 && pair.substring(0, eq).equals(name)) {
                String value = pair.substring(eq + 1).trim();
                return value.isEmpty() ? null : value;
            }
        }
        return null;
    }

    private static boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}
