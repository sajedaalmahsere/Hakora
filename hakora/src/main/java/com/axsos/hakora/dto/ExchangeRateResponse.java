package com.axsos.hakora.dto;

import java.util.Map;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;

/**
 * The answer of https://open.er-api.com/v6/latest/ILS (read by ExchangeRateService).
 * Example: {"result":"success","base_code":"ILS","time_last_update_utc":"...","rates":{"JOD":0.21,"USD":0.30,...}}
 * rates: 1 ILS = X of that currency.
 * The API sends more fields than these; the others are ignored.
 * Not saved in the database.
 */
@JsonIgnoreProperties(ignoreUnknown = true)
public class ExchangeRateResponse {

    /** "success" or "error" */
    private String result;

    @JsonProperty("base_code")
    private String baseCode;

    @JsonProperty("time_last_update_utc")
    private String timeLastUpdateUtc;

    private Map<String, Double> rates;

    public String getResult() { return result; }
    public void setResult(String result) { this.result = result; }

    public String getBaseCode() { return baseCode; }
    public void setBaseCode(String baseCode) { this.baseCode = baseCode; }

    public String getTimeLastUpdateUtc() { return timeLastUpdateUtc; }
    public void setTimeLastUpdateUtc(String timeLastUpdateUtc) { this.timeLastUpdateUtc = timeLastUpdateUtc; }

    public Map<String, Double> getRates() { return rates; }
    public void setRates(Map<String, Double> rates) { this.rates = rates; }
}
