<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Admin – Overview (GET /admin, AdminController.overview). READ-ONLY.
  Model: overview (AdminOverview): stats, weekBars, statusBars, endingSoon, latestOrders, topSellers,
         latestUsers, categoryBars, cityBars. Every number and every bar size (percent) comes from
         AdminService – nothing is calculated here.
  Order on the page: stat cards → 7 days + status → product lifetime + ending soon → latest orders
                     → best stores + newest accounts → categories / fulfilment / cities.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="adminOverview" />
<c:set var="pageTitle" value="لوحة المدير | حاكورة" />
<c:set var="s" value="${overview.stats}" />
<c:set var="card" value="rounded-[24px] bg-white p-4 shadow-card sm:p-5" />
<c:set var="statCard" value="flex flex-col gap-1 rounded-[24px] bg-white p-4 shadow-card sm:p-5" />
<c:set var="statIcon" value="mb-1 grid h-10 w-10 place-items-center rounded-full bg-hk-pale text-hk-green" />
<c:set var="h2" value="text-lg font-semibold text-hk-green" />
<c:set var="allBtn" value="grid min-h-[40px] place-items-center rounded-full border border-hk-strong px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft" />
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
    <h1 class="heading text-3xl font-semibold leading-tight text-hk-green" data-i18n="admin.overview.title">لوحة المدير</h1>
    <p class="mt-2 text-hk-muted" data-i18n="admin.overview.sub">ملخص حاكورة: المستخدمين والبائعين والمنتجات والطلبات.</p>
  </header>

  <!-- a) 6 stat cards -->
  <div class="grid grid-cols-2 gap-3 sm:gap-5 lg:grid-cols-3">
    <a href="${ctx}/admin/users" class="${statCard} transition hover:-translate-y-0.5">
      <span class="${statIcon}" aria-hidden="true"><svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="8" r="3.5"/><path d="M2.5 20a6.5 6.5 0 0 1 13 0"/><path d="M16 4.5a3.5 3.5 0 0 1 0 7M18 14.5a6.5 6.5 0 0 1 3.5 5.5"/></svg></span>
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.users">كل المستخدمين</span>
      <span class="text-3xl font-semibold text-hk-green">${s.users}</span>
      <span class="text-xs text-hk-muted">${s.buyers} <span data-i18n="admin.w.buyer">مشتري</span> · ${s.sellers} <span data-i18n="admin.w.seller">بائع</span></span>
    </a>
    <a href="${ctx}/admin/sellers" class="${statCard} transition hover:-translate-y-0.5">
      <span class="${statIcon}" aria-hidden="true"><svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M4 10v10h16V10"/><path d="M2.5 10 5 4h14l2.5 6z"/><path d="M10 20v-5h4v5"/></svg></span>
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.sellers">البائعين</span>
      <span class="text-3xl font-semibold text-hk-green">${s.stores}</span>
      <span class="text-xs text-hk-muted">${s.farmers} <span data-i18n="admin.w.farmer">مزارع</span> · ${s.homeProducers} <span data-i18n="admin.w.home">منتج منزلي</span></span>
    </a>
    <a href="${ctx}/admin/products" class="${statCard} transition hover:-translate-y-0.5">
      <span class="${statIcon}" aria-hidden="true"><svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/></svg></span>
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.products">المنتجات المعروضة</span>
      <span class="text-3xl font-semibold text-hk-green">${s.productsOnShow}</span>
      <span class="text-xs text-hk-muted">${s.productsAvailable} <span data-i18n="admin.w.available">متوفر</span> · ${s.productsNotAvailable} <span data-i18n="admin.w.notAvailable">غير متوفر</span> · ${s.productsArchived} <span data-i18n="admin.w.archived">مؤرشف</span></span>
    </a>
    <a href="${ctx}/admin/orders" class="${statCard} transition hover:-translate-y-0.5">
      <span class="${statIcon}" aria-hidden="true"><svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M5 8h14l-1 12H6z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/></svg></span>
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.orders">الطلبات</span>
      <span class="text-3xl font-semibold text-hk-green">${s.orders}</span>
      <span class="text-xs text-hk-muted">${s.activeOrders} <span data-i18n="admin.w.active">جارية</span> · ${s.completedOrders} <span data-i18n="admin.w.completed">مكتملة</span> · ${s.cancelledOrders} <span data-i18n="admin.w.cancelled">ملغية</span></span>
    </a>
    <div class="${statCard}">
      <span class="${statIcon}" aria-hidden="true"><svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M4 18 9 12l4 3 7-8"/><path d="M15 7h5v5"/></svg></span>
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.sales">المبيعات</span>
      <span class="whitespace-nowrap text-3xl font-semibold text-hk-green"><fmt:formatNumber value="${s.sales}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
      <span class="text-xs text-hk-muted" data-i18n="admin.stat.salesSub">من الطلبات المكتملة</span>
    </div>
    <div class="${statCard}">
      <span class="${statIcon}" aria-hidden="true"><svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/></svg></span>
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.average">متوسط الطلب</span>
      <span class="whitespace-nowrap text-3xl font-semibold text-hk-green"><fmt:formatNumber value="${s.average}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
      <span class="text-xs text-hk-muted">${s.completedOrders} <span data-i18n="admin.w.completedOrder">طلب مكتمل</span></span>
    </div>
  </div>

  <!-- b) last 7 days + c) orders per status -->
  <div class="grid gap-6 lg:grid-cols-2 lg:items-start">
    <section aria-labelledby="weekTitle" class="${card}">
      <div class="mb-4 flex flex-wrap items-center justify-between gap-2">
        <h2 id="weekTitle" class="${h2}" data-i18n="admin.week.title">الطلبات في آخر 7 أيام</h2>
        <span class="hk-chip bg-hk-soft text-hk-ink">${s.weekOrders} <span data-i18n="admin.week.chip">طلب هذا الأسبوع</span></span>
      </div>
      <ol class="flex items-end gap-1.5 sm:gap-3">
        <c:forEach var="b" items="${overview.weekBars}">
          <li class="flex min-w-0 flex-1 flex-col items-center gap-1.5">
            <span class="text-sm font-semibold text-hk-ink">${b.value}</span>
            <div class="flex h-40 w-full items-end justify-center">
              <c:set var="tip"><fmt:formatNumber value="${b.money}" minFractionDigits="0" maxFractionDigits="2" /></c:set>
              <div class="hk-bar w-full max-w-10 rounded-t-xl ${b.highlight ? 'bg-hk-green' : 'bg-hk-mint'}"
                   style="height:${b.percent}%;min-height:4px" tabindex="0"
                   title="${b.value} طلبات · ₪${tip}" aria-label="${b.value} طلبات · ₪${tip}">
                <span class="hk-bar-tip" aria-hidden="true">${b.value} طلبات · ₪${tip}</span>
              </div>
            </div>
            <span class="w-full truncate text-center text-xs ${b.highlight ? 'font-semibold text-hk-ink' : 'text-hk-muted'}"><span class="hk-ar" data-no-tr><c:out value="${b.label}" /></span><span class="hk-en" data-no-tr><c:out value="${b.labelEn}" /></span></span>
            <span class="text-xs font-semibold text-hk-ink">${b.extra}</span>
          </li>
        </c:forEach>
      </ol>
    </section>

    <section aria-labelledby="statusTitle" class="${card}">
      <h2 id="statusTitle" class="${h2} mb-4" data-i18n="admin.status.title">الطلبات حسب الحالة</h2>
      <ul class="flex flex-col gap-1.5">
        <c:forEach var="b" items="${overview.statusBars}">
          <c:choose>
            <c:when test="${b.key == 'PREPARING'}"><c:set var="barCls" value="bg-hk-honey" /></c:when>
            <c:when test="${b.key == 'READY'}"><c:set var="barCls" value="bg-[#B7AADF]" /></c:when>
            <c:when test="${b.key == 'OUT_FOR_DELIVERY'}"><c:set var="barCls" value="bg-hk-mint" /></c:when>
            <c:when test="${b.key == 'CANCELLED'}"><c:set var="barCls" value="bg-hk-danger/60" /></c:when>
            <c:otherwise><c:set var="barCls" value="bg-hk-green" /></c:otherwise>
          </c:choose>
          <li>
            <a href="${ctx}/admin/orders?status=${b.key}" class="-mx-2 grid grid-cols-[8.5rem_2.5rem_minmax(0,1fr)] items-center gap-3 rounded-xl px-2 py-1 transition hover:bg-hk-soft">
              <span><hk:admin-status status="${b.key}" label="${b.label}" /></span>
              <span class="text-end font-semibold text-hk-ink">${b.value}</span>
              <span class="h-2.5 rounded-full bg-hk-soft" aria-hidden="true"><span class="block h-full rounded-full ${barCls}" style="width:${b.percent}%"></span></span>
            </a>
          </li>
        </c:forEach>
      </ul>
    </section>
  </div>

  <!-- d) product lifetime + e) products ending soon -->
  <div class="grid gap-6 lg:grid-cols-2 lg:items-start">
    <section aria-labelledby="lifeTitle" class="${card}">
      <div class="mb-4 flex flex-wrap items-start justify-between gap-2">
        <div>
          <h2 id="lifeTitle" class="${h2}" data-i18n="admin.life.title">مدة عرض المنتجات</h2>
          <p class="mt-1 text-sm text-hk-muted" data-i18n="admin.life.sub">كل منتج يُعرض 24 ساعة من وقت نشره</p>
        </div>
        <span class="hk-chip bg-hk-ink text-white" dir="ltr">24h</span>
      </div>
      <div class="grid grid-cols-2 gap-3">
        <a href="${ctx}/admin/products?state=onshow" class="flex flex-col gap-1 rounded-2xl bg-hk-pale p-3.5 transition hover:-translate-y-0.5">
          <span class="text-sm font-medium text-hk-ink" data-i18n="admin.life.onShow">معروضة الآن</span>
          <span class="text-2xl font-semibold text-hk-green">${s.productsOnShow}</span>
          <span class="text-xs text-hk-muted">${s.productsOld} <span data-i18n="admin.life.onShowSub">منها قديمة بدون مدة</span></span>
        </a>
        <a href="${ctx}/admin/products?state=soon" class="flex flex-col gap-1 rounded-2xl bg-hk-honey/30 p-3.5 transition hover:-translate-y-0.5">
          <span class="text-sm font-medium text-hk-ink" data-i18n="admin.life.soon">تنتهي خلال 6 ساعات</span>
          <span class="text-2xl font-semibold text-hk-amber">${s.productsEndingSoon}</span>
          <span class="text-xs text-hk-muted" data-i18n="admin.life.soonSub">ستختفي من المتجر قريباً</span>
        </a>
        <a href="${ctx}/admin/products?state=waiting" class="flex flex-col gap-1 rounded-2xl bg-hk-pink p-3.5 transition hover:-translate-y-0.5">
          <span class="text-sm font-medium text-hk-ink" data-i18n="admin.life.waiting">انتهت · بانتظار الحذف</span>
          <span class="text-2xl font-semibold text-hk-danger">${s.productsWaiting}</span>
          <span class="text-xs text-hk-muted" data-i18n="admin.life.waitingSub">تُحذف في الفحص القادم</span>
        </a>
        <a href="${ctx}/admin/products?state=archived" class="flex flex-col gap-1 rounded-2xl bg-hk-lav p-3.5 transition hover:-translate-y-0.5">
          <span class="text-sm font-medium text-hk-ink" data-i18n="admin.life.archived">مؤرشفة</span>
          <span class="text-2xl font-semibold text-[#4A3D7A]">${s.productsArchived}</span>
          <span class="text-xs text-hk-muted" data-i18n="admin.life.archivedSub">انتهت لكنها في طلبات قديمة</span>
        </a>
      </div>
      <p class="mt-4 text-[13px] leading-relaxed text-hk-muted" data-i18n="admin.life.note">يفحص الموقع المنتجات كل 10 دقائق: المنتج المنتهي الذي لم يُطلب يُحذف مع صورته، والمنتج الموجود في طلب يُؤرشف حتى تبقى الطلبات القديمة سليمة.</p>
    </section>

    <section aria-labelledby="soonTitle" class="${card}">
      <div class="flex flex-wrap items-start justify-between gap-2">
        <div>
          <h2 id="soonTitle" class="${h2}" data-i18n="admin.soon.title">منتجات تنتهي قريباً</h2>
          <p class="mt-1 text-sm text-hk-muted" data-i18n="admin.soon.sub">أقل من 6 ساعات على انتهاء العرض</p>
        </div>
        <a href="${ctx}/admin/products?state=soon" class="${allBtn}" data-i18n="admin.viewAll">عرض الكل</a>
      </div>
      <c:choose>
        <c:when test="${empty overview.endingSoon}">
          <p class="py-6 text-center text-hk-muted" data-i18n="admin.soon.empty">ما في منتجات تنتهي قريباً.</p>
        </c:when>
        <c:otherwise>
          <ul class="mt-3">
            <c:forEach var="p" items="${overview.endingSoon}">
              <li class="border-t border-hk-divider first:border-t-0">
                <a href="${ctx}/admin/sellers/${p.storeId}" class="flex items-center gap-3 rounded-2xl px-1 py-3 transition hover:bg-hk-soft">
                  <span class="flex min-w-0 flex-1 flex-col">
                    <span class="truncate font-semibold text-hk-ink"><bdi><c:out value="${p.name}" /></bdi></span>
                    <span class="truncate text-[13px] text-hk-muted"><c:out value="${p.storeName}" /><c:if test="${not empty p.categoryName}"> · <c:out value="${p.categoryName}" /></c:if></span>
                  </span>
                  <span class="hk-chip shrink-0 bg-hk-honey/40 text-hk-amber"><c:out value="${p.hoursText}" /></span>
                </a>
              </li>
            </c:forEach>
          </ul>
        </c:otherwise>
      </c:choose>
    </section>
  </div>

  <!-- f) latest orders -->
  <section aria-labelledby="latestTitle" class="${card}">
    <div class="mb-3 flex flex-wrap items-center justify-between gap-2">
      <h2 id="latestTitle" class="${h2}" data-i18n="admin.latest.title">أحدث الطلبات</h2>
      <a href="${ctx}/admin/orders" class="${allBtn}" data-i18n="admin.viewAll">عرض الكل</a>
    </div>
    <hk:admin-orders orders="${overview.latestOrders}" caption="أحدث الطلبات" />
  </section>

  <!-- g) best stores + h) newest accounts -->
  <div class="grid gap-6 lg:grid-cols-2 lg:items-start">
    <section aria-labelledby="topTitle" class="${card}">
      <div class="mb-2 flex flex-wrap items-start justify-between gap-2">
        <div>
          <h2 id="topTitle" class="${h2}" data-i18n="admin.top.title">أفضل البائعين</h2>
          <p class="mt-1 text-sm text-hk-muted" data-i18n="admin.top.sub">حسب المبيعات المكتملة</p>
        </div>
        <a href="${ctx}/admin/sellers?sort=sales" class="${allBtn}" data-i18n="admin.viewAll">عرض الكل</a>
      </div>
      <c:choose>
        <c:when test="${empty overview.topSellers}">
          <p class="py-6 text-center text-hk-muted" data-i18n="admin.sellers.emptyAll">ما في بائعين بعد.</p>
        </c:when>
        <c:otherwise>
          <ol>
            <c:forEach var="st" items="${overview.topSellers}" varStatus="loop">
              <li class="border-t border-hk-divider first:border-t-0">
                <a href="${ctx}/admin/sellers/${st.id}" class="flex items-center gap-3 rounded-2xl px-1 py-3 transition hover:bg-hk-soft">
                  <span class="w-5 shrink-0 text-center text-sm font-semibold text-hk-muted">${loop.index + 1}</span>
                  <span class="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-hk-pale font-semibold text-hk-ink" aria-hidden="true"><c:out value="${st.initial}" /></span>
                  <span class="flex min-w-0 flex-1 flex-col">
                    <span class="truncate font-semibold text-hk-ink"><bdi><c:out value="${st.businessName}" /></bdi></span>
                    <span class="truncate text-[13px] text-hk-muted"><c:out value="${st.sellerTypeLabel}" /><c:if test="${not empty st.city}"> · <c:out value="${st.city}" /></c:if></span>
                  </span>
                  <span class="flex shrink-0 flex-col items-end">
                    <span class="whitespace-nowrap font-semibold text-hk-ink"><fmt:formatNumber value="${st.sales}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
                    <span class="whitespace-nowrap text-xs text-hk-muted">${st.orderCount} <span data-i18n="admin.w.orders">طلبات</span></span>
                  </span>
                </a>
              </li>
            </c:forEach>
          </ol>
        </c:otherwise>
      </c:choose>
    </section>

    <section aria-labelledby="newUsersTitle" class="${card}">
      <div class="mb-2 flex flex-wrap items-center justify-between gap-2">
        <h2 id="newUsersTitle" class="${h2}" data-i18n="admin.newUsers.title">أحدث المستخدمين</h2>
        <a href="${ctx}/admin/users" class="${allBtn}" data-i18n="admin.viewAll">عرض الكل</a>
      </div>
      <c:choose>
        <c:when test="${empty overview.latestUsers}">
          <p class="py-6 text-center text-hk-muted" data-i18n="admin.users.emptyAll">ما في مستخدمين بعد.</p>
        </c:when>
        <c:otherwise>
          <ul>
            <c:forEach var="u" items="${overview.latestUsers}">
              <li class="border-t border-hk-divider first:border-t-0">
                <a href="${ctx}/admin/users/${u.id}" class="flex items-center gap-3 rounded-2xl px-1 py-3 transition hover:bg-hk-soft">
                  <span class="grid h-10 w-10 shrink-0 place-items-center rounded-full bg-hk-pale font-semibold text-hk-ink" aria-hidden="true"><c:out value="${u.initial}" /></span>
                  <span class="flex min-w-0 flex-1 flex-col">
                    <span class="truncate font-semibold text-hk-ink"><bdi><c:out value="${u.fullName}" /></bdi></span>
                    <span class="truncate text-[13px] text-hk-muted"><bdi dir="ltr"><c:out value="${u.email}" /></bdi></span>
                  </span>
                  <span class="hk-chip shrink-0 ${u.seller ? 'bg-hk-pale text-hk-green' : 'bg-hk-soft text-hk-ink'}" data-i18n="${u.seller ? 'admin.role.SELLER' : 'admin.role.BUYER'}">${u.seller ? 'بائع' : 'مشتري'}</span>
                </a>
              </li>
            </c:forEach>
          </ul>
        </c:otherwise>
      </c:choose>
    </section>
  </div>

  <!-- i) categories, fulfilment, cities -->
  <div class="grid gap-6 lg:grid-cols-3 lg:items-start">
    <section aria-labelledby="catTitle" class="${card}">
      <h2 id="catTitle" class="${h2} mb-4" data-i18n="admin.cat.title">المنتجات حسب الفئة</h2>
      <ul class="flex flex-col gap-3">
        <c:forEach var="b" items="${overview.categoryBars}">
          <li class="flex flex-col gap-1">
            <span class="flex items-center justify-between gap-2 text-sm"><span class="truncate"><c:out value="${b.label}" /></span><span class="font-semibold text-hk-ink">${b.value}</span></span>
            <span class="h-2 rounded-full bg-hk-soft" aria-hidden="true"><span class="block h-full rounded-full bg-hk-green2" style="width:${b.percent}%"></span></span>
          </li>
        </c:forEach>
      </ul>
    </section>

    <section aria-labelledby="fulTitle" class="${card}">
      <h2 id="fulTitle" class="${h2}" data-i18n="admin.ful.title">طريقة الاستلام</h2>
      <p class="mt-1 text-sm text-hk-muted" data-i18n="admin.ful.sub">كل الطلبات، مع الملغية</p>
      <div class="mt-4 flex h-3 overflow-hidden rounded-full bg-hk-soft" aria-hidden="true">
        <span class="block h-full bg-hk-green" style="width:${s.deliveryPercent}%"></span>
        <span class="block h-full bg-hk-honey" style="width:${s.pickupPercent}%"></span>
      </div>
      <ul class="mt-4 flex flex-col gap-2 text-sm">
        <li class="flex items-center gap-2">
          <span class="h-2.5 w-2.5 rounded-full bg-hk-green" aria-hidden="true"></span>
          <span class="flex-1" data-i18n="admin.fulfil.delivery">توصيل</span>
          <span class="font-semibold text-hk-ink">${s.deliveryOrders}</span>
          <span class="w-12 text-end text-hk-muted" dir="ltr">${s.deliveryPercent}%</span>
        </li>
        <li class="flex items-center gap-2">
          <span class="h-2.5 w-2.5 rounded-full bg-hk-honey" aria-hidden="true"></span>
          <span class="flex-1" data-i18n="admin.fulfil.pickup">استلام</span>
          <span class="font-semibold text-hk-ink">${s.pickupOrders}</span>
          <span class="w-12 text-end text-hk-muted" dir="ltr">${s.pickupPercent}%</span>
        </li>
      </ul>
      <p class="mt-4 border-t border-hk-divider pt-3 text-[13px] text-hk-muted">${s.storesDelivering} <span data-i18n="admin.ful.storesDeliver">بائعين يوصّلون</span> · ${s.storesPickup} <span data-i18n="admin.ful.storesPickup">يتيحون الاستلام</span></p>
    </section>

    <section aria-labelledby="cityTitle" class="${card}">
      <h2 id="cityTitle" class="${h2} mb-4" data-i18n="admin.city.title">البائعين حسب المدينة</h2>
      <c:choose>
        <c:when test="${empty overview.cityBars}">
          <p class="py-4 text-center text-sm text-hk-muted" data-i18n="admin.city.empty">ما في مدن محددة بعد.</p>
        </c:when>
        <c:otherwise>
          <ul class="flex flex-col gap-3">
            <c:forEach var="b" items="${overview.cityBars}">
              <li class="flex flex-col gap-1">
                <span class="flex items-center justify-between gap-2 text-sm"><span class="truncate"><c:out value="${b.label}" /></span><span class="font-semibold text-hk-ink">${b.value}</span></span>
                <span class="h-2 rounded-full bg-hk-soft" aria-hidden="true"><span class="block h-full rounded-full bg-hk-mint" style="width:${b.percent}%"></span></span>
              </li>
            </c:forEach>
          </ul>
        </c:otherwise>
      </c:choose>
    </section>
  </div>

  <p class="text-center text-[13px] text-hk-muted" data-i18n="admin.salesNote">المبيعات = مجموع الطلبات المسلّمة أو المستلمة.</p>
</main>

<%@ include file="/WEB-INF/partials/admin-footer.jsp" %>
</body>
</html>
