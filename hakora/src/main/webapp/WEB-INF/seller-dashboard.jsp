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
<c:set var="pageTitle" value="لوحة البائع | حاكورة" />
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
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header class="flex flex-wrap items-end justify-between gap-3">
      <div>
        <h1 class="heading text-3xl font-bold leading-tight text-brand-700">أهلاً، <c:out value="${seller.fullName}" /></h1>
        <p class="mt-1.5 text-brand-600/80">هذا ملخص متجرك اليوم.</p>
      </div>
      <a href="${ctx}/seller/products/new" class="grid h-12 place-items-center rounded-xl bg-brand-700 px-5 text-[15px] font-semibold text-white transition hover:bg-brand-800">+ إضافة منتج</a>
    </header>

    <!-- New orders alert -->
    <c:if test="${newOrderCount > 0}">
      <div class="flex flex-wrap items-center gap-3 rounded-2xl border border-amber-300 bg-cream-100 px-4 py-3.5">
        <span class="min-w-0 flex-1 basis-52 font-semibold text-amber-900">لديك ${newOrderCount} طلبات جديدة بانتظار القبول أو الرفض.</span>
        <a href="${ctx}/seller/orders?filter=new" class="grid h-10 place-items-center rounded-lg bg-brand-700 px-4 text-sm font-semibold text-white transition hover:bg-brand-800">راجع الطلبات</a>
      </div>
    </c:if>

    <!-- Counts -->
    <div class="grid grid-cols-2 gap-3 sm:gap-5 lg:grid-cols-3">
      <%-- url:label:count --%>
      <a href="${ctx}/seller/products" class="rounded-2xl border border-brand-100 bg-white p-4 transition hover:border-brand-500/60 sm:p-5">
        <span class="block text-sm text-brand-600/80">إجمالي المنتجات</span>
        <span class="mt-1 block text-3xl font-bold text-brand-700">${productCount}</span>
      </a>
      <a href="${ctx}/seller/products?status=active" class="rounded-2xl border border-brand-100 bg-white p-4 transition hover:border-brand-500/60 sm:p-5">
        <span class="block text-sm text-brand-600/80">منتجات نشطة</span>
        <span class="mt-1 block text-3xl font-bold text-brand-700">${activeCount}</span>
      </a>
      <a href="${ctx}/seller/products?status=out" class="rounded-2xl border border-brand-100 bg-white p-4 transition hover:border-brand-500/60 sm:p-5">
        <span class="block text-sm text-brand-600/80">نفدت كميتها</span>
        <span class="mt-1 block text-3xl font-bold text-red-700">${outCount}</span>
      </a>
      <a href="${ctx}/seller/orders?filter=new" class="rounded-2xl border border-brand-100 bg-white p-4 transition hover:border-brand-500/60 sm:p-5">
        <span class="block text-sm text-brand-600/80">طلبات جديدة</span>
        <span class="mt-1 block text-3xl font-bold text-amber-900">${newOrderCount}</span>
      </a>
      <a href="${ctx}/seller/orders?filter=progress" class="rounded-2xl border border-brand-100 bg-white p-4 transition hover:border-brand-500/60 sm:p-5">
        <span class="block text-sm text-brand-600/80">قيد التنفيذ</span>
        <span class="mt-1 block text-3xl font-bold text-brand-700">${progressCount}</span>
      </a>
      <a href="${ctx}/seller/orders?filter=done" class="rounded-2xl border border-brand-100 bg-white p-4 transition hover:border-brand-500/60 sm:p-5">
        <span class="block text-sm text-brand-600/80">طلبات مكتملة</span>
        <span class="mt-1 block text-3xl font-bold text-brand-700">${doneCount}</span>
      </a>
    </div>

    <div class="grid gap-6 xl:grid-cols-[minmax(0,3fr)_minmax(0,2fr)] xl:items-start">

      <!-- Latest orders -->
      <section aria-labelledby="latestOrdersTitle" class="flex flex-col rounded-2xl border border-brand-100 bg-white p-4 sm:p-5">
        <div class="mb-1 flex flex-wrap items-center justify-between gap-2">
          <h2 id="latestOrdersTitle" class="text-lg font-bold text-brand-700">أحدث الطلبات</h2>
          <c:if test="${not empty latestOrders}">
            <a href="${ctx}/seller/orders?filter=all" class="text-[15px] font-semibold text-brand-700 underline-offset-4 hover:underline">كل الطلبات</a>
          </c:if>
        </div>
        <c:choose>
          <c:when test="${empty latestOrders}">
            <p class="py-6 text-center text-brand-600/80">لم يصلك أي طلب بعد. عندما يطلب أحد منتجاتك ستظهر هنا.</p>
          </c:when>
          <c:otherwise>
            <ul>
              <c:forEach var="o" items="${latestOrders}">
                <li class="flex flex-wrap items-center gap-x-4 gap-y-2 border-t border-brand-100 py-3 first:border-t-0">
                  <div class="flex min-w-0 flex-1 basis-40 flex-col">
                    <span class="truncate font-bold">#${o.id} · <c:out value="${o.customer.fullName}" /></span>
                    <span class="text-[13px] text-brand-600/80"><c:out value="${o.createdAtText}" /> · ${o.fulfillmentLabel}</span>
                  </div>
                  <span class="whitespace-nowrap font-bold"><fmt:formatNumber value="${o.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
                  <hk:order-status order="${o}" />
                  <a href="${ctx}/seller/orders/${o.id}" class="grid h-10 place-items-center rounded-lg border border-brand-700 px-3 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">التفاصيل</a>
                </li>
              </c:forEach>
            </ul>
          </c:otherwise>
        </c:choose>
      </section>

      <!-- Latest products -->
      <section aria-labelledby="latestProductsTitle" class="flex flex-col rounded-2xl border border-brand-100 bg-white p-4 sm:p-5">
        <div class="mb-1 flex flex-wrap items-center justify-between gap-2">
          <h2 id="latestProductsTitle" class="text-lg font-bold text-brand-700">أحدث المنتجات</h2>
          <c:if test="${not empty latestProducts}">
            <a href="${ctx}/seller/products" class="text-[15px] font-semibold text-brand-700 underline-offset-4 hover:underline">كل المنتجات</a>
          </c:if>
        </div>
        <c:choose>
          <c:when test="${empty latestProducts}">
            <div class="flex flex-col items-center gap-3 py-6 text-center">
              <p class="text-brand-600/80">لم تضف أي منتج بعد.</p>
              <a href="${ctx}/seller/products/new" class="grid h-11 place-items-center rounded-xl bg-brand-700 px-5 text-sm font-semibold text-white transition hover:bg-brand-800">أضف أول منتج</a>
            </div>
          </c:when>
          <c:otherwise>
            <ul>
              <c:forEach var="p" items="${latestProducts}">
                <li class="flex items-center gap-3 border-t border-brand-100 py-3 first:border-t-0">
                  <span class="grid h-12 w-12 shrink-0 place-items-center overflow-hidden rounded-lg bg-brand-50 text-brand-200">
                    <c:choose>
                      <c:when test="${not empty p.imageUrl}"><img src="<c:out value='${p.imageUrl}'/>" alt="" onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'" class="h-full w-full object-cover"></c:when>
                      <c:otherwise><svg class="h-7 w-7" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/></svg></c:otherwise>
                    </c:choose>
                  </span>
                  <div class="flex min-w-0 flex-1 flex-col">
                    <span class="truncate font-semibold"><c:out value="${p.name}" /></span>
                    <span class="text-[13px] text-brand-600/80"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty p.unit}"> / <c:out value="${p.unit}" /></c:if></span>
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