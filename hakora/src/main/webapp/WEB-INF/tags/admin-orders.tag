<%@ tag pageEncoding="UTF-8" body-content="empty" description="Orders table on the admin pages (table from md, cards below)" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Usage: <hk:admin-orders orders="${latestOrders}" caption="أحدث الطلبات" />

  orders  = List<AdminOrderRow> (AdminService). Every number in it comes from the server.
  caption = a short name for screen readers (the visible title is the card's <h2>).
  Columns: رقم الطلب, المشتري, البائع, التاريخ, الاستلام, الدفع, المجموع, الحالة.
  From md (768px) a real <table> (scrolls sideways if it is too wide); below md one card per order.
  The order number links to the order page (/admin/orders/{id}).
  Empty list -> «ما في طلبات بعد.»
--%>
<%@ attribute name="orders" required="true" type="java.util.List" %>
<%@ attribute name="caption" required="false" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="th" value="whitespace-nowrap px-3 py-3 text-start text-[13px] font-semibold text-hk-muted" />
<c:set var="td" value="whitespace-nowrap px-3 py-3 align-middle" />
<c:choose>
  <c:when test="${empty orders}">
    <p class="py-6 text-center text-hk-muted" data-i18n="admin.orders.empty">ما في طلبات بعد.</p>
  </c:when>
  <c:otherwise>
    <%-- Desktop / tablet: table --%>
    <div class="hidden overflow-x-auto md:block">
      <table class="w-full min-w-[860px] border-collapse text-sm">
        <c:if test="${not empty caption}"><caption class="sr-only"><c:out value="${caption}" /></caption></c:if>
        <thead>
          <tr class="border-b border-hk-divider">
            <th scope="col" class="${th}" data-i18n="admin.col.order">رقم الطلب</th>
            <th scope="col" class="${th}" data-i18n="admin.col.buyer">المشتري</th>
            <th scope="col" class="${th}" data-i18n="admin.col.seller">البائع</th>
            <th scope="col" class="${th}" data-i18n="admin.col.date">التاريخ</th>
            <th scope="col" class="${th}" data-i18n="admin.col.fulfillment">الاستلام</th>
            <th scope="col" class="${th}" data-i18n="admin.col.payment">الدفع</th>
            <th scope="col" class="${th}" data-i18n="admin.col.total">المجموع</th>
            <th scope="col" class="${th}" data-i18n="admin.col.status">الحالة</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="o" items="${orders}">
            <tr class="border-b border-hk-divider last:border-b-0">
              <td class="${td} font-semibold"><a href="${ctx}/admin/orders/${o.id}" class="text-hk-ink underline-offset-4 hover:text-hk-green hover:underline" dir="ltr">#${o.id}</a></td>
              <td class="${td} max-w-[12rem] truncate">
                <c:choose>
                  <c:when test="${not empty o.buyerId}"><a href="${ctx}/admin/users/${o.buyerId}" class="font-medium text-hk-ink underline-offset-4 hover:text-hk-green hover:underline" dir="auto"><c:out value="${o.buyerName}" /></a></c:when>
                  <c:otherwise>—</c:otherwise>
                </c:choose>
              </td>
              <td class="${td} max-w-[12rem] truncate">
                <c:choose>
                  <c:when test="${not empty o.sellerId}"><a href="${ctx}/admin/sellers/${o.sellerId}" class="font-medium text-hk-ink underline-offset-4 hover:text-hk-green hover:underline" dir="auto"><c:out value="${o.sellerName}" /></a></c:when>
                  <c:otherwise>—</c:otherwise>
                </c:choose>
              </td>
              <td class="${td} text-hk-muted"><span class="hk-ar" data-no-tr><c:out value="${o.dateAr}" /></span><span class="hk-en" data-no-tr><c:out value="${o.dateEn}" /></span></td>
              <td class="${td}" data-i18n="${o.pickup ? 'admin.fulfil.pickup' : 'admin.fulfil.delivery'}">${o.pickup ? 'استلام' : 'توصيل'}</td>
              <td class="${td} text-hk-muted" data-i18n="${o.payOnPickup ? 'admin.pay.pickup' : 'admin.pay.delivery'}">${o.payOnPickup ? 'كاش عند الاستلام' : 'كاش عند التوصيل'}</td>
              <td class="${td}">
                <span class="block font-semibold text-hk-ink"><fmt:formatNumber value="${o.total}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
                <span class="block text-xs text-hk-muted">${o.itemCount} منتجات</span>
              </td>
              <td class="${td}"><hk:admin-status status="${o.status}" label="${o.statusLabel}" /></td>
            </tr>
          </c:forEach>
        </tbody>
      </table>
    </div>

    <%-- Mobile: one card per order --%>
    <ul class="flex flex-col gap-3 md:hidden">
      <c:forEach var="o" items="${orders}">
        <li class="flex flex-col gap-2 rounded-2xl border border-hk-divider p-3.5">
          <div class="flex flex-wrap items-center justify-between gap-2">
            <a href="${ctx}/admin/orders/${o.id}" class="font-semibold text-hk-ink underline underline-offset-4" dir="ltr">#${o.id}</a>
            <hk:admin-status status="${o.status}" label="${o.statusLabel}" />
          </div>
          <dl class="grid grid-cols-[auto_minmax(0,1fr)] gap-x-3 gap-y-1 text-sm">
            <dt class="text-hk-muted" data-i18n="admin.col.buyer">المشتري</dt>
            <dd class="truncate">
              <c:choose>
                <c:when test="${not empty o.buyerId}"><a href="${ctx}/admin/users/${o.buyerId}" class="font-medium text-hk-ink underline underline-offset-4" dir="auto"><c:out value="${o.buyerName}" /></a></c:when>
                <c:otherwise>—</c:otherwise>
              </c:choose>
            </dd>
            <dt class="text-hk-muted" data-i18n="admin.col.seller">البائع</dt>
            <dd class="truncate">
              <c:choose>
                <c:when test="${not empty o.sellerId}"><a href="${ctx}/admin/sellers/${o.sellerId}" class="font-medium text-hk-ink underline underline-offset-4" dir="auto"><c:out value="${o.sellerName}" /></a></c:when>
                <c:otherwise>—</c:otherwise>
              </c:choose>
            </dd>
            <dt class="text-hk-muted" data-i18n="admin.col.date">التاريخ</dt>
            <dd><span class="hk-ar" data-no-tr><c:out value="${o.dateAr}" /></span><span class="hk-en" data-no-tr><c:out value="${o.dateEn}" /></span></dd>
            <dt class="text-hk-muted" data-i18n="admin.col.fulfillment">الاستلام</dt>
            <dd><span data-i18n="${o.pickup ? 'admin.fulfil.pickup' : 'admin.fulfil.delivery'}">${o.pickup ? 'استلام' : 'توصيل'}</span> · <span data-i18n="${o.payOnPickup ? 'admin.pay.pickup' : 'admin.pay.delivery'}">${o.payOnPickup ? 'كاش عند الاستلام' : 'كاش عند التوصيل'}</span></dd>
            <dt class="text-hk-muted" data-i18n="admin.col.total">المجموع</dt>
            <dd><span class="font-semibold text-hk-ink"><fmt:formatNumber value="${o.total}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span> <span class="text-xs text-hk-muted">· ${o.itemCount} منتجات</span></dd>
          </dl>
        </li>
      </c:forEach>
    </ul>
  </c:otherwise>
</c:choose>
