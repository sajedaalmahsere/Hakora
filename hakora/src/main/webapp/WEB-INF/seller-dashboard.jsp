<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Seller dashboard – Overview (GET /seller/dashboard, SellerController.dashboard)
  Model: seller, productCount, activeCount, outCount, progressCount, doneCount,
         newOrderCount (waiting orders, added to every page), latestOrders (max 3),
         latestProducts (max 3), sellerTab = overview, categories (footer)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="sellerOverview" />
<c:set var="pageTitle" value="لوحة البائع | حاكورة" />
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
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header class="flex flex-wrap items-end justify-between gap-3">
      <div>
        <h1 class="heading text-3xl font-semibold leading-tight text-hk-green">أهلاً، <c:out value="${seller.fullName}" /></h1>
        <%-- The store (was the card at the top of the old side menu): avatar + name · type · city --%>
        <p class="mt-2 flex items-center gap-2.5">
          <span class="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-hk-pale text-[13px] font-semibold text-hk-ink" aria-hidden="true"><c:out value="${fn:substring(seller.sellerProfile.businessName, 0, 1)}" /></span>
          <span class="min-w-0 text-sm text-hk-muted">
            <strong class="font-semibold text-hk-ink"><c:out value="${seller.sellerProfile.businessName}" /></strong>
            · <span><c:choose><c:when test="${seller.sellerProfile.sellerType == 'FARMER'}">مزارع</c:when><c:otherwise>منتج منزلي</c:otherwise></c:choose></span><c:if test="${not empty seller.sellerProfile.city}"> · <span><c:out value="${seller.sellerProfile.city}" /></span></c:if>
          </span>
        </p>
        <p class="mt-2 text-hk-muted">هذا ملخص متجرك اليوم.</p>
      </div>
      <a href="${ctx}/seller/products/new" class="grid min-h-[52px] place-items-center rounded-full bg-hk-green px-5 text-[15px] font-semibold text-white transition hover:bg-hk-ink">+ إضافة منتج</a>
    </header>

    <!-- New orders alert -->
    <c:if test="${newOrderCount > 0}">
      <div class="flex flex-wrap items-center gap-3 rounded-2xl bg-hk-cream px-4 py-3.5">
        <span class="min-w-0 flex-1 basis-52 font-semibold text-hk-amber">لديك ${newOrderCount} طلبات جديدة قيد التحضير.</span>
        <a href="${ctx}/seller/orders?filter=new" class="grid min-h-[42px] place-items-center rounded-full bg-hk-green px-4 text-sm font-semibold text-white transition hover:bg-hk-ink">راجع الطلبات</a>
      </div>
    </c:if>

    <!-- Counts -->
    <div class="grid grid-cols-2 gap-3 sm:gap-5 lg:grid-cols-3">
      <%-- url:label:count --%>
      <a href="${ctx}/seller/products" class="rounded-[24px] bg-white p-4 shadow-card transition hover:-translate-y-0.5 sm:p-5">
        <span class="block text-sm text-hk-muted">إجمالي المنتجات</span>
        <span class="mt-1 block text-3xl font-semibold text-hk-green">${productCount}</span>
      </a>
      <a href="${ctx}/seller/products?status=active" class="rounded-[24px] bg-white p-4 shadow-card transition hover:-translate-y-0.5 sm:p-5">
        <span class="block text-sm text-hk-muted">منتجات نشطة</span>
        <span class="mt-1 block text-3xl font-semibold text-hk-green">${activeCount}</span>
      </a>
      <a href="${ctx}/seller/products?status=out" class="rounded-[24px] bg-white p-4 shadow-card transition hover:-translate-y-0.5 sm:p-5">
        <span class="block text-sm text-hk-muted">نفدت كميتها</span>
        <span class="mt-1 block text-3xl font-semibold text-hk-danger">${outCount}</span>
      </a>
      <a href="${ctx}/seller/orders?filter=new" class="rounded-[24px] bg-white p-4 shadow-card transition hover:-translate-y-0.5 sm:p-5">
        <span class="block text-sm text-hk-muted">طلبات جديدة</span>
        <span class="mt-1 block text-3xl font-semibold text-hk-amber">${newOrderCount}</span>
      </a>
      <a href="${ctx}/seller/orders?filter=progress" class="rounded-[24px] bg-white p-4 shadow-card transition hover:-translate-y-0.5 sm:p-5">
        <span class="block text-sm text-hk-muted">قيد التنفيذ</span>
        <span class="mt-1 block text-3xl font-semibold text-hk-green">${progressCount}</span>
      </a>
      <a href="${ctx}/seller/orders?filter=done" class="rounded-[24px] bg-white p-4 shadow-card transition hover:-translate-y-0.5 sm:p-5">
        <span class="block text-sm text-hk-muted">طلبات مكتملة</span>
        <span class="mt-1 block text-3xl font-semibold text-hk-green">${doneCount}</span>
      </a>
    </div>

    <div class="grid gap-6 xl:grid-cols-[minmax(0,3fr)_minmax(0,2fr)] xl:items-start">

      <!-- Latest orders -->
      <section aria-labelledby="latestOrdersTitle" class="flex flex-col rounded-[24px] bg-white shadow-card p-4 sm:p-5">
        <div class="mb-1 flex flex-wrap items-center justify-between gap-2">
          <h2 id="latestOrdersTitle" class="text-lg font-semibold text-hk-green">أحدث الطلبات</h2>
          <c:if test="${not empty latestOrders}">
            <a href="${ctx}/seller/orders?filter=all" class="text-[15px] font-semibold text-hk-green underline-offset-4 hover:underline">كل الطلبات</a>
          </c:if>
        </div>
        <c:choose>
          <c:when test="${empty latestOrders}">
            <p class="py-6 text-center text-hk-muted">لم يصلك أي طلب بعد. عندما يطلب أحد منتجاتك ستظهر هنا.</p>
          </c:when>
          <c:otherwise>
            <ul>
              <c:forEach var="o" items="${latestOrders}">
                <li class="flex flex-wrap items-center gap-x-4 gap-y-2 border-t border-hk-divider py-3 first:border-t-0">
                  <div class="flex min-w-0 flex-1 basis-40 flex-col">
                    <span class="truncate font-semibold">#${o.id} · <c:out value="${o.customer.fullName}" /></span>
                    <span class="text-[13px] text-hk-muted"><c:out value="${o.createdAtText}" /> · ${o.fulfillmentLabel}</span>
                  </div>
                  <span class="whitespace-nowrap font-semibold"><fmt:formatNumber value="${o.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
                  <hk:order-status order="${o}" />
                  <a href="${ctx}/seller/orders/${o.id}" class="grid min-h-[42px] place-items-center rounded-full border border-hk-strong px-3 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft">التفاصيل</a>
                </li>
              </c:forEach>
            </ul>
          </c:otherwise>
        </c:choose>
      </section>

      <!-- Latest products -->
      <section aria-labelledby="latestProductsTitle" class="flex flex-col rounded-[24px] bg-white shadow-card p-4 sm:p-5">
        <div class="mb-1 flex flex-wrap items-center justify-between gap-2">
          <h2 id="latestProductsTitle" class="text-lg font-semibold text-hk-green">أحدث المنتجات</h2>
          <c:if test="${not empty latestProducts}">
            <a href="${ctx}/seller/products" class="text-[15px] font-semibold text-hk-green underline-offset-4 hover:underline">كل المنتجات</a>
          </c:if>
        </div>
        <c:choose>
          <c:when test="${empty latestProducts}">
            <div class="flex flex-col items-center gap-3 py-6 text-center">
              <p class="text-hk-muted">لم تضف أي منتج بعد.</p>
              <a href="${ctx}/seller/products/new" class="grid min-h-[42px] place-items-center rounded-full bg-hk-green px-5 text-sm font-semibold text-white transition hover:bg-hk-ink">أضف أول منتج</a>
            </div>
          </c:when>
          <c:otherwise>
            <ul>
              <c:forEach var="p" items="${latestProducts}">
                <li class="flex items-center gap-3 border-t border-hk-divider py-3 first:border-t-0">
                  <span class="grid h-12 w-12 shrink-0 place-items-center overflow-hidden rounded-lg bg-hk-soft text-hk-pale">
                    <c:choose>
                      <c:when test="${not empty p.imageUrl}"><img src="<c:out value='${p.imageUrl}'/>" alt="" onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'" class="h-full w-full object-cover"></c:when>
                      <c:otherwise><svg class="h-7 w-7" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/></svg></c:otherwise>
                    </c:choose>
                  </span>
                  <div class="flex min-w-0 flex-1 flex-col">
                    <span class="truncate font-semibold"><c:out value="${p.name}" /></span>
                    <span class="text-[13px] text-hk-muted"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty p.unit}"> / <c:out value="${p.unit}" /></c:if></span>
                  </div>
                  <hk:stock-badge product="${p}" />
                </li>
              </c:forEach>
            </ul>
          </c:otherwise>
        </c:choose>
      </section>
    </div>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>