package com.sliit.edufix.controller;

// Lecturer materials controller: CRUD with dead-video block on save.

import com.sliit.edufix.dto.LectureMaterialFormDto;
import com.sliit.edufix.model.LectureMaterial;
import com.sliit.edufix.model.LectureMaterialType;
import com.sliit.edufix.model.User;
import com.sliit.edufix.service.LectureMaterialService;
import com.sliit.edufix.service.UserService;
import com.sliit.edufix.service.VideoHealthService;
import com.sliit.edufix.service.YouTubeVideoValidator;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.validation.Valid;
import java.util.List;

/**
 * Lecturer-only CRUD for lecture materials. The route is under
 * /lecturer/** so the existing rule already allows LECTURER only.
 * Every change checks that the material belongs to this lecturer.
 */
@Controller
@RequestMapping("/lecturer/materials")
public class LecturerMaterialController {

    @Autowired
    private LectureMaterialService materialService;

    @Autowired
    private UserService userService;

    @Autowired
    private YouTubeVideoValidator youTubeVideoValidator;

    @Autowired
    private VideoHealthService videoHealthService;

    @GetMapping
    public String listMyMaterials(Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }
        List<LectureMaterial> materials = materialService.getMaterialsByLecturer(currentUser);
        model.addAttribute("materials", materials);
        model.addAttribute("videoHealth", videoHealthService.scanLecturerVideos(currentUser));
        model.addAttribute("currentUser", currentUser);
        return "lecturer/materials";
    }

    @GetMapping("/new")
    public String showCreateForm(Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }
        model.addAttribute("materialForm", new LectureMaterialFormDto());
        model.addAttribute("types", LectureMaterialType.values());
        model.addAttribute("currentUser", currentUser);
        model.addAttribute("isNew", true);
        return "lecturer/material-form";
    }

    @PostMapping
    public String createMaterial(@Valid @ModelAttribute("materialForm") LectureMaterialFormDto form,
                                  BindingResult bindingResult,
                                  @RequestParam(value = "file", required = false) MultipartFile file,
                                  Authentication authentication, Model model,
                                  RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        String error = validateForType(form, file, null);
        if (bindingResult.hasErrors() || error != null) {
            if (error != null) {
                model.addAttribute("error", error);
            }
            model.addAttribute("types", LectureMaterialType.values());
            model.addAttribute("currentUser", currentUser);
            model.addAttribute("isNew", true);
            return "lecturer/material-form";
        }

        LectureMaterial material = new LectureMaterial();
        applyForm(material, form, currentUser);
        materialService.saveMaterial(material, file);
        redirectAttributes.addFlashAttribute("message", "Lecture material created. Students can see it now.");
        return "redirect:/lecturer/materials";
    }

    @GetMapping("/{id}/edit")
    public String showEditForm(@PathVariable Long id, Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        LectureMaterial material = materialService.getMaterialById(id);
        if (currentUser == null || material == null) {
            return "redirect:/lecturer/materials";
        }
        if (!materialService.isOwner(material, currentUser)) {
            return "redirect:/access-denied";
        }

        LectureMaterialFormDto form = new LectureMaterialFormDto();
        form.setId(material.getId());
        form.setTitle(material.getTitle());
        form.setDescription(material.getDescription());
        form.setSubject(material.getSubject());
        form.setKeywords(material.getKeywords());
        form.setMaterialType(material.getMaterialType());
        form.setContentUrl(material.getContentUrl());

        model.addAttribute("materialForm", form);
        model.addAttribute("material", material);
        model.addAttribute("types", LectureMaterialType.values());
        model.addAttribute("currentUser", currentUser);
        model.addAttribute("isNew", false);
        return "lecturer/material-form";
    }

    @PostMapping("/{id}/edit")
    public String updateMaterial(@PathVariable Long id,
                                  @Valid @ModelAttribute("materialForm") LectureMaterialFormDto form,
                                  BindingResult bindingResult,
                                  @RequestParam(value = "file", required = false) MultipartFile file,
                                  Authentication authentication, Model model,
                                  RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        LectureMaterial material = materialService.getMaterialById(id);
        if (currentUser == null || material == null) {
            return "redirect:/lecturer/materials";
        }
        if (!materialService.isOwner(material, currentUser)) {
            return "redirect:/access-denied";
        }

        String error = validateForType(form, file, material);
        if (bindingResult.hasErrors() || error != null) {
            if (error != null) {
                model.addAttribute("error", error);
            }
            model.addAttribute("material", material);
            model.addAttribute("types", LectureMaterialType.values());
            model.addAttribute("currentUser", currentUser);
            model.addAttribute("isNew", false);
            return "lecturer/material-form";
        }

        applyForm(material, form, currentUser);
        materialService.saveMaterial(material, file);
        redirectAttributes.addFlashAttribute("message", "Lecture material updated.");
        return "redirect:/lecturer/materials";
    }

    @PostMapping("/{id}/delete")
    public String deleteMaterial(@PathVariable Long id, Authentication authentication,
                                  RedirectAttributes redirectAttributes) {
        User currentUser = userService.findByUsername(authentication.getName());
        LectureMaterial material = materialService.getMaterialById(id);
        if (currentUser == null || material == null) {
            return "redirect:/lecturer/materials";
        }
        if (!materialService.isOwner(material, currentUser)) {
            return "redirect:/access-denied";
        }
        materialService.deleteMaterial(material);
        redirectAttributes.addFlashAttribute("message", "Lecture material deleted.");
        return "redirect:/lecturer/materials";
    }

    private void applyForm(LectureMaterial material, LectureMaterialFormDto form, User lecturer) {
        material.setTitle(form.getTitle().trim());
        material.setDescription(form.getDescription().trim());
        material.setSubject(form.getSubject() == null ? "" : form.getSubject().trim());
        material.setKeywords(form.getKeywords() == null ? "" : form.getKeywords().trim());
        material.setMaterialType(form.getMaterialType());
        material.setContentUrl(form.getContentUrl() == null ? "" : form.getContentUrl().trim());
        material.setLecturer(lecturer);
    }

    /**
     * Type rules: VIDEO needs a link, BLOG needs a link,
     * PDF needs an upload on create (on update the old file stays),
     * ARTICLE needs no link or file.
     */
    private String validateForType(LectureMaterialFormDto form, MultipartFile file, LectureMaterial existing) {
        if (form.getMaterialType() == null) {
            return null; // Bean Validation already reports this.
        }
        boolean hasFile = file != null && !file.isEmpty();
        switch (form.getMaterialType()) {
            case VIDEO:
                if (isBlank(form.getContentUrl())) {
                    return "Please add the video link (for example a YouTube link).";
                }
                // Block a dead YouTube link before it is saved, so
                // students never open a "Video unavailable" player.
                String linkError = youTubeVideoValidator.validateVideoLink(form.getContentUrl());
                if (linkError != null) {
                    return linkError;
                }
                break;
            case BLOG:
                if (isBlank(form.getContentUrl())) {
                    return "Please add the blog link.";
                }
                break;
            case PDF:
                if (!hasFile && (existing == null || existing.getFilePath() == null)) {
                    return "Please upload a PDF file.";
                }
                if (hasFile) {
                    String name = file.getOriginalFilename() == null ? "" : file.getOriginalFilename().toLowerCase();
                    if (!name.endsWith(".pdf")) {
                        return "Only PDF files are allowed for a PDF material.";
                    }
                }
                break;
            case ARTICLE:
                break;
        }
        return null;
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
