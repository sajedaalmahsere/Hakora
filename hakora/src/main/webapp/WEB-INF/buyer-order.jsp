<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Buyer – Order details & tracking (GET /buyer/orders/{id}, BuyerController.orderDetails)
  Design: the ORDER CARD – one white card with the order's tracking, info and summary.

  Model:
    buyer    – the signed-in User (role BUYER)
    order    – this buyer's Order (the controller already checked the owner)
    steps    – List<OrderStep> for «تتبع الطلب» (OrderService.getBuyerTimeline):
               delivery 6 steps, pickup 5 steps; a rejected / cancelled order ends with a red step
    buyerTab – "orders" (active menu item)

  Cancel: POST /buyer/orders/{id}/cancel, shown only while PENDING, after a confirmation box.
  The server checks the owner and the status again before cancelling.
  order-live.js redraws [data-live-steps] with the same markup as the <li> below.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Header: highlights «مشترياتي» for a seller (buyers have no such link, so nothing changes for them) --%>
<c:set var="activeNav" value="purchases" />
<c:set var="pageTitle" value="الطلب #${order.id} | حاكورة" />
<c:set var="seller" value="${order.seller}" />
<c:set var="labelCls" value="text-[13px] text-hk-muted" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
<script src="${ctx}/js/order-live.js" data-url="${ctx}/buyer/orders/live" defer></script>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-[1280px] flex-col gap-6 px-5 pb-16 pt-6 md:px-10 lg:flex-row lg:items-start lg:gap-8 lg:px-20 lg:pt-10">
<%@ include file="/WEB-INF/partials/buyer-menu.jsp" %>

  <main class="flex min-w-0 flex-1 flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <article class="flex flex-col gap-6 rounded-[28px] bg-white p-5 shadow-card sm:p-8" aria-labelledby="orderTitle">

      <!-- ===================== Top row: icon · number · status · date | actions ===================== -->
      <header class="flex flex-wrap items-center justify-between gap-4">
        <div class="flex min-w-0 items-center gap-4">
          <span class="grid h-[52px] w-[52px] shrink-0 place-items-center rounded-2xl bg-hk-pale text-hk-green" aria-hidden="true">
            <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M21 8 12 3 3 8v8l9 5 9-5z"/><path d="m3 8 9 5 9-5M12 13v8"/></svg>
          </span>
          <div class="flex min-w-0 flex-col gap-1">
            <div class="flex flex-wrap items-center gap-2.5">
              <h1 id="orderTitle" class="text-2xl font-semibold leading-tight text-hk-ink">طلب #${order.id}</h1>
              <hk:status-badge order="${order}" />
            </div>
            <p class="text-sm text-hk-muted">بتاريخ <c:out value="${order.createdAtText}" /></p>
          </div>
        </div>
        <a href="${ctx}/buyer/orders" class="hk-btn hk-btn-sm hk-btn-secondary gap-1.5 px-4 text-sm">
          <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
          العودة إلى طلباتي
        </a>
      </header>

      <!-- ===================== «تتبع الطلب»: horizontal track ===================== -->
      <section aria-labelledby="stepsTitle" class="rounded-[22px] bg-hk-soft p-4 sm:p-6">
        <h2 id="stepsTitle" class="mb-5 text-lg font-semibold text-hk-ink" data-i18n="order.track"></h2>
        <div class="-mx-1 overflow-x-auto pb-1">
          <ol class="flex" data-live-steps="${order.id}">
            <c:forEach var="st" items="${steps}" varStatus="loop">
              <c:choose>
                <c:when test="${st.stopped}"><c:set var="dotCls" value="bg-hk-danger text-white" /></c:when>
                <c:when test="${st.done}"><c:set var="dotCls" value="bg-hk-green text-white" /></c:when>
                <c:when test="${st.current}"><c:set var="dotCls" value="bg-white text-hk-ink ring-4 ring-hk-honey" /></c:when>
                <c:otherwise><c:set var="dotCls" value="bg-white text-hk-muted ring-1 ring-hk-strong" /></c:otherwise>
              </c:choose>
              <li class="relative flex min-w-[68px] flex-1 flex-col items-center gap-2 text-center" ${st.current ? 'aria-current="step"' : ''}>
                <c:if test="${not loop.first}"><span class="absolute -start-1/2 top-[17px] h-0.5 w-full ${st.done or st.current or st.stopped ? 'bg-hk-green' : 'bg-hk-divider'}" aria-hidden="true"></span></c:if>
                <span class="relative grid h-9 w-9 shrink-0 place-items-center rounded-full text-sm font-semibold ${dotCls}">
                  <c:choose>
                    <c:when test="${st.stopped}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg></c:when>
                    <c:when test="${st.done}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg><span class="sr-only">تمّت:</span></c:when>
                    <c:otherwise>${st.number}</c:otherwise>
                  </c:choose>
                </span>
                <span class="px-1 text-xs leading-snug sm:text-[13px] ${st.stopped ? 'font-semibold text-hk-danger' : st.current ? 'font-semibold text-hk-ink' : st.done ? 'text-hk-text' : 'text-hk-muted'}"><c:out value="${st.label}" /></span>
              </li>
            </c:forEach>
          </ol>
        </div>

        <c:if test="${order.cancellableByBuyer}">
          <div class="mt-5 flex flex-col gap-3 border-t border-hk-divider pt-4" data-live-cancel="${order.id}">
            <p class="text-sm text-hk-muted">يمكنك إلغاء الطلب ما دام قيد التحضير ولم يصبح جاهزاً.</p>
            <%-- Confirmation box without JavaScript: «إلغاء الطلب» opens it, «لا، أبقِ الطلب» closes it. --%>
            <details class="group">
              <summary class="inline-flex min-h-[42px] cursor-pointer list-none items-center rounded-full border border-hk-danger bg-white px-5 text-sm font-semibold text-hk-danger transition hover:bg-hk-pink group-open:hidden [&::-webkit-details-marker]:hidden">إلغاء الطلب</summary>
              <div role="alertdialog" aria-labelledby="cxTitle" aria-describedby="cxText" class="flex max-w-md flex-col gap-3 rounded-2xl bg-hk-pink p-4">
                <p id="cxTitle" class="font-semibold text-hk-danger">هل تريد إلغاء هذا الطلب؟</p>
                <p id="cxText" class="text-sm">سيتم إبلاغ البائع ولا يمكن التراجع.</p>
                <form action="${ctx}/buyer/orders/${order.id}/cancel" method="post">
                  <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                  <button type="submit" class="min-h-[52px] w-full rounded-full bg-hk-danger font-semibold text-white transition hover:bg-hk-danger/90">نعم، ألغِ الطلب</button>
                </form>
                <a href="${ctx}/buyer/orders/${order.id}" onclick="this.closest('details').open = false; return false;"
                   class="grid min-h-[52px] place-items-center rounded-full border border-hk-strong bg-white font-semibold text-hk-ink transition hover:bg-hk-soft">لا، أبقِ الطلب</a>
              </div>
            </details>
          </div>
        </c:if>
      </section>

      <!-- ===================== Info columns ===================== -->
      <div class="grid gap-5 sm:grid-cols-3">
        <div class="flex flex-col gap-1">
          <span class="${labelCls}" data-i18n="order.seller"></span>
          <span class="font-semibold"><c:out value="${seller.businessName}" /></span>
        </div>

        <%-- Delivery: the address as it was when the order was placed (copied into the order), so editing
             or deleting the saved address later does not change this order. Pickup: the seller's place. --%>
        <div class="flex flex-col gap-1">
          <c:choose>
            <c:when test="${order.pickup}">
              <span class="${labelCls}">مكان الاستلام</span>
              <address class="flex flex-col gap-0.5 not-italic">
                <c:if test="${not empty seller.city or not empty seller.address}">
                  <span class="font-semibold"><c:out value="${seller.city}" /><c:if test="${not empty seller.city and not empty seller.address}">، </c:if><c:out value="${seller.address}" /></span>
                </c:if>
                <c:if test="${not empty seller.user.phone}">
                  <span class="text-sm">هاتف البائع: <a href="tel:${seller.user.phone}" dir="ltr" class="font-semibold text-hk-green underline underline-offset-4"><c:out value="${seller.user.phone}" /></a></span>
                </c:if>
              </address>
            </c:when>
            <c:otherwise>
              <span class="${labelCls}">عنوان التوصيل</span>
              <address class="flex flex-col gap-0.5 not-italic">
                <span class="font-semibold"><c:out value="${order.deliveryCity}" /><c:if test="${not empty order.deliveryStreet}"> · <c:out value="${order.deliveryStreet}" /></c:if></span>
                <span class="text-sm text-hk-muted"><c:out value="${order.deliveryDetails}" /></span>
                <span class="text-sm">المستلم: <c:out value="${order.recipientName}" /> · <span dir="ltr"><c:out value="${order.recipientPhone}" /></span></span>
              </address>
            </c:otherwise>
          </c:choose>
        </div>

        <div class="flex flex-col items-start gap-1">
          <span class="${labelCls}">الدفع</span>
          <span class="font-semibold"><c:out value="${order.paymentLabel}" /></span>
          <span class="hk-chip mt-1 bg-hk-honey px-3 font-medium text-hk-ink">غير مدفوع بعد</span>
        </div>
      </div>

      <c:if test="${not order.pickup and not empty order.deliveryInstructions}">
        <p class="rounded-2xl bg-hk-soft px-4 py-3 text-[15px]"><strong class="font-semibold">تعليمات التوصيل:</strong> <c:out value="${order.deliveryInstructions}" /></p>
      </c:if>

      <!-- ===================== «ملخص الطلب» ===================== -->
      <section aria-labelledby="itemsTitle" class="rounded-[22px] bg-hk-soft p-4 sm:p-6">
        <h2 id="itemsTitle" class="mb-2 text-lg font-semibold text-hk-ink" data-i18n="order.summary"></h2>
        <ul class="divide-y divide-hk-divider">
          <c:forEach var="it" items="${order.orderItems}">
            <li class="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1 py-3">
              <span class="min-w-0">
                <span class="font-semibold">${it.quantity} × <c:out value="${it.product.name}" /></span>
                <span class="text-sm text-hk-muted">(<fmt:formatNumber value="${it.unitPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty it.product.unit}"> / <c:out value="${it.product.unit}" /></c:if>)</span>
              </span>
              <span class="whitespace-nowrap font-semibold"><fmt:formatNumber value="${it.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
            </li>
          </c:forEach>
        </ul>
        <p class="mt-1 flex items-center justify-between border-t border-hk-divider pt-4">
          <span class="text-lg font-semibold">المجموع</span>
          <span class="text-[28px] font-semibold leading-none text-hk-ink"><fmt:formatNumber value="${order.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
        </p>
      </section>
    </article>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
