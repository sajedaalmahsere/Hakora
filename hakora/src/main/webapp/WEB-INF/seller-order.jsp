<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Seller – Order details & status (GET /seller/orders/{id}, SellerController.orderDetails)
  Model: seller, order, steps (List<OrderStep>, empty when rejected / cancelled), actions (List<OrderAction>)
  Change status: POST /seller/orders/{id}/status  (from = current status, to = chosen status).
  Reject / cancel ask for a confirmation first.
  Design: the ORDER CARD (same layout as the buyer's order page); the status buttons are the action pills.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="sellerOrders" />
<c:set var="pageTitle" value="الطلب #${order.id} | حاكورة" />
<c:set var="buyerPhone" value="${empty order.recipientPhone ? order.customer.phone : order.recipientPhone}" />
<c:set var="labelCls" value="text-[13px] text-hk-muted" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<%-- Full width (no side menu): the seller links are in the header nav, profile + logout in the account menu --%>
<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:px-10 lg:pt-10">

  <main class="flex min-w-0 flex-1 flex-col gap-6">
    <a href="${ctx}/seller/orders" class="hk-btn hk-btn-sm hk-btn-secondary gap-1.5 self-start px-4 text-sm">
      <svg class="h-4 w-4 rtl:rotate-0 ltr:rotate-180" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
      العودة إلى الطلبات
    </a>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <article class="flex flex-col gap-6 rounded-[28px] bg-white p-5 shadow-card sm:p-8" aria-labelledby="orderTitle">

      <!-- ===================== Top row: icon · number · status · date | status actions ===================== -->
      <header class="flex flex-wrap items-start justify-between gap-4">
        <div class="flex min-w-0 items-center gap-4">
          <span class="grid h-[52px] w-[52px] shrink-0 place-items-center rounded-2xl bg-hk-pale text-hk-green" aria-hidden="true">
            <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M21 8 12 3 3 8v8l9 5 9-5z"/><path d="m3 8 9 5 9-5M12 13v8"/></svg>
          </span>
          <div class="flex min-w-0 flex-col gap-1">
            <div class="flex flex-wrap items-center gap-2.5">
              <h1 id="orderTitle" class="text-2xl font-semibold leading-tight text-hk-ink">طلب #${order.id}</h1>
              <hk:order-status order="${order}" />
            </div>
            <p class="text-sm text-hk-muted"><c:out value="${order.createdAtText}" /> · ${order.fulfillmentLabel}</p>
          </div>
        </div>

        <%-- Next step buttons --%>
        <c:if test="${not empty actions}">
          <div class="flex flex-wrap items-start gap-2" aria-label="تغيير حالة الطلب">
            <c:forEach var="a" items="${actions}">
              <c:choose>
                <c:when test="${a.danger}">
                  <%-- Reject / cancel: confirmation step without JavaScript --%>
                  <details class="group sm:max-w-sm">
                    <summary class="inline-flex min-h-[42px] cursor-pointer list-none items-center rounded-full border border-hk-danger bg-white px-5 text-sm font-semibold text-hk-danger transition hover:bg-hk-pink group-open:hidden [&::-webkit-details-marker]:hidden">${a.label}</summary>
                    <div role="alertdialog" aria-labelledby="cx${a.name}" class="flex flex-col gap-3 rounded-2xl bg-hk-pink p-4">
                      <p id="cx${a.name}" class="font-semibold text-hk-danger">
                        <c:choose><c:when test="${a.name == 'REJECTED'}">هل تريد رفض هذا الطلب؟</c:when><c:otherwise>هل تريد إلغاء هذا الطلب؟</c:otherwise></c:choose>
                      </p>
                      <p class="text-sm">سيرى المشتري ذلك فوراً، ولا يمكن التراجع عنه.</p>
                      <form action="${ctx}/seller/orders/${order.id}/status" method="post">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                        <input type="hidden" name="from" value="${order.orderStatus}">
                        <input type="hidden" name="to" value="${a.name}">
                        <button type="submit" class="min-h-[42px] w-full rounded-full bg-hk-danger font-semibold text-white transition hover:bg-hk-danger/90">
                          <c:choose><c:when test="${a.name == 'REJECTED'}">نعم، ارفض الطلب</c:when><c:otherwise>نعم، ألغِ الطلب</c:otherwise></c:choose>
                        </button>
                      </form>
                      <a href="${ctx}/seller/orders/${order.id}" class="grid min-h-[42px] place-items-center rounded-full border border-hk-strong bg-white font-semibold text-hk-ink">تراجع</a>
                    </div>
                  </details>
                </c:when>
                <c:otherwise>
                  <form action="${ctx}/seller/orders/${order.id}/status" method="post">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    <input type="hidden" name="from" value="${order.orderStatus}">
                    <input type="hidden" name="to" value="${a.name}">
                    <button type="submit" class="min-h-[42px] rounded-full bg-hk-green px-5 text-sm font-semibold text-white transition hover:bg-hk-ink">${a.label}</button>
                  </form>
                </c:otherwise>
              </c:choose>
            </c:forEach>
          </div>
        </c:if>
      </header>

      <!-- ===================== «تتبع الطلب» ===================== -->
      <section aria-labelledby="stepsTitle" class="rounded-[22px] bg-hk-soft p-4 sm:p-6">
        <h2 id="stepsTitle" class="mb-5 text-lg font-semibold text-hk-ink" data-i18n="order.track"></h2>
        <c:choose>
          <c:when test="${empty steps}">
            <%-- Rejected / cancelled: no track, only the status --%>
            <div class="flex flex-wrap items-center gap-3">
              <hk:order-status order="${order}" />
              <p class="font-semibold text-hk-danger">
                <c:choose><c:when test="${order.orderStatus == 'REJECTED'}">رفضت هذا الطلب. لا يمكن تغييره.</c:when><c:otherwise>هذا الطلب ملغى ولا يحتاج أي إجراء.</c:otherwise></c:choose>
              </p>
            </div>
          </c:when>
          <c:otherwise>
            <div class="-mx-1 overflow-x-auto pb-1">
              <ol class="flex">
                <c:forEach var="st" items="${steps}" varStatus="loop">
                  <li class="relative flex min-w-[68px] flex-1 flex-col items-center gap-2 text-center" ${st.current ? 'aria-current="step"' : ''}>
                    <c:if test="${not loop.first}"><span class="absolute -start-1/2 top-[17px] h-0.5 w-full ${st.done or st.current ? 'bg-hk-green' : 'bg-hk-divider'}" aria-hidden="true"></span></c:if>
                    <span class="relative grid h-9 w-9 shrink-0 place-items-center rounded-full text-sm font-semibold
                                 ${st.done ? 'bg-hk-green text-white' : st.current ? 'bg-white text-hk-ink ring-4 ring-hk-honey' : 'bg-white text-hk-muted ring-1 ring-hk-strong'}">
                      <c:choose><c:when test="${st.done}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg><span class="sr-only">تمّت</span></c:when><c:otherwise>${st.number}</c:otherwise></c:choose>
                    </span>
                    <span class="flex flex-col px-1 text-xs leading-snug sm:text-[13px]">
                      <span class="${st.current ? 'font-semibold text-hk-ink' : st.done ? 'text-hk-text' : 'text-hk-muted'}"><c:out value="${st.label}" /></span>
                      <c:if test="${st.current}"><span class="text-[11px] text-hk-muted">الحالة الحالية</span></c:if>
                    </span>
                  </li>
                </c:forEach>
              </ol>
            </div>
          </c:otherwise>
        </c:choose>

        <%-- Hint for the next step (or: final state) --%>
        <p class="mt-5 border-t border-hk-divider pt-4 text-sm text-hk-muted">
          <c:choose>
            <c:when test="${empty actions}">هذه حالة نهائية ولا يمكن تغييرها.</c:when>
            <c:when test="${order.orderStatus == 'PREPARING'}">عند الانتهاء، علّم الطلب جاهزاً.</c:when>
            <c:when test="${order.orderStatus == 'READY' and order.pickup}">عندما يستلم المشتري الطلب منك، أكّد الاستلام.</c:when>
            <c:when test="${order.orderStatus == 'READY'}">عند خروج الطلب للتوصيل، حدّث الحالة.</c:when>
            <c:otherwise>عند وصول الطلب للمشتري، أكّد التسليم.</c:otherwise>
          </c:choose>
        </p>
      </section>

      <!-- ===================== Info columns ===================== -->
      <div class="grid gap-5 sm:grid-cols-3">
        <div class="flex flex-col gap-1">
          <span class="${labelCls}" data-i18n="order.buyer"></span>
          <span class="font-semibold"><c:out value="${order.customer.fullName}" /></span>
          <c:if test="${not empty buyerPhone}">
            <span class="text-sm">هاتف: <a href="tel:${buyerPhone}" dir="ltr" class="font-semibold text-hk-green underline underline-offset-4"><c:out value="${buyerPhone}" /></a></span>
          </c:if>
        </div>

        <div class="flex flex-col gap-1">
          <c:choose>
            <c:when test="${order.pickup}">
              <span class="${labelCls}">الاستلام من متجرك</span>
              <span class="font-semibold"><c:out value="${seller.sellerProfile.businessName}" /></span>
              <c:if test="${not empty seller.sellerProfile.city or not empty seller.sellerProfile.address}">
                <span class="text-sm"><c:out value="${seller.sellerProfile.city}" /><c:if test="${not empty seller.sellerProfile.city and not empty seller.sellerProfile.address}">، </c:if><c:out value="${seller.sellerProfile.address}" /></span>
              </c:if>
            </c:when>
            <c:otherwise>
              <span class="${labelCls}">عنوان التوصيل</span>
              <span class="font-semibold"><c:out value="${order.deliveryCity}" />، <c:out value="${order.deliveryStreet}" /></span>
              <span class="text-sm text-hk-muted"><c:out value="${order.deliveryDetails}" /></span>
            </c:otherwise>
          </c:choose>
        </div>

        <div class="flex flex-col gap-1">
          <span class="${labelCls}">الدفع</span>
          <span class="font-semibold">${order.paymentLabel}</span>
        </div>
      </div>

      <c:if test="${not order.pickup}">
        <p class="rounded-2xl bg-hk-soft px-4 py-3 text-[15px]">
          <strong class="font-semibold">تعليمات التوصيل:</strong>
          <c:choose><c:when test="${not empty order.deliveryInstructions}"><c:out value="${order.deliveryInstructions}" /></c:when><c:otherwise>لا توجد تعليمات.</c:otherwise></c:choose>
        </p>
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
