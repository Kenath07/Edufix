package com.sliit.edufix.service;

import com.sliit.edufix.model.EmailVerificationStatus;
import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import com.sliit.edufix.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
public class CustomUserDetailsService implements UserDetailsService {

    @Autowired
    private UserRepository userRepository;

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new UsernameNotFoundException("User not found: " + username));

        // The account must be enabled and the email address must be verified
        boolean enabled = Boolean.TRUE.equals(user.getEnabled())
                && user.getEmailVerificationStatus() == EmailVerificationStatus.VERIFIED;

        List<SimpleGrantedAuthority> authorities = new ArrayList<>();
        authorities.add(new SimpleGrantedAuthority(user.getRole().name()));
        // The seeded first admin is SYSTEM_ADMINISTRATOR. Give it the
        // ADMINISTRATIVE_STAFF authority too, so one setup account can do
        // everything: /admin/** (tickets, users, templates, API key) and
        // /system-admin/** (user and role management). All other accounts
        // keep only their own role.
        if (user.getRole() == UserRole.SYSTEM_ADMINISTRATOR) {
            authorities.add(new SimpleGrantedAuthority(UserRole.ADMINISTRATIVE_STAFF.name()));
        }

        return new org.springframework.security.core.userdetails.User(
                user.getUsername(),
                user.getPassword(),
                enabled,
                true,
                true,
                true,
                authorities
        );
    }
}
