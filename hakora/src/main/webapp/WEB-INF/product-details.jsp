<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Hakora – Product details (GET /products/{id}, ProductController.productDetails)

  Shared pieces:  WEB-INF/partials/site-*.jsp     (head, navbar, footer)
                  WEB-INF/tags/product-card.tag    (related products)
  Page script:    /js/product-details.js           (page text, quantity box, live total, stock text, date format)

  What the controller needs to provide:
    product          – Product       (must be listed: available, with a name and a price)
    relatedProducts  – List<Product> up to 4 other products (same category first)
    categories       – List<Category> for the footer
    ownProduct       – true when the signed-in seller is this product's seller (the buy form is disabled;
                       the server refuses it anyway: CartService.addItem / OrderService.placeOrders)

  The "Add to cart" form posts productId + quantity to /cart/add (same as the product card).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="p" value="${product}" />
<c:set var="seller" value="${p.seller}" />
<c:set var="city" value="${seller.city}" />
<c:set var="activeNav" value="products" />
<c:set var="pageTitle"><c:out value="${p.name}" /> | حاكورة</c:set>

<%-- Same stock rule as the product card: out = hidden or quantity 0, low = 5 or less, ok = otherwise --%>
<c:set var="stock" value="${(not p.availability or (p.quantity != null and p.quantity le 0)) ? 'out' : (p.quantity != null and p.quantity le 5) ? 'low' : 'ok'}" />
<c:set var="soldOut" value="${stock == 'out'}" />
<%-- A seller can't buy their own product: the form is shown disabled, like a sold-out product --%>
<%-- The admin account can't buy: its buy form is hidden (it stays in the page because product-details.js also
     fills the stock line and the dates) and a short line is shown instead. Buyers and sellers: unchanged. --%>
<c:set var="adminView" value="${pageContext.request.isUserInRole('ADMIN')}" />
<c:set var="buyBlocked" value="${soldOut or ownProduct or adminView}" />
<c:set var="maxQty" value="${p.quantity != null ? p.quantity : 99}" />
<c:set var="cardCls" value="rounded-[24px] bg-white shadow-card" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
<script src="${ctx}/js/product-ai.js" defer></script>
  <script src="${ctx}/js/product-details.js" defer></script>
</head>

