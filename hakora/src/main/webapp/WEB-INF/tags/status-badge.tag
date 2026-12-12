<%@ tag pageEncoding="UTF-8" body-content="empty" description="Order status chip (dot + text) (colour + text)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Usage: <hk:status-badge order="${order}" />

  The TEXT comes from Order.getStatusLabel() -> OrderStatus.label(pickup): the only place where
  status labels are written (READY / DELIVERED depend on delivery or pickup).
  This tag only chooses the COLOUR, and always shows the text too (never colour alone):
    PENDING                                   honey, dark text  (same classes as order-live.js)
    ACCEPTED, PREPARING, READY, OUT_FOR_DELIVERY  light green, dark green text
    DELIVERED, PICKED_UP                      deep green, white text
    REJECTED, CANCELLED                       light red, red text
  (The seller pages keep using order-status.tag.)
--%>
<%@ attribute name="order" required="true" type="com.axsos.hakora.model.Order" %>
<c:set var="g" value="${order.statusGroup}" />
<c:choose>
  <c:when test="${order.orderStatus == 'PENDING'}"><c:set var="badgeCls" value="bg-hk-honey text-hk-ink" /></c:when>
  <c:when test="${g == 'done'}"><c:set var="badgeCls" value="bg-hk-green text-white" /></c:when>
  <c:when test="${g == 'cancelled'}"><c:set var="badgeCls" value="bg-hk-pink text-hk-danger" /></c:when>
  <c:otherwise><c:set var="badgeCls" value="bg-hk-pale text-hk-ink" /></c:otherwise>
</c:choose>
<span data-live-badge="${order.id}" data-status="${order.orderStatus}" data-group="${g}" aria-live="polite"
      class="hk-chip hk-dot ${badgeCls}"><c:out value="${order.statusLabel}" /></span>
