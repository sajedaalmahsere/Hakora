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
<c:set var="headingCls" value="font-['El_Messiri'] font-bold text-[#285943]" />
<c:set var="radioCardCls" value="flex cursor-pointer gap-3 rounded-xl border border-[#D5E6DC] bg-white p-4 transition hover:border-[#72A98F] has-[:checked]:border-2 has-[:checked]:border-[#285943] has-[:checked]:bg-[#EEF6F1] has-[:checked]:p-[15px] has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-[#72A98F]" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
<%@ include file="/WEB-INF/partials/design-fonts.jsp" %>
</head>
<body class="min-h-screen bg-white font-sans text-[#292D27] antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-[1280px] flex-col gap-6 px-5 pb-16 pt-6 md:px-10 lg:px-20 lg:pt-8">
<%@ include file="/WEB-INF/partials/checkout-stepper.jsp" %>

  <div class="flex flex-col gap-6 md:flex-row md:items-start">

    <!-- ========== Main column ========== -->
    <form action="${ctx}/checkout/payment" method="post" novalidate
          class="flex min-w-0 flex-col gap-5 md:flex-[2] lg:min-w-[560px]">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
      <header>
        <h1 class="${headingCls} text-3xl leading-tight">طريقة الدفع</h1>
        <p class="mt-1.5 text-[#5C6157]">لكل طلب طريقة دفع تناسب طريقة التوصيل أو الاستلام التي اخترتها. تدفع للبائع مباشرة، ولا يُعتبر الطلب مدفوعاً قبل ذلك.</p>
      </header>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

      <fieldset class="flex flex-col gap-4">
        <legend class="mb-4 text-lg font-bold text-[#292D27]">طريقة الدفع</legend>

        <c:forEach var="group" items="${groups}" varStatus="loop">
          <c:set var="sid" value="${group.seller.id}" />
          <c:set var="pickup" value="${methods[sid] == 'PICKUP'}" />
          <c:set var="paymentError" value="${paymentErrors[sid]}" />
          <div class="rounded-2xl border bg-white p-5 ${not empty paymentError ? 'border-[#A63A2E]' : 'border-[#D5E6DC]'}"
               role="group" aria-labelledby="orderTitle-${sid}" ${not empty paymentError ? 'aria-describedby="paymentError-'.concat(sid).concat('"') : ''}>
            <p id="orderTitle-${sid}" class="mb-3 font-bold text-[#292D27]">
              الطلب ${loop.index + 1} · <c:out value="${group.seller.businessName}" /> · ${pickup ? 'استلام' : 'توصيل'}
            </p>

            <label class="${radioCardCls}">
              <input type="radio" name="payment_${sid}" value="${payments[sid]}" checked
                     class="mt-1 h-5 w-5 shrink-0 accent-[#285943]">
              <span class="flex flex-col gap-1">
                <c:choose>
                  <c:when test="${pickup}">
                    <span class="font-bold text-[#292D27]">الدفع نقداً عند الاستلام</span>
                    <span class="text-sm text-[#5C6157]">تدفع نقداً للبائع عندما تستلم الطلب منه.</span>
                  </c:when>
                  <c:otherwise>
                    <span class="font-bold text-[#292D27]">الدفع نقداً عند التوصيل</span>
                    <span class="text-sm text-[#5C6157]">تدفع نقداً للبائع عندما يصلك الطلب.</span>
                  </c:otherwise>
                </c:choose>
              </span>
            </label>

            <c:if test="${not empty paymentError}">
              <p id="paymentError-${sid}" class="mt-3 flex items-center gap-1.5 text-sm font-semibold text-[#A63A2E]" role="alert">
                <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
                <c:out value="${paymentError}" />
              </p>
            </c:if>
          </div>
        </c:forEach>

        <!-- Online payment: shown, but not available (no payment gateway in the project). -->
        <div class="flex cursor-not-allowed gap-3 rounded-xl border border-[#D5E6DC] bg-white p-4 opacity-55" aria-disabled="true">
          <input type="radio" disabled class="mt-1 h-5 w-5 shrink-0" aria-labelledby="onlinePayTitle" aria-describedby="onlinePayDesc">
          <span class="flex flex-col gap-1">
            <span class="flex flex-wrap items-center gap-2">
              <span id="onlinePayTitle" class="font-bold text-[#292D27]">الدفع الإلكتروني</span>
              <span class="rounded-full bg-[#E3F0E8] px-2.5 py-0.5 text-xs font-semibold text-[#5C6157]">غير متاح حالياً</span>
            </span>
            <span id="onlinePayDesc" class="text-sm text-[#5C6157]">لا توجد بوابة دفع مرتبطة بالمشروع، لذلك لا يمكن الدفع بالبطاقة الآن.</span>
          </span>
        </div>
      </fieldset>

      <!-- Button row: back + next -->
      <div class="flex flex-wrap items-center justify-between gap-3 border-t border-[#D5E6DC] pt-5">
        <a href="${ctx}/checkout/delivery" class="grid h-12 place-items-center rounded-[10px] border border-[#285943] bg-white px-6 text-base font-semibold text-[#285943] transition hover:bg-[#EEF6F1]">السابق</a>
        <button type="submit" class="h-12 rounded-[10px] bg-[#285943] px-8 text-base font-semibold text-white transition hover:bg-[#1E4433]">التالي</button>
      </div>
    </form>

    <!-- ========== Summary sidebar ========== -->
    <div class="md:flex-1 lg:min-w-[300px]">
<%@ include file="/WEB-INF/partials/checkout-summary.jsp" %>
    </div>
  </div>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
