<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Order confirmation «تم إرسال طلبك!» of "Cart & checkout · Desktop"
  (GET /orders/confirmation, CheckoutController.confirmation) – no stepper on this screen.

  Model:
    buyer       – the signed-in User
    orders      – List<Order>: the orders just placed, only this buyer's (one per seller)

  Per order: «طلب #id», badge «بانتظار موافقة البائع» (while PENDING; afterwards the real status),
  seller, method · place, payment · «غير مدفوع بعد», items with subtotals, «مجموع الطلب»,
  and «تتبع الطلب #id» -> /buyer/orders/{id}.
  Everything comes from the saved order (prices, delivery snapshot), not from the cart.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="تم إرسال طلبك | حاكورة" />
<c:set var="headingCls" value="font-['El_Messiri'] font-bold text-[#285943]" />
<c:set var="outlineBtn" value="grid h-12 place-items-center rounded-[10px] border border-[#285943] bg-white px-6 text-base font-semibold text-[#285943] transition hover:bg-[#EEF6F1]" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
<%@ include file="/WEB-INF/partials/design-fonts.jsp" %>
<script src="${ctx}/js/order-live.js" data-url="${ctx}/buyer/orders/live" defer></script>
</head>
<body class="min-h-screen bg-white font-sans text-[#292D27] antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-[820px] flex-col gap-6 px-5 pb-16 pt-8 md:px-10 lg:pt-12">

  <!-- ========== Header: icon + title + text ========== -->
  <header class="flex flex-col items-center gap-3 text-center">
    <span class="grid h-16 w-16 place-items-center rounded-full bg-[#EEF6F1] text-[#285943] ring-1 ring-[#D5E6DC]" aria-hidden="true">
      <svg class="h-8 w-8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="m5 12 5 5 9-10"/></svg>
    </span>
    <h1 class="${headingCls} text-3xl leading-tight">تم إرسال طلبك!</h1>
    <p class="max-w-[620px] text-[#5C6157]">
      <c:choose>
        <c:when test="${orders.size() gt 1}">
          أُرسلت ${orders.size()} طلبات إلى البائعين. سيقبل كل بائع طلبه ويبدأ بتحضيره، وتستطيع متابعة الحالة من لوحة المشتري.
        </c:when>
        <c:otherwise>
          أُرسل طلبك إلى البائع. سيقبل البائع طلبك ويبدأ بتحضيره، وتستطيع متابعة الحالة من لوحة المشتري.
        </c:otherwise>
      </c:choose>
    </p>
  </header>

  <!-- ========== One card per order ========== -->
  <c:forEach var="order" items="${orders}">
    <c:set var="seller" value="${order.seller}" />
    <section class="flex flex-col gap-4 rounded-2xl border border-[#D5E6DC] bg-white p-5" aria-labelledby="order-${order.id}">
      <div class="flex flex-wrap items-start justify-between gap-3">
        <div class="min-w-0">
          <h2 id="order-${order.id}" class="text-lg font-bold text-[#292D27]">طلب #${order.id}</h2>
          <p class="text-[#5C6157]"><c:out value="${seller.businessName}" /></p>
        </div>
        <c:choose>
          <c:when test="${order.orderStatus == 'PENDING'}">
            <span class="inline-flex items-center whitespace-nowrap rounded-full bg-[#F2C078] px-3 text-[13px] font-semibold leading-7 text-[#292D27]">بانتظار موافقة البائع</span>
          </c:when>
          <c:otherwise><hk:status-badge order="${order}" /></c:otherwise>
        </c:choose>
      </div>

      <dl class="flex flex-col gap-2 border-t border-[#D5E6DC] pt-4 text-[15px]">
        <div>
          <dt class="sr-only">طريقة الاستلام</dt>
          <dd class="font-semibold text-[#292D27]">
            <c:choose>
              <c:when test="${order.pickup}">
                استلام<c:if test="${not empty seller.address or not empty seller.city}"> · <c:out value="${seller.address}" /><c:if test="${not empty seller.address and not empty seller.city}">، </c:if><c:out value="${seller.city}" /></c:if>
              </c:when>
              <c:otherwise>
                توصيل · <c:out value="${order.deliveryCity}" /><c:if test="${not empty order.deliveryStreet}">، <c:out value="${order.deliveryStreet}" /></c:if>
              </c:otherwise>
            </c:choose>
          </dd>
        </div>
        <div class="flex flex-wrap items-center gap-x-1.5 gap-y-1">
          <dt class="sr-only">الدفع</dt>
          <dd><c:out value="${order.paymentLabel}" /> · <span class="text-[#5C6157]">غير مدفوع بعد</span></dd>
        </div>
      </dl>

      <ul class="flex flex-col gap-2 border-t border-[#D5E6DC] pt-4 text-[15px]">
        <c:forEach var="item" items="${order.orderItems}">
          <li class="flex items-start justify-between gap-3">
            <span class="min-w-0">${item.quantity} × <c:out value="${item.product.name}" /></span>
            <span class="shrink-0 font-semibold"><fmt:formatNumber value="${item.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
          </li>
        </c:forEach>
      </ul>

      <div class="flex items-center justify-between gap-3 border-t border-[#D5E6DC] pt-4">
        <span class="font-bold text-[#292D27]">مجموع الطلب</span>
        <span class="font-bold text-[#285943]"><fmt:formatNumber value="${order.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
      </div>

      <a href="${ctx}/buyer/orders/${order.id}" class="${outlineBtn} self-start">تتبع الطلب #${order.id}</a>
    </section>
  </c:forEach>

  <!-- ========== Buttons ========== -->
  <div class="flex flex-wrap items-center justify-center gap-3 pt-2">
    <a href="${ctx}/buyer/orders" class="grid h-12 place-items-center rounded-[10px] bg-[#285943] px-6 text-base font-semibold text-white transition hover:bg-[#1E4433]">عرض طلباتي</a>
    <a href="${ctx}/products" class="${outlineBtn}">متابعة التسوق</a>
  </div>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
