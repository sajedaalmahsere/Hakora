<%@ tag pageEncoding="UTF-8" body-content="empty" description="One order in a list (card on mobile, row on wider screens)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%-- Usage: <hk:order-row order="${order}" />   (inside a <ul>) --%>
<%@ attribute name="order" required="true" type="com.axsos.hakora.model.Order" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="n" value="${fn:length(order.orderItems)}" />
<li class="flex flex-col gap-3 rounded-2xl border border-brand-100 bg-white p-4 sm:flex-row sm:items-center sm:gap-6">
  <div class="flex min-w-0 flex-1 flex-col gap-1">
    <div class="flex flex-wrap items-center gap-x-3 gap-y-1">
      <span class="font-bold">طلب #${order.id}</span>
      <hk:order-status order="${order}" />
    </div>
    <p class="text-sm text-brand-600/80">
      <c:out value="${order.createdAtText}" /> · <c:out value="${order.seller.businessName}" /> ·
      <c:choose><c:when test="${n == 1}">منتج واحد</c:when><c:when test="${n == 2}">منتجان</c:when><c:otherwise>${n} منتجات</c:otherwise></c:choose>
    </p>
    <p class="text-sm text-brand-600/80">${order.fulfillmentLabel} · ${order.paymentLabel}</p>
  </div>
  <div class="flex items-center justify-between gap-4 sm:flex-col sm:items-end sm:gap-1.5">
    <span class="whitespace-nowrap text-lg font-bold"><fmt:formatNumber value="${order.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
    <a href="${ctx}/buyer/orders/${order.id}" class="grid h-11 place-items-center whitespace-nowrap rounded-xl border border-brand-700 px-4 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">عرض التفاصيل</a>
  </div>
</li>
