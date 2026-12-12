package com.sliit.edufix.service;

import com.sliit.edufix.model.LectureMaterial;
import com.sliit.edufix.model.LectureMaterialType;
import com.sliit.edufix.model.User;
import com.sliit.edufix.repository.LectureMaterialRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import javax.annotation.PostConstruct;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * Business rules for lecture materials. The ticket flow does not
 * use this service; it only touches the lecture_materials table
 * and its own uploads folder.
 */
@Service
public class LectureMaterialService {

    @Autowired
    private LectureMaterialRepository materialRepository;

    @Value("${file.upload-dir:uploads}")
    private String uploadDir;

    private Path materialStorageLocation;

    @PostConstruct
    public void init() {
        try {
            this.materialStorageLocation = Paths.get(uploadDir, "materials").toAbsolutePath().normalize();
            Files.createDirectories(this.materialStorageLocation);
        } catch (IOException ex) {
            throw new RuntimeException("Could not create the lecture materials folder.", ex);
        }
    }

    // ---------- public reading ----------

    /** All materials, newest first. */
    public List<LectureMaterial> getAllMaterialsOrderByNewest() {
        return materialRepository.findAllByOrderByCreatedAtDesc();
    }

    /**
     * Search the public list. Blank query returns everything.
     * Up to four words; each word must match the title, subject,
     * keywords, description or the lecturer name.
     */
    public List<LectureMaterial> searchMaterials(String query) {
        if (query == null || query.trim().isEmpty()) {
            return getAllMaterialsOrderByNewest();
        }
        List<String> words = new ArrayList<>();
        for (String word : query.trim().toLowerCase().split("\\s+")) {
            if (!word.isEmpty()) {
                words.add("%" + word + "%");
            }
        }
        if (words.isEmpty()) {
            return getAllMaterialsOrderByNewest();
        }
        if (words.size() == 1) {
            return materialRepository.searchSingleWord(words.get(0));
        }
        while (words.size() < 4) {
            words.add("%%%");
        }
        return materialRepository.searchFourWords(words.get(0), words.get(1), words.get(2), words.get(3));
    }

    public LectureMaterial getMaterialById(Long id) {
        return materialRepository.findById(id).orElse(null);
    }

    // ---------- lecturer own materials ----------

    public List<LectureMaterial> getMaterialsByLecturer(User lecturer) {
        return materialRepository.findByLecturerOrderByCreatedAtDesc(lecturer);
    }

    /** True only when the material belongs to this lecturer. */
    public boolean isOwner(LectureMaterial material, User user) {
        return material != null && user != null
                && material.getLecturer() != null
                && material.getLecturer().getId().equals(user.getId());
    }

    /**
     * Create or update a material from the lecturer form.
     * For PDF, a new upload replaces the old file; when no file is
     * chosen on update, the existing file stays.
     */
    public LectureMaterial saveMaterial(LectureMaterial material, MultipartFile file) {
        if (material.getMaterialType() == LectureMaterialType.PDF) {
            if (file != null && !file.isEmpty()) {
                deleteStoredFile(material.getFilePath());
                storePdf(material, file);
            }
        } else {
            // VIDEO / ARTICLE / BLOG never keep an uploaded file.
            deleteStoredFile(material.getFilePath());
            material.setFileName(null);
            material.setFilePath(null);
            if (material.getMaterialType() == LectureMaterialType.ARTICLE) {
                material.setContentUrl(null);
            }
        }

        if (material.getId() == null) {
            material.setCreatedAt(LocalDateTime.now());
        }
        material.setUpdatedAt(LocalDateTime.now());
        return materialRepository.save(material);
    }

    /** Delete the material row and its uploaded PDF file, if any. */
    public void deleteMaterial(LectureMaterial material) {
        deleteStoredFile(material.getFilePath());
        materialRepository.delete(material);
    }

    /** The uploads/materials folder path (for serving PDFs). */
    public Path getMaterialStorageLocation() {
        return materialStorageLocation;
    }

    private void storePdf(LectureMaterial material, MultipartFile file) {
        String original = StringUtils.cleanPath(file.getOriginalFilename());
        String extension = "";
        int dot = original.lastIndexOf('.');
        if (dot > 0) {
            extension = original.substring(dot);
        }
        String storedName = UUID.randomUUID().toString() + "_" + original;
        try {
            Path target = this.materialStorageLocation.resolve(storedName).normalize();
            Files.copy(file.getInputStream(), target, StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException ex) {
            throw new RuntimeException("Could not save the PDF file. Please try again!", ex);
        }
        material.setFileName(original);
        material.setFilePath(storedName);
        material.setContentUrl("/lectures/" + material.getId() + "/file");
    }

    private void deleteStoredFile(String storedName) {
        if (storedName == null || storedName.trim().isEmpty()) {
            return;
        }
        try {
            Files.deleteIfExists(this.materialStorageLocation.resolve(storedName).normalize());
        } catch (IOException ignored) {
            // The row delete continues even if the file is already gone.
        }
    }
}
