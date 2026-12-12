package com.sliit.edufix.repository;

import com.sliit.edufix.model.LectureMaterial;
import com.sliit.edufix.model.LectureMaterialType;
import com.sliit.edufix.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface LectureMaterialRepository extends JpaRepository<LectureMaterial, Long> {

    /** Newest first, for the public Lectures page. */
    List<LectureMaterial> findAllByOrderByCreatedAtDesc();

    /** Materials of one lecturer, newest first (lecturer "My materials" page). */
    List<LectureMaterial> findByLecturerOrderByCreatedAtDesc(User lecturer);

    /** VIDEO materials of one lecturer (for the video health scan). */
    List<LectureMaterial> findByLecturerAndMaterialTypeOrderByTitleAsc(User lecturer, LectureMaterialType materialType);

    /** All VIDEO materials, title order (for the admin video health scan). */
    List<LectureMaterial> findByMaterialTypeOrderByTitleAsc(LectureMaterialType materialType);

    /**
     * Public search: matches the title, subject, keywords, description
     * or the lecturer name. One word can match several fields; several
     * words must all match somewhere (each word checks every field).
     */
    @Query("SELECT m FROM LectureMaterial m JOIN m.lecturer l WHERE " +
            "LOWER(m.title) LIKE :q0 OR LOWER(m.subject) LIKE :q0 OR " +
            "LOWER(m.keywords) LIKE :q0 OR LOWER(m.description) LIKE :q0 OR " +
            "LOWER(l.firstName) LIKE :q0 OR LOWER(l.lastName) LIKE :q0 " +
            "ORDER BY m.createdAt DESC")
    List<LectureMaterial> searchSingleWord(@Param("q0") String q0);

    /**
     * Multi-word search: every word must appear in at least one field.
     */
    @Query("SELECT m FROM LectureMaterial m JOIN m.lecturer l WHERE " +
            "(LOWER(m.title) LIKE :q0 OR LOWER(m.subject) LIKE :q0 OR " +
            " LOWER(m.keywords) LIKE :q0 OR LOWER(m.description) LIKE :q0 OR " +
            " LOWER(l.firstName) LIKE :q0 OR LOWER(l.lastName) LIKE :q0) AND " +
            "(LOWER(m.title) LIKE :q1 OR LOWER(m.subject) LIKE :q1 OR " +
            " LOWER(m.keywords) LIKE :q1 OR LOWER(m.description) LIKE :q1 OR " +
            " LOWER(l.firstName) LIKE :q1 OR LOWER(l.lastName) LIKE :q1) AND " +
            "(LOWER(m.title) LIKE :q2 OR LOWER(m.subject) LIKE :q2 OR " +
            " LOWER(m.keywords) LIKE :q2 OR LOWER(m.description) LIKE :q2 OR " +
            " LOWER(l.firstName) LIKE :q2 OR LOWER(l.lastName) LIKE :q2) AND " +
            "(LOWER(m.title) LIKE :q3 OR LOWER(m.subject) LIKE :q3 OR " +
            " LOWER(m.keywords) LIKE :q3 OR LOWER(m.description) LIKE :q3 OR " +
            " LOWER(l.firstName) LIKE :q3 OR LOWER(l.lastName) LIKE :q3) " +
            "ORDER BY m.createdAt DESC")
    List<LectureMaterial> searchFourWords(@Param("q0") String q0,
                                          @Param("q1") String q1,
                                          @Param("q2") String q2,
                                          @Param("q3") String q3);
}
