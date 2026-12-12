package com.sliit.edufix;

import com.sliit.edufix.model.LectureMaterial;
import com.sliit.edufix.util.YouTubeLinks;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Link-shape rules only. No network calls here; the live oEmbed
 * block is covered by the save test.
 */
class YouTubeLinksTest {

    @Test
    void extractsIdFromWatchLink() {
        assertEquals("3c-iBn73dDE",
                YouTubeLinks.extractVideoId("https://www.youtube.com/watch?v=3c-iBn73dDE"));
        assertEquals("3c-iBn73dDE",
                YouTubeLinks.extractVideoId("https://www.youtube.com/watch?v=3c-iBn73dDE&t=42s"));
        assertEquals("3c-iBn73dDE",
                YouTubeLinks.extractVideoId("https://www.youtube.com/watch?list=PLx&v=3c-iBn73dDE"));
        assertEquals("3c-iBn73dDE",
                YouTubeLinks.extractVideoId("https://m.youtube.com/watch?v=3c-iBn73dDE"));
    }

    @Test
    void extractsIdFromShortAndPathLinks() {
        assertEquals("3c-iBn73dDE",
                YouTubeLinks.extractVideoId("https://youtu.be/3c-iBn73dDE?t=10"));
        assertEquals("3c-iBn73dDE",
                YouTubeLinks.extractVideoId("https://www.youtube.com/embed/3c-iBn73dDE"));
        assertEquals("3c-iBn73dDE",
                YouTubeLinks.extractVideoId("https://www.youtube.com/shorts/3c-iBn73dDE"));
        assertEquals("3c-iBn73dDE",
                YouTubeLinks.extractVideoId("https://www.youtube.com/live/3c-iBn73dDE"));
        assertEquals("3c-iBn73dDE",
                YouTubeLinks.extractVideoId("https://www.youtube.com/v/3c-iBn73dDE"));
    }

    @Test
    void noIdForBrokenOrForeignLinks() {
        assertNull(YouTubeLinks.extractVideoId("https://www.youtube.com/watch"));
        assertNull(YouTubeLinks.extractVideoId("https://www.youtube.com/"));
        assertNull(YouTubeLinks.extractVideoId("https://youtu.be/"));
        assertNull(YouTubeLinks.extractVideoId("https://vimeo.com/12345"));
        assertNull(YouTubeLinks.extractVideoId("not a url"));
        assertNull(YouTubeLinks.extractVideoId(null));
        assertNull(YouTubeLinks.extractVideoId(""));
    }

    @Test
    void detectsYouTubeHostsOnly() {
        assertTrue(YouTubeLinks.isYouTubeUrl("https://www.youtube.com/watch?v=x"));
        assertTrue(YouTubeLinks.isYouTubeUrl("https://youtube.com/watch?v=x"));
        assertTrue(YouTubeLinks.isYouTubeUrl("https://m.youtube.com/watch?v=x"));
        assertTrue(YouTubeLinks.isYouTubeUrl("https://youtu.be/x"));
        assertFalse(YouTubeLinks.isYouTubeUrl("https://vimeo.com/12345"));
        assertFalse(YouTubeLinks.isYouTubeUrl("https://example.com/video"));
        assertFalse(YouTubeLinks.isYouTubeUrl("https://evil-youtube.com/watch?v=x"));
        assertFalse(YouTubeLinks.isYouTubeUrl(null));
    }

    @Test
    void embedUrlUsesTheSameRule() {
        assertEquals("https://www.youtube.com/embed/3c-iBn73dDE",
                YouTubeLinks.embedUrl("https://www.youtube.com/watch?v=3c-iBn73dDE&t=5"));
        assertEquals("https://www.youtube.com/embed/3c-iBn73dDE",
                YouTubeLinks.embedUrl("https://youtu.be/3c-iBn73dDE"));
        assertNull(YouTubeLinks.embedUrl("https://vimeo.com/12345"));
        assertNull(YouTubeLinks.embedUrl("https://www.youtube.com/watch"));
    }

    @Test
    void materialEmbedStillWorks() {
        LectureMaterial material = new LectureMaterial();
        material.setMaterialType(com.sliit.edufix.model.LectureMaterialType.VIDEO);
        material.setContentUrl("https://www.youtube.com/watch?v=3c-iBn73dDE");
        assertEquals("https://www.youtube.com/embed/3c-iBn73dDE", material.getYoutubeEmbedUrl());

        material.setContentUrl("https://www.youtube.com/shorts/3c-iBn73dDE");
        assertEquals("https://www.youtube.com/embed/3c-iBn73dDE", material.getYoutubeEmbedUrl());

        material.setContentUrl("https://vimeo.com/12345");
        assertNull(material.getYoutubeEmbedUrl());
    }
}
