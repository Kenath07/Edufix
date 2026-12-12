package com.sliit.edufix.config;

// First admin seeder: creates the setup account on an empty database.

import com.sliit.edufix.model.EmailVerificationStatus;
import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.repository.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

/**
 * Creates the first admin account on a fresh (empty) database, so the
 * application is sign-in-able right after deploy with no manual step.
 *
 * Rules:
 * - Runs only when the users table is empty. An existing database is
 *   never touched: no new rows, no changes to existing accounts.
 * - Username, email and password come from environment variables
 *   (ADMIN_SEED_USERNAME / ADMIN_SEED_EMAIL / ADMIN_SEED_PASSWORD).
 *   Local defaults: adminui / adminui@edufix.local / pass1234 (demo copy).
 * - The account is SYSTEM_ADMINISTRATOR, enabled and VERIFIED, so
 *   it can sign in at once. CustomUserDetailsService also grants it
 *   the ADMINISTRATIVE_STAFF authority, so this one setup account
 *   can use /admin/** (tickets, users, templates, Groq API key)
 *   and /system-admin/** (user and role management). Change the
 *   password after first sign-in on a public server.
 */
@Component
public class FirstAdminSeeder implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(FirstAdminSeeder.class);

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Value("${admin.seed.username:adminui}")
    private String seedUsername;

    @Value("${admin.seed.email:adminui@edufix.local}")
    private String seedEmail;

    @Value("${admin.seed.password:pass1234}")
    private String seedPassword;

    @Override
    public void run(ApplicationArguments args) {
        if (userRepository.count() > 0) {
            return;
        }

        User admin = new User();
        admin.setUsername(seedUsername);
        admin.setEmail(seedEmail);
        admin.setPassword(passwordEncoder.encode(seedPassword));
        admin.setFirstName("EduFix");
        admin.setLastName("Admin");
        admin.setRole(UserRole.SYSTEM_ADMINISTRATOR);
        admin.setDepartment("Administration");
        admin.setEnabled(true);
        admin.setEmailVerificationStatus(EmailVerificationStatus.VERIFIED);
        userRepository.save(admin);

        log.info("First admin account created on empty database: username={} (password from ADMIN_SEED_PASSWORD). "
                + "Change this password after first sign-in on a public server.", seedUsername);
    }
}
