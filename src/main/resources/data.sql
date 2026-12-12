CREATE DATABASE edufix_db;
USE edufix_db;

CREATE TABLE users (
                       id BIGINT PRIMARY KEY AUTO_INCREMENT,
                       username VARCHAR(50) UNIQUE NOT NULL,
                       password VARCHAR(100) NOT NULL,
                       email VARCHAR(100) UNIQUE NOT NULL,
                       first_name VARCHAR(50) NOT NULL,
                       last_name VARCHAR(50) NOT NULL,
                       role ENUM('STUDENT', 'LECTURER', 'SUPPORT_STAFF', 'ADMINISTRATIVE_STAFF', 'SYSTEM_ADMINISTRATOR', 'MANAGEMENT') NOT NULL,
                       enabled BOOLEAN DEFAULT TRUE,
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tickets (
                         id BIGINT PRIMARY KEY AUTO_INCREMENT,
                         title VARCHAR(200) NOT NULL,
                         description TEXT NOT NULL,
                         status ENUM('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED') DEFAULT 'OPEN',
                         priority ENUM('LOW', 'MEDIUM', 'HIGH') DEFAULT 'MEDIUM',
                         category ENUM('ACADEMIC', 'ADMINISTRATIVE', 'TECHNICAL', 'FINANCIAL', 'FACILITY', 'OTHER') NOT NULL,
                         created_by BIGINT NOT NULL,
                         assigned_to BIGINT,
                         created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                         updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                         FOREIGN KEY (created_by) REFERENCES users(id),
                         FOREIGN KEY (assigned_to) REFERENCES users(id)
);

CREATE TABLE ticket_replies (
                                id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                ticket_id BIGINT NOT NULL,
                                user_id BIGINT NOT NULL,
                                message TEXT NOT NULL,
                                is_internal_note BOOLEAN DEFAULT FALSE,
                                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                FOREIGN KEY (ticket_id) REFERENCES tickets(id),
                                FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE attachments (
                             id BIGINT PRIMARY KEY AUTO_INCREMENT,
                             ticket_id BIGINT NOT NULL,
                             file_name VARCHAR(255) NOT NULL,
                             file_path VARCHAR(500) NOT NULL,
                             uploaded_by BIGINT NOT NULL,
                             uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                             FOREIGN KEY (ticket_id) REFERENCES tickets(id),
                             FOREIGN KEY (uploaded_by) REFERENCES users(id)
);

CREATE TABLE response_templates (
                                    id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                    title VARCHAR(200) NOT NULL,
                                    content TEXT NOT NULL,
                                    category ENUM('ACADEMIC', 'ADMINISTRATIVE', 'TECHNICAL', 'FINANCIAL', 'FACILITY', 'OTHER') NOT NULL,
                                    created_by BIGINT NOT NULL,
                                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                    FOREIGN KEY (created_by) REFERENCES users(id)
);

drop table response_templates;
CREATE TABLE response_templates (
                                    id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                    title VARCHAR(200) NOT NULL,
                                    content TEXT NOT NULL,
                                    category ENUM('ACADEMIC', 'ADMINISTRATIVE', 'TECHNICAL', 'FINANCIAL', 'FACILITY', 'OTHER') NOT NULL,
                                    created_by BIGINT NOT NULL,
                                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                    usage_count INT DEFAULT 0, -- added column
                                    FOREIGN KEY (created_by) REFERENCES users(id)
);

-- Insert sample data
INSERT INTO users (username, password, email, first_name, last_name, role) VALUES
                                                                               ('student1', '$2a$10$rOzZUMs2hKcU0hX6Q2nzBeFqT1l5N4Qk8n5JkLm2Vd1N3vBxYyZz', 'student1@university.edu', 'John', 'Doe', 'STUDENT'),
                                                                               ('lecturer1', '$2a$10$rOzZUMs2hKcU0hX6Q2nzBeFqT1l5N4Qk8n5JkLm2Vd1N3vBxYyZz', 'lecturer1@university.edu', 'Jane', 'Smith', 'LECTURER'),
                                                                               ('support1', '$2a$10$rOzZUMs2hKcU0hX6Q2nzBeFqT1l5N4Qk8n5JkLm2Vd1N3vBxYyZz', 'support1@university.edu', 'Robert', 'Johnson', 'SUPPORT_STAFF'),
                                                                               ('admin1', '$2a$10$rOzZUMs2hKcU0hX6Q2nzBeFqT1l5N4Qk8n5JkLm2Vd1N3vBxYyZz', 'admin1@university.edu', 'Sarah', 'Williams', 'ADMINISTRATIVE_STAFF'),
                                                                               ('sysadmin1', '$2a$10$rOzZUMs2hKcU0hX6Q2nzBeFqT1l5N4Qk8n5JkLm2Vd1N3vBxYyZz', 'sysadmin1@university.edu', 'Michael', 'Brown', 'SYSTEM_ADMINISTRATOR'),
                                                                               ('management1', '$2a$10$rOzZUMs2hKcU0hX6Q2nzBeFqT1l5N4Qk8n5JkLm2Vd1N3vBxYyZz', 'management1@university.edu', 'Emily', 'Davis', 'MANAGEMENT');

INSERT INTO tickets (title, description, category, created_by, assigned_to, status, priority) VALUES
                                                                                                  ('Cannot access online course materials', 'I am unable to access the course materials for SE2030 on the learning platform.', 'TECHNICAL', 1, 3, 'IN_PROGRESS', 'HIGH'),
                                                                                                  ('Request for grade review', 'I would like to request a review of my grade for the recent assignment.', 'ACADEMIC', 1, 2, 'OPEN', 'MEDIUM'),
                                                                                                  ('Library access issues', 'My student ID card is not working for library access.', 'FACILITY', 1, 4, 'RESOLVED', 'LOW');

INSERT INTO ticket_replies (ticket_id, user_id, message, is_internal_note) VALUES
                                                                               (1, 3, 'Thank you for reporting this issue. We are looking into it.', FALSE),
                                                                               (1, 3, 'Internal note: Issue seems to be with the user account permissions. Need to check with sysadmin.', TRUE),
                                                                               (3, 4, 'Your library access has been restored. Please try your card again.', FALSE);

INSERT INTO response_templates (title, content, category, created_by) VALUES
                                                                          ('Password Reset', 'We have reset your password as requested. Your new temporary password is: temp123. Please change it after logging in.', 'TECHNICAL', 3),
                                                                          ('Grade Review Acknowledgement', 'Thank you for your grade review request. It has been forwarded to the course instructor who will respond within 5 working days.', 'ACADEMIC', 4);