package com.sliit.edufix.model;

public enum TicketPriority {
    LOW,
    MEDIUM,
    HIGH;

    public String getLabel() {
        switch (this) {
            case LOW:
                return "Low";
            case MEDIUM:
                return "Medium";
            case HIGH:
                return "High";
            default:
                return name();
        }
    }
}
