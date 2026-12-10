<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Hakora – Products page (frontend only)

  Shared pieces:  WEB-INF/partials/site-head.jsp, header.jsp, footer.jsp
                  css/hakoura.css (hk-* classes)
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
<c:set var="fieldCls" value="hk-input !min-h-[44px] !py-2 !text-[15px]" />
<c:set var="chipCls" value="flex h-10 shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-4 text-sm font-semibold transition-colors hover:border-ink" />
<c:set var="groupCls" value="border-t border-line py-5" />
<c:set var="choiceCls" value="flex min-h-9 cursor-pointer items-center gap-2.5 text-[15px]" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/products.js" defer></script>
</head>

<body class="min-h-screen bg-sand font-sans text-ink antialiased" data-title-key="products.pageTitle">
<%@ include file="/WEB-INF/partials/header.jsp" %>

<main>
  <!-- ===================== PAGE HEADER + SEARCH ===================== -->
  <section class="hk-container pt-8 lg:pt-12">
    <nav class="text-center text-sm text-ink-2" data-i18n-aria="products.breadcrumb" aria-label="Breadcrumb">
      <a href="${ctx}/" class="hover:text-green hover:underline" data-i18n="nav.home"></a>
      <span aria-hidden="true" class="mx-1">/</span>
      <span data-i18n="nav.products"></span>
    </nav>

    <div class="hk-section-head !mb-8 mt-6">
      <p class="hk-eyebrow" data-i18n="products.title"></p>
      <h1 class="hk-h2" data-i18n="nav.products"></h1>
      <p class="hk-lead" data-i18n="products.subtitle"></p>
    </div>

    <!-- Search (works without JS too: sends ?q= to the server) -->
    <form id="searchForm" role="search" action="${ctx}/products" method="get" class="mx-auto max-w-2xl">
      <label for="q" class="sr-only" data-i18n="products.searchLabel"></label>
      <div class="flex h-[54px] items-center gap-2.5 rounded-full border border-line-strong bg-white pe-1.5 ps-5 text-ink-2 transition-colors focus-within:border-green focus-within:outline focus-within:outline-2 focus-within:outline-green hover:border-ink">
        <svg class="h-[22px] w-[22px] shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/></svg>
        <input id="q" name="q" type="search" autocomplete="off" value="<c:out value='${param.q}'/>"
              data-i18n-placeholder="products.searchPh"
              class="h-full min-w-0 flex-1 bg-transparent text-base text-ink placeholder:text-ink-2/70 focus:outline-none">
        <button id="clearSearch" type="button" class="hidden h-10 w-10 shrink-0 place-items-center rounded-full text-ink hover:bg-sand-2"
                data-i18n-aria="products.clearSearch" aria-label="Clear search">
          <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg>
        </button>
      </div>
    </form>
  </section>

  <!-- ===================== CATEGORY CHIPS ===================== -->
  <div id="categories" class="hk-container scroll-mt-24 pt-6">
    <div role="group" data-i18n-aria="nav.categories" aria-label="Categories"
         class="flex gap-2 overflow-x-auto pb-2 lg:flex-wrap lg:justify-center">
      <button type="button" data-chip="all" aria-pressed="true"
              class="${chipCls}">
        <span data-i18n="products.all"></span><span class="font-medium opacity-80">(<span data-count="all">0</span>)</span>
      </button>
      <c:forEach var="cat" items="${categories}">
        <button type="button" data-chip="${cat.id}" aria-pressed="false"
                class="${chipCls}">
          <c:out value="${cat.name}" /><span class="font-medium opacity-80">(<span data-count="${cat.id}">0</span>)</span>
        </button>
      </c:forEach>
    </div>
  </div>

  <!-- ===================== FILTERS + RESULTS ===================== -->
  <div class="hk-container flex flex-col gap-6 pb-[clamp(64px,9vw,112px)] pt-8 lg:flex-row lg:items-start lg:gap-12">

    <!-- Mobile: show / hide filters -->
    <button id="filtersToggle" type="button" aria-expanded="false" aria-controls="filters"
            class="hk-btn hk-btn-secondary lg:hidden">
      <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true"><path d="M4 6h16M7 12h10M10 18h4"/></svg>
      <span id="filtersToggleText" data-i18n="products.showFilters"></span>
      <span id="activeFilters" class="hidden rounded-full bg-green px-2 text-xs leading-5 text-white"></span>
    </button>

    <!-- Filters panel -->
    <aside id="filters" data-i18n-aria="products.filters" aria-label="Filters"
           class="hidden w-full shrink-0 lg:sticky lg:top-[108px] lg:block lg:w-64">
      <div class="mb-1 flex items-center justify-between">
        <h2 class="font-display text-[26px] font-bold" data-i18n="products.filters"></h2>
        <button type="button" data-reset class="hk-link h-9 text-sm underline underline-offset-4" data-i18n="products.reset"></button>
      </div>

      <!-- Category -->
      <div class="${groupCls}">
        <fieldset class="flex flex-col gap-0.5">
        <legend class="mb-2 text-[15px] font-bold" data-i18n="products.category"></legend>
        <label class="${choiceCls}">
          <input type="radio" name="category" value="all" checked class="h-[18px] w-[18px] accent-green">
          <span class="flex-1" data-i18n="products.all"></span>
          <span class="text-[13px] text-ink-2" data-count="all">0</span>
        </label>
        <c:forEach var="cat" items="${categories}">
          <label class="${choiceCls}">
            <input type="radio" name="category" value="${cat.id}" class="h-[18px] w-[18px] accent-green">
            <span class="flex-1"><c:out value="${cat.name}" /></span>
            <span class="text-[13px] text-ink-2" data-count="${cat.id}">0</span>
          </label>
        </c:forEach>
      </fieldset>
      </div>

      <!-- Price -->
      <div class="${groupCls}">
        <fieldset class="flex flex-col gap-2.5">
        <legend class="mb-2 text-[15px] font-bold" data-i18n="products.price"></legend>
        <div class="grid grid-cols-2 gap-2.5">
          <label class="flex flex-col gap-1.5 text-[13px] text-ink-2">
            <span data-i18n="products.min"></span>
            <span class="relative">
              <input id="minPrice" type="number" inputmode="decimal" min="0" placeholder="0" dir="ltr" class="${fieldCls} pr-8">
              <span class="pointer-events-none absolute inset-y-0 right-3 flex items-center">₪</span>
            </span>
          </label>
          <label class="flex flex-col gap-1.5 text-[13px] text-ink-2">
            <span data-i18n="products.max"></span>
            <span class="relative">
              <input id="maxPrice" type="number" inputmode="decimal" min="0" placeholder="100" dir="ltr" class="${fieldCls} pr-8">
              <span class="pointer-events-none absolute inset-y-0 right-3 flex items-center">₪</span>
            </span>
          </label>
        </div>
        <p id="priceError" class="hk-error hidden !mt-0 !text-[13px]" data-i18n="products.priceError"></p>
      </fieldset>
      </div>

      <!-- City (options are filled from the products by products.js) -->
      <div class="${groupCls} flex flex-col gap-2">
        <label for="city" class="text-[15px] font-bold" data-i18n="products.city"></label>
        <select id="city" class="${fieldCls}">
          <option value="all" data-i18n="products.allCities"></option>
        </select>
      </div>

      <!-- Availability -->
      <div class="${groupCls} !pb-0">
        <fieldset class="flex flex-col gap-0.5">
        <legend class="mb-2 text-[15px] font-bold" data-i18n="products.availability"></legend>
        <label class="${choiceCls}">
          <input id="inStock" type="checkbox" class="h-[18px] w-[18px] accent-green">
          <span data-i18n="products.inStock"></span>
        </label>
      </fieldset>
      </div>

      <!-- Mobile: close the panel -->
      <button id="showResults" type="button"
              class="hk-btn hk-btn-primary mt-6 w-full lg:hidden"></button>
    </aside>

    <!-- Results -->
    <section class="flex min-w-0 flex-1 flex-col gap-5" data-i18n-aria="nav.products" aria-label="Products">
      <div class="flex flex-wrap items-center justify-between gap-3">
        <p id="resultCount" class="text-[15px] text-ink-2" aria-live="polite"></p>
        <label class="flex items-center gap-2 text-sm text-ink-2">
          <span data-i18n="products.sortBy"></span>
          <select id="sort" class="hk-input !min-h-[44px] !w-auto !rounded-full !py-2 !text-[15px] font-medium">
            <option value="new" data-i18n="products.sortNew"></option>
            <option value="asc" data-i18n="products.sortAsc"></option>
            <option value="desc" data-i18n="products.sortDesc"></option>
          </select>
        </label>
      </div>

      <!-- Product grid -->
      <div id="productGrid" class="grid grid-cols-2 gap-3.5 sm:gap-6 lg:grid-cols-[repeat(auto-fill,minmax(230px,1fr))]">
        <c:forEach var="p" items="${products}">
          <hk:product-card product="${p}" />
        </c:forEach>
      </div>

      <!-- Empty state (shown by products.js when nothing matches) -->
      <div id="emptyState" role="status"
          class="hk-panel hidden flex-col items-center gap-3 px-6 py-14 text-center">
        <div class="hk-trio" aria-hidden="true">
          <svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg>
        </div>
        <h2 id="emptyTitle" class="font-display text-[28px] font-bold leading-snug"></h2>
        <p id="emptyText" class="max-w-md text-ink-2"></p>
        <div class="mt-2 flex flex-wrap justify-center gap-2.5">
          <button id="emptyClearSearch" type="button" class="hk-btn hk-btn-secondary hk-btn-sm hidden" data-i18n="products.clearSearch"></button>
          <button type="button" data-reset class="hk-btn hk-btn-primary hk-btn-sm" data-i18n="products.resetAll"></button>
        </div>
      </div>
    </section>
  </div>
</main>

<%@ include file="/WEB-INF/partials/footer.jsp" %>
</body>
</html>
