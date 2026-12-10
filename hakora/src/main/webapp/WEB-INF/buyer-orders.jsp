<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Buyer – My orders (GET /buyer/orders?status=all|active|done|cancelled, BuyerController.orders)
  Model: buyer, orders (already filtered), status, totalCount, activeCount, doneCount, cancelledCount
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="طلباتي | حاكورة" />
<c:set var="chipOn" value="border-brand-700 bg-brand-700 text-white" />
<c:set var="chipOff" value="border-brand-200 bg-white text-brand-900 hover:border-brand-500" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
<%@ include file="/WEB-INF/partials/design-fonts.jsp" %>
</head>
<body class="min-h-screen bg-white font-sans text-brand-900 antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:flex-row lg:items-start lg:gap-8 lg:px-10 lg:pt-10">
<%@ include file="/WEB-INF/partials/buyer-menu.jsp" %>

  <main class="flex min-w-0 flex-1 flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header>
      <h1 class="heading text-3xl font-bold leading-tight text-brand-700">طلباتي</h1>
      <p class="mt-1.5 text-brand-600/80">كل طلب يخص بائعاً واحداً. افتح الطلب لترى منتجاته ومراحله.</p>
    </header>

    <!-- Status filter (links, so it works without JavaScript) -->
    <nav aria-label="تصفية الطلبات حسب الحالة" class="flex gap-2 overflow-x-auto pb-1">
      <%-- value:label --%>
      <c:forTokens var="entry" delims="," items="all:الكل,active:نشطة,done:مكتملة,cancelled:ملغاة">
        <c:set var="key" value="${fn:substringBefore(entry, ':')}" />
        <c:set var="count" value="${key == 'all' ? totalCount : key == 'active' ? activeCount : key == 'done' ? doneCount : cancelledCount}" />
        <a href="${ctx}/buyer/orders${key == 'all' ? '' : '?status='.concat(key)}" ${status == key ? 'aria-current="page"' : ''}
           class="flex h-11 shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-4 text-sm font-semibold transition ${status == key ? chipOn : chipOff}">
          ${fn:substringAfter(entry, ':')} <span class="font-medium opacity-80">(${count})</span>
        </a>
      </c:forTokens>
    </nav>

    <c:choose>
      <c:when test="${totalCount == 0}">
        <div class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-brand-200 bg-brand-50/60 px-6 py-12 text-center">
          <h2 class="text-xl font-bold text-brand-700">لا توجد طلبات بعد</h2>
          <p class="max-w-md text-brand-600/80">عندما تطلب من أحد البائعين ستظهر طلباتك هنا.</p>
          <a href="${ctx}/products" class="grid h-11 place-items-center rounded-xl bg-brand-700 px-5 text-sm font-semibold text-white transition hover:bg-brand-800">تصفح المنتجات</a>
        </div>
      </c:when>
      <c:when test="${empty orders}">
        <div class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-brand-200 px-6 py-10 text-center">
          <p class="text-brand-600/80">لا توجد طلبات بهذه الحالة.</p>
          <a href="${ctx}/buyer/orders" class="grid h-11 place-items-center rounded-xl border border-brand-700 px-5 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">عرض كل الطلبات</a>
        </div>
      </c:when>
      <c:otherwise>
        <ul class="flex flex-col gap-3">
          <c:forEach var="o" items="${orders}"><hk:order-row order="${o}" /></c:forEach>
        </ul>
      </c:otherwise>
    </c:choose>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
