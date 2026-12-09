package com.axsos.hakora.service;

/** Thrown when someone registers with an email that already has an account. */
public class EmailTakenException extends RuntimeException {
    public EmailTakenException(String email) {
        super("Email already registered: " + email);
    }
}
