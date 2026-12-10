<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Checkout – step ٢ «التوصيل أو الاستلام» of "Cart & checkout · Desktop"
  (GET/POST /checkout/delivery, CheckoutController.delivery / saveDelivery)

  Model:
    buyer         – the signed-in User (role BUYER)
    groups        – List<CartSellerGroup>: one per seller = one order
    cartTotal     – BigDecimal, sum of the orders (from PRODUCT.price)
    methods       – Map sellerId -> DELIVERY | PICKUP: the selected card per seller
                    (saved choice, or the only method a seller offers)
    methodErrors  – Map sellerId -> red message under that seller (after a POST with errors)
    checkoutStep  – 2 (stepper + summary)

  The form sends one field per seller: method_<sellerId>. A method the seller doesn't offer is a
  disabled card with the reason as its description, and the server checks it again.
  (The «عنوان التوصيل» part of step ٢ comes in feature/checkout-address.)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="التوصيل أو الاستلام | حاكورة" />
<c:set var="cardCls" value="rounded-2xl border border-[#D5E6DC] bg-white" />
<c:set var="headingCls" value="font-['El_Messiri'] font-bold text-[#285943]" />
<%-- Radio card: the whole card is the <label>. Selected = 2px green border + light green background. --%>
<c:set var="radioCardCls" value="flex gap-3 rounded-xl border border-[#D5E6DC] bg-white p-4 transition has-[:checked]:border-2 has-[:checked]:border-[#285943] has-[:checked]:bg-[#EEF6F1] has-[:checked]:p-[15px] has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-[#72A98F]" />
<c:set var="radioOn" value="cursor-pointer hover:border-[#72A98F]" />
<c:set var="radioOff" value="cursor-not-allowed opacity-55" />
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
    <form action="${ctx}/checkout/delivery" method="post" novalidate
          class="flex min-w-0 flex-col gap-5 md:flex-[2] lg:min-w-[560px]">
      <header>
        <h1 class="${headingCls} text-3xl leading-tight">التوصيل أو الاستلام</h1>
        <p class="mt-1.5 text-[#5C6157]">اختر لكل بائع كيف تريد استلام طلبك منه.</p>
      </header>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

      <c:forEach var="group" items="${groups}">
        <c:set var="seller" value="${group.seller}" />
        <c:set var="sid" value="${seller.id}" />
        <c:set var="selected" value="${methods[sid]}" />
        <c:set var="methodError" value="${methodErrors[sid]}" />
        <div class="rounded-2xl border bg-white p-5 ${not empty methodError ? 'border-[#A63A2E]' : 'border-[#D5E6DC]'}">
          <fieldset ${not empty methodError ? 'aria-describedby="methodError-'.concat(sid).concat('"') : ''}>
            <legend class="mb-4 text-lg font-bold text-[#292D27]">
              طلب من <c:out value="${seller.businessName}" /> · ${group.pieceCount} قطع · <fmt:formatNumber value="${group.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪
            </legend>

            <div class="grid gap-3 sm:grid-cols-2">
              <!-- Delivery -->
              <label class="${radioCardCls} ${seller.offersDelivery ? radioOn : radioOff}">
                <input type="radio" name="method_${sid}" value="DELIVERY" class="mt-1 h-5 w-5 shrink-0 accent-[#285943]"
                       ${selected == 'DELIVERY' and seller.offersDelivery ? 'checked' : ''} ${seller.offersDelivery ? '' : 'disabled'}>
                <span class="flex flex-col gap-1">
                  <span class="font-bold text-[#292D27]">توصيل</span>
                  <span class="text-sm text-[#5C6157]">
                    <c:choose>
                      <c:when test="${seller.offersDelivery}">يوصل البائع الطلب إلى عنوانك.</c:when>
                      <c:otherwise>هذا البائع لا يوفّر التوصيل.</c:otherwise>
                    </c:choose>
                  </span>
                </span>
              </label>

              <!-- Pickup -->
              <label class="${radioCardCls} ${seller.offersPickup ? radioOn : radioOff}">
                <input type="radio" name="method_${sid}" value="PICKUP" class="mt-1 h-5 w-5 shrink-0 accent-[#285943]"
                       ${selected == 'PICKUP' and seller.offersPickup ? 'checked' : ''} ${seller.offersPickup ? '' : 'disabled'}>
                <span class="flex flex-col gap-1">
                  <span class="font-bold text-[#292D27]">استلام</span>
                  <span class="text-sm text-[#5C6157]">
                    <c:choose>
                      <c:when test="${seller.offersPickup}">
                        تستلم الطلب بنفسك من البائع، ولا حاجة لعنوان توصيل.
                        <c:if test="${not empty seller.address or not empty seller.city}">
                          المكان: <c:out value="${seller.address}" /><c:if test="${not empty seller.address and not empty seller.city}">، </c:if><c:out value="${seller.city}" />
                        </c:if>
                        <c:if test="${not empty seller.user.phone}">
                          · هاتف البائع: <span dir="ltr"><c:out value="${seller.user.phone}" /></span>
                        </c:if>
                      </c:when>
                      <c:otherwise>هذا البائع لا يوفّر الاستلام.</c:otherwise>
                    </c:choose>
                  </span>
                </span>
              </label>
            </div>

            <c:if test="${not empty methodError}">
              <p id="methodError-${sid}" class="mt-3 flex items-center gap-1.5 text-sm font-semibold text-[#A63A2E]" role="alert">
                <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
                <c:out value="${methodError}" />
              </p>
            </c:if>
          </fieldset>
        </div>
      </c:forEach>

      <!-- Button row: back + next -->
      <div class="flex flex-wrap items-center justify-between gap-3 border-t border-[#D5E6DC] pt-5">
        <a href="${ctx}/cart" class="grid h-12 place-items-center rounded-[10px] border border-[#285943] bg-white px-6 text-base font-semibold text-[#285943] transition hover:bg-[#EEF6F1]">العودة إلى السلة</a>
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
