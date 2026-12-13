<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Seller – My products (GET /seller/products?q=&status=&category=, SellerController.products)
  Model: seller, products (already filtered), totalCount, activeCount, q, status, selectedCategory, categories
  Hide / show: POST /seller/products/{id}/toggle    Delete: POST /seller/products/{id}/delete (after a confirmation step)
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="activeNav" value="sellerProducts" />
<c:set var="pageTitle" value="منتجاتي | حاكورة" />
<c:set var="selectCls" value="h-12 w-full rounded-xl border border-hk-strong bg-white px-3 text-[15px] text-hk-ink focus:border-hk-green2 focus:outline-none focus:ring-4 focus:ring-hk-pale" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<%-- Full width (no side menu): the seller links are in the header nav, profile + logout in the account menu --%>
<div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:px-10 lg:pt-10">

  <main class="flex min-w-0 flex-1 flex-col gap-6">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

    <header class="flex flex-wrap items-end justify-between gap-3">
      <div>
        <h1 class="heading text-3xl font-semibold leading-tight text-hk-green">منتجاتي</h1>
        <p class="mt-1.5 text-hk-muted">${totalCount} منتجات · ${activeCount} نشطة</p>
      </div>
      <a href="${ctx}/seller/products/new" class="grid min-h-[52px] place-items-center rounded-full bg-hk-green px-5 text-[15px] font-semibold text-white transition hover:bg-hk-ink">+ إضافة منتج</a>
    </header>

    <c:if test="${totalCount > 0}">
      <!-- Search + filters (a normal GET form, so it works without JavaScript) -->
      <form action="${ctx}/seller/products" method="get" class="grid gap-3 sm:grid-cols-2 lg:grid-cols-[2fr_1fr_1fr_auto]" role="search">
        <input type="search" name="q" value="<c:out value='${q}'/>" placeholder="ابحث في منتجاتك…" aria-label="ابحث في منتجاتك"
               class="h-12 w-full rounded-xl border border-hk-strong bg-white px-3.5 text-[15px] focus:border-hk-green2 focus:outline-none focus:ring-4 focus:ring-hk-pale">
        <select name="status" aria-label="تصفية حسب الحالة" class="${selectCls}">
          <c:forTokens var="entry" delims="," items="all:كل الحالات,active:نشطة,low:كمية قليلة,out:نفدت الكمية,hidden:مخفية">
            <option value="${fn:substringBefore(entry, ':')}" ${status == fn:substringBefore(entry, ':') ? 'selected' : ''}>${fn:substringAfter(entry, ':')}</option>
          </c:forTokens>
        </select>
        <select name="category" aria-label="تصفية حسب الفئة" class="${selectCls}">
          <option value="">كل الفئات</option>
          <c:forEach var="cat" items="${categories}">
            <option value="${cat.id}" ${selectedCategory == cat.id ? 'selected' : ''}><c:out value="${cat.name}" /></option>
          </c:forEach>
        </select>
        <div class="flex gap-2">
          <button type="submit" class="min-h-[52px] flex-1 rounded-full bg-hk-green px-5 text-[15px] font-semibold text-white transition hover:bg-hk-ink">تصفية</button>
          <c:if test="${not empty q or status != 'all' or not empty selectedCategory}">
            <a href="${ctx}/seller/products" class="grid min-h-[52px] place-items-center rounded-full border border-hk-green px-4 text-[15px] font-semibold text-hk-green transition hover:bg-hk-soft">مسح</a>
          </c:if>
        </div>
      </form>
    </c:if>

    <c:choose>
      <c:when test="${totalCount == 0}">
        <div class="flex flex-col items-center gap-3 rounded-[24px] border border-dashed border-hk-strong bg-white px-6 py-12 text-center">
          <h2 class="text-xl font-semibold text-hk-green">لم تضف أي منتج بعد</h2>
          <p class="max-w-md text-hk-muted">أضف منتجاتك ليراها المشترون ويطلبوها من متجرك.</p>
          <a href="${ctx}/seller/products/new" class="grid min-h-[42px] place-items-center rounded-full bg-hk-green px-5 text-sm font-semibold text-white transition hover:bg-hk-ink">إضافة منتج</a>
        </div>
      </c:when>
      <c:when test="${empty products}">
        <div class="flex flex-col items-center gap-3 rounded-[24px] border border-dashed border-hk-strong px-6 py-10 text-center">
          <p class="text-hk-muted">لا توجد منتجات تطابق البحث أو الفلتر.</p>
          <a href="${ctx}/seller/products" class="grid min-h-[42px] place-items-center rounded-full border border-hk-strong px-5 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft">عرض كل المنتجات</a>
        </div>
      </c:when>
      <c:otherwise>
        <ul class="flex flex-col gap-3">
          <c:forEach var="p" items="${products}">
            <li class="flex flex-col gap-3 rounded-[24px] bg-white shadow-card p-4">
              <div class="flex flex-wrap items-center gap-x-4 gap-y-3">
                <span class="grid h-16 w-16 shrink-0 place-items-center overflow-hidden rounded-xl bg-hk-soft text-hk-pale">
                  <c:choose>
                    <c:when test="${not empty p.imageUrl}"><img src="<c:out value='${p.imageUrl}'/>" alt="" onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'" class="h-full w-full object-cover"></c:when>
                    <c:otherwise><svg class="h-9 w-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/></svg></c:otherwise>
                  </c:choose>
                </span>

                <div class="flex min-w-0 flex-1 basis-52 flex-col gap-0.5">
                  <span class="truncate text-base font-semibold"><c:out value="${p.name}" /></span>
                  <span class="text-[13px] text-hk-muted"><c:out value="${p.category.name}" /></span>
                  <span class="flex flex-wrap gap-x-4 text-sm">
                    <span class="font-semibold"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty p.unit}"> / <c:out value="${p.unit}" /></c:if></span>
                    <c:if test="${p.quantity != null}"><span class="text-hk-muted">المخزون: ${p.quantity}<c:if test="${not empty p.unit}"> <c:out value="${p.unit}" /></c:if></span></c:if>
                     <c:if test="${p.hoursLeft != null and p.hoursLeft > 0}"><span class="text-brand-600/80">سيُحذف المنتج بعد ${p.hoursLeft} ساعة</span></c:if>
                  </span>
                </div>

                <hk:stock-badge product="${p}" />

                <div class="flex flex-wrap gap-2">
                  <form action="${ctx}/seller/products/${p.id}/toggle" method="post">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    <button type="submit" class="min-h-[42px] rounded-full border border-hk-strong bg-white px-3 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft">${p.availability ? 'إخفاء من المتجر' : 'إظهار في المتجر'}</button>
                  </form>
                  <a href="${ctx}/seller/products/${p.id}/edit" class="grid min-h-[42px] place-items-center rounded-full border border-hk-strong px-3 text-sm font-semibold text-hk-ink transition hover:bg-hk-soft">تعديل</a>
                </div>
              </div>

              <%-- Confirmation step without JavaScript: the button opens the confirm box. --%>
              <details class="group">
                <summary class="inline-grid min-h-[42px] cursor-pointer list-none place-items-center rounded-full border border-hk-danger/30 px-3 text-sm font-semibold text-hk-danger transition hover:bg-hk-pink group-open:hidden [&::-webkit-details-marker]:hidden">حذف</summary>
                <div role="alertdialog" aria-labelledby="del${p.id}" class="flex flex-col gap-3 rounded-xl border border-hk-danger/30 bg-hk-pink p-4">
                  <p id="del${p.id}" class="font-semibold text-hk-danger">حذف «<c:out value="${p.name}" />» نهائياً؟</p>
                  <p class="text-sm">إذا كان المنتج موجوداً في طلبات سابقة فلن يُحذف، وبإمكانك إخفاؤه من المتجر.</p>
                  <div class="flex flex-wrap gap-2">
                    <form action="${ctx}/seller/products/${p.id}/delete" method="post">
                      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                      <button type="submit" class="min-h-[42px] rounded-full bg-hk-danger px-4 text-sm font-semibold text-white transition hover:bg-hk-danger/90">نعم، احذف</button>
                    </form>
                    <a href="${ctx}/seller/products" class="grid min-h-[42px] place-items-center rounded-full border border-hk-strong bg-white px-4 text-sm font-semibold text-hk-ink">تراجع</a>
                  </div>
                </div>
              </details>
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