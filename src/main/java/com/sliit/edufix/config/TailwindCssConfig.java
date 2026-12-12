package com.sliit.edufix.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class TailwindCssConfig implements WebMvcConfigurer {

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        // Add resource handler for CSS files
        registry.addResourceHandler("/css/**")
                .addResourceLocations("classpath:/static/css/");

        // Add resource handler for JavaScript files
        registry.addResourceHandler("/js/**")
                .addResourceLocations("classpath:/static/js/");

        // Add resource handler for static images
        registry.addResourceHandler("/images/**")
                .addResourceLocations("classpath:/static/images/");

        // Add resource handler for uploaded files
        registry.addResourceHandler("/uploads/**")
                .addResourceLocations("file:./uploads/");

        // Add resource handler for other static resources
        registry.addResourceHandler("/resources/**")
                .addResourceLocations("classpath:/static/resources/");
    }
}