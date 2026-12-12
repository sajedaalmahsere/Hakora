<%@ tag pageEncoding="UTF-8" body-content="empty" description="Order status badge (colour + text)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Usage: <hk:order-status order="${order}" /> --%>
<%@ attribute name="order" required="true" type="com.axsos.hakora.model.Order" %>
<c:set var="g" value="${order.statusGroup}" />
<span class="hk-chip hk-dot ${order.orderStatus == 'PENDING' ? 'bg-hk-honey text-hk-ink' : g == 'done' ? 'bg-hk-green text-white' : g == 'cancelled' ? 'bg-hk-pink text-hk-danger' : 'bg-hk-pale text-hk-ink'}"><c:out value="${order.statusLabel}" /></span>
