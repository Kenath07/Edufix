package com.sliit.edufix.repository;

import com.sliit.edufix.model.ResponseTemplate;
import com.sliit.edufix.model.TicketCategory;
import com.sliit.edufix.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ResponseTemplateRepository extends JpaRepository<ResponseTemplate, Long> {

    /**
     * Find all response templates created by a specific user
     * @param createdBy the user who created the templates
     * @return list of response templates created by the user
     */
    List<ResponseTemplate> findByCreatedBy(User createdBy);

    /**
     * Find response templates by category
     * @param category the ticket category
     * @return list of response templates for the specified category
     */
    List<ResponseTemplate> findByCategory(TicketCategory category);

    /**
     * Find response templates by category and created user
     * @param category the ticket category
     * @param createdBy the user who created the templates
     * @return list of response templates matching both criteria
     */
    List<ResponseTemplate> findByCategoryAndCreatedBy(TicketCategory category, User createdBy);

    /**
     * Find response templates containing the search term in title or content
     * @param searchTerm the term to search for
     * @return list of response templates matching the search term
     */
    @Query("SELECT rt FROM ResponseTemplate rt WHERE LOWER(rt.title) LIKE LOWER(CONCAT('%', :searchTerm, '%')) OR LOWER(rt.content) LIKE LOWER(CONCAT('%', :searchTerm, '%'))")
    List<ResponseTemplate> findBySearchTerm(@Param("searchTerm") String searchTerm);

    /**
     * Find response templates by category with search term
     * @param category the ticket category
     * @param searchTerm the term to search for
     * @return list of response templates matching both criteria
     */
    @Query("SELECT rt FROM ResponseTemplate rt WHERE rt.category = :category AND (LOWER(rt.title) LIKE LOWER(CONCAT('%', :searchTerm, '%')) OR LOWER(rt.content) LIKE LOWER(CONCAT('%', :searchTerm, '%')))")
    List<ResponseTemplate> findByCategoryAndSearchTerm(@Param("category") TicketCategory category, @Param("searchTerm") String searchTerm);

    /**
     * Find the most frequently used response templates (by some metric)
     * @param limit the maximum number of templates to return
     * @return list of popular response templates
     */
    @Query(value = "SELECT rt.* FROM response_templates rt ORDER BY rt.usage_count DESC LIMIT :limit", nativeQuery = true)
    List<ResponseTemplate> findMostPopularTemplates(@Param("limit") int limit);

    /**
     * Find response templates created within a specific time period
     * @param startDate the start date of the period
     * @param endDate the end date of the period
     * @return list of response templates created within the period
     */
    @Query("SELECT rt FROM ResponseTemplate rt WHERE rt.createdAt BETWEEN :startDate AND :endDate")
    List<ResponseTemplate> findByCreatedAtBetween(@Param("startDate") java.time.LocalDateTime startDate, @Param("endDate") java.time.LocalDateTime endDate);

    /**
     * Count response templates by category
     * @param category the ticket category
     * @return count of response templates in the category
     */
    Long countByCategory(TicketCategory category);

    /**
     * Count response templates by user
     * @param createdBy the user who created the templates
     * @return count of response templates created by the user
     */
    Long countByCreatedBy(User createdBy);

    /**
     * Find response template by title (exact match)
     * @param title the exact title to search for
     * @return optional containing the response template if found
     */
    Optional<ResponseTemplate> findByTitle(String title);

    /**
     * Find response templates with similar titles
     * @param title the title to search for
     * @return list of response templates with similar titles
     */
    @Query("SELECT rt FROM ResponseTemplate rt WHERE LOWER(rt.title) LIKE LOWER(CONCAT('%', :title, '%'))")
    List<ResponseTemplate> findByTitleContainingIgnoreCase(@Param("title") String title);
}