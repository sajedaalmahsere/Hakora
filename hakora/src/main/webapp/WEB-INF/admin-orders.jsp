<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Admin – Orders (GET /admin/orders?q=&status=all|PREPARING|READY|OUT_FOR_DELIVERY|DELIVERED|PICKED_UP|CANCELLED
  &method=all|DELIVERY|PICKUP&period=all|today|7days|30days&sort=newest|oldest|total&page=, AdminController.orders). READ-ONLY.
  Model: orders (List<AdminOrderRow>: only the rows of this page, filtered and sorted on the server),
         pageInfo (AdminPageInfo), totals (AdminStats: orders, activeOrders, completedOrders, sales),
         counts (Map status -> count, + "all"), q, status, method, period, sort.
  The 4 boxes and the status pills follow the search, method and period (not the chosen status).
  Only the 6 statuses are shown; old PENDING / ACCEPTED / REJECTED orders are left out.
  GET form: every filter stays in the URL (and after a refresh).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="adminOrders" />
<c:set var="pageTitle" value="الطلبات | لوحة المدير | حاكورة" />
<c:set var="pillOn" value="bg-hk-green text-white" />
<c:set var="pillOff" value="border border-hk-strong bg-white text-hk-ink hover:bg-hk-soft" />
<c:set var="label" value="text-sm font-semibold text-hk-ink" />
<c:set var="statCard" value="flex flex-col gap-1 rounded-[24px] bg-white p-4 shadow-card sm:p-5" />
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
    <h1 class="heading text-3xl font-semibold leading-tight text-hk-green" data-i18n="admin.ordersPage.title">الطلبات</h1>
    <p class="mt-2 text-hk-muted" data-i18n="admin.ordersPage.sub">كل طلبات حاكورة من كل المتاجر.</p>
  </header>

  <!-- 4 boxes for the chosen search, method and period -->
  <div class="grid grid-cols-2 gap-3 sm:gap-5 lg:grid-cols-4">
    <div class="${statCard}">
      <span class="text-sm text-hk-muted" data-i18n="admin.ordersPage.count">عدد الطلبات</span>
      <span class="text-3xl font-semibold text-hk-green">${totals.orders}</span>
    </div>
    <div class="${statCard}">
      <span class="text-sm text-hk-muted" data-i18n="admin.ordersPage.active">جارية</span>
      <span class="text-3xl font-semibold text-hk-green">${totals.activeOrders}</span>
    </div>
    <div class="${statCard}">
      <span class="text-sm text-hk-muted" data-i18n="admin.ordersPage.completed">مكتملة</span>
      <span class="text-3xl font-semibold text-hk-green">${totals.completedOrders}</span>
    </div>
    <div class="${statCard}">
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.sales">المبيعات</span>
      <span class="whitespace-nowrap text-3xl font-semibold text-hk-green"><fmt:formatNumber value="${totals.sales}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
      <span class="text-xs text-hk-muted" data-i18n="admin.stat.salesSub">من الطلبات المكتملة</span>
    </div>
  </div>

  <section class="flex flex-col gap-4 rounded-[24px] bg-white p-4 shadow-card sm:p-5">
    <!-- Search, method, period, sort (GET: stays in the URL) -->
    <form action="${ctx}/admin/orders" method="get" role="search" class="grid gap-3 sm:grid-cols-2 lg:grid-cols-[minmax(0,2fr)_minmax(0,1fr)_minmax(0,1fr)_minmax(0,1fr)_auto] lg:items-end">
      <input type="hidden" name="status" value="${status}">
      <div class="flex min-w-0 flex-col gap-1.5 sm:col-span-2 lg:col-span-1">
        <label for="q" class="${label}" data-i18n="admin.ordersPage.searchLabel">ابحث برقم الطلب أو اسم المشتري أو المتجر أو هاتف المستلم</label>
        <input id="q" name="q" type="search" value="<c:out value='${q}'/>" maxlength="100" class="hk-field"
               data-i18n-placeholder="admin.ordersPage.searchPh" placeholder="مثال: 12 أو ليلى">
      </div>
      <div class="flex min-w-0 flex-col gap-1.5">
        <label for="method" class="${label}" data-i18n="admin.col.fulfillment">الاستلام</label>
        <select id="method" name="method" class="hk-field cursor-pointer">
          <option value="all" ${method == 'all' ? 'selected' : ''} data-i18n="admin.pill.all">الكل</option>
          <option value="DELIVERY" ${method == 'DELIVERY' ? 'selected' : ''} data-i18n="admin.fulfil.delivery">توصيل</option>
          <option value="PICKUP" ${method == 'PICKUP' ? 'selected' : ''} data-i18n="admin.fulfil.pickup">استلام</option>
        </select>
      </div>
      <div class="flex min-w-0 flex-col gap-1.5">
        <label for="period" class="${label}" data-i18n="admin.filter.period">الفترة</label>
        <select id="period" name="period" class="hk-field cursor-pointer">
          <option value="all" ${period == 'all' ? 'selected' : ''} data-i18n="admin.period.all">كل الوقت</option>
          <option value="today" ${period == 'today' ? 'selected' : ''} data-i18n="admin.period.today">اليوم</option>
          <option value="7days" ${period == '7days' ? 'selected' : ''} data-i18n="admin.period.7days">آخر 7 أيام</option>
          <option value="30days" ${period == '30days' ? 'selected' : ''} data-i18n="admin.period.30days">آخر 30 يوم</option>
        </select>
      </div>
      <div class="flex min-w-0 flex-col gap-1.5">
        <label for="sort" class="${label}" data-i18n="admin.sellers.sort">الترتيب</label>
        <select id="sort" name="sort" class="hk-field cursor-pointer">
          <option value="newest" ${sort == 'newest' ? 'selected' : ''} data-i18n="admin.sort.newest">الأحدث</option>
          <option value="oldest" ${sort == 'oldest' ? 'selected' : ''} data-i18n="admin.sort.oldest">الأقدم</option>
          <option value="total" ${sort == 'total' ? 'selected' : ''} data-i18n="admin.sort.total">الأعلى قيمة</option>
        </select>
      </div>
      <button type="submit" class="hk-btn hk-btn-primary min-h-12 px-6 sm:col-span-2 lg:col-span-1" data-i18n="admin.apply">عرض</button>
    </form>

    <!-- Status pills (keep the other filters); the numbers follow the search, method and period -->
    <div class="flex flex-wrap items-center gap-2">
      <c:forEach var="pill" items="all,PREPARING,READY,OUT_FOR_DELIVERY,DELIVERED,PICKED_UP,CANCELLED">
        <c:url var="pillUrl" value="/admin/orders"><c:param name="q" value="${q}" /><c:param name="method" value="${method}" /><c:param name="period" value="${period}" /><c:param name="sort" value="${sort}" /><c:param name="status" value="${pill}" /></c:url>
        <a href="${pillUrl}" class="inline-flex min-h-10 items-center gap-1.5 rounded-full px-4 text-sm font-semibold transition ${status == pill ? pillOn : pillOff}" ${status == pill ? 'aria-current="page"' : ''}>
          <c:choose>
            <c:when test="${pill == 'all'}"><span data-i18n="admin.pill.all">الكل</span></c:when>
            <c:when test="${pill == 'PREPARING'}"><span data-i18n="admin.st.PREPARING">قيد التحضير</span></c:when>
            <c:when test="${pill == 'READY'}"><span data-i18n="admin.st.READY">جاهز</span></c:when>
            <c:when test="${pill == 'OUT_FOR_DELIVERY'}"><span data-i18n="admin.st.OUT_FOR_DELIVERY">في الطريق</span></c:when>
            <c:when test="${pill == 'DELIVERED'}"><span data-i18n="admin.st.DELIVERED">تم التسليم</span></c:when>
            <c:when test="${pill == 'PICKED_UP'}"><span data-i18n="admin.st.PICKED_UP">تم الاستلام</span></c:when>
            <c:otherwise><span data-i18n="admin.st.CANCELLED">ملغي</span></c:otherwise>
          </c:choose>
          · ${counts[pill]}</a>
      </c:forEach>
    </div>
  </section>

  <c:choose>
    <c:when test="${empty orders}">
      <p class="rounded-[24px] bg-white p-8 text-center text-hk-muted shadow-card" data-i18n="admin.ordersPage.empty">ما في طلبات بهالاختيار.</p>
    </c:when>
    <c:otherwise>
      <section class="flex flex-col gap-4 rounded-[24px] bg-white p-4 shadow-card sm:p-5">
        <hk:admin-orders orders="${orders}" caption="الطلبات" />
        <c:url var="pagerBase" value="/admin/orders"><c:param name="q" value="${q}" /><c:param name="status" value="${status}" /><c:param name="method" value="${method}" /><c:param name="period" value="${period}" /><c:param name="sort" value="${sort}" /></c:url>
        <%@ include file="/WEB-INF/partials/admin-pager.jsp" %>
      </section>
    </c:otherwise>
  </c:choose>
</main>

<%@ include file="/WEB-INF/partials/admin-footer.jsp" %>
</body>
</html>
