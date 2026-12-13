<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Admin – one store (GET /admin/sellers/{id}, {id} = SellerProfile id, AdminController.seller). READ-ONLY.
  Model: store (AdminSellerRow), statusBars (only the statuses that have orders, without «تم الاستلام»),
         products (List<AdminProductRow>: ALL the store's products – on show first, then waiting cleanup,
                   then archived; the 24-hour state comes from Product.getHoursLeft() in AdminService),
         orders (List<AdminOrderRow>, newest first).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="adminSellers" />
<%-- the name is escaped here, because site-head.jsp writes ${pageTitle} as it is --%>
<c:set var="pageTitle"><c:out value="${store.businessName}" /> | لوحة المدير | حاكورة</c:set>
<c:set var="card" value="rounded-[24px] bg-white p-4 shadow-card sm:p-5" />
<c:set var="numCard" value="flex flex-col gap-1 rounded-[24px] bg-white p-4 shadow-card sm:p-5" />
<c:set var="h2" value="text-lg font-semibold text-hk-green" />
<c:set var="th" value="whitespace-nowrap px-3 py-3 text-start text-[13px] font-semibold text-hk-muted" />
<c:set var="td" value="whitespace-nowrap px-3 py-3 align-middle" />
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
    <a href="${ctx}/admin/sellers" class="inline-flex min-h-10 w-fit items-center gap-1.5 rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft">
      <svg class="h-4 w-4 rtl:rotate-180" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m15 18-6-6 6-6"/></svg>
      <span data-i18n="admin.back">رجوع</span>
    </a>
    <div>
      <h1 class="heading break-words text-3xl font-semibold leading-tight text-hk-green"><bdi><c:out value="${store.businessName}" /></bdi></h1>
      <p class="mt-2 text-hk-muted"><c:out value="${store.sellerTypeLabel}" /><c:if test="${not empty store.city}"> · <c:out value="${store.city}" /></c:if></p>
    </div>
  </header>

  <!-- Header card -->
  <section class="${card} flex flex-wrap items-start gap-4">
    <span class="grid h-16 w-16 shrink-0 place-items-center rounded-2xl bg-hk-pale text-2xl font-semibold text-hk-ink" aria-hidden="true"><c:out value="${store.initial}" /></span>
    <div class="flex min-w-0 flex-1 basis-64 flex-col gap-2">
      <p class="flex flex-wrap gap-2">
        <span class="hk-chip bg-hk-soft text-hk-ink"><c:out value="${store.sellerTypeLabel}" /></span>
        <c:if test="${store.offersDelivery}"><span class="hk-chip bg-hk-pale text-hk-green" data-i18n="admin.chip.delivery">توصيل</span></c:if>
        <c:if test="${store.offersPickup}"><span class="hk-chip bg-hk-honey/40 text-hk-amber" data-i18n="admin.chip.pickup">استلام</span></c:if>
      </p>
      <h2 class="text-sm font-semibold text-hk-ink" data-i18n="admin.store.about">عن المتجر</h2>
      <c:choose>
        <c:when test="${not empty store.description}"><p class="whitespace-pre-line break-words text-sm leading-relaxed text-hk-muted"><bdi><c:out value="${store.description}" /></bdi></p></c:when>
        <c:otherwise><p class="text-sm text-hk-muted" data-i18n="admin.store.noDescription">ما في وصف للمتجر.</p></c:otherwise>
      </c:choose>
    </div>
    <c:if test="${not empty store.userId}">
      <a href="${ctx}/admin/users/${store.userId}" class="hk-btn hk-btn-primary min-h-11 px-5 text-sm" data-i18n="admin.store.viewOwner">عرض حساب صاحب المتجر</a>
    </c:if>
  </section>

  <!-- 4 numbers -->
  <div class="grid grid-cols-2 gap-3 sm:gap-5 lg:grid-cols-4">
    <div class="${numCard}">
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.products">المنتجات المعروضة</span>
      <span class="text-3xl font-semibold text-hk-green">${store.productsOnShow}</span>
      <span class="text-xs text-hk-muted">${store.productsAvailable} <span data-i18n="admin.w.available">متوفر</span> · ${store.productsNotAvailable} <span data-i18n="admin.w.notAvailable">غير متوفر</span> · ${store.productsEndingSoon} <span data-i18n="admin.mini.soon">تنتهي قريباً</span></span>
    </div>
    <div class="${numCard}">
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.orders">الطلبات</span>
      <span class="text-3xl font-semibold text-hk-green">${store.orderCount}</span>
      <span class="text-xs text-hk-muted">${store.activeOrders} <span data-i18n="admin.store.activeNow">جارية الآن</span></span>
    </div>
    <div class="${numCard}">
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.sales">المبيعات</span>
      <span class="whitespace-nowrap text-3xl font-semibold text-hk-green"><fmt:formatNumber value="${store.sales}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
      <span class="text-xs text-hk-muted">${store.completedOrders} <span data-i18n="admin.w.completedOrder">طلب مكتمل</span></span>
    </div>
    <div class="${numCard}">
      <span class="text-sm text-hk-muted" data-i18n="admin.stat.average">متوسط الطلب</span>
      <span class="whitespace-nowrap text-3xl font-semibold text-hk-green"><fmt:formatNumber value="${store.average}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
      <span class="text-xs text-hk-muted" data-i18n="admin.stat.salesSub">من الطلبات المكتملة</span>
    </div>
  </div>

  <!-- Store info + orders per status -->
  <div class="grid gap-6 lg:grid-cols-2 lg:items-start">
    <section aria-labelledby="infoTitle" class="${card}">
      <h2 id="infoTitle" class="${h2} mb-3" data-i18n="admin.store.info">معلومات المتجر</h2>
      <dl class="grid grid-cols-[auto_minmax(0,1fr)] gap-x-4 gap-y-2.5 text-sm">
        <dt class="text-hk-muted" data-i18n="admin.store.owner">صاحب المتجر</dt>
        <dd class="truncate"><bdi><c:out value="${store.ownerName}" /></bdi></dd>
        <dt class="text-hk-muted" data-i18n="admin.col.email">الإيميل</dt>
        <dd class="truncate"><bdi dir="ltr"><c:out value="${store.ownerEmail}" /></bdi></dd>
        <dt class="text-hk-muted" data-i18n="admin.col.phone">الهاتف</dt>
        <dd><c:choose><c:when test="${not empty store.ownerPhone}"><bdi dir="ltr"><c:out value="${store.ownerPhone}" /></bdi></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
        <dt class="text-hk-muted" data-i18n="admin.col.city">المدينة</dt>
        <dd><c:choose><c:when test="${not empty store.city}"><c:out value="${store.city}" /></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
        <dt class="text-hk-muted" data-i18n="admin.store.address">العنوان</dt>
        <dd class="break-words"><c:choose><c:when test="${not empty store.address}"><bdi><c:out value="${store.address}" /></bdi></c:when><c:otherwise>—</c:otherwise></c:choose></dd>
        <%-- Health certificate (home producers only, read-only). The status comes from CertificateService. --%>
        <c:if test="${store.sellerType == 'HOME_PRODUCER'}">
          <dt class="text-hk-muted" data-i18n="admin.cert.title">الشهادة الصحية</dt>
          <dd class="flex min-w-0 flex-col items-start gap-1.5">
            <span class="flex flex-wrap items-center gap-x-3 gap-y-1.5">
              <hk:certificate-chip status="${store.certificateStatus}" />
              <c:if test="${store.certificateStatus != 'NONE'}">
                <a href="${ctx}/admin/sellers/${store.id}/certificate" target="_blank" rel="noopener"
                   class="font-semibold text-hk-green underline underline-offset-4 hover:text-hk-ink" data-i18n="admin.cert.view">عرض الشهادة</a>
              </c:if>
            </span>
            <c:if test="${store.certificateStatus != 'NONE'}">
              <span class="flex flex-col text-xs text-hk-muted">
                <span>
                  <span data-i18n="admin.cert.expires">تاريخ الانتهاء:</span>
                  <c:choose>
                    <c:when test="${empty store.certificateExpiry}"><span data-i18n="admin.cert.noDate">غير محدد</span></c:when>
                    <c:otherwise><bdi dir="ltr" class="whitespace-nowrap"><c:out value="${store.certificateExpiry}" /></bdi></c:otherwise>
                  </c:choose>
                </span>
                <span><span data-i18n="admin.cert.uploaded">تاريخ الرفع:</span> <bdi dir="ltr" class="whitespace-nowrap"><c:out value="${store.certificateUploadedAt}" /></bdi></span>
              </span>
            </c:if>
          </dd>
        </c:if>
      </dl>
    </section>

    <section aria-labelledby="stTitle" class="${card}">
      <h2 id="stTitle" class="${h2} mb-4" data-i18n="admin.store.statusTitle">حالة طلبات المتجر</h2>
      <c:choose>
        <c:when test="${empty orders}">
          <p class="py-4 text-center text-sm text-hk-muted" data-i18n="admin.orders.empty">ما في طلبات بعد.</p>
        </c:when>
        <c:otherwise>
          <ul class="flex flex-col gap-3.5">
            <c:forEach var="b" items="${statusBars}">
              <c:choose>
                <c:when test="${b.key == 'PREPARING'}"><c:set var="barCls" value="bg-hk-honey" /></c:when>
                <c:when test="${b.key == 'READY'}"><c:set var="barCls" value="bg-[#B7AADF]" /></c:when>
                <c:when test="${b.key == 'OUT_FOR_DELIVERY'}"><c:set var="barCls" value="bg-hk-mint" /></c:when>
                <c:when test="${b.key == 'CANCELLED'}"><c:set var="barCls" value="bg-hk-danger/60" /></c:when>
                <c:otherwise><c:set var="barCls" value="bg-hk-green" /></c:otherwise>
              </c:choose>
              <li class="grid grid-cols-[8.5rem_2.5rem_minmax(0,1fr)] items-center gap-3">
                <span><hk:admin-status status="${b.key}" label="${b.label}" /></span>
                <span class="text-end font-semibold text-hk-ink">${b.value}</span>
                <span class="h-2.5 rounded-full bg-hk-soft" aria-hidden="true"><span class="block h-full rounded-full ${barCls}" style="width:${b.percent}%"></span></span>
              </li>
            </c:forEach>
          </ul>
        </c:otherwise>
      </c:choose>
    </section>
  </div>

  <!-- All products of the store -->
  <section aria-labelledby="prodTitle" class="${card}">
    <div class="mb-3 flex flex-wrap items-center justify-between gap-2">
      <h2 id="prodTitle" class="${h2}" data-i18n="admin.store.products">منتجات المتجر</h2>
      <a href="${ctx}/admin/products?store=${store.id}&amp;state=all" class="grid min-h-[40px] place-items-center rounded-full border border-hk-strong px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft" data-i18n="admin.viewAll">عرض الكل</a>
    </div>
    <c:choose>
      <c:when test="${empty products}">
        <p class="py-6 text-center text-hk-muted" data-i18n="admin.store.noProducts">ما في منتجات لهذا المتجر.</p>
      </c:when>
      <c:otherwise>
        <div class="overflow-x-auto">
          <table class="w-full min-w-[880px] border-collapse text-sm">
            <caption class="sr-only" data-i18n="admin.store.products">منتجات المتجر</caption>
            <thead>
              <tr class="border-b border-hk-divider">
                <th scope="col" class="${th}" data-i18n="admin.col.product">المنتج</th>
                <th scope="col" class="${th}" data-i18n="admin.col.category">الفئة</th>
                <th scope="col" class="${th}" data-i18n="admin.col.price">السعر</th>
                <th scope="col" class="${th}" data-i18n="admin.col.quantity">الكمية</th>
                <th scope="col" class="${th}" data-i18n="admin.col.productionDate">تاريخ الإنتاج</th>
                <th scope="col" class="${th}" data-i18n="admin.col.availability">التوفر</th>
                <th scope="col" class="${th}" data-i18n="admin.col.lifetime">مدة العرض</th>
              </tr>
            </thead>
            <tbody>
              <c:forEach var="p" items="${products}">
                <tr class="border-b border-hk-divider last:border-b-0 ${p.lifeState == 'archived' ? 'opacity-60' : ''}">
                  <td class="${td} max-w-[16rem] truncate font-semibold text-hk-ink"><bdi><c:out value="${p.name}" /></bdi></td>
                  <td class="${td}"><c:choose><c:when test="${not empty p.categoryName}"><c:out value="${p.categoryName}" /></c:when><c:otherwise>—</c:otherwise></c:choose></td>
                  <td class="${td}"><span><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty p.unit}"> / <c:out value="${p.unit}" /></c:if></span></td>
                  <td class="${td}"><c:choose><c:when test="${p.quantity != null}">${p.quantity}</c:when><c:otherwise>—</c:otherwise></c:choose></td>
                  <td class="${td} text-hk-muted"><c:choose><c:when test="${not empty p.productionDateAr}"><span class="hk-ar" data-no-tr><c:out value="${p.productionDateAr}" /></span><span class="hk-en" data-no-tr><c:out value="${p.productionDateEn}" /></span></c:when><c:otherwise>—</c:otherwise></c:choose></td>
                  <td class="${td}"><span class="hk-chip ${p.available ? 'bg-hk-pale text-hk-green' : 'bg-hk-soft text-hk-muted'}" data-i18n="${p.available ? 'admin.prod.available' : 'admin.prod.notAvailable'}">${p.available ? 'متوفر' : 'غير متوفر'}</span></td>
                  <td class="${td}">
                    <c:choose>
                      <c:when test="${p.lifeState == 'soon'}"><span class="hk-chip bg-hk-honey/40 text-hk-amber"><c:out value="${p.hoursText}" /></span></c:when>
                      <c:when test="${p.lifeState == 'show'}"><span class="hk-chip bg-hk-pale text-hk-green"><c:out value="${p.hoursText}" /></span></c:when>
                      <c:when test="${p.lifeState == 'waiting'}"><span class="hk-chip bg-hk-pink text-hk-danger" data-i18n="admin.life.chipWaiting">انتهى · بانتظار الحذف</span></c:when>
                      <c:when test="${p.lifeState == 'archived'}"><span class="hk-chip bg-hk-lav text-[#4A3D7A]" data-i18n="admin.life.chipArchived">مؤرشف · في طلب</span></c:when>
                      <c:otherwise><span class="hk-chip bg-hk-soft text-hk-muted" data-i18n="admin.life.chipOld">بدون مدة (منتج قديم)</span></c:otherwise>
                    </c:choose>
                  </td>
                </tr>
              </c:forEach>
            </tbody>
          </table>
        </div>
      </c:otherwise>
    </c:choose>
  </section>

  <!-- Orders of the store -->
  <section aria-labelledby="ordTitle" class="${card}">
    <h2 id="ordTitle" class="${h2} mb-3" data-i18n="admin.store.orders">طلبات المتجر</h2>
    <hk:admin-orders orders="${orders}" caption="${store.businessName}" />
  </section>
</main>

<%@ include file="/WEB-INF/partials/admin-footer.jsp" %>
</body>
</html>
