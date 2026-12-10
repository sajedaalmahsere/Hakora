package com.axsos.hakora.service;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

import com.axsos.hakora.dto.ExchangeRateResponse;

/**
 * Approximate exchange rates for showing product prices in JOD, USD or EUR instead of ₪ (the visitor picks one).
 * DISPLAY ONLY: carts, orders and totals always use ₪ (PRODUCT.price) and never these rates.
 *
 * The rates come from a free API (open.er-api.com, "Rates By Exchange Rate API").
 * They change once a day, so the API is called at most once every 24 hours and the rates are
 * kept in memory (not in the database).
 *
 * If the API is down or answers with an error, the old rates are kept (if there are any) and the
 * next try is in 1 hour. getJodRate() / getUsdRate() / getEurRate() then return the old rates, or null when there
 * were never any rates – the pages then simply show ₪ only.
 */
@Service
public class ExchangeRateService {

    private static final Logger log = LoggerFactory.getLogger(ExchangeRateService.class);

    /** How long good rates are used before asking the API again. */
    static final int REFRESH_HOURS = 24;
    /** After a failed call, wait this long before trying again. */
    static final int RETRY_AFTER_FAILURE_HOURS = 1;
    /** A page must never wait long for the API: give up after 3 seconds. */
    private static final Duration TIMEOUT = Duration.ofSeconds(3);

    private final String url;
    private final RestClient restClient;

    private Double jodRate;          // 1 ILS = jodRate JOD, null until the first good answer
    private Double usdRate;          // 1 ILS = usdRate USD, null until the first good answer
    private Double eurRate;          // 1 ILS = eurRate EUR, null until the first good answer
    private LocalDateTime lastFetched; // when the API was last asked (null = never)

    public ExchangeRateService(@Value("${hakora.exchange.url}") String url) {
        this.url = url;

        SimpleClientHttpRequestFactory requestFactory = new SimpleClientHttpRequestFactory();
        requestFactory.setConnectTimeout(TIMEOUT);
        requestFactory.setReadTimeout(TIMEOUT);
        this.restClient = RestClient.builder().requestFactory(requestFactory).build();
    }

    /** 1 ILS = ? JOD, or null when no rate is known. */
    public Double getJodRate() {
        refreshIfNeeded();
        return jodRate;
    }

    /** 1 ILS = ? USD, or null when no rate is known. */
    public Double getUsdRate() {
        refreshIfNeeded();
        return usdRate;
    }

    /** 1 ILS = ? EUR, or null when no rate is known. */
    public Double getEurRate() {
        refreshIfNeeded();
        return eurRate;
    }

    /**
     * Asks the API again only when needed (see needsRefresh).
     * "synchronized": if two visitors open a page at the same moment, only one of them calls the API;
     * the other waits and then uses the new rates.
     */
    private synchronized void refreshIfNeeded() {
        LocalDateTime now = LocalDateTime.now();
        if (!needsRefresh(lastFetched, now)) {
            return;
        }

        try {
            ExchangeRateResponse response = restClient.get().uri(url).retrieve().body(ExchangeRateResponse.class);

            Double jod = null;
            Double usd = null;
            Double eur = null;
            if (response != null && "success".equals(response.getResult()) && response.getRates() != null) {
                Map<String, Double> rates = response.getRates();
                jod = rates.get("JOD");
                usd = rates.get("USD");
                eur = rates.get("EUR");
            }

            if (isGoodRate(jod) && isGoodRate(usd) && isGoodRate(eur)) {
                jodRate = jod;
                usdRate = usd;
                eurRate = eur;
                lastFetched = now;
                log.info("Exchange rate API called: 1 ILS = {} JOD, {} USD, {} EUR (rates from {})",
                        jod, usd, eur, response.getTimeLastUpdateUtc());
            } else {
                failed(now, "the answer had no JOD/USD/EUR rates");
            }
        } catch (Exception e) {
            // No connection, timeout, HTTP error, unreadable JSON...: the site must keep working.
            failed(now, e.getMessage());
        }
    }

    /** Keeps the old rates (if any) and makes the next try happen in 1 hour, not on every page view. */
    private void failed(LocalDateTime now, String reason) {
        lastFetched = now.minusHours(REFRESH_HOURS - RETRY_AFTER_FAILURE_HOURS);

        // Keep the warning to one short line (an HTTP error message can contain a whole HTML page).
        if (reason == null) {
            reason = "unknown error";
        }
        reason = reason.replaceAll("\\s+", " ");
        if (reason.length() > 150) {
            reason = reason.substring(0, 150) + "...";
        }
        log.warn("Exchange rate API call failed ({}); trying again in {} hour, showing {}",
                reason, RETRY_AFTER_FAILURE_HOURS, jodRate != null ? "the last known rates" : "₪ only");
    }

    private boolean isGoodRate(Double rate) {
        return rate != null && rate > 0;
    }

    /**
     * True when the API should be asked: never asked yet, or the last call is 24 hours old or more.
     * (After a failure lastFetched is set 23 hours back, so this becomes true again 1 hour later.)
     * Package-visible so ExchangeRateServiceTest can check it without calling the real API.
     */
    static boolean needsRefresh(LocalDateTime lastFetched, LocalDateTime now) {
        if (lastFetched == null) {
            return true;
        }
        LocalDateTime nextCall = lastFetched.plusHours(REFRESH_HOURS);
        return !now.isBefore(nextCall);
    }
}
