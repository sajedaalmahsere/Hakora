<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Seller – Order details & status (GET /seller/orders/{id}, SellerController.orderDetails)
  Model: seller, order, steps (List<OrderStep>, empty when rejected / cancelled), actions (List<OrderAction>)
  Change status: POST /seller/orders/{id}/status  (from = current status, to = chosen status).
  Reject / cancel ask for a confirmation first.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="الطلب #${order.id} | حاكورة" />
<c:set var="buyerPhone" value="${empty order.recipientPhone ? order.customer.phone : order.recipientPhone}" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-white font-sans text-brand-900 antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:flex-row lg:items-start lg:gap-8 lg:px-10 lg:pt-10">
<%@ include file="/WEB-INF/partials/seller-menu.jsp" %>

  <main class="flex min-w-0 flex-1 flex-col gap-6">
    <a href="${ctx}/seller/orders" class="flex h-11 items-center gap-1.5 self-start font-semibold text-brand-700 hover:underline">
      <svg class="h-[18px] w-[18px] rtl:rotate-0 ltr:rotate-180" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
      العودة إلى الطلبات
    </a>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header class="flex flex-col gap-1.5">
      <div class="flex flex-wrap items-center gap-3">
        <h1 class="heading text-3xl font-bold leading-tight text-brand-700">الطلب #${order.id}</h1>
        <hk:order-status order="${order}" />
      </div>
      <p class="text-brand-600/80"><c:out value="${order.createdAtText}" /> · ${order.fulfillmentLabel}</p>
    </header>

    <!-- Next step buttons -->
    <c:if test="${not empty actions}">
      <section aria-labelledby="actionsTitle" class="flex flex-col gap-4 rounded-2xl border border-brand-100 bg-brand-50 p-4 sm:p-5">
        <h2 id="actionsTitle" class="font-bold text-brand-800">
          <c:choose>
            <c:when test="${order.orderStatus == 'PENDING'}">راجع الطلب ثم اقبله أو ارفضه.</c:when>
            <c:when test="${order.orderStatus == 'ACCEPTED'}">ابدأ التحضير عندما تكون جاهزاً.</c:when>
            <c:when test="${order.orderStatus == 'PREPARING'}">عند الانتهاء، علّم الطلب جاهزاً.</c:when>
            <c:when test="${order.orderStatus == 'READY' and order.pickup}">عندما يستلم المشتري الطلب منك، أكّد الاستلام.</c:when>
            <c:when test="${order.orderStatus == 'READY'}">عند خروج الطلب للتوصيل، حدّث الحالة.</c:when>
            <c:otherwise>عند وصول الطلب للمشتري، أكّد التسليم.</c:otherwise>
          </c:choose>
        </h2>
        <div class="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-start">
          <c:forEach var="a" items="${actions}">
            <c:choose>
              <c:when test="${a.danger}">
                <%-- Reject / cancel: confirmation step without JavaScript --%>
                <details class="group sm:max-w-md">
                  <summary class="grid h-12 cursor-pointer list-none place-items-center rounded-xl border border-red-700 bg-white px-5 font-semibold text-red-700 transition hover:bg-red-50 group-open:hidden [&::-webkit-details-marker]:hidden">${a.label}</summary>
                  <div role="alertdialog" aria-labelledby="cx${a.name}" class="flex flex-col gap-3 rounded-xl border border-red-200 bg-red-50 p-4">
                    <p id="cx${a.name}" class="font-bold text-red-700">
                      <c:choose><c:when test="${a.name == 'REJECTED'}">هل تريد رفض هذا الطلب؟</c:when><c:otherwise>هل تريد إلغاء هذا الطلب؟</c:otherwise></c:choose>
                    </p>
                    <p class="text-sm">سيرى المشتري ذلك فوراً، ولا يمكن التراجع عنه.</p>
                    <form action="${ctx}/seller/orders/${order.id}/status" method="post">
                      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                      <input type="hidden" name="from" value="${order.orderStatus}">
                      <input type="hidden" name="to" value="${a.name}">
                      <button type="submit" class="h-11 w-full rounded-xl bg-red-700 font-semibold text-white transition hover:bg-red-800">
                        <c:choose><c:when test="${a.name == 'REJECTED'}">نعم، ارفض الطلب</c:when><c:otherwise>نعم، ألغِ الطلب</c:otherwise></c:choose>
                      </button>
                    </form>
                    <a href="${ctx}/seller/orders/${order.id}" class="grid h-11 place-items-center rounded-xl border border-brand-700 bg-white font-semibold text-brand-700">تراجع</a>
                  </div>
                </details>
              </c:when>
              <c:otherwise>
                <form action="${ctx}/seller/orders/${order.id}/status" method="post">
                  <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                  <input type="hidden" name="from" value="${order.orderStatus}">
                  <input type="hidden" name="to" value="${a.name}">
                  <button type="submit" class="h-12 w-full rounded-xl bg-brand-700 px-6 font-semibold text-white transition hover:bg-brand-800 sm:w-auto">${a.label}</button>
                </form>
              </c:otherwise>
            </c:choose>
          </c:forEach>
        </div>
      </section>
    </c:if>
    <c:if test="${empty actions}">
      <p class="text-sm text-brand-600/80">هذه حالة نهائية ولا يمكن تغييرها.</p>
    </c:if>

    <div class="grid gap-6 xl:grid-cols-[minmax(0,1fr)_340px] xl:items-start">
      <div class="flex min-w-0 flex-col gap-6">

        <!-- Items -->
        <section aria-labelledby="itemsTitle" class="rounded-2xl border border-brand-100 bg-white p-4 sm:p-5">
          <h2 id="itemsTitle" class="mb-2 text-lg font-bold">منتجاتك في هذا الطلب</h2>
          <ul class="divide-y divide-brand-100">
            <c:forEach var="it" items="${order.orderItems}">
              <li class="flex flex-wrap items-center justify-between gap-x-4 gap-y-1 py-3">
                <span class="flex min-w-0 flex-col">
                  <span class="font-semibold"><c:out value="${it.product.name}" /></span>
                  <span class="text-sm text-brand-600/80">
                    ${it.quantity} × <fmt:formatNumber value="${it.unitPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty it.product.unit}"> / <c:out value="${it.product.unit}" /></c:if>
                  </span>
                </span>
                <span class="whitespace-nowrap font-semibold"><fmt:formatNumber value="${it.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
              </li>
            </c:forEach>
          </ul>
          <p class="mt-2 flex items-center justify-between border-t border-brand-100 pt-3 text-lg font-bold">
            <span>المجموع</span>
            <span class="text-xl text-brand-700"><fmt:formatNumber value="${order.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
          </p>
        </section>

        <!-- Buyer -->
        <section aria-labelledby="buyerTitle" class="flex flex-col gap-1.5 rounded-2xl border border-brand-100 bg-white p-4 sm:p-5">
          <h2 id="buyerTitle" class="text-lg font-bold">المشتري</h2>
          <p class="font-semibold"><c:out value="${order.customer.fullName}" /></p>
          <c:if test="${not empty buyerPhone}">
            <p>هاتف: <a href="tel:${buyerPhone}" dir="ltr" class="font-semibold text-brand-700 underline underline-offset-4"><c:out value="${buyerPhone}" /></a></p>
          </c:if>
        </section>

        <!-- Delivery address OR pickup place -->
        <section aria-labelledby="whereTitle" class="flex flex-col gap-1.5 rounded-2xl border border-brand-100 bg-white p-4 sm:p-5">
          <c:choose>
            <c:when test="${order.pickup}">
              <h2 id="whereTitle" class="text-lg font-bold">الاستلام من متجرك</h2>
              <p class="font-semibold"><c:out value="${seller.sellerProfile.businessName}" /></p>
              <c:if test="${not empty seller.sellerProfile.city or not empty seller.sellerProfile.address}">
                <p><c:out value="${seller.sellerProfile.city}" /><c:if test="${not empty seller.sellerProfile.city and not empty seller.sellerProfile.address}">، </c:if><c:out value="${seller.sellerProfile.address}" /></p>
              </c:if>
            </c:when>
            <c:otherwise>
              <h2 id="whereTitle" class="text-lg font-bold">عنوان التوصيل</h2>
              <p><c:out value="${order.deliveryCity}" />، <c:out value="${order.deliveryStreet}" /></p>
              <p class="text-brand-600/80"><c:out value="${order.deliveryDetails}" /></p>
              <p class="mt-1.5 rounded-xl bg-brand-50 px-3 py-2.5 text-[15px]">
                <strong>تعليمات التوصيل:</strong>
                <c:choose><c:when test="${not empty order.deliveryInstructions}"><c:out value="${order.deliveryInstructions}" /></c:when><c:otherwise>لا توجد تعليمات.</c:otherwise></c:choose>
              </p>
            </c:otherwise>
          </c:choose>
        </section>

        <!-- Payment -->
        <section aria-labelledby="payTitle" class="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-brand-100 bg-white p-4 sm:p-5">
          <div>
            <h2 id="payTitle" class="text-lg font-bold">الدفع</h2>
            <p class="mt-0.5">${order.paymentLabel}</p>
          </div>
        </section>
      </div>

      <!-- Status timeline -->
      <section aria-labelledby="stepsTitle" class="rounded-2xl border border-brand-100 bg-white p-4 sm:p-5">
        <h2 id="stepsTitle" class="mb-3 text-lg font-bold">مراحل الطلب</h2>
        <c:choose>
          <c:when test="${empty steps}">
            <p class="rounded-xl bg-red-50 px-4 py-3 font-semibold text-red-700">
              <c:choose><c:when test="${order.orderStatus == 'REJECTED'}">رفضت هذا الطلب. لا يمكن تغييره.</c:when><c:otherwise>هذا الطلب ملغى ولا يحتاج أي إجراء.</c:otherwise></c:choose>
            </p>
          </c:when>
          <c:otherwise>
            <ol class="flex flex-col">
              <c:forEach var="st" items="${steps}" varStatus="loop">
                <li class="flex gap-3" ${st.current ? 'aria-current="step"' : ''}>
                  <span class="flex flex-col items-center">
                    <span class="grid h-8 w-8 shrink-0 place-items-center rounded-full text-sm font-bold
                                 ${st.done ? 'bg-brand-700 text-white' : st.current ? 'bg-amber-300 text-brand-900 ring-4 ring-amber-100' : 'border-2 border-brand-200 bg-white text-brand-600'}">
                      <c:choose><c:when test="${st.done}"><svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg><span class="sr-only">تمّت</span></c:when><c:otherwise>${st.number}</c:otherwise></c:choose>
                    </span>
                    <c:if test="${not loop.last}"><span class="min-h-5 w-0.5 flex-1 ${st.done ? 'bg-brand-700' : 'bg-brand-200'}" aria-hidden="true"></span></c:if>
                  </span>
                  <span class="flex flex-col pb-4 pt-1 leading-snug">
                    <span class="${st.current ? 'font-bold' : st.done ? '' : 'text-brand-600/80'}"><c:out value="${st.label}" /></span>
                    <c:if test="${st.current}"><span class="text-[13px] text-brand-600/80">الحالة الحالية</span></c:if>
                  </span>
                </li>
              </c:forEach>
            </ol>
          </c:otherwise>
        </c:choose>
      </section>
    </div>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>