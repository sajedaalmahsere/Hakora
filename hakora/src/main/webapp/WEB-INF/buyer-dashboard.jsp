<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Buyer dashboard – Overview (GET /buyer/dashboard, BuyerController.dashboard)
  Model: buyer, activeCount, doneCount, latestOrders (max 3), buyerTab = overview, categories (footer)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="لوحة التحكم | حاكورة" />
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
      <h1 class="heading text-3xl font-bold leading-tight text-brand-700">أهلاً، <c:out value="${buyer.fullName}" /></h1>
      <p class="mt-1.5 text-brand-600/80">من هنا تتابع طلباتك وعناوينك وبيانات حسابك.</p>
    </header>

    <!-- Counts -->
    <div class="grid grid-cols-2 gap-3 sm:gap-5">
      <a href="${ctx}/buyer/orders?status=active" class="rounded-2xl border border-brand-100 bg-white p-4 transition hover:border-brand-500/60 sm:p-5">
        <span class="block text-sm text-brand-600/80">الطلبات النشطة</span>
        <span class="mt-1 block text-3xl font-bold text-brand-700">${activeCount}</span>
      </a>
      <a href="${ctx}/buyer/orders?status=done" class="rounded-2xl border border-brand-100 bg-white p-4 transition hover:border-brand-500/60 sm:p-5">
        <span class="block text-sm text-brand-600/80">الطلبات المكتملة</span>
        <span class="mt-1 block text-3xl font-bold text-brand-700">${doneCount}</span>
      </a>
    </div>

    <!-- Latest orders -->
    <section aria-labelledby="latestTitle" class="flex flex-col gap-4">
      <div class="flex flex-wrap items-center justify-between gap-2">
        <h2 id="latestTitle" class="text-xl font-bold">آخر الطلبات</h2>
        <c:if test="${not empty latestOrders}">
          <a href="${ctx}/buyer/orders" class="text-[15px] font-semibold text-brand-700 underline-offset-4 hover:underline">عرض كل الطلبات</a>
        </c:if>
      </div>
      <c:choose>
        <c:when test="${empty latestOrders}">
          <div class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-brand-200 bg-brand-50/60 px-6 py-10 text-center">
            <p class="text-brand-600/80">لم تطلب أي شيء بعد. ابدأ بتصفح منتجات المزارعين والأسر المنتجة.</p>
            <a href="${ctx}/products" class="grid h-11 place-items-center rounded-xl bg-brand-700 px-5 text-sm font-semibold text-white transition hover:bg-brand-800">تصفح المنتجات</a>
          </div>
        </c:when>
        <c:otherwise>
          <ul class="flex flex-col gap-3">
            <c:forEach var="o" items="${latestOrders}"><hk:order-row order="${o}" /></c:forEach>
          </ul>
        </c:otherwise>
      </c:choose>
    </section>

    <!-- Profile summary -->
    <section aria-labelledby="profileTitle" class="flex flex-col gap-3 rounded-2xl border border-brand-100 bg-white p-4 sm:flex-row sm:items-center sm:justify-between sm:p-5">
      <div class="flex min-w-0 flex-col gap-0.5">
        <h2 id="profileTitle" class="text-lg font-bold">بيانات الحساب</h2>
        <p class="truncate text-sm text-brand-600/80"><c:out value="${buyer.fullName}" /> · <span dir="ltr"><c:out value="${buyer.email}" /></span> · <span dir="ltr"><c:out value="${buyer.phone}" /></span></p>
      </div>
      <a href="${ctx}/buyer/profile" class="grid h-11 shrink-0 place-items-center rounded-xl border border-brand-700 px-4 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">تعديل الحساب</a>
    </section>

    <div class="flex flex-wrap gap-3">
      <a href="${ctx}/products" class="grid h-12 place-items-center rounded-xl bg-brand-700 px-6 text-[15px] font-semibold text-white transition hover:bg-brand-800">تصفح المنتجات</a>
      <a href="${ctx}/buyer/orders" class="grid h-12 place-items-center rounded-xl border border-brand-700 bg-white px-6 text-[15px] font-semibold text-brand-700 transition hover:bg-brand-50">طلباتي</a>
    </div>
  </main>
</div>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
