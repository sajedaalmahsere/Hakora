<%@ tag pageEncoding="UTF-8" body-content="empty" description="Order status badge (colour + text)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Usage: <hk:order-status order="${order}" /> --%>
<%@ attribute name="order" required="true" type="com.axsos.hakora.model.Order" %>
<c:set var="g" value="${order.statusGroup}" />
<span class="inline-flex items-center whitespace-nowrap rounded-md px-2.5 text-[13px] font-semibold leading-6
             ${order.orderStatus == 'PENDING' ? 'bg-amber-100 text-amber-900' : g == 'done' ? 'bg-brand-200 text-brand-900' : g == 'cancelled' ? 'bg-red-100 text-red-800' : 'bg-sky-100 text-sky-900'}"><c:out value="${order.statusLabel}" /></span>
