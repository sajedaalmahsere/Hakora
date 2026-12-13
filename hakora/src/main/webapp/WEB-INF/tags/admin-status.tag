<%@ tag pageEncoding="UTF-8" body-content="empty" description="Order status chip on the admin pages" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Usage: <hk:admin-status status="${row.status}" label="${row.statusLabel}" />

  Admin pages only (the buyer pages keep status-badge.tag, the seller pages order-status.tag).
  The text comes from the server (OrderStatus.label / filterLabel); this tag only picks the colour,
  and always shows the text too (never colour alone):
    PREPARING              honey tint
    READY                  lavender tint
    OUT_FOR_DELIVERY       mint tint
    DELIVERED, PICKED_UP   pale green
    CANCELLED              light red, dark red text
--%>
<%@ attribute name="status" required="true" %>
<%@ attribute name="label" required="true" %>
<c:choose>
  <c:when test="${status == 'PREPARING'}"><c:set var="chipCls" value="bg-hk-honey/40 text-hk-amber" /></c:when>
  <c:when test="${status == 'READY'}"><c:set var="chipCls" value="bg-hk-lav text-[#4A3D7A]" /></c:when>
  <c:when test="${status == 'OUT_FOR_DELIVERY'}"><c:set var="chipCls" value="bg-hk-mint/35 text-hk-ink" /></c:when>
  <c:when test="${status == 'DELIVERED' or status == 'PICKED_UP'}"><c:set var="chipCls" value="bg-hk-pale text-hk-green" /></c:when>
  <c:otherwise><c:set var="chipCls" value="bg-hk-pink text-hk-danger" /></c:otherwise>
</c:choose>
<span class="hk-chip hk-dot ${chipCls}"><c:out value="${label}" /></span>
