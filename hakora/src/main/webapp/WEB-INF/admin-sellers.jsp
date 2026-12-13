<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Admin – Sellers (GET /admin/sellers?q=&type=all|FARMER|HOME_PRODUCER&city=&sort=orders|sales|products,
  AdminController.sellers). READ-ONLY.
  Model: sellers (List<AdminSellerRow>, already filtered and sorted on the server), cities (for the select),
         q, type, city, sort, countAll / countFarmers / countHome (pills), shownCount.
  GET form: the search, city, sort and type stay in the URL (and after a refresh).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="adminSellers" />
<c:set var="pageTitle" value="البائعين | لوحة المدير | حاكورة" />
<c:set var="pillOn" value="bg-hk-green text-white" />
<c:set var="pillOff" value="border border-hk-strong bg-white text-hk-ink hover:bg-hk-soft" />
<c:set var="label" value="text-sm font-semibold text-hk-ink" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/admin-i18n.js" defer></script>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-10 pt-6 lg:px-10 lg:pt-10">

  <header>
    <h1 class="heading text-3xl font-semibold leading-tight text-hk-green" data-i18n="admin.sellers.title">البائعين</h1>
    <p class="mt-2 text-hk-muted" data-i18n="admin.sellers.sub">المزارعين والمنتجين المنزليين ومتاجرهم.</p>
  </header>

  <section class="flex flex-col gap-4 rounded-[24px] bg-white p-4 shadow-card sm:p-5">
    <!-- Search, city, sort (GET: stays in the URL) -->
    <form action="${ctx}/admin/sellers" method="get" role="search" class="grid gap-3 sm:grid-cols-2 lg:grid-cols-[minmax(0,2fr)_minmax(0,1fr)_minmax(0,1fr)_auto] lg:items-end">
      <input type="hidden" name="type" value="${type}">
      <div class="flex min-w-0 flex-col gap-1.5 sm:col-span-2 lg:col-span-1">
        <label for="q" class="${label}" data-i18n="admin.sellers.searchLabel">ابحث باسم المتجر أو صاحبه</label>
        <input id="q" name="q" type="search" value="<c:out value='${q}'/>" maxlength="100" class="hk-field"
               data-i18n-placeholder="admin.sellers.searchPh" placeholder="مثال: مزرعة">
      </div>
      <div class="flex min-w-0 flex-col gap-1.5">
        <label for="city" class="${label}" data-i18n="admin.col.city">المدينة</label>
        <select id="city" name="city" class="hk-field cursor-pointer">
          <option value="" data-i18n="admin.sellers.allCities">كل المدن</option>
          <c:forEach var="ct" items="${cities}">
            <option value="<c:out value='${ct}'/>" ${ct == city ? 'selected' : ''}><c:out value="${ct}" /></option>
          </c:forEach>
        </select>
      </div>
      <div class="flex min-w-0 flex-col gap-1.5">
        <label for="sort" class="${label}" data-i18n="admin.sellers.sort">الترتيب</label>
        <select id="sort" name="sort" class="hk-field cursor-pointer">
          <option value="orders" ${sort == 'orders' ? 'selected' : ''} data-i18n="admin.sort.orders">الأكثر طلبات</option>
          <option value="sales" ${sort == 'sales' ? 'selected' : ''} data-i18n="admin.sort.sales">الأعلى مبيعات</option>
          <option value="products" ${sort == 'products' ? 'selected' : ''} data-i18n="admin.sort.products">الأكثر منتجات</option>
        </select>
      </div>
      <button type="submit" class="hk-btn hk-btn-primary min-h-12 px-6 sm:col-span-2 lg:col-span-1" data-i18n="admin.apply">عرض</button>
    </form>

    <!-- Type pills (keep the search, city and sort) -->
    <div class="flex flex-wrap items-center gap-2">
      <c:url var="tAll" value="/admin/sellers"><c:param name="q" value="${q}" /><c:param name="city" value="${city}" /><c:param name="sort" value="${sort}" /><c:param name="type" value="all" /></c:url>
      <c:url var="tFarm" value="/admin/sellers"><c:param name="q" value="${q}" /><c:param name="city" value="${city}" /><c:param name="sort" value="${sort}" /><c:param name="type" value="FARMER" /></c:url>
      <c:url var="tHome" value="/admin/sellers"><c:param name="q" value="${q}" /><c:param name="city" value="${city}" /><c:param name="sort" value="${sort}" /><c:param name="type" value="HOME_PRODUCER" /></c:url>
      <a href="${tAll}" class="inline-flex min-h-10 items-center gap-1.5 rounded-full px-4 text-sm font-semibold transition ${type == 'all' ? pillOn : pillOff}" ${type == 'all' ? 'aria-current="page"' : ''}><span data-i18n="admin.pill.all">الكل</span> · ${countAll}</a>
      <a href="${tFarm}" class="inline-flex min-h-10 items-center gap-1.5 rounded-full px-4 text-sm font-semibold transition ${type == 'FARMER' ? pillOn : pillOff}" ${type == 'FARMER' ? 'aria-current="page"' : ''}><span data-i18n="admin.pill.farmers">مزارعين</span> · ${countFarmers}</a>
      <a href="${tHome}" class="inline-flex min-h-10 items-center gap-1.5 rounded-full px-4 text-sm font-semibold transition ${type == 'HOME_PRODUCER' ? pillOn : pillOff}" ${type == 'HOME_PRODUCER' ? 'aria-current="page"' : ''}><span data-i18n="admin.pill.home">منتجين منزليين</span> · ${countHome}</a>
      <span class="ms-auto text-sm text-hk-muted" role="status">${shownCount} <span data-i18n="admin.sellers.count">بائع</span></span>
    </div>
  </section>

  <c:choose>
    <c:when test="${empty sellers}">
      <p class="rounded-[24px] bg-white p-8 text-center text-hk-muted shadow-card" data-i18n="admin.sellers.empty">ما في بائعين بهالاختيار.</p>
    </c:when>
    <c:otherwise>
      <ul class="grid gap-5 md:grid-cols-2 lg:grid-cols-3">
        <c:forEach var="st" items="${sellers}">
          <li class="flex flex-col gap-4 rounded-[24px] bg-white p-4 shadow-card sm:p-5">
            <div class="flex items-start gap-3">
              <span class="grid h-12 w-12 shrink-0 place-items-center rounded-2xl bg-hk-pale text-lg font-semibold text-hk-ink" aria-hidden="true"><c:out value="${st.initial}" /></span>
              <div class="flex min-w-0 flex-1 flex-col">
                <h2 class="truncate text-lg font-semibold text-hk-ink"><bdi><c:out value="${st.businessName}" /></bdi></h2>
                <p class="truncate text-[13px] text-hk-muted"><bdi><c:out value="${st.ownerName}" /></bdi><c:if test="${not empty st.city}"> · <c:out value="${st.city}" /></c:if></p>
              </div>
            </div>
            <c:if test="${not empty st.description}">
              <p class="line-clamp-2 text-sm leading-relaxed text-hk-muted"><bdi><c:out value="${st.description}" /></bdi></p>
            </c:if>
            <p class="flex flex-wrap gap-2">
              <span class="hk-chip bg-hk-soft text-hk-ink"><c:out value="${st.sellerTypeLabel}" /></span>
              <c:if test="${st.offersDelivery}"><span class="hk-chip bg-hk-pale text-hk-green" data-i18n="admin.chip.delivery">توصيل</span></c:if>
              <c:if test="${st.offersPickup}"><span class="hk-chip bg-hk-honey/40 text-hk-amber" data-i18n="admin.chip.pickup">استلام</span></c:if>
              <%-- Home producers: «شهادة صحية» in the status colour, or «بدون شهادة» in grey --%>
              <c:if test="${st.sellerType == 'HOME_PRODUCER'}"><hk:certificate-chip status="${st.certificateStatus}" compact="true" /></c:if>
            </p>
            <dl class="mt-auto grid grid-cols-3 gap-2 border-t border-hk-divider pt-3 text-center">
              <div class="flex min-w-0 flex-col">
                <dt class="text-xs text-hk-muted" data-i18n="admin.mini.products">المنتجات</dt>
                <dd class="text-lg font-semibold text-hk-green">${st.productsOnShow}</dd>
                <dd class="truncate text-[11px] text-hk-muted">
                  <c:choose>
                    <c:when test="${st.productsEndingSoon > 0}"><span class="text-hk-amber">${st.productsEndingSoon} <span data-i18n="admin.mini.soon">تنتهي قريباً</span></span></c:when>
                    <c:otherwise>${st.productsAvailable} <span data-i18n="admin.w.available">متوفر</span></c:otherwise>
                  </c:choose>
                </dd>
              </div>
              <div class="flex min-w-0 flex-col">
                <dt class="text-xs text-hk-muted" data-i18n="admin.col.orders">الطلبات</dt>
                <dd class="text-lg font-semibold text-hk-green">${st.orderCount}</dd>
                <dd class="truncate text-[11px] text-hk-muted">${st.activeOrders} <span data-i18n="admin.w.active">جارية</span></dd>
              </div>
              <div class="flex min-w-0 flex-col">
                <dt class="text-xs text-hk-muted" data-i18n="admin.stat.sales">المبيعات</dt>
                <dd class="whitespace-nowrap text-lg font-semibold text-hk-green"><fmt:formatNumber value="${st.sales}" minFractionDigits="0" maxFractionDigits="2" /> ₪</dd>
              </div>
            </dl>
            <a href="${ctx}/admin/sellers/${st.id}" class="hk-btn hk-btn-secondary hk-btn-sm" data-i18n="admin.sellers.details">عرض التفاصيل</a>
          </li>
        </c:forEach>
      </ul>
    </c:otherwise>
  </c:choose>
</main>

<%@ include file="/WEB-INF/partials/admin-footer.jsp" %>
</body>
</html>
