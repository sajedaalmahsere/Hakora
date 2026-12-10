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
<c:set var="fieldCls" value="h-11 w-full rounded-xl border border-brand-200 bg-brand-50 px-3 text-[15px] text-brand-900 transition hover:border-brand-500/60 focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 focus:ring-brand-200" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/products.js" defer></script>
</head>

<body class="min-h-screen bg-white font-sans text-brand-900 antialiased" data-title-key="products.pageTitle">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main>
  <!-- ===================== PAGE HEADER + SEARCH ===================== -->
  <section class="bg-gradient-to-b from-brand-50 to-white">
    <div class="mx-auto flex max-w-7xl flex-col gap-3.5 px-5 pb-6 pt-6 lg:px-10 lg:pt-12">
      <nav class="text-sm text-brand-600/80" data-i18n-aria="products.breadcrumb" aria-label="Breadcrumb">
        <a href="${ctx}/" class="text-brand-700 hover:underline" data-i18n="nav.home"></a>
        <span aria-hidden="true" class="mx-1">/</span>
        <span data-i18n="nav.products"></span>
      </nav>

      <h1 class="heading text-3xl font-bold leading-tight text-brand-700 lg:text-[40px]" data-i18n="products.title"></h1>
      <p class="max-w-2xl text-[17px] leading-relaxed text-brand-600/80" data-i18n="products.subtitle"></p>

      <!-- Search (works without JS too: sends ?q= to the server) -->
      <form id="searchForm" role="search" action="${ctx}/products" method="get" class="mt-1.5 max-w-2xl">
        <label for="q" class="sr-only" data-i18n="products.searchLabel"></label>
        <div class="flex h-[52px] items-center gap-2.5 rounded-xl border border-brand-200 bg-white pe-1.5 ps-4 text-brand-500 shadow-sm transition focus-within:border-brand-500 focus-within:ring-4 focus-within:ring-brand-200 hover:border-brand-500/60">
          <svg class="h-[22px] w-[22px] shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/></svg>
          <input id="q" name="q" type="search" autocomplete="off" value="<c:out value='${param.q}'/>"
                data-i18n-placeholder="products.searchPh"
                class="h-full min-w-0 flex-1 bg-transparent text-base text-brand-900 placeholder:text-brand-600/60 focus:outline-none">
          <button id="clearSearch" type="button" class="hidden h-10 w-10 shrink-0 place-items-center rounded-lg text-brand-700 hover:bg-brand-50"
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
              class="flex h-10 shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-4 text-sm font-semibold transition hover:border-brand-500">
        <span data-i18n="products.all"></span><span class="font-medium opacity-80">(<span data-count="all">0</span>)</span>
      </button>
      <c:forEach var="cat" items="${categories}">
        <button type="button" data-chip="${cat.id}" aria-pressed="false"
                class="flex h-10 shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-4 text-sm font-semibold transition hover:border-brand-500">
          <c:out value="${cat.name}" /><span class="font-medium opacity-80">(<span data-count="${cat.id}">0</span>)</span>
        </button>
      </c:forEach>
    </div>
  </div>

  <!-- ===================== FILTERS + RESULTS ===================== -->
  <div class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-12 pt-4 lg:flex-row lg:items-start lg:gap-8 lg:px-10 lg:pb-20">

    <!-- Mobile: show / hide filters -->
    <button id="filtersToggle" type="button" aria-expanded="false" aria-controls="filters"
            class="flex h-12 items-center justify-center gap-2 rounded-xl border border-brand-700 bg-white text-[15px] font-semibold text-brand-700 lg:hidden">
      <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><path d="M4 6h16M7 12h10M10 18h4"/></svg>
      <span id="filtersToggleText" data-i18n="products.showFilters"></span>
      <span id="activeFilters" class="hidden rounded-full bg-brand-700 px-2 text-xs leading-5 text-white"></span>
    </button>

    <!-- Filters panel -->
    <aside id="filters" data-i18n-aria="products.filters" aria-label="Filters"
           class="hidden w-full shrink-0 rounded-2xl border border-brand-100 bg-white p-5 lg:sticky lg:top-24 lg:block lg:w-72">
      <div class="mb-3 flex items-center justify-between">
        <h2 class="text-lg font-bold text-brand-700" data-i18n="products.filters"></h2>
        <button type="button" data-reset class="h-9 rounded-lg px-2.5 text-sm font-semibold text-brand-700 underline underline-offset-4 hover:bg-brand-50" data-i18n="products.reset"></button>
      </div>

      <!-- Category -->
      <div class="border-t border-brand-100 py-4">
        <fieldset class="flex flex-col gap-0.5">
        <legend class="mb-2 text-sm font-semibold" data-i18n="products.category"></legend>
        <label class="flex min-h-9 cursor-pointer items-center gap-2.5 text-[15px]">
          <input type="radio" name="category" value="all" checked class="h-[18px] w-[18px] accent-brand-700">
          <span class="flex-1" data-i18n="products.all"></span>
          <span class="text-[13px] text-brand-600/80" data-count="all">0</span>
        </label>
        <c:forEach var="cat" items="${categories}">
          <label class="flex min-h-9 cursor-pointer items-center gap-2.5 text-[15px]">
            <input type="radio" name="category" value="${cat.id}" class="h-[18px] w-[18px] accent-brand-700">
            <span class="flex-1"><c:out value="${cat.name}" /></span>
            <span class="text-[13px] text-brand-600/80" data-count="${cat.id}">0</span>
          </label>
        </c:forEach>
      </fieldset>
      </div>

      <!-- Price -->
      <div class="border-t border-brand-100 py-4">
        <fieldset class="flex flex-col gap-2.5">
        <legend class="mb-2 text-sm font-semibold" data-i18n="products.price"></legend>
        <div class="grid grid-cols-2 gap-2.5">
          <label class="flex flex-col gap-1.5 text-[13px] text-brand-600/80">
            <span data-i18n="products.min"></span>
            <span class="relative">
              <input id="minPrice" type="number" inputmode="decimal" min="0" placeholder="0" dir="ltr" class="${fieldCls} pr-8">
              <span class="pointer-events-none absolute inset-y-0 right-3 flex items-center">₪</span>
            </span>
          </label>
          <label class="flex flex-col gap-1.5 text-[13px] text-brand-600/80">
            <span data-i18n="products.max"></span>
            <span class="relative">
              <input id="maxPrice" type="number" inputmode="decimal" min="0" placeholder="100" dir="ltr" class="${fieldCls} pr-8">
              <span class="pointer-events-none absolute inset-y-0 right-3 flex items-center">₪</span>
            </span>
          </label>
        </div>
        <p id="priceError" class="hidden text-[13px] font-medium text-red-700" data-i18n="products.priceError"></p>
      </fieldset>
      </div>

      <!-- City (options are filled from the products by products.js) -->
      <div class="flex flex-col gap-2 border-t border-brand-100 py-4">
        <label for="city" class="text-sm font-semibold" data-i18n="products.city"></label>
        <select id="city" class="${fieldCls}">
          <option value="all" data-i18n="products.allCities"></option>
        </select>
      </div>

      <!-- Availability -->
      <div class="border-t border-brand-100 pt-4">
        <fieldset class="flex flex-col gap-0.5">
        <legend class="mb-2 text-sm font-semibold" data-i18n="products.availability"></legend>
        <label class="flex min-h-9 cursor-pointer items-center gap-2.5 text-[15px]">
          <input id="inStock" type="checkbox" class="h-[18px] w-[18px] accent-brand-700">
          <span data-i18n="products.inStock"></span>
        </label>
      </fieldset>
      </div>

      <!-- Mobile: close the panel -->
      <button id="showResults" type="button"
              class="mt-4 h-12 w-full rounded-xl bg-brand-700 text-[15px] font-semibold text-white transition hover:bg-brand-800 lg:hidden"></button>
    </aside>

    <!-- Results -->
    <section class="flex min-w-0 flex-1 flex-col gap-5" data-i18n-aria="nav.products" aria-label="Products">
      <div class="flex flex-wrap items-center justify-between gap-3">
        <p id="resultCount" class="text-[15px] text-brand-600/80" aria-live="polite"></p>
        <label class="flex items-center gap-2 text-sm text-brand-600/80">
          <span data-i18n="products.sortBy"></span>
          <select id="sort" class="h-11 rounded-xl border border-brand-200 bg-white px-3 text-[15px] font-medium text-brand-900 focus:border-brand-500 focus:outline-none focus:ring-4 focus:ring-brand-200">
            <option value="new" data-i18n="products.sortNew"></option>
            <option value="asc" data-i18n="products.sortAsc"></option>
            <option value="desc" data-i18n="products.sortDesc"></option>
          </select>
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
          class="hidden flex-col items-center gap-3 rounded-2xl border border-dashed border-brand-200 bg-brand-50/60 px-6 py-12 text-center">
        <span class="grid h-[72px] w-[72px] place-items-center rounded-full bg-brand-100 text-brand-700">
          <svg class="h-9 w-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-4-4M8.5 11h5"/></svg>
        </span>
        <h2 id="emptyTitle" class="text-xl font-bold text-brand-700"></h2>
        <p id="emptyText" class="max-w-md text-brand-600/80"></p>
        <div class="mt-1 flex flex-wrap justify-center gap-2.5">
          <button id="emptyClearSearch" type="button" class="hidden h-11 rounded-xl border border-brand-700 bg-white px-5 text-sm font-semibold text-brand-700 hover:bg-brand-50" data-i18n="products.clearSearch"></button>
          <button type="button" data-reset class="h-11 rounded-xl bg-brand-700 px-5 text-sm font-semibold text-white hover:bg-brand-800" data-i18n="products.resetAll"></button>
        </div>
      </div>
    </section>
  </div>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
