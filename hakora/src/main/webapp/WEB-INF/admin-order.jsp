<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Admin – one order (GET /admin/orders/{id}, AdminController.order). READ-ONLY: no buttons that change anything.
  Model: order (AdminOrderDetail): date + time, status, the tracker steps (OrderService.getTimeline: the same steps
         as the seller page; empty for a cancelled order), buyer, store, delivery / pickup, payment, the lines with
         the prices SAVED in the order (never today's product price) and the saved total (Order.totalPrice).
  The tracker is tags/order-track.tag (the same tag as the buyer and seller order pages).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="adminOrders" />
<c:set var="pageTitle" value="طلب #${order.id} | لوحة المدير | حاكورة" />
<c:set var="card" value="rounded-[24px] bg-white p-4 shadow-card sm:p-5" />
<c:set var="h2" value="text-lg font-semibold text-hk-green" />
<c:set var="dt" value="text-[13px] text-hk-muted" />
<c:set var="dd" value="mb-2 min-w-0 break-words font-medium text-hk-ink" />
<c:set var="th" value="whitespace-nowrap px-3 py-3 text-start text-[13px] font-semibold text-hk-muted" />
<c:set var="td" value="px-3 py-3 align-middle" />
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
    <a href="${ctx}/admin/orders" class="inline-flex min-h-10 w-fit items-center gap-1.5 rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft">
      <svg class="h-4 w-4 rtl:rotate-180" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m15 18-6-6 6-6"/></svg>
      <span data-i18n="admin.back">رجوع</span>
    </a>
    <div class="flex flex-wrap items-center gap-3">
      <h1 class="heading text-3xl font-semibold leading-tight text-hk-green"><span data-i18n="admin.order.title">طلب</span> <bdi dir="ltr">#${order.id}</bdi></h1>
      <hk:admin-status status="${order.status}" label="${order.statusLabel}" />
    </div>
    <p class="text-hk-muted"><span class="hk-ar" data-no-tr><c:out value="${order.dateAr}" /></span><span class="hk-en" data-no-tr><c:out value="${order.dateEn}" /></span><c:if test="${not empty order.time}"> · <bdi dir="ltr"><c:out value="${order.time}" /></bdi></c:if></p>
  </header>

  <!-- Tracker (or the red box for a cancelled order) -->
  <section aria-labelledby="stepsTitle" class="${card}">
    <h2 id="stepsTitle" class="${h2} mb-5" data-i18n="order.track">تتبع الطلب</h2>
    <c:choose>
      <c:when test="${order.cancelled}">
        <p class="rounded-2xl bg-hk-pink px-4 py-3 font-semibold text-hk-danger" data-i18n="admin.order.cancelled">تم إلغاء هذا الطلب من المشتري</p>
      </c:when>
      <c:otherwise>
        <hk:order-track steps="${order.steps}" variant="seller" />
      </c:otherwise>
    </c:choose>
  </section>

  <!-- Buyer · Seller · Fulfilment and payment -->
  <div class="grid gap-6 md:grid-cols-2 lg:grid-cols-3 lg:items-start">
    <section aria-labelledby="buyerTitle" class="${card}">
      <h2 id="buyerTitle" class="${h2} mb-3" data-i18n="admin.col.buyer">المشتري</h2>
      <dl>
        <dt class="${dt}" data-i18n="admin.col.name">الاسم</dt>
        <dd class="${dd}">
          <c:choose>
            <c:when test="${not empty order.buyerId}"><a href="${ctx}/admin/users/${order.buyerId}" class="text-hk-ink underline underline-offset-4 hover:text-hk-green"><bdi><c:out value="${order.buyerName}" /></bdi></a></c:when>
            <c:otherwise>—</c:otherwise>
          </c:choose>
        </dd>
        <c:if test="${not empty order.buyerEmail}">
          <dt class="${dt}" data-i18n="admin.col.email">الإيميل</dt>
          <dd class="${dd}"><bdi dir="ltr" class="break-all"><c:out value="${order.buyerEmail}" /></bdi></dd>
        </c:if>
        <c:if test="${not empty order.buyerPhone}">
          <dt class="${dt}" data-i18n="admin.col.phone">الهاتف</dt>
          <dd class="${dd}"><bdi dir="ltr"><c:out value="${order.buyerPhone}" /></bdi></dd>
        </c:if>
      </dl>
    </section>

    <section aria-labelledby="sellerTitle" class="${card}">
      <h2 id="sellerTitle" class="${h2} mb-3" data-i18n="admin.col.seller">البائع</h2>
      <dl>
        <dt class="${dt}" data-i18n="admin.col.store">المتجر</dt>
        <dd class="${dd}">
          <c:choose>
            <c:when test="${not empty order.storeId}"><a href="${ctx}/admin/sellers/${order.storeId}" class="text-hk-ink underline underline-offset-4 hover:text-hk-green"><bdi><c:out value="${order.storeName}" /></bdi></a></c:when>
            <c:otherwise>—</c:otherwise>
          </c:choose>
        </dd>
        <c:if test="${not empty order.ownerName}">
          <dt class="${dt}" data-i18n="admin.store.owner">صاحب المتجر</dt>
          <dd class="${dd}"><bdi><c:out value="${order.ownerName}" /></bdi></dd>
        </c:if>
        <c:if test="${not empty order.ownerPhone}">
          <dt class="${dt}" data-i18n="admin.col.phone">الهاتف</dt>
          <dd class="${dd}"><bdi dir="ltr"><c:out value="${order.ownerPhone}" /></bdi></dd>
        </c:if>
      </dl>
    </section>

    <section aria-labelledby="fulfilTitle" class="${card} md:col-span-2 lg:col-span-1">
      <h2 id="fulfilTitle" class="${h2} mb-3" data-i18n="admin.order.fulfilTitle">الاستلام والدفع</h2>
      <p class="mb-3 flex flex-wrap gap-2">
        <span class="hk-chip ${order.pickup ? 'bg-hk-honey/40 text-hk-amber' : 'bg-hk-pale text-hk-green'}" data-i18n="${order.pickup ? 'admin.fulfil.pickup' : 'admin.fulfil.delivery'}">${order.pickup ? 'استلام' : 'توصيل'}</span>
        <span class="hk-chip bg-hk-soft text-hk-ink" data-i18n="${order.payOnPickup ? 'admin.pay.pickup' : 'admin.pay.delivery'}">${order.payOnPickup ? 'كاش عند الاستلام' : 'كاش عند التوصيل'}</span>
      </p>
      <c:choose>
        <c:when test="${order.pickup}">
          <dl>
            <dt class="${dt}" data-i18n="admin.order.pickupFrom">الاستلام من المتجر</dt>
            <dd class="${dd}">
              <c:choose>
                <c:when test="${not empty order.storeCity or not empty order.storeAddress}"><c:out value="${order.storeCity}" /><c:if test="${not empty order.storeCity and not empty order.storeAddress}">، </c:if><bdi><c:out value="${order.storeAddress}" /></bdi></c:when>
                <c:otherwise>—</c:otherwise>
              </c:choose>
            </dd>
          </dl>
        </c:when>
        <c:otherwise>
          <dl>
            <c:if test="${not empty order.recipientName}">
              <dt class="${dt}" data-i18n="admin.order.recipient">المستلم</dt>
              <dd class="${dd}"><bdi><c:out value="${order.recipientName}" /></bdi></dd>
            </c:if>
            <c:if test="${not empty order.recipientPhone}">
              <dt class="${dt}" data-i18n="admin.order.recipientPhone">هاتف المستلم</dt>
              <dd class="${dd}"><bdi dir="ltr"><c:out value="${order.recipientPhone}" /></bdi></dd>
            </c:if>
            <c:if test="${not empty order.deliveryCity}">
              <dt class="${dt}" data-i18n="admin.col.city">المدينة</dt>
              <dd class="${dd}"><c:out value="${order.deliveryCity}" /></dd>
            </c:if>
            <c:if test="${not empty order.deliveryStreet}">
              <dt class="${dt}" data-i18n="admin.order.street">الشارع</dt>
              <dd class="${dd}"><bdi><c:out value="${order.deliveryStreet}" /></bdi></dd>
            </c:if>
            <c:if test="${not empty order.deliveryDetails}">
              <dt class="${dt}" data-i18n="admin.order.details">تفاصيل العنوان</dt>
              <dd class="${dd}"><bdi><c:out value="${order.deliveryDetails}" /></bdi></dd>
            </c:if>
            <c:if test="${not empty order.deliveryInstructions}">
              <dt class="${dt}" data-i18n="admin.order.instructions">تعليمات التوصيل</dt>
              <dd class="${dd}"><bdi><c:out value="${order.deliveryInstructions}" /></bdi></dd>
            </c:if>
          </dl>
        </c:otherwise>
      </c:choose>
    </section>
  </div>

  <!-- Lines of the order: the SAVED prices -->
  <section aria-labelledby="itemsTitle" class="${card}">
    <h2 id="itemsTitle" class="${h2} mb-3" data-i18n="admin.order.items">المنتجات في الطلب</h2>
    <div class="overflow-x-auto">
      <table class="w-full min-w-[520px] border-collapse text-sm">
        <caption class="sr-only" data-i18n="admin.order.items">المنتجات في الطلب</caption>
        <thead>
          <tr class="border-b border-hk-divider">
            <th scope="col" class="${th}" data-i18n="admin.col.product">المنتج</th>
            <th scope="col" class="${th}" data-i18n="admin.col.quantity">الكمية</th>
            <th scope="col" class="${th}" data-i18n="admin.col.unitPrice">سعر الوحدة</th>
            <th scope="col" class="${th}" data-i18n="admin.col.total">المجموع</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="it" items="${order.items}">
            <tr class="border-b border-hk-divider">
              <td class="${td}">
                <c:choose>
                  <c:when test="${it.deleted}"><span class="text-hk-muted" data-i18n="admin.order.deletedProduct">منتج محذوف</span></c:when>
                  <c:otherwise>
                    <span class="font-semibold text-hk-ink"><bdi><c:out value="${it.name}" /></bdi></span>
                    <c:if test="${it.archived}"><span class="hk-chip ms-2 bg-hk-lav text-[#4A3D7A]" data-i18n="admin.order.archivedChip">مؤرشف</span></c:if>
                  </c:otherwise>
                </c:choose>
              </td>
              <td class="${td} whitespace-nowrap">${it.quantity}</td>
              <td class="${td} whitespace-nowrap"><fmt:formatNumber value="${it.unitPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</td>
              <td class="${td} whitespace-nowrap font-semibold text-hk-ink"><fmt:formatNumber value="${it.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</td>
            </tr>
          </c:forEach>
        </tbody>
        <tfoot>
          <tr>
            <th scope="row" colspan="3" class="px-3 pt-4 text-start text-base font-semibold text-hk-ink" data-i18n="admin.order.total">مجموع الطلب</th>
            <td class="whitespace-nowrap px-3 pt-4 text-xl font-semibold text-hk-green"><fmt:formatNumber value="${order.total}" minFractionDigits="0" maxFractionDigits="2" /> ₪</td>
          </tr>
        </tfoot>
      </table>
    </div>
  </section>
</main>

<%@ include file="/WEB-INF/partials/admin-footer.jsp" %>
</body>
</html>
