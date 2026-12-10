<%@ tag pageEncoding="UTF-8" body-content="empty" description="Order status badge in the buyer-dashboard design (colour + text)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Usage: <hk:status-badge order="${order}" />

  The TEXT comes from Order.getStatusLabel() -> OrderStatus.label(pickup): the only place where
  status labels are written (READY / DELIVERED depend on delivery or pickup).
  This tag only chooses the COLOUR, and always shows the text too (never colour alone):
    PENDING                                   honey, dark text
    ACCEPTED, PREPARING, READY, OUT_FOR_DELIVERY  light green, dark green text
    DELIVERED, PICKED_UP                      deep green, white text
    REJECTED, CANCELLED                       light red, red text
  (The seller pages keep using order-status.tag.)
--%>
<%@ attribute name="order" required="true" type="com.axsos.hakora.model.Order" %>
<c:set var="g" value="${order.statusGroup}" />
<c:choose>
  <c:when test="${order.orderStatus == 'PENDING'}"><c:set var="badgeCls" value="bg-[#F2C078] text-[#292D27]" /></c:when>
  <c:when test="${g == 'done'}"><c:set var="badgeCls" value="bg-[#285943] text-white" /></c:when>
  <c:when test="${g == 'cancelled'}"><c:set var="badgeCls" value="bg-[#A63A2E]/10 text-[#A63A2E]" /></c:when>
  <c:otherwise><c:set var="badgeCls" value="bg-[#E3F0E8] text-[#1E4433]" /></c:otherwise>
</c:choose>
<span data-live-badge="${order.id}" data-status="${order.orderStatus}" data-group="${g}" aria-live="polite"
      class="inline-flex items-center whitespace-nowrap rounded-full px-3 text-[13px] font-semibold leading-7 ${badgeCls}"><c:out value="${order.statusLabel}" /></span>