<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased" data-product-name="<c:out value='${p.name}'/>">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-7xl flex-col gap-10 px-5 pb-16 pt-5 lg:gap-16 lg:px-10 lg:pb-24">
<%-- Error from POST /cart/add (e.g. not enough stock) after the redirect back to this page --%>
<%@ include file="/WEB-INF/partials/flash.jsp" %>

  <!-- ===================== BREADCRUMB ===================== -->
  <nav class="text-sm text-hk-muted" data-i18n-aria="pd.breadcrumb" aria-label="Breadcrumb">
    <a href="${ctx}/" class="text-hk-green hover:underline" data-i18n="nav.home"></a>
    <span aria-hidden="true" class="mx-1">/</span>
    <a href="${ctx}/products" class="text-hk-green hover:underline" data-i18n="nav.products"></a>
    <span aria-hidden="true" class="mx-1">/</span>
    <a href="${ctx}/products?category=${p.category.id}" class="text-hk-green hover:underline"><c:out value="${p.category.name}" /></a>
    <span aria-hidden="true" class="mx-1">/</span>
    <span aria-current="page" class="font-medium text-hk-ink"><c:out value="${p.name}" /></span>
  </nav>

  <!-- ===================== PRODUCT: PHOTO + INFO ===================== -->
  <section class="grid items-start gap-8 lg:grid-cols-2 lg:gap-14" aria-labelledby="productName">

    <!-- Photo -->
    <div class="relative aspect-square max-h-[560px] w-full overflow-hidden rounded-[28px] bg-hk-soft shadow-card">
      <c:choose>
        <c:when test="${not empty p.imageUrl}">
          <img src="<c:out value='${p.imageUrl}'/>" alt="<c:out value='${p.name}'/>" class="h-full w-full object-cover">
        </c:when>
        <c:otherwise>
          <span class="grid h-full w-full place-items-center text-hk-mint">
            <svg class="h-40 w-40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/></svg>
          </span>
        </c:otherwise>
      </c:choose>
      <span class="hk-chip absolute start-4 top-4 px-3 font-semibold
                   ${stock == 'out' ? 'bg-hk-pink text-hk-danger' : stock == 'low' ? 'bg-hk-honey text-hk-ink' : 'bg-white text-hk-green'}"
            data-i18n="products.stock.${stock}"></span>
    </div>

    <!-- Info -->
    <div class="flex min-w-0 flex-col gap-4">
      <a href="${ctx}/products?category=${p.category.id}" class="hk-chip self-start bg-hk-pale px-3 font-medium text-hk-ink hover:bg-hk-mint/40"><c:out value="${p.category.name}" /></a>

      <h1 id="productName" class="heading text-[32px] font-semibold leading-tight text-hk-ink lg:text-[44px]"><c:out value="${p.name}" /></h1>

      <p class="flex items-center gap-1.5 text-[15px] text-hk-muted">
        <svg class="h-4 w-4 shrink-0 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <c:choose>
            <c:when test="${seller.sellerType == 'HOME_PRODUCER'}"><path d="M3 11 12 4l9 7M5 10v10h14V10"/><path d="M10 20v-5h4v5"/></c:when>
            <c:otherwise><path d="M12 21v-8M12 13c0-4 3-7 7-7 0 4-3 7-7 7zM12 15c0-3-2.5-5.5-6-5.5 0 3.5 2.5 5.5 6 5.5z"/><path d="M5 21h14"/></c:otherwise>
          </c:choose>
        </svg>
        <span><c:out value="${seller.businessName}" /><c:if test="${not empty city}"> · <c:out value="${city}" /></c:if></span>
      </p>

      <p class="mt-1 flex items-baseline gap-2 whitespace-nowrap">
        <span class="text-[34px] font-semibold text-hk-ink" data-price-ils="${p.price}"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
        <c:if test="${not empty p.unit}"><span class="text-base text-hk-muted">/ <c:out value="${p.unit}" /></span></c:if>
      </p>

      <%-- Text is filled by product-details.js (it contains the number and the unit) --%>
      <p class="flex items-center gap-2 text-sm font-semibold ${stock == 'out' ? 'text-hk-danger' : stock == 'low' ? 'text-hk-amber' : 'text-hk-green'}">
        <span class="h-2.5 w-2.5 rounded-full ${stock == 'out' ? 'bg-hk-danger' : stock == 'low' ? 'bg-hk-honey' : 'bg-hk-green2'}" aria-hidden="true"></span>
        <span id="stockText" data-stock="${stock}" data-left="${p.quantity}" data-unit="<c:out value='${p.unit}'/>"></span>
      </p>

      <p class="whitespace-pre-line text-base leading-loose"><c:out value="${p.description}" /></p>

      <!-- Quantity + add to cart -->
      <form id="buyForm" action="${ctx}/cart/add" method="post"
            data-price="${p.price}" data-max="${maxQty}" data-unit="<c:out value='${p.unit}'/>" data-soldout="${buyBlocked}"
            class="flex flex-col gap-3 rounded-[24px] bg-white p-4 shadow-card sm:p-5 ${adminView ? 'hidden' : ''}">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
        <input type="hidden" name="productId" value="${p.id}">

        <div class="flex flex-wrap items-end gap-3">
          <div class="flex flex-col gap-1.5">
            <label for="quantity" class="text-sm font-semibold text-hk-ink"><span data-i18n="pd.qty"></span><c:if test="${not empty p.unit}"> (<c:out value="${p.unit}" />)</c:if></label>
            <div class="flex h-[52px] items-center overflow-hidden rounded-full border border-hk-strong bg-white">
              <button type="button" id="qtyDec" data-i18n-aria="pd.dec" aria-label="Decrease"
                      class="h-[52px] w-12 text-[22px] font-semibold text-hk-green transition hover:bg-hk-soft disabled:cursor-not-allowed disabled:text-hk-pale" ${buyBlocked ? 'disabled' : ''}>−</button>
              <input id="quantity" name="quantity" type="number" inputmode="numeric" min="1" max="${maxQty}" value="1" dir="ltr" ${buyBlocked ? 'disabled' : ''}
                     class="h-full w-14 border-x border-hk-line bg-white text-center text-[17px] font-semibold focus:outline-none focus-visible:ring-2 focus-visible:ring-hk-green disabled:bg-hk-soft">
              <button type="button" id="qtyInc" data-i18n-aria="pd.inc" aria-label="Increase"
                      class="h-[52px] w-12 text-[22px] font-semibold text-hk-green transition hover:bg-hk-soft disabled:cursor-not-allowed disabled:text-hk-pale" ${buyBlocked ? 'disabled' : ''}>+</button>
            </div>
          </div>

          <button type="submit" ${buyBlocked ? 'disabled' : ''}
                  class="flex min-h-[52px] min-w-48 flex-1 items-center justify-center gap-2 rounded-full bg-hk-green px-6 text-base font-semibold text-white transition hover:bg-hk-ink disabled:cursor-not-allowed disabled:bg-hk-pale disabled:text-hk-green">
            <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/></svg>
            <span data-i18n="${ownProduct ? 'pd.ownProduct' : soldOut ? 'pd.unavailable' : 'pd.add'}"></span>
          </button>
        </div>

         <p id="totalText" class="border-t border-hk-divider pt-3 text-2xl font-semibold text-hk-ink empty:hidden"></p>
        <p id="limitMsg" class="text-[13px] font-semibold text-hk-amber" role="status"></p>
      </form>
      <c:if test="${adminView}">
        <p class="rounded-[24px] bg-hk-soft px-4 py-3.5 text-sm font-medium text-hk-ink" data-i18n="admin.noBuy">حساب المدير لا يمكنه الشراء</p>
      </c:if>
    </div>
  </section>
  <!-- ===================== AI PHOTO CHECK ===================== -->
  <c:if test="${fn:startsWith(p.imageUrl, '/uploads/products/')}">
    <section id="aiCard" data-url="${ctx}/products/${p.id}/ai-review" aria-labelledby="aiTitle"
             class="${cardCls} flex flex-col gap-4 p-5 sm:p-6">
      <div class="flex flex-wrap items-center justify-between gap-3">
        <div class="min-w-0 flex-1 basis-64">
          <h2 id="aiTitle" class="heading text-2xl font-semibold text-hk-ink" data-i18n="pd.ai.title"></h2>
          <p class="mt-1 text-sm text-hk-muted" data-i18n="pd.ai.intro"></p>
        </div>
        <button type="button" id="aiAsk"
                class="min-h-[52px] rounded-full bg-hk-green px-6 font-semibold text-white transition hover:bg-hk-ink disabled:cursor-wait disabled:opacity-60"
                data-i18n="pd.ai.ask"></button>
      </div>
      <p id="aiStatus" class="text-sm font-semibold text-hk-green" role="status" aria-live="polite"></p>
      <%-- data-no-tr: the AI's text is already in the page language, i18n-auto.js must not touch it --%>
      <div id="aiResult" class="hidden flex-col gap-4" data-no-tr></div>
    </section>
  </c:if>
  <!-- ===================== DETAILS + SELLER ===================== -->
  <section class="grid items-stretch gap-6 lg:grid-cols-[minmax(0,2fr)_minmax(0,1fr)]">

    <div class="${cardCls} p-5 sm:p-7">
      <h2 class="heading mb-2 text-2xl font-semibold text-hk-ink" data-i18n="pd.detailsTitle"></h2>
      <dl class="flex flex-col">
        <div class="flex flex-wrap gap-x-4 gap-y-1 border-t border-hk-divider py-3.5 first:border-t-0">
          <dt class="w-32 shrink-0 text-hk-muted sm:w-40" data-i18n="pd.category"></dt>
          <dd class="min-w-0 flex-1 font-semibold"><a href="${ctx}/products?category=${p.category.id}" class="hover:underline"><c:out value="${p.category.name}" /></a></dd>
        </div>
        <div class="flex flex-wrap gap-x-4 gap-y-1 border-t border-hk-divider py-3.5">
          <dt class="w-32 shrink-0 text-hk-muted sm:w-40" data-i18n="pd.origin"></dt>
          <dd class="min-w-0 flex-1 font-semibold"><c:if test="${not empty city}"><c:out value="${city}" /> · </c:if><c:out value="${seller.businessName}" /></dd>
        </div>
        <c:if test="${not empty p.unit}">
          <div class="flex flex-wrap gap-x-4 gap-y-1 border-t border-hk-divider py-3.5">
            <dt class="w-32 shrink-0 text-hk-muted sm:w-40" data-i18n="pd.unit"></dt>
            <dd class="min-w-0 flex-1 font-semibold"><c:out value="${p.unit}" /></dd>
          </div>
        </c:if>
        <c:if test="${p.productionDate != null}">
          <div class="flex flex-wrap gap-x-4 gap-y-1 border-t border-hk-divider py-3.5">
            <dt class="w-32 shrink-0 text-hk-muted sm:w-40" data-i18n="pd.madeOn"></dt>
            <%-- product-details.js writes the date in the page language; the ISO date is the fallback --%>
            <dd class="min-w-0 flex-1 font-semibold"><time datetime="${p.productionDate}" data-date dir="auto">${p.productionDate}</time></dd>
          </div>
        </c:if>
      </dl>
    </div>

    <aside class="${cardCls} flex flex-col gap-3 p-5 sm:p-6" aria-labelledby="sellerName">
      <div class="flex items-center gap-3">
        <span class="grid h-[52px] w-[52px] shrink-0 place-items-center rounded-2xl bg-hk-pale text-hk-green" aria-hidden="true">
          <svg class="h-7 w-7" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
            <c:choose>
              <c:when test="${seller.sellerType == 'HOME_PRODUCER'}"><path d="M3 11 12 4l9 7M5 10v10h14V10"/><path d="M10 20v-5h4v5"/></c:when>
              <c:otherwise><path d="M12 21v-8M12 13c0-4 3-7 7-7 0 4-3 7-7 7zM12 15c0-3-2.5-5.5-6-5.5 0 3.5 2.5 5.5 6 5.5z"/><path d="M5 21h14"/></c:otherwise>
            </c:choose>
          </svg>
        </span>
        <div class="min-w-0">
          <span class="block text-[13px] text-hk-muted" data-i18n="pd.sellerTitle"></span>
          <h2 id="sellerName" class="text-xl font-semibold leading-snug text-hk-ink"><c:out value="${seller.businessName}" /></h2>
        </div>
      </div>

      <div class="flex flex-wrap gap-2">
        <span class="hk-chip bg-hk-pale px-3 font-medium text-hk-ink" data-i18n="${seller.sellerType == 'HOME_PRODUCER' ? 'pd.type.home' : 'pd.type.farm'}"></span>
        <c:if test="${not empty city}"><span class="hk-chip bg-hk-soft px-3 text-hk-ink"><c:out value="${city}" /></span></c:if>
      </div>

      <!-- How the buyer gets the order -->
      <c:if test="${seller.offersDelivery or seller.offersPickup}">
        <ul class="flex flex-wrap gap-2 text-[13px]">
          <c:if test="${seller.offersDelivery}">
            <li class="hk-chip gap-1.5 border border-hk-line bg-white px-3 text-hk-ink">
              <svg class="h-4 w-4 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 7h11v9H3zM14 10h4l3 3v3h-7M7 19a2 2 0 1 0 0-.01M17 19a2 2 0 1 0 0-.01"/></svg>
              <span data-i18n="pd.delivery"></span>
            </li>
          </c:if>
          <c:if test="${seller.offersPickup}">
            <li class="hk-chip gap-1.5 border border-hk-line bg-white px-3 text-hk-ink">
              <svg class="h-4 w-4 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 9 5.5 4h13L20 9M5 9v11h14V9M10 20v-5h4v5"/></svg>
              <span>
                <c:choose>
                  <c:when test="${not empty city}"><span data-i18n="pd.pickupIn"></span> <c:out value="${city}" /></c:when>
                  <c:otherwise><span data-i18n="pd.pickup"></span></c:otherwise>
                </c:choose>
              </span>
            </li>
          </c:if>
        </ul>
      </c:if>

      <c:if test="${not empty seller.description}">
        <p class="mt-1 text-[15px] leading-relaxed"><c:out value="${seller.description}" /></p>
      </c:if>
      <%-- The products page search also looks at the seller name, so this lists this seller's products --%>
      <c:url var="sellerUrl" value="/products"><c:param name="q" value="${seller.businessName}" /></c:url>
      <a href="${sellerUrl}" class="mt-auto flex min-h-[52px] items-center justify-center rounded-full border border-hk-strong font-semibold text-hk-ink transition hover:bg-hk-soft" data-i18n="pd.sellerProducts"></a>
    </aside>
  </section>

  <!-- ===================== RELATED ===================== -->
  <c:if test="${not empty relatedProducts}">
    <section class="flex flex-col gap-6" aria-labelledby="relatedTitle">
      <h2 id="relatedTitle" class="heading text-[26px] font-semibold leading-tight text-hk-ink lg:text-[34px]" data-i18n="pd.related"></h2>
      <div class="grid grid-cols-2 gap-3 sm:gap-5 lg:grid-cols-4">
        <c:forEach var="r" items="${relatedProducts}"><hk:product-card product="${r}" /></c:forEach>
      </div>
    </section>
  </c:if>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
