package com.axsos.hakora.dto;

import java.math.BigDecimal;

/**
 * One bar of a small HTML/CSS chart on the admin pages.
 * Every number (value, percent, money) is calculated in AdminService – the JSP only shows them.
 */
public class BarItem {

    private String key;          // e.g. the status name "PREPARING" (chooses the chip colour) – may be null
    private String label;        // Arabic text under / next to the bar
    private String labelEn;      // English text, only for the weekday names (null otherwise)
    private String extra;        // small extra text, e.g. the day number "13"
    private long value;          // the count
    private int percent;         // bar size 0–100, calculated on the server
    private BigDecimal money = BigDecimal.ZERO; // e.g. the value of the orders of that day
    private boolean highlight;   // true = draw it dark (today's bar)

    /** An empty bar; fill it with the setters. */
    public BarItem() {
    }

    /** A bar with a label and a count (the percent is set later). */
    public BarItem(String key, String label, long value) {
        this.key = key;
        this.label = label;
        this.value = value;
    }

    /** The key, e.g. "PREPARING". */
    public String getKey() {
        return key;
    }

    /** Sets the key. */
    public void setKey(String key) {
        this.key = key;
    }

    /** The Arabic label. */
    public String getLabel() {
        return label;
    }

    /** Sets the Arabic label. */
    public void setLabel(String label) {
        this.label = label;
    }

    /** The English label (weekday names only). */
    public String getLabelEn() {
        return labelEn;
    }

    /** Sets the English label. */
    public void setLabelEn(String labelEn) {
        this.labelEn = labelEn;
    }

    /** Small extra text. */
    public String getExtra() {
        return extra;
    }

    /** Sets the small extra text. */
    public void setExtra(String extra) {
        this.extra = extra;
    }

    /** The count. */
    public long getValue() {
        return value;
    }

    /** Sets the count. */
    public void setValue(long value) {
        this.value = value;
    }

    /** Bar size in percent (0–100). */
    public int getPercent() {
        return percent;
    }

    /** Sets the bar size in percent. */
    public void setPercent(int percent) {
        this.percent = percent;
    }

    /** Money shown in the tooltip. */
    public BigDecimal getMoney() {
        return money;
    }

    /** Sets the money. */
    public void setMoney(BigDecimal money) {
        this.money = money;
    }

    /** True for the highlighted bar. */
    public boolean isHighlight() {
        return highlight;
    }

    /** Marks the bar as highlighted. */
    public void setHighlight(boolean highlight) {
        this.highlight = highlight;
    }
}
