package com.sliit.edufix.model;

public enum UserRole {
    STUDENT,
    LECTURER,
    SUPPORT_STAFF,
    ADMINISTRATIVE_STAFF,
    SYSTEM_ADMINISTRATOR,
    MANAGEMENT;

        /**
     * True when this role can do the full administrative setup work:
     * the administrative-staff pages (tickets, users, templates and the
     * Groq API key card) and the system-administrator pages (user and
     * role management). The seeded first admin on an empty database is
     * SYSTEM_ADMINISTRATOR, so it gets both authorities. Existing
     * ADMINISTRATIVE_STAFF and SYSTEM_ADMINISTRATOR accounts keep their
     * single role and are not changed.
     */
    public boolean canSetupApp() {
        return this == ADMINISTRATIVE_STAFF || this == SYSTEM_ADMINISTRATOR;
    }

    public String getLabel() {
        switch (this) {
            case STUDENT:
                return "Student";
            case LECTURER:
                return "Lecturer";
            case SUPPORT_STAFF:
                return "Support staff";
            case ADMINISTRATIVE_STAFF:
                return "Administrative staff";
            case SYSTEM_ADMINISTRATOR:
                return "System administrator";
            case MANAGEMENT:
                return "Management";
            default:
                return name();
        }
    }
}
