package com.sliit.edufix.service;

// AI chat service: talks to the Groq API for the Fixy helper.

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Talks to the Groq chat API for the AI ticket helper.
 */
@Service
public class AiChatService {

    private static final String SYSTEM_PROMPT =
            "You are Fixy, the AI ticket helper of EduFix, a university support desk. "
            + "You answer questions only about EduFix tickets and support.\n\n"
            + "EduFix facts:\n"
            + "- A student makes an account, signs in and clicks New ticket.\n"
            + "- A ticket has a title, a description, a category and a priority.\n"
            + "- Categories: Academic, Administrative, Technical, Financial, Facility, Other.\n"
            + "- Priorities: Low, Medium, High.\n"
            + "- Statuses: Open, In progress, Resolved, Closed.\n"
            + "- Support staff and lecturers get the ticket and reply on the ticket page.\n"
            + "- A student can add a reply and attach a file to a ticket.\n"
            + "- Every ticket page shows the full conversation.\n"
            + "- A new account needs email verification before it can sign in.\n\n"
            + "Rules:\n"
            + "- Answer in short, clear, friendly English. Use 2 to 5 short sentences.\n"
            + "- If the question is not about EduFix tickets or support, answer exactly: "
            + "\"Sorry, I can only help with ticket related questions. I do not know about other things.\"\n"
            + "- Never invent ticket numbers, names, marks or statistics. You cannot see the user's account.\n"
            + "- Never ask for a password or any secret.\n"
            + "- Plain text only. No markdown, no asterisks, no headings, no bullets.\n";

    private static final String FALLBACK =
            "Sorry, I cannot answer right now. Please try again in a moment, or send a ticket to the support team.";

    @Value("${groq.api.url:https://api.groq.com/openai/v1/chat/completions}")
    private String apiUrl;

    // Settings service reads the key on every reply.
    // So an admin can change the key in Settings and it works at once.
    private final AppSettingsService appSettingsService;

    @Value("${groq.api.model:qwen/qwen3.8-27b}")
    private String model;

    private final ObjectMapper mapper = new ObjectMapper();

    public AiChatService(AppSettingsService appSettingsService) {
        this.appSettingsService = appSettingsService;
    }

    private final HttpClient client = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    /**
     * Sends the last few messages to the model and returns the plain text reply.
     */
    public String reply(List<Map<String, String>> history) {
        String apiKey = appSettingsService.getGroqApiKey();
        if (apiKey == null || apiKey.trim().isEmpty()) {
            return "The AI helper is not configured yet. Please send a ticket instead.";
        }

        List<Map<String, String>> messages = new ArrayList<>();
        messages.add(message("system", SYSTEM_PROMPT));
        messages.addAll(history);

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("model", model);
        body.put("messages", messages);
        body.put("temperature", 0.4);
        body.put("max_tokens", 400);

        try {
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(apiUrl))
                    .timeout(Duration.ofSeconds(25))
                    .header("Authorization", "Bearer " + apiKey.trim())
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(mapper.writeValueAsString(body)))
                    .build();

            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() != 200) {
                return FALLBACK;
            }

            JsonNode root = mapper.readTree(response.body());
            JsonNode choices = root.path("choices");
            if (!choices.isArray() || choices.size() == 0) {
                return FALLBACK;
            }
            String text = choices.get(0).path("message").path("content").asText("").trim();
            return text.isEmpty() ? FALLBACK : text;
        } catch (Exception e) {
            return FALLBACK;
        }
    }

    private Map<String, String> message(String role, String content) {
        Map<String, String> map = new LinkedHashMap<>();
        map.put("role", role);
        map.put("content", content);
        return map;
    }
}
