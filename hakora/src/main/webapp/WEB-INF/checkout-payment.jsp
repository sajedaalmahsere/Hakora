<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Checkout – step ٣ «طريقة الدفع» of "Cart & checkout · Desktop"
  (GET/POST /checkout/payment, CheckoutController.payment / savePayment)

  Model:
    buyer           – the signed-in User (role BUYER)
    groups          – List<CartSellerGroup>: one per seller = one order
    cartTotal       – BigDecimal, sum of the orders
    methods         – Map sellerId -> DELIVERY | PICKUP (saved in step ٢)
    payments        – Map sellerId -> CASH_ON_DELIVERY | CASH_ON_PICKUP: the only fitting method,
                      decided by the server from the delivery method
    paymentErrors   – Map sellerId -> red message under that order (after a POST with a wrong value)
    deliveryAddress – the chosen Address when delivery is used (summary «التوصيل إلى»)
    checkoutStep    – 3 (stepper + summary)

  The form sends payment_<sellerId> for every order. «الدفع الإلكتروني» is shown disabled:
  the project has no payment gateway.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="طريقة الدفع | حاكورة" />
<c:set var="headingCls" value="hk-h3" />
<c:set var="radioCardCls" value="flex cursor-pointer gap-3 rounded-2xl border border-line-strong bg-white p-4 transition-colors hover:border-ink has-[:checked]:border-2 has-[:checked]:border-green has-[:checked]:p-[15px] has-[:focus-visible]:outline has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-offset-2 has-[:focus-visible]:outline-green" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-sand font-sans text-ink antialiased">
<%@ include file="/WEB-INF/partials/header.jsp" %>

<main class="hk-container flex flex-col gap-6 pb-[clamp(64px,9vw,112px)] pt-6 lg:gap-8 lg:pt-8">
<%@ include file="/WEB-INF/partials/checkout-stepper.jsp" %>

  <div class="flex flex-col gap-6 lg:flex-row lg:items-start lg:gap-8">

    <!-- ========== Main column ========== -->
    <form action="${ctx}/checkout/payment" method="post" novalidate
          class="flex min-w-0 flex-col gap-5 lg:flex-[2] lg:min-w-[560px]">
      <header>
        <h1 class="${headingCls}">طريقة الدفع</h1>
        <p class="mt-1 text-ink-2">لكل طلب طريقة دفع تناسب طريقة التوصيل أو الاستلام التي اخترتها. تدفع للبائع مباشرة، ولا يُعتبر الطلب مدفوعاً قبل ذلك.</p>
      </header>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

      <fieldset class="flex flex-col gap-4">
        <legend class="mb-4 text-lg font-bold text-ink">طريقة الدفع</legend>

        <c:forEach var="group" items="${groups}" varStatus="loop">
          <c:set var="sid" value="${group.seller.id}" />
          <c:set var="pickup" value="${methods[sid] == 'PICKUP'}" />
          <c:set var="paymentError" value="${paymentErrors[sid]}" />
          <div class="hk-panel border p-5 sm:p-6 ${not empty paymentError ? 'border-danger' : 'border-transparent'}"
               role="group" aria-labelledby="orderTitle-${sid}" ${not empty paymentError ? 'aria-describedby="paymentError-'.concat(sid).concat('"') : ''}>
            <p id="orderTitle-${sid}" class="mb-3 font-bold text-ink">
              الطلب ${loop.index + 1} · <c:out value="${group.seller.businessName}" /> · ${pickup ? 'استلام' : 'توصيل'}
            </p>

            <label class="${radioCardCls}">
              <input type="radio" name="payment_${sid}" value="${payments[sid]}" checked
                     class="mt-1 h-5 w-5 shrink-0 accent-green">
              <span class="flex flex-col gap-1">
                <c:choose>
                  <c:when test="${pickup}">
                    <span class="font-bold text-ink">الدفع نقداً عند الاستلام</span>
                    <span class="text-sm text-ink-2">تدفع نقداً للبائع عندما تستلم الطلب منه.</span>
                  </c:when>
                  <c:otherwise>
                    <span class="font-bold text-ink">الدفع نقداً عند التوصيل</span>
                    <span class="text-sm text-ink-2">تدفع نقداً للبائع عندما يصلك الطلب.</span>
                  </c:otherwise>
                </c:choose>
              </span>
            </label>

            <c:if test="${not empty paymentError}">
              <p id="paymentError-${sid}" class="mt-3 flex items-center gap-1.5 text-sm font-semibold text-danger" role="alert">
                <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
                <c:out value="${paymentError}" />
              </p>
            </c:if>
          </div>
        </c:forEach>

        <!-- Online payment: shown, but not available (no payment gateway in the project). -->
        <div class="flex cursor-not-allowed gap-3 rounded-2xl border border-line-strong bg-panel p-4 opacity-60" aria-disabled="true">
          <input type="radio" disabled class="mt-1 h-5 w-5 shrink-0" aria-labelledby="onlinePayTitle" aria-describedby="onlinePayDesc">
          <span class="flex flex-col gap-1">
            <span class="flex flex-wrap items-center gap-2">
              <span id="onlinePayTitle" class="font-bold text-ink">الدفع الإلكتروني</span>
              <span class="hk-badge bg-sand-2 text-ink-2">غير متاح حالياً</span>
            </span>
            <span id="onlinePayDesc" class="text-sm text-ink-2">لا توجد بوابة دفع مرتبطة بالمشروع، لذلك لا يمكن الدفع بالبطاقة الآن.</span>
          </span>
        </div>
      </fieldset>

      <!-- Button row: back + next -->
      <div class="flex flex-wrap items-center justify-between gap-3 border-t border-line pt-5">
        <a href="${ctx}/checkout/delivery" class="hk-btn hk-btn-secondary">السابق</a>
        <button type="submit" class="hk-btn hk-btn-primary px-10">التالي</button>
      </div>
    </form>

    <!-- ========== Summary sidebar ========== -->
    <div class="lg:flex-1 lg:min-w-[300px]">
<%@ include file="/WEB-INF/partials/checkout-summary.jsp" %>
    </div>
  </div>
</main>

<%@ include file="/WEB-INF/partials/footer.jsp" %>
</body>
</html>
