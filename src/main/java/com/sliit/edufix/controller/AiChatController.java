package com.sliit.edufix.controller;

// AI chat controller: public rate-limited Fixy endpoint.

import com.sliit.edufix.service.AiChatService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import javax.servlet.http.HttpServletRequest;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Public endpoint for the landing page AI ticket helper.
 */
@RestController
@RequestMapping("/api/ai")
public class AiChatController {

    private static final int MAX_MESSAGES = 10;
    private static final int MAX_MESSAGE_LENGTH = 1200;
    private static final long MIN_GAP_MS = 700L;

    private final Map<String, Long> lastCallByIp = new ConcurrentHashMap<>();

    @Autowired
    private AiChatService aiChatService;

    @SuppressWarnings("unchecked")
    @PostMapping("/chat")
    public ResponseEntity<Map<String, String>> chat(@RequestBody Map<String, Object> body,
                                                    HttpServletRequest request) {
        Map<String, String> answer = new LinkedHashMap<>();

        String ip = request.getRemoteAddr();
        long now = System.currentTimeMillis();
        Long last = lastCallByIp.get(ip);
        if (last != null && now - last < MIN_GAP_MS) {
            answer.put("reply", "Please wait a moment before the next question.");
            return ResponseEntity.status(HttpStatus.TOO_MANY_REQUESTS).body(answer);
        }
        lastCallByIp.put(ip, now);
        if (lastCallByIp.size() > 500) {
            lastCallByIp.clear();
        }

        Object rawMessages = body.get("messages");
        if (!(rawMessages instanceof List)) {
            answer.put("reply", "Please type a question about your ticket.");
            return ResponseEntity.badRequest().body(answer);
        }

        List<Map<String, String>> history = new ArrayList<>();
        for (Object item : (List<Object>) rawMessages) {
            if (!(item instanceof Map)) {
                continue;
            }
            Map<String, Object> message = (Map<String, Object>) item;
            String role = String.valueOf(message.get("role"));
            String content = message.get("content") == null ? "" : String.valueOf(message.get("content")).trim();
            if (content.isEmpty()) {
                continue;
            }
            if (!"user".equals(role) && !"assistant".equals(role)) {
                continue;
            }
            if (content.length() > MAX_MESSAGE_LENGTH) {
                content = content.substring(0, MAX_MESSAGE_LENGTH);
            }
            history.add(toMessage(role, content));
        }

        if (history.isEmpty()) {
            answer.put("reply", "Please type a question about your ticket.");
            return ResponseEntity.badRequest().body(answer);
        }
        if (history.size() > MAX_MESSAGES) {
            history = new ArrayList<>(history.subList(history.size() - MAX_MESSAGES, history.size()));
        }
        if (!"user".equals(history.get(history.size() - 1).get("role"))) {
            answer.put("reply", "Please type a question about your ticket.");
            return ResponseEntity.badRequest().body(answer);
        }

        answer.put("reply", aiChatService.reply(history));
        return ResponseEntity.ok(answer);
    }

    private Map<String, String> toMessage(String role, String content) {
        Map<String, String> message = new HashMap<>();
        message.put("role", role);
        message.put("content", content);
        return message;
    }
}
