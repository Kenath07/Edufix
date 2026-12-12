package com.sliit.edufix.config;

// Security config: role rules for every URL area.

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.util.matcher.AntPathRequestMatcher;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .authorizeRequests()
                .antMatchers("/", "/index", "/lectures", "/lectures/**", "/register", "/login", "/verify-email", "/api/username-check", "/api/ai/chat", "/about", "/faq", "/contact", "/privacy", "/terms", "/css/**", "/js/**", "/images/**", "/uploads/**", "/error", "/access-denied").permitAll()
                .antMatchers("/student/**").hasAuthority("STUDENT")
                .antMatchers("/lecturer/**").hasAuthority("LECTURER")
                .antMatchers("/support/**").hasAuthority("SUPPORT_STAFF")
                .antMatchers("/admin/**").hasAuthority("ADMINISTRATIVE_STAFF")
                .antMatchers("/system-admin/**").hasAuthority("SYSTEM_ADMINISTRATOR")
                .antMatchers("/management/**").hasAuthority("MANAGEMENT")
                .anyRequest().authenticated()
                .and()
                .formLogin()
                .loginPage("/login")
                .loginProcessingUrl("/login")
                .defaultSuccessUrl("/dashboard", true)
                .permitAll()
                .and()
                .logout()
                .logoutRequestMatcher(new AntPathRequestMatcher("/logout"))
                .logoutSuccessUrl("/login?logout")
                .invalidateHttpSession(true)
                .deleteCookies("JSESSIONID")
                .permitAll()
                .and()
                .exceptionHandling()
                .accessDeniedPage("/access-denied");

        return http.build();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
