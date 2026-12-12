<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Checkout – step ٤ «مراجعة الطلب وتأكيده» of "Cart & checkout · Desktop"
  (GET /checkout/review, POST /checkout/place – CheckoutController.review / place)

  Model:
    buyer           – the signed-in User (recipient name and phone come from the account)
    groups          – List<CartSellerGroup>: one per seller = one order
    cartTotal       – BigDecimal, sum of the orders (the «تأكيد الطلب · [total] ₪» button)
    methods         – Map sellerId -> DELIVERY | PICKUP (step ٢)
    payments        – Map sellerId -> CASH_ON_DELIVERY | CASH_ON_PICKUP (step ٣)
    deliveryAddress – the chosen Address when delivery is used
    instructions    – the delivery instructions (may be empty)
    placeToken      – one-time code of the form (against a double submit)
    placeError      – (flash) why placing failed; the cart was kept
    checkoutStep    – 4 (stepper + summary)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="مراجعة الطلب وتأكيده | حاكورة" />
<c:set var="headingCls" value="font-semibold text-hk-ink" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-[1280px] flex-col gap-6 px-5 pb-16 pt-6 md:px-10 lg:px-20 lg:pt-8">
<%@ include file="/WEB-INF/partials/checkout-stepper.jsp" %>

  <div class="flex flex-col gap-6 md:flex-row md:items-start">

    <!-- ========== Main column ========== -->
    <form id="placeForm" action="${ctx}/checkout/place" method="post"
          class="flex min-w-0 flex-col gap-5 md:flex-[2] lg:min-w-[560px]">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
      <input type="hidden" name="placeToken" value="${placeToken}">
      <header class="flex flex-col gap-3">
        <h1 class="${headingCls} text-3xl leading-tight">مراجعة الطلب وتأكيده</h1>
        <c:if test="${groups.size() gt 1}">
          <p class="rounded-xl bg-hk-soft px-3 py-2.5 text-sm text-hk-text">
            سلتك فيها منتجات من ${groups.size()} بائعين، لذلك سيُنشأ ${groups.size()} طلبات منفصلة، طلب لكل بائع.
          كل بائع يحضّر طلبه بنفسه.
          </p>
        </c:if>
      </header>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

      <%-- Placing failed: nothing was saved, the cart is still there. --%>
      <c:if test="${not empty placeError}">
        <div role="alert" class="flex items-start gap-2 rounded-xl border border-hk-danger bg-white px-4 py-3 text-hk-danger">
          <svg class="mt-0.5 h-5 w-5 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
          <span class="flex flex-col gap-0.5">
            <span class="font-semibold"><c:out value="${placeError}" /></span>
            <span class="text-sm">لم تُفرَّغ سلتك، يمكنك المحاولة مرة أخرى.</span>
          </span>
        </div>
      </c:if>

      <c:forEach var="group" items="${groups}" varStatus="loop">
        <c:set var="seller" value="${group.seller}" />
        <c:set var="sid" value="${seller.id}" />
        <c:set var="pickup" value="${methods[sid] == 'PICKUP'}" />
        <section class="flex flex-col gap-4 rounded-[24px] bg-white p-5 shadow-card sm:p-6" aria-labelledby="reviewOrder-${sid}">
          <!-- Head: «الطلب N» · seller + «تغيير» -->
          <div class="flex items-start justify-between gap-3">
            <div class="min-w-0">
              <h2 id="reviewOrder-${sid}" class="text-lg font-semibold text-hk-text">الطلب ${loop.index + 1}</h2>
              <p class="text-hk-muted"><c:out value="${seller.businessName}" /></p>
            </div>
            <a href="${ctx}/checkout/delivery" class="grid h-11 shrink-0 place-items-center rounded-full px-3 text-sm font-semibold text-hk-green underline-offset-4 hover:underline"
               aria-label="تغيير التوصيل أو الاستلام للطلب ${loop.index + 1}">تغيير</a>
          </div>

          <!-- Method, place, recipient, instructions, payment -->
          <dl class="flex flex-col gap-2 border-t border-hk-divider pt-4 text-[15px]">
            <div>
              <dt class="sr-only">طريقة الاستلام</dt>
              <dd class="font-semibold text-hk-text">
                <c:choose>
                  <c:when test="${pickup}">
                    استلام<c:if test="${not empty seller.address or not empty seller.city}"> · <c:out value="${seller.address}" /><c:if test="${not empty seller.address and not empty seller.city}">، </c:if><c:out value="${seller.city}" /></c:if>
                  </c:when>
                  <c:otherwise>
                    توصيل · <c:out value="${deliveryAddress.city}" /><c:if test="${not empty deliveryAddress.street}">، <c:out value="${deliveryAddress.street}" /></c:if>
                  </c:otherwise>
                </c:choose>
              </dd>
            </div>
            <div class="flex flex-wrap gap-x-1.5">
              <dt class="text-hk-muted">المستلم:</dt>
              <dd><c:out value="${buyer.fullName}" /> · <span dir="ltr"><c:out value="${buyer.phone}" /></span></dd>
            </div>
            <c:if test="${not pickup and not empty instructions}">
              <div class="flex flex-wrap gap-x-1.5">
                <dt class="text-hk-muted">تعليمات التوصيل:</dt>
                <dd><c:out value="${instructions}" /></dd>
              </div>
            </c:if>
            <div class="flex flex-wrap gap-x-1.5">
              <dt class="text-hk-muted">الدفع:</dt>
              <dd>${payments[sid] == 'CASH_ON_PICKUP' ? 'نقداً عند الاستلام' : 'نقداً عند التوصيل'} <span class="text-hk-muted">(غير مدفوع بعد)</span></dd>
            </div>
          </dl>

          <!-- Items -->
          <ul class="flex flex-col gap-2 border-t border-hk-divider pt-4 text-[15px]">
            <c:forEach var="line" items="${group.lines}">
              <li class="flex items-start justify-between gap-3">
                <span class="min-w-0">${line.quantity} × <c:out value="${line.product.name}" /></span>
                <span class="shrink-0 font-semibold"><fmt:formatNumber value="${line.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
              </li>
            </c:forEach>
          </ul>

          <div class="flex items-center justify-between gap-3 border-t border-hk-divider pt-4">
            <span class="font-semibold text-hk-text">مجموع الطلب</span>
            <span class="font-semibold text-hk-green"><fmt:formatNumber value="${group.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
          </div>
        </section>
      </c:forEach>

      <!-- Button row: back + place order -->
      <div class="flex flex-wrap items-center justify-between gap-3 border-t border-hk-divider pt-5">
        <a href="${ctx}/checkout/payment" class="grid min-h-[52px] place-items-center rounded-full border border-hk-strong bg-white px-6 text-base font-semibold text-hk-ink transition hover:bg-hk-soft">السابق</a>
        <button type="submit" id="placeButton"
                class="min-h-[52px] rounded-full bg-hk-green px-8 text-base font-semibold text-white transition hover:bg-hk-ink disabled:cursor-not-allowed disabled:bg-hk-mint">تأكيد الطلب · <fmt:formatNumber value="${cartTotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</button>
      </div>
    </form>

    <!-- ========== Summary sidebar ========== -->
    <div class="md:flex-1 lg:min-w-[300px]">
<%@ include file="/WEB-INF/partials/checkout-summary.jsp" %>
    </div>
  </div>
</main>

<script>
  // While the order is being sent: disable the button and show «جارٍ إرسال الطلب…», so it can't be
  // clicked twice. (The server also accepts only the first submit of this page.)
  (function () {
    var form = document.getElementById('placeForm');
    var button = document.getElementById('placeButton');
    var sending = false;
    form.addEventListener('submit', function (event) {
      if (sending) {
        event.preventDefault();
        return;
      }
      sending = true;
      button.disabled = true;
      button.setAttribute('aria-busy', 'true');
      button.textContent = 'جارٍ إرسال الطلب…';
    });
    // Coming back with the browser's «back» button shows the page from its cache: enable the button again.
    window.addEventListener('pageshow', function (event) {
      if (event.persisted) {
        sending = false;
        button.disabled = false;
        button.removeAttribute('aria-busy');
        window.location.reload(); // a fresh page = a fresh one-time code
      }
    });
  })();
</script>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
