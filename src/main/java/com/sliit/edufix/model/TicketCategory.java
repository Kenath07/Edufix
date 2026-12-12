package com.sliit.edufix.model;

public enum TicketCategory {
    ACADEMIC,
    ADMINISTRATIVE,
    TECHNICAL,
    FINANCIAL,
    FACILITY,
    OTHER;

    public String getName() {
        return name();
    }

    public String getLabel() {
        String lower = name().substring(1).toLowerCase();
        return name().charAt(0) + lower;
    }
}
