package com.axsos.hakora.model;

/**
 * All statuses an order can have. The database stores the name as text (e.g. "PENDING").
 *
 * Flow (the seller moves it forward):
 *   PREPARING (the starting status: there is no accept / reject)
 *   PREPARING -> READY -> OUT_FOR_DELIVERY (delivery) or PICKED_UP (pickup)
 *   OUT_FOR_DELIVERY -> DELIVERED
 * The buyer may cancel only while PREPARING.
 * PENDING, ACCEPTED and REJECTED are no longer used; they stay only so that old orders can still be read.
 */
public enum OrderStatus {
    PENDING, ACCEPTED, PREPARING, READY, OUT_FOR_DELIVERY, DELIVERED, PICKED_UP, REJECTED, CANCELLED;

    /** Arabic label. READY depends on delivery or pickup. */
    public String label(boolean pickup) {
        switch (this) {
            case PENDING: return "بانتظار التأكيد";
            case ACCEPTED: return "مقبول";
            case PREPARING: return "قيد التحضير";
            case READY: return pickup ? "جاهز للاستلام" : "جاهز للتوصيل";
            case OUT_FOR_DELIVERY: return "في الطريق";
            case DELIVERED: return "تم التسليم";
            case PICKED_UP: return "تم الاستلام";
            case REJECTED: return "مرفوض";
            default: return "ملغي";
        }
    }

    /**
     * Label in the «الحالة:» filter of «طلباتي». One entry covers delivery and pickup orders,
     * so READY gets a short label that fits both.
     */
    public String filterLabel() {
        if (this == READY) {
            return "جاهز";
        }
        return label(false);
    }

    /** "active", "done" or "cancelled" – used by the badge colours. */
    public String group() {
        if (this == DELIVERED || this == PICKED_UP) {
            return "done";
        }
        if (this == REJECTED || this == CANCELLED) {
            return "cancelled";
        }
        return "active";
    }
}
