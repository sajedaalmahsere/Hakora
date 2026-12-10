package com.axsos.hakora.dto;

/** The answer of the AI photo check, sent as JSON to product-ai.js (GET /products/{id}/ai-review). */
public class AiReviewResult {

    private final String error;       // null when it worked, otherwise a code the page translates, e.g. "busy"
    private final String takenAt;     // date saved inside the photo file, e.g. "2026-11-12T08:14", or null
    private final String reviewJson;  // Gemini's answer as JSON text, or null

    public AiReviewResult(String error, String takenAt, String reviewJson) {
        this.error = error;
        this.takenAt = takenAt;
        this.reviewJson = reviewJson;
    }

    public static AiReviewResult error(String code) {
        return new AiReviewResult(code, null, null);
    }

    public String getError() { return error; }
    public String getTakenAt() { return takenAt; }
    public String getReviewJson() { return reviewJson; }
}