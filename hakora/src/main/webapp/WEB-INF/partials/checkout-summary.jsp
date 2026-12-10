<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Order summary sidebar «ملخص الطلب» (cart and every checkout step).

  Needs in the model / page:
    ${groups}        – List<CartSellerGroup> (one per seller = one order)
    ${cartTotal}     – BigDecimal, sum of the orders
    ${checkoutStep}  – 1 = cart, 2 = delivery, 3 = payment, 4 = review
    ${hasProblems}   – (cart step) true when an item must be fixed before checkout
    ${methods}         – (checkout steps) Map sellerId -> DELIVERY | PICKUP, the method chosen per order
    ${deliveryAddress} – (checkout steps) the chosen Address when delivery is used, otherwise empty
    ${payments}        – (step ٣ on) Map sellerId -> CASH_ON_DELIVERY | CASH_ON_PICKUP

  Rows: one per seller order «[seller] · توصيل/استلام» (the method once it is chosen) with its subtotal,
  «التوصيل إلى [city، street]» when delivery is used, «الدفع» from step ٣ on, then «المجموع الكلي»,
  the delivery-fee note and, for more than one seller, the "separate orders" note.
  Cart step only: the «متابعة إلى الدفع» button and the «متابعة التسوق» link.

  Warm heritage design: cream panel (hk-panel), hairlines, display-font title, pill buttons.
--%>
<aside class="hk-panel flex flex-col gap-4 p-6 lg:sticky lg:top-[108px]" aria-labelledby="summaryTitle">
  <h2 id="summaryTitle" class="font-display text-[28px] font-bold leading-snug text-ink">ملخص الطلب</h2>

  <ul class="flex flex-col gap-2.5 border-t border-line pt-4 text-[15px]">
    <c:forEach var="summaryGroup" items="${groups}">
      <li class="flex items-start justify-between gap-3">
        <c:set var="summaryMethod" value="${methods[summaryGroup.seller.id]}" />
        <span class="min-w-0 text-ink-2"><c:out value="${summaryGroup.seller.businessName}" /><c:if test="${checkoutStep ge 2}"><c:if test="${summaryMethod == 'DELIVERY'}"> · توصيل</c:if><c:if test="${summaryMethod == 'PICKUP'}"> · استلام</c:if></c:if></span>
        <span class="shrink-0 font-semibold tabular-nums text-ink"><fmt:formatNumber value="${summaryGroup.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
      </li>
    </c:forEach>
  </ul>

  <%-- «التوصيل إلى»: only when at least one order uses delivery and an address is chosen. --%>
  <c:if test="${checkoutStep ge 2 and not empty deliveryAddress}">
    <div class="flex items-start justify-between gap-3 border-t border-line pt-4 text-[15px]">
      <span class="shrink-0 text-ink-2">التوصيل إلى</span>
      <span class="text-end font-semibold text-ink"><c:out value="${deliveryAddress.city}" /><c:if test="${not empty deliveryAddress.street}">، <c:out value="${deliveryAddress.street}" /></c:if></span>
    </div>
  </c:if>

  <%-- «الدفع»: from step ٣ on (cash on delivery and/or cash on pickup, from the payment per order). --%>
  <c:if test="${checkoutStep ge 3 and not empty payments}">
    <c:set var="payOnDelivery" value="false" />
    <c:set var="payOnPickup" value="false" />
    <c:forEach var="summaryGroup" items="${groups}">
      <c:if test="${payments[summaryGroup.seller.id] == 'CASH_ON_DELIVERY'}"><c:set var="payOnDelivery" value="true" /></c:if>
      <c:if test="${payments[summaryGroup.seller.id] == 'CASH_ON_PICKUP'}"><c:set var="payOnPickup" value="true" /></c:if>
    </c:forEach>
    <div class="flex items-start justify-between gap-3 border-t border-line pt-4 text-[15px]">
      <span class="shrink-0 text-ink-2">الدفع</span>
      <span class="text-end font-semibold text-ink">
        <c:choose>
          <c:when test="${payOnDelivery and payOnPickup}">نقداً عند التوصيل أو الاستلام</c:when>
          <c:when test="${payOnPickup}">نقداً عند الاستلام</c:when>
          <c:otherwise>نقداً عند التوصيل</c:otherwise>
        </c:choose>
      </span>
    </div>
  </c:if>

  <div class="flex items-center justify-between gap-3 border-t border-line-strong pt-4">
    <span class="text-lg font-bold text-ink">المجموع الكلي</span>
    <span class="hk-price text-[22px] text-green"><fmt:formatNumber value="${cartTotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
  </div>

  <p class="text-sm leading-relaxed text-ink-2">لا تُضاف رسوم توصيل: لم تُحدَّد رسوم توصيل في المشروع بعد.</p>

  <c:if test="${groups.size() gt 1}">
    <p class="rounded-2xl bg-sand-2 px-4 py-3 text-sm leading-relaxed text-ink">
      سلتك فيها منتجات من ${groups.size()} بائعين، لذلك سيُنشأ ${groups.size()} طلبات منفصلة، طلب لكل بائع.
      كل بائع يقبل طلبه ويحضّره بنفسه.
    </p>
  </c:if>

  <c:if test="${checkoutStep == 1}">
    <c:choose>
      <c:when test="${hasProblems}">
        <p class="text-sm font-semibold text-danger" role="alert">بعض المنتجات في سلتك تحتاج إلى تعديل قبل المتابعة.</p>
        <button type="button" disabled class="hk-btn hk-btn-primary w-full">متابعة إلى الدفع</button>
      </c:when>
      <c:otherwise>
        <a href="${ctx}/checkout/delivery" class="hk-btn hk-btn-primary w-full">متابعة إلى الدفع</a>
      </c:otherwise>
    </c:choose>
    <a href="${ctx}/products" class="hk-link self-center text-sm">متابعة التسوق</a>
  </c:if>
</aside>
