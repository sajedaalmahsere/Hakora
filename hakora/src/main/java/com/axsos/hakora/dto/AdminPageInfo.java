package com.axsos.hakora.dto;

/**
 * Which part of a long admin list is shown (20 rows per page).
 * Used for «عرض X–Y من N» and the «السابق / التالي» links.
 */
public class AdminPageInfo {

    private int page;        // the shown page, from 1
    private int totalPages;  // at least 1 (also when the list is empty)
    private int from;        // number of the first shown row (0 when the list is empty)
    private int to;          // number of the last shown row
    private int total;       // all rows of the list

    /** Calculates everything from the list size, the page size and the asked page (kept between 1 and the last page). */
    public AdminPageInfo(int total, int pageSize, int askedPage) {
        this.total = total;
        this.totalPages = (total + pageSize - 1) / pageSize;
        if (this.totalPages < 1) {
            this.totalPages = 1;
        }
        this.page = askedPage;
        if (this.page < 1) {
            this.page = 1;
        }
        if (this.page > this.totalPages) {
            this.page = this.totalPages;
        }
        if (total == 0) {
            this.from = 0;
            this.to = 0;
        } else {
            this.from = (this.page - 1) * pageSize + 1;
            this.to = Math.min(this.page * pageSize, total);
        }
    }

    /** The shown page (from 1). */
    public int getPage() {
        return page;
    }

    /** How many pages there are (at least 1). */
    public int getTotalPages() {
        return totalPages;
    }

    /** Number of the first shown row (0 when empty). */
    public int getFrom() {
        return from;
    }

    /** Number of the last shown row. */
    public int getTo() {
        return to;
    }

    /** All rows of the list. */
    public int getTotal() {
        return total;
    }

    /** True when there is a page before this one. */
    public boolean isHasPrevious() {
        return page > 1;
    }

    /** True when there is a page after this one. */
    public boolean isHasNext() {
        return page < totalPages;
    }
}
