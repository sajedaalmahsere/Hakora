<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Admin – one user (GET /admin/users/{id}, AdminController.user). READ-ONLY.
  Model: user (AdminUserRow – no password or security data)
         buyer:  addresses (List<AdminAddressRow>), orders (the orders they placed)
         seller: store (AdminSellerRow), orders (the orders their store received),
                 purchases (what the seller bought from other sellers – the table is shown only if not empty)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="adminUsers" />
<%-- the name is escaped here, because site-head.jsp writes ${pageTitle} as it is --%>
<c:set var="pageTitle"><c:out value="${user.fullName}" /> | لوحة المدير | حاكورة</c:set>
<c:set var="card" value="rounded-[24px] bg-white p-4 shadow-card sm:p-5" />
<c:set var="numCard" value="flex flex-col gap-1 rounded-[24px] bg-white p-4 shadow-card sm:p-5" />
<c:set var="h2" value="text-lg font-semibold text-hk-green" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/admin-i18n.js" defer></script>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-10 pt-6 lg:px-10 lg:pt-10">

  <header class="flex flex-col gap-3">
    <a href="${ctx}/admin/users" class="inline-flex min-h-10 w-fit items-center gap-1.5 rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft">
      <svg class="h-4 w-4 rtl:rotate-180" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m15 18-6-6 6-6"/></svg>
      <span data-i18n="admin.back">رجوع</span>
    </a>
    <div>
      <h1 class="heading break-words text-3xl font-semibold leading-tight text-hk-green"><bdi><c:out value="${user.fullName}" /></bdi></h1>
      <p class="mt-2 text-hk-muted">
        <c:choose>
          <c:when test="${user.seller}"><span data-i18n="admin.user.sellerAccount">حساب بائع</span><c:if test="${not empty user.storeName}"> · <bdi><c:out value="${user.storeName}" /></bdi></c:if></c:when>
          <c:otherwise><span data-i18n="admin.user.buyerAccount">حساب مشتري</span></c:otherwise>
        </c:choose>
      </p>
    </div>
  </header>

  <!-- Header card -->
  <section class="${card} flex flex-wrap items-center gap-4">
    <span class="grid h-16 w-16 shrink-0 place-items-center rounded-full bg-hk-pale text-2xl font-semibold text-hk-ink" aria-hidden="true"><c:out value="${user.initial}" /></span>
    <div class="flex min-w-0 flex-1 basis-60 flex-col gap-1">
      <span class="truncate text-hk-ink"><bdi dir="ltr"><c:out value="${user.email}" /></bdi></span>
      <span class="text-sm text-hk-muted"><c:choose><c:when test="${not empty user.phone}"><bdi dir="ltr"><c:out value="${user.phone}" /></bdi></c:when><c:otherwise>—</c:otherwise></c:choose></span>
      <span class="mt-1 flex flex-wrap gap-2">
        <span class="hk-chip ${user.seller ? 'bg-hk-pale text-hk-green' : 'bg-hk-soft text-hk-ink'}" data-i18n="${user.seller ? 'admin.role.SELLER' : 'admin.role.BUYER'}">${user.seller ? 'بائع' : 'مشتري'}</span>
        <c:if test="${not empty user.city}"><span class="hk-chip bg-hk-soft text-hk-ink"><c:out value="${user.city}" /></span></c:if>
      </span>
    </div>
    <c:if test="${user.seller and not empty user.storeId}">
      <a href="${ctx}/admin/sellers/${user.storeId}" class="hk-btn hk-btn-primary min-h-11 px-5 text-sm" data-i18n="admin.user.viewStore">عرض صفحة المتجر</a>
    </c:if>
  </section>

  <!-- 4 numbers -->
  <div class="grid grid-cols-2 gap-3 sm:gap-5 lg:grid-cols-4">
    <c:choose>
      <c:when test="${user.seller}">
        <div class="${numCard}"><span class="text-sm text-hk-muted" data-i18n="admin.user.received">طلبات مستلمة</span><span class="text-3xl font-semibold text-hk-green">${user.orderCount}</span></div>
        <div class="${numCard}"><span class="text-sm text-hk-muted" data-i18n="admin.stat.sales">المبيعات</span><span class="whitespace-nowrap text-3xl font-semibold text-hk-green"><fmt:formatNumber value="${user.amount}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span></div>
        <div class="${numCard}"><span class="text-sm text-hk-muted" data-i18n="admin.stat.products">المنتجات المعروضة</span><span class="text-3xl font-semibold text-hk-green">${user.productsOnShow}</span></div>
      </c:when>
      <c:otherwise>
        <div class="${numCard}"><span class="text-sm text-hk-muted" data-i18n="admin.stat.orders">الطلبات</span><span class="text-3xl font-semibold text-hk-green">${user.orderCount}</span></div>
        <div class="${numCard}"><span class="text-sm text-hk-muted" data-i18n="admin.user.purchasesTotal">المشتريات</span><span class="whitespace-nowrap text-3xl font-semibold text-hk-green"><fmt:formatNumber value="${user.amount}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span></div>
        <div class="${numCard}"><span class="text-sm text-hk-muted" data-i18n="admin.user.addresses">العناوين</span><span class="text-3xl font-semibold text-hk-green">${user.addressCount}</span></div>
      </c:otherwise>
    </c:choose>
    <div class="${numCard}"><span class="text-sm text-hk-muted" data-i18n="admin.user.active">طلبات جارية</span><span class="text-3xl font-semibold text-hk-amber">${user.activeOrders}</span></div>
  </div>

  <!-- Contact + addresses / store -->
  <div class="grid gap-6 lg:grid-cols-2 lg:items-start">
    <section aria-labelledby="contactTitle" class="${card}">
      <h2 id="contactTitle" class="${h2} mb-3" data-i18n="admin.user.contact">معلومات التواصل</h2>
      <dl class="grid grid-cols-[auto_minmax(0,1fr)] gap-x-4 gap-y-2.5 text-sm">
        <dt class="text-hk-muted" data-i18n="admin.col.email">الإيميل</dt>
        <dd class="truncate"><bdi dir="ltr"><c:out value="${user.email}" /></bdi></dd>
        <dt class="text-hk-muted" data-i18n="admin.col.phone">الهاتف</dt>
        <dd><c:choose><c:when test="${not empty user.phone}"><bdi dir="ltr"><c:out value="${user.phone}" /></bdi></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
        <dt class="text-hk-muted" data-i18n="admin.col.accountType">نوع الحساب</dt>
        <dd data-i18n="${user.seller ? 'admin.role.SELLER' : 'admin.role.BUYER'}">${user.seller ? 'بائع' : 'مشتري'}</dd>
        <dt class="text-hk-muted" data-i18n="admin.col.city">المدينة</dt>
        <dd><c:choose><c:when test="${not empty user.city}"><c:out value="${user.city}" /></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
        <c:if test="${user.seller}">
          <dt class="text-hk-muted" data-i18n="admin.user.store">المتجر</dt>
          <dd class="truncate"><bdi><c:out value="${user.storeName}" /></bdi></dd>
          <dt class="text-hk-muted" data-i18n="admin.user.sellerType">نوع البائع</dt>
          <dd><c:out value="${user.sellerTypeLabel}" /></dd>
        </c:if>
      </dl>
    </section>

    <c:choose>
      <c:when test="${user.seller}">
        <section aria-labelledby="storeInfoTitle" class="${card}">
          <h2 id="storeInfoTitle" class="${h2} mb-3" data-i18n="admin.store.info">معلومات المتجر</h2>
          <dl class="grid grid-cols-[auto_minmax(0,1fr)] gap-x-4 gap-y-2.5 text-sm">
            <dt class="text-hk-muted" data-i18n="admin.col.city">المدينة</dt>
            <dd><c:choose><c:when test="${not empty store.city}"><c:out value="${store.city}" /></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
            <dt class="text-hk-muted" data-i18n="admin.store.address">العنوان</dt>
            <dd class="break-words"><c:choose><c:when test="${not empty store.address}"><bdi><c:out value="${store.address}" /></bdi></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
          </dl>
          <p class="mt-3 flex flex-wrap gap-2">
            <c:if test="${store.offersDelivery}"><span class="hk-chip bg-hk-pale text-hk-green" data-i18n="admin.chip.delivery">توصيل</span></c:if>
            <c:if test="${store.offersPickup}"><span class="hk-chip bg-hk-honey/40 text-hk-amber" data-i18n="admin.chip.pickup">استلام</span></c:if>
          </p>
        </section>
      </c:when>
      <c:otherwise>
        <section aria-labelledby="addrTitle" class="${card}">
          <h2 id="addrTitle" class="${h2} mb-3" data-i18n="admin.user.savedAddresses">العناوين المحفوظة</h2>
          <c:choose>
            <c:when test="${empty addresses}">
              <p class="py-4 text-center text-sm text-hk-muted" data-i18n="admin.user.noAddresses">ما في عناوين محفوظة.</p>
            </c:when>
            <c:otherwise>
              <ul class="flex flex-col gap-2.5">
                <c:forEach var="a" items="${addresses}">
                  <li class="flex flex-wrap items-start gap-2 rounded-2xl border border-hk-divider p-3">
                    <span class="flex min-w-0 flex-1 basis-48 flex-col">
                      <span class="font-semibold text-hk-ink"><c:out value="${a.city}" /></span>
                      <span class="break-words text-sm text-hk-muted"><bdi><c:out value="${a.street}" /></bdi><c:if test="${not empty a.details}"> · <bdi><c:out value="${a.details}" /></bdi></c:if></span>
                    </span>
                    <c:if test="${a.primary}"><span class="hk-chip bg-hk-pale text-hk-green" data-i18n="admin.user.primary">العنوان الأساسي</span></c:if>
                  </li>
                </c:forEach>
              </ul>
            </c:otherwise>
          </c:choose>
        </section>
      </c:otherwise>
    </c:choose>
  </div>

  <!-- Orders: buyer = placed, seller = received by the store -->
  <section aria-labelledby="ordersTitle" class="${card}">
    <h2 id="ordersTitle" class="${h2} mb-3" data-i18n="${user.seller ? 'admin.store.orders' : 'admin.user.orders'}">${user.seller ? 'طلبات المتجر' : 'طلبات المشتري'}</h2>
    <hk:admin-orders orders="${orders}" caption="${user.fullName}" />
  </section>

  <%-- A seller can buy from other sellers: their purchases, only when there are any --%>
  <c:if test="${user.seller and not empty purchases}">
    <section aria-labelledby="purchasesTitle" class="${card}">
      <h2 id="purchasesTitle" class="${h2} mb-3" data-i18n="admin.user.sellerPurchases">مشتريات البائع</h2>
      <hk:admin-orders orders="${purchases}" caption="${user.fullName}" />
    </section>
  </c:if>
</main>

<%@ include file="/WEB-INF/partials/admin-footer.jsp" %>
</body>
</html>
