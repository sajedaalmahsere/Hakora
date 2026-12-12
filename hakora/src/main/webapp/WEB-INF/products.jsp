<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Hakora – Products page (frontend only)

  Shared pieces:  WEB-INF/partials/site-*.jsp   (head, navbar, footer)
                  WEB-INF/tags/product-card.tag (<hk:product-card>)
  Page script:    /js/products.js  (search, category, price, city, stock filters + sorting, all in the browser)

  What the controller needs to provide (GET /products):
    products    – List<Product>   all products to show
    categories  – List<Category>  for the chips, the filter list and the footer

  The page also understands these URL parameters (for links from other pages):
    ?q=<search text>   ?category=<category id>   ?sort=new|asc|desc
  e.g. a home-page category link:  /products?category=3
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="المنتجات | حاكورة" />
<c:set var="activeNav" value="products" />
<c:set var="fieldCls" value="h-11 w-full rounded-xl border border-hk-strong bg-white px-3 text-[15px] text-hk-ink transition hover:border-hk-green2 focus:border-hk-green focus:outline-none focus:ring-4 focus:ring-hk-pale" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/products.js" defer></script>
  <script src="${ctx}/js/pull-refresh.js" defer></script>
</head>

<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased" data-title-key="products.pageTitle">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main>
<%@ include file="/WEB-INF/partials/pull-refresh.jsp" %>
  <!-- ===================== PAGE HEADER + SEARCH ===================== -->
  <section>
    <div class="mx-auto flex max-w-7xl flex-col gap-3.5 px-5 pb-6 pt-4 lg:px-10 lg:pt-8">
      <nav class="text-sm text-hk-muted" data-i18n-aria="products.breadcrumb" aria-label="Breadcrumb">
        <a href="${ctx}/" class="text-hk-green hover:underline" data-i18n="nav.home"></a>
        <span aria-hidden="true" class="mx-1">/</span>
        <span data-i18n="nav.products"></span>
      </nav>

      <h1 class="heading text-[32px] font-semibold leading-tight text-hk-ink lg:text-[44px]" data-i18n="products.title"></h1>
      <p class="max-w-2xl text-[17px] leading-relaxed text-hk-muted" data-i18n="products.subtitle"></p>

      <!-- Search (works without JS too: sends ?q= to the server) -->
      <form id="searchForm" role="search" action="${ctx}/products" method="get" class="mt-1.5 max-w-2xl">
        <label for="q" class="sr-only" data-i18n="products.searchLabel"></label>
        <div class="flex h-[52px] items-center gap-2.5 rounded-full border border-hk-line bg-white pe-1.5 ps-5 text-hk-green2 shadow-card transition focus-within:border-hk-green focus-within:ring-4 focus-within:ring-hk-pale hover:border-hk-strong">
          <svg class="h-[22px] w-[22px] shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/></svg>
          <input id="q" name="q" type="search" autocomplete="off" value="<c:out value='${param.q}'/>"
                data-i18n-placeholder="products.searchPh"
                class="h-full min-w-0 flex-1 bg-transparent text-base text-hk-ink placeholder:text-hk-muted/70 focus:outline-none">
          <button id="clearSearch" type="button" class="hidden h-10 w-10 shrink-0 place-items-center rounded-full text-hk-green hover:bg-hk-soft"
                  data-i18n-aria="products.clearSearch" aria-label="Clear search">
            <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg>
          </button>
        </div>
      </form>
    </div>
  </section>

  <!-- ===================== CATEGORY CHIPS ===================== -->
  <div id="categories" class="mx-auto max-w-7xl scroll-mt-24 px-5 pt-2 lg:px-10">
    <div role="group" data-i18n-aria="nav.categories" aria-label="Categories"
         class="flex gap-2 overflow-x-auto pb-2 lg:flex-wrap">
      <button type="button" data-chip="all" aria-pressed="true"
              class="flex h-10 shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-4 text-sm font-medium transition hover:border-hk-green">
        <span data-i18n="products.all"></span><span class="font-medium opacity-80">(<span data-count="all">0</span>)</span>
      </button>
      <c:forEach var="cat" items="${categories}">
        <button type="button" data-chip="${cat.id}" aria-pressed="false"
                class="flex h-10 shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-4 text-sm font-medium transition hover:border-hk-green">
          <c:out value="${cat.name}" /><span class="font-medium opacity-80">(<span data-count="${cat.id}">0</span>)</span>
        </button>
      </c:forEach>
    </div>
  </div>

  <!-- ===================== FILTERS + RESULTS ===================== -->
  <div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-12 pt-4 lg:flex-row lg:items-start lg:gap-8 lg:px-10 lg:pb-20">

    <!-- Mobile: show / hide filters -->
    <button id="filtersToggle" type="button" aria-expanded="false" aria-controls="filters"
            class="flex min-h-[52px] items-center justify-center gap-2 rounded-full border border-hk-strong bg-white text-[15px] font-semibold text-hk-ink transition hover:bg-hk-soft lg:hidden">
      <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><path d="M4 6h16M7 12h10M10 18h4"/></svg>
      <span id="filtersToggleText" data-i18n="products.showFilters"></span>
      <span id="activeFilters" class="hidden rounded-full bg-hk-honey px-2 text-xs leading-5 text-hk-ink"></span>
    </button>

    <!-- Filters panel -->
    <aside id="filters" data-i18n-aria="products.filters" aria-label="Filters"
           class="hidden w-full shrink-0 rounded-[24px] bg-white p-5 shadow-card lg:sticky lg:top-24 lg:block lg:w-72">
      <div class="mb-3 flex items-center justify-between">
        <h2 class="text-lg font-semibold text-hk-ink" data-i18n="products.filters"></h2>
        <button type="button" data-reset class="h-9 rounded-full px-3 text-sm font-medium text-hk-green underline underline-offset-4 hover:bg-hk-soft" data-i18n="products.reset"></button>
      </div>

      <!-- Category -->
      <div class="border-t border-hk-divider py-4">
        <fieldset class="flex flex-col gap-0.5">
        <legend class="mb-2 text-sm font-semibold" data-i18n="products.category"></legend>
        <label class="flex min-h-9 cursor-pointer items-center gap-2.5 text-[15px]">
          <input type="radio" name="category" value="all" checked class="h-[18px] w-[18px] accent-hk-green">
          <span class="flex-1" data-i18n="products.all"></span>
          <span class="text-[13px] text-hk-muted" data-count="all">0</span>
        </label>
        <c:forEach var="cat" items="${categories}">
          <label class="flex min-h-9 cursor-pointer items-center gap-2.5 text-[15px]">
            <input type="radio" name="category" value="${cat.id}" class="h-[18px] w-[18px] accent-hk-green">
            <span class="flex-1"><c:out value="${cat.name}" /></span>
            <span class="text-[13px] text-hk-muted" data-count="${cat.id}">0</span>
          </label>
        </c:forEach>
      </fieldset>
      </div>

      <!-- Price -->
      <div class="border-t border-hk-divider py-4">
        <fieldset class="flex flex-col gap-2.5">
        <legend class="mb-2 text-sm font-semibold" data-i18n="products.price"></legend>
        <div class="grid grid-cols-2 gap-2.5">
          <label class="flex flex-col gap-1.5 text-[13px] text-hk-muted">
            <span data-i18n="products.min"></span>
            <span class="relative">
              <input id="minPrice" type="number" inputmode="decimal" min="0" placeholder="0" dir="ltr" class="${fieldCls} pr-8">
              <span class="pointer-events-none absolute inset-y-0 right-3 flex items-center">₪</span>
            </span>
          </label>
          <label class="flex flex-col gap-1.5 text-[13px] text-hk-muted">
            <span data-i18n="products.max"></span>
            <span class="relative">
              <input id="maxPrice" type="number" inputmode="decimal" min="0" placeholder="100" dir="ltr" class="${fieldCls} pr-8">
              <span class="pointer-events-none absolute inset-y-0 right-3 flex items-center">₪</span>
            </span>
          </label>
        </div>
        <p id="priceError" class="hidden text-[13px] font-medium text-hk-danger" data-i18n="products.priceError"></p>
      </fieldset>
      </div>

      <!-- City (options are filled from the products by products.js) -->
      <div class="flex flex-col gap-2 border-t border-hk-divider py-4">
        <label for="city" class="text-sm font-semibold" data-i18n="products.city"></label>
        <span class="relative">
          <select id="city" class="${fieldCls} cursor-pointer appearance-none pe-9">
          <option value="all" data-i18n="products.allCities"></option>
        </select>
          <svg class="pointer-events-none absolute end-3 top-1/2 h-4 w-4 -translate-y-1/2 text-hk-ink" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
        </span>
      </div>

      <!-- Availability -->
      <div class="border-t border-hk-divider pt-4">
        <fieldset class="flex flex-col gap-0.5">
        <legend class="mb-2 text-sm font-semibold" data-i18n="products.availability"></legend>
        <label class="flex min-h-9 cursor-pointer items-center gap-2.5 text-[15px]">
          <input id="inStock" type="checkbox" class="h-[18px] w-[18px] accent-hk-green">
          <span data-i18n="products.inStock"></span>
        </label>
      </fieldset>
      </div>

      <!-- Mobile: close the panel -->
      <button id="showResults" type="button"
              class="mt-4 min-h-[52px] w-full rounded-full bg-hk-green text-[15px] font-semibold text-white transition hover:bg-hk-ink lg:hidden"></button>
    </aside>

    <!-- Results -->
    <section class="flex min-w-0 flex-1 flex-col gap-5" data-i18n-aria="nav.products" aria-label="Products">
      <div class="flex flex-wrap items-center justify-between gap-3">
        <p id="resultCount" class="text-[15px] text-hk-muted" aria-live="polite"></p>
        <label class="flex items-center gap-2 text-sm text-hk-muted">
          <span data-i18n="products.sortBy"></span>
          <span class="relative">
            <select id="sort" class="h-[42px] cursor-pointer appearance-none rounded-full pe-9 border border-hk-strong bg-white px-4 text-[15px] font-medium text-hk-ink focus:border-hk-green focus:outline-none focus:ring-4 focus:ring-hk-pale">
            <option value="new" data-i18n="products.sortNew"></option>
            <option value="asc" data-i18n="products.sortAsc"></option>
            <option value="desc" data-i18n="products.sortDesc"></option>
          </select>
            <svg class="pointer-events-none absolute end-3 top-1/2 h-4 w-4 -translate-y-1/2 text-hk-ink" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
          </span>
        </label>
      </div>

      <!-- Product grid -->
      <div id="productGrid" class="grid grid-cols-2 gap-3 sm:gap-5 lg:grid-cols-[repeat(auto-fill,minmax(220px,1fr))]">
        <c:forEach var="p" items="${products}">
          <hk:product-card product="${p}" />
        </c:forEach>
      </div>

      <!-- Empty state (shown by products.js when nothing matches) -->
      <div id="emptyState" role="status"
          class="hidden flex-col items-center gap-3 rounded-[24px] bg-white px-6 py-12 text-center shadow-card">
        <span class="grid h-[72px] w-[72px] place-items-center rounded-full bg-hk-pale text-hk-green">
          <svg class="h-9 w-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-4-4M8.5 11h5"/></svg>
        </span>
        <h2 id="emptyTitle" class="text-xl font-semibold text-hk-ink"></h2>
        <p id="emptyText" class="max-w-md text-hk-muted"></p>
        <div class="mt-1 flex flex-wrap justify-center gap-2.5">
          <button id="emptyClearSearch" type="button" class="hidden min-h-[42px] rounded-full border border-hk-strong bg-white px-5 text-sm font-semibold text-hk-ink hover:bg-hk-soft" data-i18n="products.clearSearch"></button>
          <button type="button" data-reset class="min-h-[42px] rounded-full bg-hk-green px-5 text-sm font-semibold text-white hover:bg-hk-ink" data-i18n="products.resetAll"></button>
        </div>
      </div>
    </section>
  </div>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
