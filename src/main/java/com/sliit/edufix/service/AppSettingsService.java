package com.sliit.edufix.service;

// App settings service: database API key with properties fallback.

import com.sliit.edufix.model.AppSetting;
import com.sliit.edufix.repository.AppSettingRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

/**
 * Reads and saves app settings such as the AI API key.
 *
 * The database value is used first. If no value is saved in the database,
 * the value from application.properties is used as the fallback.
 * A change made by an admin applies at once. No restart is needed,
 * because the chat code asks this service for the key on every reply.
 */
@Service
public class AppSettingsService {

    public static final String GROQ_API_KEY = "groq.api.key";

    private final AppSettingRepository repository;

    @Value("${groq.api.key:}")
    private String configuredApiKey;

    public AppSettingsService(AppSettingRepository repository) {
        this.repository = repository;
    }

    /** Current API key. Database value wins. Properties value is the fallback. */
    public String getGroqApiKey() {
        try {
            Optional<AppSetting> saved = repository.findBySettingKey(GROQ_API_KEY);
            if (saved.isPresent() && saved.get().getSettingValue() != null
                    && !saved.get().getSettingValue().trim().isEmpty()) {
                return saved.get().getSettingValue().trim();
            }
        } catch (Exception e) {
            // If the settings table is not ready, fall back to the properties value.
        }
        return configuredApiKey == null ? "" : configuredApiKey.trim();
    }

    /** True when a key exists in the database or in the properties file. */
    public boolean hasGroqApiKey() {
        return !getGroqApiKey().isEmpty();
    }

    /** True when the admin has saved a key in the database. */
    public boolean isApiKeySavedInDatabase() {
        try {
            Optional<AppSetting> saved = repository.findBySettingKey(GROQ_API_KEY);
            return saved.isPresent() && saved.get().getSettingValue() != null
                    && !saved.get().getSettingValue().trim().isEmpty();
        } catch (Exception e) {
            return false;
        }
    }

    /** Masked form for display. Only the first 4 and last 4 characters show. */
    public String getMaskedGroqApiKey() {
        String key = getGroqApiKey();
        if (key.length() <= 8) {
            return "••••••••";
        }
        return key.substring(0, 4) + "••••••••••••" + key.substring(key.length() - 4);
    }

    /** Saves a new key. The new key is used by the chat code on the next reply. */
    @Transactional
    public void saveGroqApiKey(String newKey) {
        String cleanKey = newKey == null ? "" : newKey.trim();
        AppSetting setting = repository.findBySettingKey(GROQ_API_KEY)
                .orElseGet(() -> new AppSetting(GROQ_API_KEY, cleanKey));
        setting.setSettingValue(cleanKey);
        repository.save(setting);
    }
}
