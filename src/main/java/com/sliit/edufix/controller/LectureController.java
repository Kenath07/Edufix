package com.sliit.edufix.controller;

// Public lectures controller: search and read without sign-in.

import com.sliit.edufix.model.LectureMaterial;
import com.sliit.edufix.model.LectureMaterialType;
import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.service.LectureMaterialService;
import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;

import java.net.MalformedURLException;
import java.nio.file.Path;
import java.util.List;

/**
 * Public lecture materials pages. Anyone (even guests who did not
 * sign in) can browse, search and read. Only lecturers create or
 * change materials, from their own dashboard pages.
 */
@Controller
public class LectureController {

    @Autowired
    private LectureMaterialService materialService;

    @Autowired
    private UserService userService;

    @GetMapping("/lectures")
    public String listMaterials(@RequestParam(value = "q", required = false) String query,
                                @RequestParam(value = "type", required = false) String type,
                                Authentication authentication, Model model) {
        List<LectureMaterial> materials = materialService.searchMaterials(query);

        // Optional type filter (Video / PDF / Article / Blog chips)
        LectureMaterialType selectedType = null;
        if (type != null && !type.trim().isEmpty()) {
            try {
                selectedType = LectureMaterialType.valueOf(type.trim().toUpperCase());
            } catch (IllegalArgumentException ignored) {
                selectedType = null;
            }
        }
        if (selectedType != null) {
            final LectureMaterialType wanted = selectedType;
            materials.removeIf(m -> m.getMaterialType() != wanted);
        }

        model.addAttribute("materials", materials);
        model.addAttribute("types", LectureMaterialType.values());
        model.addAttribute("selectedType", selectedType);
        model.addAttribute("searchQuery", query == null ? "" : query.trim());
        model.addAttribute("currentUser", currentUserOrGuest(authentication));
        return "lectures/list";
    }

    @GetMapping("/lectures/{id}")
    public String viewMaterial(@PathVariable Long id, Authentication authentication, Model model) {
        LectureMaterial material = materialService.getMaterialById(id);
        if (material == null) {
            return "redirect:/lectures";
        }
        model.addAttribute("material", material);
        model.addAttribute("currentUser", currentUserOrGuest(authentication));
        return "lectures/detail";
    }

    /**
     * Serve an uploaded PDF (public, read-only).
     */
    @GetMapping("/lectures/{id}/file")
    public ResponseEntity<Resource> downloadPdf(@PathVariable Long id,
                                                @RequestParam(value = "download", required = false) String downloadParam) {
        LectureMaterial material = materialService.getMaterialById(id);
        if (material == null || material.getFilePath() == null) {
            return ResponseEntity.notFound().build();
        }
        try {
            Path filePath = materialService.getMaterialStorageLocation()
                    .resolve(material.getFilePath()).normalize();
            Resource resource = new UrlResource(filePath.toUri());
            if (!resource.exists()) {
                return ResponseEntity.notFound().build();
            }
            String downloadName = material.getFileName() == null ? "lecture.pdf" : material.getFileName();
            boolean download = "1".equals(downloadParam);
            return ResponseEntity.ok()
                    .contentType(MediaType.APPLICATION_PDF)
                    .header(HttpHeaders.CONTENT_DISPOSITION, (download ? "attachment" : "inline") + "; filename=\"" + downloadName + "\"")
                    .body(resource);
        } catch (MalformedURLException ex) {
            return ResponseEntity.notFound().build();
        }
    }

    private User currentUserOrGuest(Authentication authentication) {
        if (authentication != null && !authentication.getName().equals("anonymousUser")) {
            User currentUser = userService.findByUsername(authentication.getName());
            if (currentUser != null) {
                return currentUser;
            }
        }
        User guest = new User();
        guest.setFirstName("Guest");
        guest.setLastName("");
        guest.setUsername("guest");
        guest.setRole(UserRole.STUDENT);
        return guest;
    }
}
