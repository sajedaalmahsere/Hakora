package com.axsos.hakora.service;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.LocalDateTime;

import org.junit.jupiter.api.Test;

/**
 * Checks the "is it time to call the API again?" rule of ExchangeRateService.
 * These tests never call the real API.
 */
class ExchangeRateServiceTest {

    private final LocalDateTime now = LocalDateTime.of(2026, 12, 10, 12, 0);

    @Test
    void neverFetched_callsTheApi() {
        assertTrue(ExchangeRateService.needsRefresh(null, now));
    }

    @Test
    void fetchedOneMinuteAgo_doesNotCallAgain() {
        assertFalse(ExchangeRateService.needsRefresh(now.minusMinutes(1), now));
    }

    @Test
    void fetched23HoursAgo_doesNotCallAgain() {
        assertFalse(ExchangeRateService.needsRefresh(now.minusHours(23), now));
    }

    @Test
    void fetchedExactly24HoursAgo_callsAgain() {
        assertTrue(ExchangeRateService.needsRefresh(now.minusHours(24), now));
    }

    @Test
    void fetched25HoursAgo_callsAgain() {
        assertTrue(ExchangeRateService.needsRefresh(now.minusHours(25), now));
    }

    /** After a failure the service sets lastFetched 23 hours back, so it tries again after 1 hour. */
    @Test
    void afterFailure_waitsOneHour() {
        LocalDateTime failedAt = now;
        LocalDateTime lastFetched = failedAt.minusHours(
                ExchangeRateService.REFRESH_HOURS - ExchangeRateService.RETRY_AFTER_FAILURE_HOURS);

        assertFalse(ExchangeRateService.needsRefresh(lastFetched, failedAt.plusMinutes(30)));
        assertFalse(ExchangeRateService.needsRefresh(lastFetched, failedAt.plusMinutes(59)));
        assertTrue(ExchangeRateService.needsRefresh(lastFetched, failedAt.plusMinutes(60)));
        assertTrue(ExchangeRateService.needsRefresh(lastFetched, failedAt.plusMinutes(61)));
    }
}
