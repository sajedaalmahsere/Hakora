<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Seller – Orders (GET /seller/orders?filter=new|progress|done|closed|all, SellerController.orders)
  Model: seller, orders (already filtered), filter, totalCount, newCount, progressCount, doneCount, closedCount
  Only orders that contain this seller's products.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="الطلبات | حاكورة" />
<c:set var="chipOn" value="border-brand-700 bg-brand-700 text-white" />
<c:set var="chipOff" value="border-brand-200 bg-white text-brand-900 hover:border-brand-500" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:flex-row lg:items-start lg:gap-8 lg:px-10 lg:pt-10">
<%@ include file="/WEB-INF/partials/seller-menu.jsp" %>

  <main class="flex min-w-0 flex-1 flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header>
      <h1 class="heading text-3xl font-bold leading-tight text-brand-700">الطلبات</h1>
      <p class="mt-1.5 text-brand-600/80">الطلبات التي تحتوي على منتجاتك فقط.</p>
    </header>

    <!-- Filter (links, so it works without JavaScript) -->
    <nav aria-label="تصفية الطلبات" class="flex gap-2 overflow-x-auto pb-1">
      <%-- value:label --%>
      <c:forTokens var="entry" delims="," items="new:جديدة,progress:قيد التنفيذ,done:مكتملة,closed:ملغاة ومرفوضة,all:الكل">
        <c:set var="key" value="${fn:substringBefore(entry, ':')}" />
        <c:set var="count" value="${key == 'new' ? newCount : key == 'progress' ? progressCount : key == 'done' ? doneCount : key == 'closed' ? closedCount : totalCount}" />
        <a href="${ctx}/seller/orders?filter=${key}" ${filter == key ? 'aria-current="page"' : ''}
           class="flex h-11 shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-4 text-sm font-semibold transition ${filter == key ? chipOn : chipOff}">
          ${fn:substringAfter(entry, ':')} <span class="font-medium opacity-80">(${count})</span>
        </a>
      </c:forTokens>
    </nav>

    <c:choose>
      <c:when test="${totalCount == 0}">
        <div class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-brand-200 bg-brand-50/60 px-6 py-12 text-center">
          <h2 class="text-xl font-bold text-brand-700">لا توجد طلبات بعد</h2>
          <p class="max-w-md text-brand-600/80">عندما يطلب أحد المشترين من منتجاتك ستظهر طلباته هنا.</p>
        </div>
      </c:when>
      <c:when test="${empty orders}">
        <div class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-brand-200 px-6 py-10 text-center">
          <p class="text-brand-600/80">لا توجد طلبات هنا.</p>
          <a href="${ctx}/seller/orders?filter=all" class="grid h-11 place-items-center rounded-xl border border-brand-700 px-5 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">عرض كل الطلبات</a>
        </div>
      </c:when>
      <c:otherwise>
        <ul class="flex flex-col gap-4">
          <c:forEach var="o" items="${orders}">
            <li class="flex flex-col gap-3 rounded-2xl border bg-white p-4 sm:p-5 ${o.orderStatus == 'PREPARING' ? 'border-amber-300' : 'border-brand-100'}">
              <div class="flex flex-wrap items-center gap-x-3 gap-y-2">
                <span class="text-[17px] font-bold">طلب #${o.id}</span>
                <hk:order-status order="${o}" />
                <span class="text-[13px] text-brand-600/80 sm:ms-auto"><c:out value="${o.createdAtText}" /></span>
                <a href="${ctx}/seller/orders/${o.id}" class="grid h-10 place-items-center rounded-lg border border-brand-700 px-3 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">التفاصيل</a>
              </div>

              <p class="text-[15px]">
                <strong><c:out value="${o.customer.fullName}" /></strong> · ${o.fulfillmentLabel}
                <c:if test="${not o.pickup}"><span class="text-brand-600/80"> · <c:out value="${o.deliveryCity}" />، <c:out value="${o.deliveryStreet}" /></span></c:if>
              </p>

              <ul class="flex flex-col gap-1.5 rounded-xl bg-brand-50 px-4 py-3 text-sm">
                <c:forEach var="it" items="${o.orderItems}">
                  <li class="flex justify-between gap-3">
                    <span>${it.quantity} × <c:out value="${it.product.name}" /></span>
                    <span class="whitespace-nowrap font-semibold"><fmt:formatNumber value="${it.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
                  </li>
                </c:forEach>
                <li class="flex justify-between gap-3 border-t border-brand-200 pt-1.5 font-bold">
                  <span>مجموع الطلب</span>
                  <span><fmt:formatNumber value="${o.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
                </li>
              </ul>
            </li>
          </c:forEach>
        </ul>
      </c:otherwise>
    </c:choose>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>