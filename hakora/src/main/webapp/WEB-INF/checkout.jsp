<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Checkout (GET /checkout, CheckoutController.checkout)

  Model:
    sellerBlocked – true when the signed-in account is not a buyer (only the message is shown)
    buyer         – the signed-in User (role BUYER)
    groups        – List<CartSellerGroup>: one per seller = one order (seller, lines, subtotal)
    cartTotal     – BigDecimal, sum of all orders
    step          – current step of the indicator (1 = التوصيل أو الاستلام, 2 = الدفع, 3 = المراجعة)
    categories    – for the footer

  This version shows the orders read-only. The delivery / pickup choice, payment and review
  are added in the next steps. Every amount was calculated on the server from PRODUCT.price.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="إتمام الشراء | حاكورة" />
<c:set var="cardCls" value="rounded-2xl border border-brand-100 bg-white" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-white font-sans text-brand-900 antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:px-10 lg:pt-10">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

  <c:choose>
    <%-- ===================== NOT A BUYER ===================== --%>
    <c:when test="${sellerBlocked}">
      <div class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-brand-200 bg-brand-50/60 px-6 py-14 text-center" role="alert">
        <span class="grid h-16 w-16 place-items-center rounded-full bg-amber-100 text-amber-900">
          <svg class="h-8 w-8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
        </span>
        <h1 class="text-xl font-bold text-brand-700">حساب البائع لا يمكنه الشراء</h1>
        <p class="max-w-md text-brand-600/80">إتمام الشراء متاح لحسابات المشترين فقط. لتطلب منتجات، سجّل الدخول بحساب مشترٍ.</p>
        <div class="flex flex-wrap justify-center gap-3">
          <a href="${ctx}/dashboard" class="grid h-11 place-items-center rounded-xl bg-brand-700 px-5 text-sm font-semibold text-white transition hover:bg-brand-800">لوحة التحكم</a>
          <a href="${ctx}/products" class="grid h-11 place-items-center rounded-xl border border-brand-700 px-5 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">تصفح المنتجات</a>
        </div>
      </div>
    </c:when>

    <%-- ===================== CHECKOUT ===================== --%>
    <c:otherwise>
      <header class="flex flex-col gap-4">
        <div>
          <h1 class="heading text-3xl font-bold leading-tight text-brand-700">إتمام الشراء</h1>
          <p class="mt-1.5 text-brand-600/80">لكل بائع طلب مستقل. ستختار لكل طلب التوصيل أو الاستلام، ثم تراجع طلباتك قبل التأكيد.</p>
        </div>

        <!-- Step indicator -->
        <ol class="flex flex-wrap items-center gap-2 text-sm font-semibold sm:gap-3" aria-label="خطوات إتمام الشراء">
          <c:forTokens var="entry" delims="," items="1:١:التوصيل أو الاستلام,2:٢:الدفع,3:٣:المراجعة">
            <c:set var="num" value="${fn:substringBefore(entry, ':')}" />
            <c:set var="rest" value="${fn:substringAfter(entry, ':')}" />
            <c:set var="current" value="${num == step}" />
            <c:set var="done" value="${num lt step}" />
            <li class="flex items-center gap-2" ${current ? 'aria-current="step"' : ''}>
              <c:if test="${num != '1'}"><span class="hidden h-px w-6 bg-brand-200 sm:block" aria-hidden="true"></span></c:if>
              <span class="grid h-8 w-8 place-items-center rounded-full text-[15px] ${current ? 'bg-brand-700 text-white' : done ? 'bg-brand-200 text-brand-800' : 'bg-brand-50 text-brand-600 ring-1 ring-brand-200'}">${fn:substringBefore(rest, ':')}</span>
              <span class="${current ? 'text-brand-700' : 'text-brand-600/80'}">${fn:substringAfter(rest, ':')}</span>
            </li>
          </c:forTokens>
        </ol>
      </header>

      <div class="grid items-start gap-6 lg:grid-cols-[minmax(0,1fr)_340px]">

        <!-- One section per seller = one order -->
        <div class="flex flex-col gap-5">
          <c:forEach var="group" items="${groups}" varStatus="loop">
            <c:set var="seller" value="${group.seller}" />
            <section class="${cardCls} overflow-hidden" aria-labelledby="order-${loop.index}">

              <header class="flex flex-wrap items-center gap-x-4 gap-y-2 border-b border-brand-100 bg-brand-50 px-4 py-3 sm:px-5">
                <span class="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-brand-700 text-white" aria-hidden="true">
                  <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 9 5.5 4h13L20 9M5 9v11h14V9M10 20v-5h4v5"/></svg>
                </span>
                <div class="flex min-w-0 flex-1 flex-col">
                  <span class="text-xs font-semibold text-brand-600/80">الطلب ${loop.count} من ${groups.size()}</span>
                  <h2 id="order-${loop.index}" class="truncate text-lg font-bold"><c:out value="${seller.businessName}" /></h2>
                </div>
                <c:if test="${not empty seller.city}"><span class="text-sm text-brand-600/80"><c:out value="${seller.city}" /></span></c:if>
              </header>

              <!-- Items (read-only) -->
              <ul class="divide-y divide-brand-100">
                <c:forEach var="line" items="${group.lines}">
                  <c:set var="p" value="${line.product}" />
                  <li class="flex items-center gap-4 px-4 py-3 sm:px-5">
                    <span class="grid h-14 w-14 shrink-0 place-items-center overflow-hidden rounded-xl bg-brand-50 text-brand-200" aria-hidden="true">
                      <c:choose>
                        <c:when test="${not empty p.imageUrl}">
                          <img src="<c:out value='${p.imageUrl}'/>" alt="" onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'" class="h-full w-full object-cover">
                        </c:when>
                        <c:otherwise>
                          <svg class="h-7 w-7" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/></svg>
                        </c:otherwise>
                      </c:choose>
                    </span>
                    <div class="flex min-w-0 flex-1 flex-col">
                      <span class="truncate font-semibold"><c:out value="${p.name}" /></span>
                      <span class="text-sm text-brand-600/80">
                        <span dir="ltr">${line.quantity}</span><c:if test="${not empty p.unit}"> <c:out value="${p.unit}" /></c:if>
                        × <fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪
                      </span>
                    </div>
                    <span class="font-bold"><fmt:formatNumber value="${line.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
                  </li>
                </c:forEach>
              </ul>

              <!-- How the seller can hand over the order (the choice is added in the next step) -->
              <div class="flex flex-wrap items-center gap-2 border-t border-brand-100 px-4 py-3 text-sm sm:px-5">
                <span class="font-semibold text-brand-600/80">يوفّر هذا البائع:</span>
                <c:if test="${seller.offersDelivery}"><span class="rounded-full bg-brand-50 px-3 py-1 font-semibold text-brand-700 ring-1 ring-brand-200">توصيل</span></c:if>
                <c:if test="${seller.offersPickup}"><span class="rounded-full bg-brand-50 px-3 py-1 font-semibold text-brand-700 ring-1 ring-brand-200">استلام من البائع</span></c:if>
                <c:if test="${not seller.offersDelivery and not seller.offersPickup}">
                  <span class="font-semibold text-red-700">لم يحدد البائع طريقة تسليم بعد</span>
                </c:if>
              </div>

              <footer class="flex items-center justify-between gap-3 border-t border-brand-100 px-4 py-3 sm:px-5">
                <span class="text-sm font-semibold text-brand-600/80">مجموع هذا الطلب</span>
                <span class="text-lg font-bold text-brand-700"><fmt:formatNumber value="${group.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
              </footer>
            </section>
          </c:forEach>
        </div>

        <!-- Order summary -->
        <aside class="${cardCls} flex flex-col gap-4 p-5 lg:sticky lg:top-24" aria-labelledby="summaryTitle">
          <h2 id="summaryTitle" class="text-lg font-bold">ملخص الطلبات</h2>
          <ul class="flex flex-col gap-2 text-[15px]">
            <c:forEach var="group" items="${groups}">
              <li class="flex justify-between gap-3">
                <span class="truncate text-brand-600/80"><c:out value="${group.seller.businessName}" /></span>
                <span class="shrink-0 font-semibold"><fmt:formatNumber value="${group.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
              </li>
            </c:forEach>
          </ul>
          <div class="flex justify-between gap-3 border-t border-brand-100 pt-3 text-lg">
            <span class="font-bold">المجموع الكلي</span>
            <span class="font-bold text-brand-700"><fmt:formatNumber value="${cartTotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
          </div>
          <p class="text-sm text-brand-600/80">عدد الطلبات: ${groups.size()} · الدفع نقداً عند التوصيل أو عند الاستلام.</p>
          <a href="${ctx}/cart" class="grid h-11 place-items-center rounded-xl border border-brand-700 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">تعديل السلة</a>
        </aside>
      </div>
    </c:otherwise>
  </c:choose>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
