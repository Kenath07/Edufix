package com.sliit.edufix.service;

// User service: registration, roles and email verification.

import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class UserService {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private EmailService emailService;

    /**
     * Find a user by username
     */
    public User findByUsername(String username) {
        return userRepository.findByUsername(username).orElse(null);
    }

    /**
     * Find a user by email
     */
    public User findByEmail(String email) {
        return userRepository.findByEmail(email).orElse(null);
    }

    /**
     * Find a user by email verification token
     */
    public User findByVerificationToken(String token) {
        return userRepository.findByVerificationToken(token).orElse(null);
    }

    /**
     * Find a user by ID
     */
    public User findById(Long id) {
        return userRepository.findById(id).orElse(null);
    }

    /**
     * Get all users
     */
    public List<User> getAllUsers() {
        return userRepository.findAll();
    }

    /**
     * Get users by role
     */
    public List<User> findByRole(UserRole role) {
        return userRepository.findByRole(role);
    }

    /**
     * Get users by multiple roles
     */
    public List<User> findByRoles(List<UserRole> roles) {
        return userRepository.findByRoleIn(roles);
    }

    /**
     * Check if a username exists
     */
    public boolean usernameExists(String username) {
        return userRepository.findByUsername(username).isPresent();
    }

    /**
     * Check if an email exists
     */
    public boolean emailExists(String email) {
        return userRepository.findByEmail(email).isPresent();
    }

    /**
     * Save a user (create or update)
     */
    public User saveUser(User user) {
        // If this is a new user, encode the password and set created date
        if (user.getId() == null) {
            user.setPassword(passwordEncoder.encode(user.getPassword()));
            user.setCreatedAt(LocalDateTime.now());

            // Send welcome email for new users
            emailService.sendWelcomeEmail(user);
        } else {
            // For existing users, check if password was changed
            User existingUser = userRepository.findById(user.getId()).orElse(null);
            if (existingUser != null && !user.getPassword().equals(existingUser.getPassword())) {
                user.setPassword(passwordEncoder.encode(user.getPassword()));
            }
        }

        return userRepository.save(user);
    }

    /**
     * Create a new user with a specific role
     */
    public User createUser(String username, String password, String email, String firstName, String lastName, UserRole role) {
        User user = new User();
        user.setUsername(username);
        user.setPassword(passwordEncoder.encode(password));
        user.setEmail(email);
        user.setFirstName(firstName);
        user.setLastName(lastName);
        user.setRole(role);
        user.setEnabled(true);
        user.setCreatedAt(LocalDateTime.now());

        User savedUser = userRepository.save(user);

        // Send welcome email
        emailService.sendWelcomeEmail(savedUser);

        return savedUser;
    }

    /**
     * Update a user's profile
     */
    public User updateUserProfile(Long userId, String firstName, String lastName, String email) {
        User user = userRepository.findById(userId).orElse(null);
        if (user == null) {
            return null;
        }

        user.setFirstName(firstName);
        user.setLastName(lastName);
        user.setEmail(email);

        return userRepository.save(user);
    }

    /**
     * Change a user's password
     */
    public boolean changePassword(Long userId, String currentPassword, String newPassword) {
        User user = userRepository.findById(userId).orElse(null);
        if (user == null || !passwordEncoder.matches(currentPassword, user.getPassword())) {
            return false;
        }

        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);

        return true;
    }

    /**
     * Reset a user's password (admin function)
     */
    public boolean resetPassword(Long userId, String newPassword) {
        User user = userRepository.findById(userId).orElse(null);
        if (user == null) {
            return false;
        }

        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);

        return true;
    }

    /**
     * Enable or disable a user account
     */
    public boolean setUserEnabled(Long userId, boolean enabled) {
        User user = userRepository.findById(userId).orElse(null);
        if (user == null) {
            return false;
        }

        user.setEnabled(enabled);
        userRepository.save(user);

        return true;
    }

    /**
     * Change a user's role
     */
    public boolean changeUserRole(Long userId, UserRole newRole) {
        User user = userRepository.findById(userId).orElse(null);
        if (user == null) {
            return false;
        }

        user.setRole(newRole);
        userRepository.save(user);

        return true;
    }

    /**
     * Delete a user account
     */
    public boolean deleteUser(Long userId) {
        if (!userRepository.existsById(userId)) {
            return false;
        }

        userRepository.deleteById(userId);
        return true;
    }

    /**
     * Search users by name or username
     */
    public List<User> searchUsers(String query) {
        return userRepository.findByFirstNameContainingIgnoreCaseOrLastNameContainingIgnoreCaseOrUsernameContainingIgnoreCase(
                query, query, query
        );
    }

    /**
     * Get the number of users by role
     */
    public long countByRole(UserRole role) {
        return userRepository.countByRole(role);
    }

    /**
     * Get the total number of users
     */
    public long countAllUsers() {
        return userRepository.count();
    }

    /**
     * Get the number of active users
     */
    public long countActiveUsers() {
        return userRepository.countActiveUsers();
    }

    /**
     * Get active users by role
     */
    public List<User> findActiveUsersByRole(UserRole role) {
        return userRepository.findByRoleAndEnabledTrue(role);
    }

    /**
     * Get all active users
     */
    public List<User> findActiveUsers() {
        return userRepository.findByEnabledTrue();
    }

    /**
     * Get all inactive users
     */
    public List<User> findInactiveUsers() {
        return userRepository.findByEnabledFalse();
    }

    /**
     * Verify user credentials
     */
    public boolean verifyCredentials(String username, String password) {
        User user = userRepository.findByUsername(username).orElse(null);
        return user != null && passwordEncoder.matches(password, user.getPassword());
    }

    /**
     * Generate a password reset token (simplified version)
     */
    public String generatePasswordResetToken(String email) {
        User user = userRepository.findByEmail(email).orElse(null);
        if (user == null) {
            return null;
        }

        // In a real implementation, you would generate a secure token and store it with an expiration date
        String resetToken = java.util.UUID.randomUUID().toString();

        // Send password reset email
        emailService.sendPasswordResetEmail(user, resetToken);

        return resetToken;
    }

    /**
     * Reset password using a token (simplified version)
     */
    public boolean resetPasswordWithToken(String email, String token, String newPassword) {
        User user = userRepository.findByEmail(email).orElse(null);
        if (user == null) {
            return false;
        }

        // In a real implementation, you would validate the token and check expiration
        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);

        return true;
    }
}