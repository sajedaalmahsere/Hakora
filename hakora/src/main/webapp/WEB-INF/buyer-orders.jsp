<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Buyer – My orders «طلباتي» (GET /buyer/orders?status=PENDING|ACCEPTED|..., BuyerController.orders)
  Design: "Buyer dashboard · Desktop" – orders list

  Model:
    buyer          – the signed-in User (role BUYER)
    orders         – List<Order> of this buyer, newest first, already filtered by the chosen status
    statuses       – OrderStatus[] for the «الحالة:» filter
    selectedStatus – the chosen status name, or "" for «كل الحالات»
    hasOrders      – true when the buyer has at least one order (before filtering)
    buyerTab       – "orders" (active menu item)

  Desktop (md and up): a table. Mobile: one card per order. Both show the same data.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Header: highlights «مشترياتي» for a seller (buyers have no such link, so nothing changes for them) --%>
<c:set var="activeNav" value="purchases" />
<c:set var="pageTitle" value="طلباتي | حاكورة" />
<c:set var="cardCls" value="rounded-[24px] bg-white shadow-card" />
<c:set var="headingCls" value="font-semibold text-hk-ink" />
<c:set var="btnPrimary" value="grid min-h-[52px] place-items-center rounded-full bg-hk-green px-6 text-base font-semibold text-white transition hover:bg-hk-ink" />
<c:set var="btnOutline" value="grid min-h-[42px] place-items-center rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft" />
<c:set var="linkCls" value="whitespace-nowrap text-sm font-semibold text-hk-green underline-offset-4 hover:underline" />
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

    <header class="flex flex-wrap items-end justify-between gap-4">
      <div>
        <h1 class="${headingCls} text-3xl leading-tight">طلباتي</h1>
        <p class="mt-1.5 text-hk-muted">كل طلباتك من البائعين المحليين.</p>
      </div>

      <!-- Status filter: a normal GET form, so the chosen status stays in the URL. -->
      <form action="${ctx}/buyer/orders" method="get" class="flex items-center gap-2">
        <label for="status" class="text-sm font-semibold">الحالة:</label>
        <select id="status" name="status" onchange="this.form.submit()"
                class="min-h-[42px] rounded-full border border-hk-divider bg-white pe-9 ps-3 text-sm focus:border-hk-green focus:outline-none focus:ring-2 focus:ring-hk-mint">
          <option value="" ${selectedStatus == '' ? 'selected' : ''}>كل الحالات</option>
          <c:forEach var="s" items="${statuses}">
            <option value="${s.name()}" ${selectedStatus == s.name() ? 'selected' : ''}>${s.filterLabel()}</option>
          </c:forEach>
        </select>
        <noscript><button type="submit" class="${btnOutline}">عرض</button></noscript>
      </form>
    </header>

    <c:choose>
      <%-- ===================== Empty state ===================== --%>
      <c:when test="${empty orders}">
        <div class="${cardCls} flex flex-col items-center gap-3 px-6 py-12 text-center">
          <span class="grid h-14 w-14 place-items-center rounded-full bg-hk-soft text-hk-green" aria-hidden="true">
            <svg class="h-7 w-7" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/></svg>
          </span>
          <p class="font-semibold">لا توجد طلبات في هذا التصنيف.</p>
          <c:choose>
            <c:when test="${hasOrders}">
              <a href="${ctx}/buyer/orders" class="${btnOutline}">كل الحالات</a>
            </c:when>
            <c:otherwise>
              <a href="${ctx}/products" class="${btnPrimary}">تسوّق الآن</a>
            </c:otherwise>
          </c:choose>
        </div>
      </c:when>

      <c:otherwise>
        <%-- ===================== Desktop: table ===================== --%>
        <div class="${cardCls} hidden overflow-hidden md:block">
          <table class="w-full text-start text-sm">
            <caption class="sr-only">طلباتي</caption>
            <thead class="bg-hk-soft text-hk-ink">
              <tr>
                <th scope="col" class="px-4 py-3 text-start font-semibold">رقم الطلب</th>
                <th scope="col" class="px-4 py-3 text-start font-semibold">التاريخ</th>
                <th scope="col" class="px-4 py-3 text-start font-semibold">المنتجات</th>
                <th scope="col" class="px-4 py-3 text-start font-semibold">المجموع</th>
                <th scope="col" class="px-4 py-3 text-start font-semibold">الحالة</th>
                <th scope="col" class="px-4 py-3"><span class="sr-only">عرض التفاصيل</span></th>
              </tr>
            </thead>
            <tbody class="divide-y divide-hk-divider">
              <c:forEach var="o" items="${orders}">
                <tr>
                  <td class="whitespace-nowrap px-4 py-4 font-semibold">#${o.id}</td>
                  <td class="whitespace-nowrap px-4 py-4 text-hk-muted"><c:out value="${o.createdAtText}" /></td>
                  <td class="px-4 py-4">
                    <c:forEach var="item" items="${o.orderItems}" varStatus="st"><c:out value="${item.product.name}" /> ×${item.quantity}<c:if test="${not st.last}">، </c:if></c:forEach>
                  </td>
                  <td class="whitespace-nowrap px-4 py-4 font-semibold"><fmt:formatNumber value="${o.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</td>
                  <td class="whitespace-nowrap px-4 py-4"><hk:status-badge order="${o}" /></td>
                  <td class="px-4 py-4 text-end">
                    <a href="${ctx}/buyer/orders/${o.id}" class="${linkCls}" aria-label="عرض تفاصيل الطلب #${o.id}">عرض التفاصيل</a>
                  </td>
                </tr>
              </c:forEach>
            </tbody>
          </table>
        </div>

        <%-- ===================== Mobile: cards ===================== --%>
        <ul class="flex flex-col gap-3 md:hidden">
          <c:forEach var="o" items="${orders}">
            <li class="${cardCls} flex flex-col gap-3 p-4">
              <div class="flex items-start justify-between gap-3">
                <div class="flex flex-col gap-0.5">
                  <span class="font-semibold">الطلب #${o.id}</span>
                  <span class="text-sm text-hk-muted"><c:out value="${o.createdAtText}" /></span>
                </div>
                <hk:status-badge order="${o}" />
              </div>
              <p class="text-sm">
                <c:forEach var="item" items="${o.orderItems}" varStatus="st"><c:out value="${item.product.name}" /> ×${item.quantity}<c:if test="${not st.last}">، </c:if></c:forEach>
              </p>
              <div class="flex items-center justify-between gap-3 border-t border-hk-divider pt-3">
                <span class="font-semibold"><fmt:formatNumber value="${o.totalPrice}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
                <a href="${ctx}/buyer/orders/${o.id}" class="${linkCls}" aria-label="عرض تفاصيل الطلب #${o.id}">عرض التفاصيل</a>
              </div>
            </li>
          </c:forEach>
        </ul>
      </c:otherwise>
    </c:choose>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
