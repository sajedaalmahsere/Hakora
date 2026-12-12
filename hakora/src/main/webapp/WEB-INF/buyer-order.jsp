<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Buyer – Order details & tracking (GET /buyer/orders/{id}, BuyerController.orderDetails)
  Design: "Buyer dashboard · Desktop" – order tracking

  Model:
    buyer    – the signed-in User (role BUYER)
    order    – this buyer's Order (the controller already checked the owner)
    steps    – List<OrderStep> for «مراحل الطلب» (OrderService.getBuyerTimeline):
               delivery 6 steps, pickup 5 steps; a rejected / cancelled order ends with a red step
    buyerTab – "orders" (active menu item)

  Cancel: POST /buyer/orders/{id}/cancel, shown only while PENDING, after a confirmation box.
  The server checks the owner and the status again before cancelling.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="الطلب #${order.id} | حاكورة" />
<c:set var="seller" value="${order.seller}" />
<c:set var="cardCls" value="rounded-2xl border border-[#D5E6DC] bg-white p-5" />
<c:set var="headingCls" value="font-['El_Messiri'] font-bold text-[#285943]" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
<%@ include file="/WEB-INF/partials/design-fonts.jsp" %>
<script src="${ctx}/js/order-live.js" data-url="${ctx}/buyer/orders/live" defer></script>
</head>
<body class="min-h-screen bg-white font-sans text-[#292D27] antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-[1280px] flex-col gap-6 px-5 pb-16 pt-6 md:px-10 lg:flex-row lg:items-start lg:gap-8 lg:px-20 lg:pt-10">
<%@ include file="/WEB-INF/partials/buyer-menu.jsp" %>

  <main class="flex min-w-0 flex-1 flex-col gap-6">
    <a href="${ctx}/buyer/orders" class="flex h-11 items-center gap-1.5 self-start text-sm font-semibold text-[#285943] underline-offset-4 hover:underline">
      <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
      العودة إلى طلباتي
    </a>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header class="flex flex-col gap-1.5">
      <div class="flex flex-wrap items-center gap-3">
        <h1 class="${headingCls} text-3xl leading-tight">الطلب #${order.id}</h1>
        <hk:status-badge order="${order}" />
      </div>
      <p class="text-[#5C6157]">بتاريخ <c:out value="${order.createdAtText}" /></p>
    </header>

    <div class="grid items-start gap-6 xl:grid-cols-[minmax(0,1fr)_340px]">
      <div class="flex min-w-0 flex-col gap-6">

        <!-- ===================== Seller + items ===================== -->
        <section aria-labelledby="itemsTitle" class="${cardCls}">
          <div class="mb-2 flex flex-wrap items-baseline justify-between gap-2">
            <h2 id="itemsTitle" class="${headingCls} text-xl">المنتجات</h2>
            <p class="text-sm text-[#5C6157]">البائع: <span class="font-semibold text-[#292D27]"><c:out value="${seller.businessName}" /></span></p>
          </div>
          <ul class="divide-y divide-[#D5E6DC]">
            <c:forEach var="it" items="${order.orderItems}">
              <li class="flex flex-wrap items-center justify-between gap-x-4 gap-y-1 py-3">
                <span class="flex min-w-0 flex-col">
                  <span class="font-semibold">${it.quantity} × <c:out value="${it.product.name}" /></span>
                  <span class="text-sm text-[#5C6157]"><fmt:formatNumber value="${it.unitPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty it.product.unit}"> / <c:out value="${it.product.unit}" /></c:if></span>
                </span>
                <span class="whitespace-nowrap font-semibold"><fmt:formatNumber value="${it.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
              </li>
            </c:forEach>
          </ul>
          <p class="mt-1 flex items-center justify-between border-t border-[#D5E6DC] pt-3 text-lg font-bold">
            <span>المجموع</span>
            <span class="text-xl text-[#285943]"><fmt:formatNumber value="${order.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
          </p>
        </section>

        <!-- ===================== Delivery snapshot OR pickup place ===================== -->
        <section aria-labelledby="whereTitle" class="${cardCls} flex flex-col gap-2">
          <c:choose>
            <c:when test="${order.pickup}">
              <h2 id="whereTitle" class="${headingCls} text-xl">مكان الاستلام</h2>
              <address class="flex flex-col gap-0.5 not-italic">
                <span class="font-semibold"><c:out value="${seller.businessName}" /></span>
                <c:if test="${not empty seller.city or not empty seller.address}">
                  <span><c:out value="${seller.city}" /><c:if test="${not empty seller.city and not empty seller.address}">، </c:if><c:out value="${seller.address}" /></span>
                </c:if>
                <c:if test="${not empty seller.user.phone}">
                  <span>هاتف البائع: <a href="tel:${seller.user.phone}" dir="ltr" class="font-semibold text-[#285943] underline underline-offset-4"><c:out value="${seller.user.phone}" /></a></span>
                </c:if>
              </address>
            </c:when>
            <c:otherwise>
              <%-- The address as it was when the order was placed (copied into the order), so editing
                   or deleting the saved address later does not change this order. --%>
              <h2 id="whereTitle" class="${headingCls} text-xl">عنوان التوصيل</h2>
              <address class="flex flex-col gap-0.5 not-italic">
                <span class="font-semibold">المستلم: <c:out value="${order.recipientName}" /> · <span dir="ltr"><c:out value="${order.recipientPhone}" /></span></span>
                <span><c:out value="${order.deliveryCity}" /><c:if test="${not empty order.deliveryStreet}"> · <c:out value="${order.deliveryStreet}" /></c:if></span>
                <span class="text-[#5C6157]"><c:out value="${order.deliveryDetails}" /></span>
              </address>
              <c:if test="${not empty order.deliveryInstructions}">
                <p class="rounded-[10px] bg-[#EEF6F1] px-3 py-2.5 text-[15px]"><strong>تعليمات التوصيل:</strong> <c:out value="${order.deliveryInstructions}" /></p>
              </c:if>
            </c:otherwise>
          </c:choose>
        </section>

        <!-- ===================== Payment ===================== -->
        <section aria-labelledby="payTitle" class="${cardCls} flex flex-wrap items-center justify-between gap-3">
          <div>
            <h2 id="payTitle" class="${headingCls} text-xl">الدفع</h2>
            <p class="mt-0.5"><c:out value="${order.paymentLabel}" /></p>
          </div>
          <span class="rounded-full bg-[#F2C078] px-3 text-[13px] font-semibold leading-7 text-[#292D27]">غير مدفوع بعد</span>
        </section>
      </div>

      <!-- ===================== «مراحل الطلب» timeline (first on mobile, side column on desktop) ===================== -->
      <section aria-labelledby="stepsTitle" class="${cardCls} order-first xl:order-none">
        <h2 id="stepsTitle" class="${headingCls} mb-4 text-xl">مراحل الطلب</h2>
          <ol class="flex flex-col" data-live-steps="${order.id}">
          <c:forEach var="st" items="${steps}" varStatus="loop">
            <c:choose>
              <c:when test="${st.stopped}"><c:set var="dotCls" value="bg-[#A63A2E] text-white" /></c:when>
              <c:when test="${st.done}"><c:set var="dotCls" value="bg-[#285943] text-white" /></c:when>
              <c:when test="${st.current}"><c:set var="dotCls" value="bg-[#F2C078] text-[#292D27] ring-4 ring-[#F2C078]/30" /></c:when>
              <c:otherwise><c:set var="dotCls" value="border-2 border-[#D5E6DC] bg-white text-[#5C6157]" /></c:otherwise>
            </c:choose>
            <li class="flex gap-3" ${st.current ? 'aria-current="step"' : ''}>
              <span class="flex flex-col items-center">
                <span class="grid h-8 w-8 shrink-0 place-items-center rounded-full text-sm font-bold ${dotCls}">
                  <c:choose>
                    <c:when test="${st.stopped}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg></c:when>
                    <c:when test="${st.done}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg><span class="sr-only">تمّت:</span></c:when>
                    <c:otherwise>${st.number}</c:otherwise>
                  </c:choose>
                </span>
                <c:if test="${not loop.last}"><span class="min-h-6 w-0.5 flex-1 ${st.done ? 'bg-[#285943]' : 'bg-[#D5E6DC]'}" aria-hidden="true"></span></c:if>
              </span>
              <span class="pb-5 pt-1 leading-snug ${st.stopped ? 'font-bold text-[#A63A2E]' : st.current ? 'font-bold' : st.done ? '' : 'text-[#5C6157]'}"><c:out value="${st.label}" /></span>
            </li>
          </c:forEach>
        </ol>

        <c:if test="${order.cancellableByBuyer}">
           <div class="mt-1 flex flex-col gap-3 border-t border-[#D5E6DC] pt-4" data-live-cancel="${order.id}">
           <p class="text-sm text-[#5C6157]">يمكنك إلغاء الطلب ما دام قيد التحضير ولم يصبح جاهزاً.</p>
            <%-- Confirmation box without JavaScript: «إلغاء الطلب» opens it, «لا، أبقِ الطلب» closes it. --%>
            <details class="group">
              <summary class="grid h-12 cursor-pointer list-none place-items-center rounded-[10px] border border-[#A63A2E] font-semibold text-[#A63A2E] transition hover:bg-[#A63A2E]/5 group-open:hidden [&::-webkit-details-marker]:hidden">إلغاء الطلب</summary>
              <div role="alertdialog" aria-labelledby="cxTitle" aria-describedby="cxText" class="flex flex-col gap-3 rounded-[10px] border border-[#A63A2E]/30 bg-[#A63A2E]/5 p-4">
                <p id="cxTitle" class="font-bold text-[#A63A2E]">هل تريد إلغاء هذا الطلب؟</p>
                <p id="cxText" class="text-sm">سيتم إبلاغ البائع ولا يمكن التراجع.</p>
                <form action="${ctx}/buyer/orders/${order.id}/cancel" method="post">
                  <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                  <button type="submit" class="h-12 w-full rounded-[10px] bg-[#A63A2E] font-semibold text-white transition hover:bg-[#8C3026]">نعم، ألغِ الطلب</button>
                </form>
                <a href="${ctx}/buyer/orders/${order.id}" onclick="this.closest('details').open = false; return false;"
                   class="grid h-12 place-items-center rounded-[10px] border border-[#285943] bg-white font-semibold text-[#285943] transition hover:bg-[#EEF6F1]">لا، أبقِ الطلب</a>
              </div>
            </details>
          </div>
        </c:if>
      </section>
    </div>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
