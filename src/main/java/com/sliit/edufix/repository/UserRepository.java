package com.sliit.edufix.repository;

import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByUsername(String username);
    Optional<User> findByEmail(String email);
    Optional<User> findByVerificationToken(String verificationToken);
    List<User> findByRole(UserRole role);
    List<User> findByRoleIn(List<UserRole> roles);
    boolean existsByUsername(String username);
    boolean existsByEmail(String email);

    @Query("SELECT u FROM User u WHERE u.role IN :roles ORDER BY u.firstName, u.lastName")
    List<User> findByRoles(@Param("roles") List<UserRole> roles);

    // Combined search method
    List<User> findByFirstNameContainingIgnoreCaseOrLastNameContainingIgnoreCaseOrUsernameContainingIgnoreCase(
            String firstName, String lastName, String username);

    // More specific search methods
    List<User> findByFirstNameContainingIgnoreCase(String firstName);
    List<User> findByLastNameContainingIgnoreCase(String lastName);
    List<User> findByUsernameContainingIgnoreCase(String username);

    long countByRole(UserRole role);

    // Paginated method to get recent users
    Page<User> findByOrderByCreatedAtDesc(Pageable pageable);

    // Updated methods to use 'enabled' instead of 'isActive'
    List<User> findByEnabledTrue();
    List<User> findByEnabledFalse();

    @Query("SELECT u FROM User u WHERE u.role = 'SUPPORT_STAFF' AND u.enabled = true ORDER BY u.firstName, u.lastName")
    List<User> findActiveSupportStaff();

    @Query("SELECT COUNT(u) FROM User u WHERE u.enabled = true")
    long countActiveUsers();

    @Query("SELECT u FROM User u WHERE u.emailVerificationStatus = 'VERIFIED'")
    List<User> findUsersWithVerifiedEmail();

    // Search users with multiple criteria
    @Query("SELECT u FROM User u WHERE " +
            "LOWER(u.firstName) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(u.lastName) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(u.username) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(u.email) LIKE LOWER(CONCAT('%', :query, '%'))")
    List<User> searchUsers(@Param("query") String query);

    // Paginated version of search
    @Query("SELECT u FROM User u WHERE " +
            "LOWER(u.firstName) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(u.lastName) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(u.username) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(u.email) LIKE LOWER(CONCAT('%', :query, '%'))")
    Page<User> searchUsers(@Param("query") String query, Pageable pageable);

    // Find users by role with pagination
    Page<User> findByRole(UserRole role, Pageable pageable);

    // Find active users by role - updated to use 'enabled'
    List<User> findByRoleAndEnabledTrue(UserRole role);

    // Find users created after a specific date
    List<User> findByCreatedAtAfter(java.time.LocalDateTime date);

    // Count users by active status and role - updated to use 'enabled'
    long countByEnabledTrueAndRole(UserRole role);
    long countByEnabledFalseAndRole(UserRole role);

    // Find users by multiple roles with pagination
    Page<User> findByRoleIn(List<UserRole> roles, Pageable pageable);

    // Find users by name pattern with pagination
    Page<User> findByFirstNameContainingIgnoreCaseOrLastNameContainingIgnoreCase(
            String firstName, String lastName, Pageable pageable);

    // Correct method using Spring Data JPA naming conventions
    Page<User> findTopByOrderByCreatedAtDesc(Pageable pageable);

    // Alternative implementation using @Query annotation
    @Query(value = "SELECT * FROM users ORDER BY created_at DESC LIMIT :limit", nativeQuery = true)
    List<User> findTopNUsers(@Param("limit") int limit);
}