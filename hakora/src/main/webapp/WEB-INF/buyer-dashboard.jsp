<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Buyer dashboard – Overview «نظرة عامة» (GET /buyer/dashboard, BuyerController.dashboard)
  Design: "Buyer dashboard · Desktop"

  Model:
    buyer         – the signed-in User (role BUYER)
    latestOrders  – List<Order>, the 3 newest orders of this buyer (newest first)
    firstAddress  – the buyer's first saved Address, or null
    buyerTab      – "overview" (active menu item)
    categories    – for the footer

  TODO (not part of this task):
    - notifications bell / page (needs a new table – not in the approved ERD)
    - "default address" badge and «تعيين كافتراضي» button on the address card
      (addresses.is_default exists, but the feature is not built yet)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="لوحة المشتري | حاكورة" />
<c:set var="cardCls" value="rounded-[24px] bg-white shadow-card" />
<c:set var="headingCls" value="font-semibold text-hk-ink" />
<c:set var="btnPrimary" value="grid min-h-[52px] place-items-center rounded-full bg-hk-green px-6 text-base font-semibold text-white transition hover:bg-hk-ink" />
<c:set var="btnOutline" value="grid min-h-[42px] place-items-center rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
<script src="${ctx}/js/order-live.js" data-url="${ctx}/buyer/orders/live" defer></script>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-[1280px] flex-col gap-6 px-5 pb-16 pt-6 md:px-10 lg:flex-row lg:items-start lg:gap-8 lg:px-20 lg:pt-10">
<%@ include file="/WEB-INF/partials/buyer-menu.jsp" %>

  <main class="flex min-w-0 flex-1 flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <!-- Greeting -->
    <header class="flex flex-wrap items-end justify-between gap-4">
      <div>
        <h1 class="${headingCls} text-3xl leading-tight">أهلاً <c:out value="${buyer.fullName}" /></h1>
        <p class="mt-1.5 text-hk-muted">تابع طلباتك وعناوينك من مكان واحد.</p>
      </div>
      <a href="${ctx}/products" class="${btnPrimary}">تسوّق الآن</a>
    </header>

    <div class="grid items-start gap-6 xl:grid-cols-[minmax(0,2fr)_minmax(0,1fr)]">

      <!-- ===================== Latest orders ===================== -->
      <section class="${cardCls} overflow-hidden" aria-labelledby="latestTitle">
        <div class="flex flex-wrap items-center justify-between gap-2 border-b border-hk-divider px-5 py-4">
          <h2 id="latestTitle" class="${headingCls} text-xl">أحدث الطلبات</h2>
          <c:if test="${not empty latestOrders}">
            <a href="${ctx}/buyer/orders" class="text-sm font-semibold text-hk-green underline-offset-4 hover:underline">كل الطلبات</a>
          </c:if>
        </div>

        <c:choose>
          <c:when test="${empty latestOrders}">
            <div class="flex flex-col items-center gap-3 px-6 py-10 text-center">
              <span class="grid h-14 w-14 place-items-center rounded-full bg-hk-soft text-hk-green" aria-hidden="true">
                <svg class="h-7 w-7" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/></svg>
              </span>
              <p class="font-semibold">لا توجد طلبات بعد.</p>
              <p class="max-w-sm text-sm text-hk-muted">عندما تطلب من البائعين المحليين ستظهر طلباتك هنا.</p>
              <a href="${ctx}/products" class="${btnOutline}">تسوّق الآن</a>
            </div>
          </c:when>
          <c:otherwise>
            <ul class="divide-y divide-hk-divider">
              <c:forEach var="o" items="${latestOrders}">
                <li class="flex flex-wrap items-center gap-x-5 gap-y-2 px-5 py-4">
                  <div class="flex min-w-0 flex-1 flex-col gap-0.5">
                    <span class="font-semibold">الطلب #${o.id}</span>
                    <span class="truncate text-sm text-hk-muted"><c:out value="${o.createdAtText}" /> · <c:out value="${o.seller.businessName}" /></span>
                  </div>
                  <span class="whitespace-nowrap font-semibold"><fmt:formatNumber value="${o.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
                  <hk:status-badge order="${o}" />
                  <a href="${ctx}/buyer/orders/${o.id}" class="text-sm font-semibold text-hk-green underline-offset-4 hover:underline"
                     aria-label="عرض الطلب #${o.id}">عرض</a>
                </li>
              </c:forEach>
            </ul>
          </c:otherwise>
        </c:choose>
      </section>

      <!-- ===================== Address card ===================== -->
      <section class="${cardCls} flex flex-col gap-4 p-5" aria-labelledby="addressTitle">
        <h2 id="addressTitle" class="${headingCls} text-xl">عنوان التوصيل</h2>
        <c:choose>
          <c:when test="${empty firstAddress}">
            <p class="text-sm text-hk-muted">لا توجد عناوين محفوظة بعد. أضف عنواناً لتستخدمه عند الطلب.</p>
            <a href="${ctx}/buyer/addresses/new" class="${btnOutline}">إضافة عنوان</a>
          </c:when>
          <c:otherwise>
            <%-- TODO: "default address" badge – addresses.is_default exists, the feature is not built yet. --%>
            <address class="flex flex-col gap-0.5 rounded-xl bg-hk-soft px-4 py-3 not-italic">
              <span class="font-semibold"><c:out value="${firstAddress.city}" /><c:if test="${not empty firstAddress.street}"> · <c:out value="${firstAddress.street}" /></c:if></span>
              <span class="text-sm text-hk-muted"><c:out value="${firstAddress.details}" /></span>
            </address>
            <a href="${ctx}/buyer/addresses" class="${btnOutline}">إدارة العناوين</a>
          </c:otherwise>
        </c:choose>
      </section>
    </div>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
