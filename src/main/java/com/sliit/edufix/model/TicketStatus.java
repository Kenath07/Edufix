package com.sliit.edufix.model;

public enum TicketStatus {
    OPEN,
    IN_PROGRESS,
    RESOLVED,
    CLOSED;

    public String getLabel() {
        switch (this) {
            case IN_PROGRESS:
                return "In progress";
            case OPEN:
                return "Open";
            case RESOLVED:
                return "Resolved";
            case CLOSED:
                return "Closed";
            default:
                return name();
        }
    }
}
