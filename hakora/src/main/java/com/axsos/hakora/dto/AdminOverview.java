package com.axsos.hakora.dto;

import java.util.ArrayList;
import java.util.List;

/**
 * Everything the admin overview page (/admin) shows, filled by AdminService.getOverview().
 */
public class AdminOverview {

    private AdminStats stats = new AdminStats();
    private List<BarItem> weekBars = new ArrayList<>();        // 7 days, oldest first, today last
    private List<BarItem> statusBars = new ArrayList<>();      // the 6 statuses, always in the same order
    private List<AdminProductRow> endingSoon = new ArrayList<>();
    private List<AdminOrderRow> latestOrders = new ArrayList<>();
    private List<AdminSellerRow> topSellers = new ArrayList<>();
    private List<AdminUserRow> latestUsers = new ArrayList<>();
    private List<BarItem> categoryBars = new ArrayList<>();
    private List<BarItem> cityBars = new ArrayList<>();

    /** The stat card numbers. */
    public AdminStats getStats() {
        return stats;
    }

    /** Sets the stat card numbers. */
    public void setStats(AdminStats stats) {
        this.stats = stats;
    }

    /** Orders of the last 7 days. */
    public List<BarItem> getWeekBars() {
        return weekBars;
    }

    /** Sets the 7-day bars. */
    public void setWeekBars(List<BarItem> weekBars) {
        this.weekBars = weekBars;
    }

    /** Orders per status. */
    public List<BarItem> getStatusBars() {
        return statusBars;
    }

    /** Sets the status bars. */
    public void setStatusBars(List<BarItem> statusBars) {
        this.statusBars = statusBars;
    }

    /** Up to 5 products with the fewest hours left. */
    public List<AdminProductRow> getEndingSoon() {
        return endingSoon;
    }

    /** Sets the products ending soon. */
    public void setEndingSoon(List<AdminProductRow> endingSoon) {
        this.endingSoon = endingSoon;
    }

    /** The newest orders. */
    public List<AdminOrderRow> getLatestOrders() {
        return latestOrders;
    }

    /** Sets the newest orders. */
    public void setLatestOrders(List<AdminOrderRow> latestOrders) {
        this.latestOrders = latestOrders;
    }

    /** The best stores by sales. */
    public List<AdminSellerRow> getTopSellers() {
        return topSellers;
    }

    /** Sets the best stores. */
    public void setTopSellers(List<AdminSellerRow> topSellers) {
        this.topSellers = topSellers;
    }

    /** The newest accounts. */
    public List<AdminUserRow> getLatestUsers() {
        return latestUsers;
    }

    /** Sets the newest accounts. */
    public void setLatestUsers(List<AdminUserRow> latestUsers) {
        this.latestUsers = latestUsers;
    }

    /** Products on show per category. */
    public List<BarItem> getCategoryBars() {
        return categoryBars;
    }

    /** Sets the category bars. */
    public void setCategoryBars(List<BarItem> categoryBars) {
        this.categoryBars = categoryBars;
    }

    /** Stores per city. */
    public List<BarItem> getCityBars() {
        return cityBars;
    }

    /** Sets the city bars. */
    public void setCityBars(List<BarItem> cityBars) {
        this.cityBars = cityBars;
    }
}
