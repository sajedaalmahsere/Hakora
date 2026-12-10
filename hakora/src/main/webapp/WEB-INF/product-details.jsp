<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Hakora – Product details (GET /products/{id}, ProductController.productDetails)

  Shared pieces:  WEB-INF/partials/site-head.jsp, header.jsp, footer.jsp, flash.jsp
                  css/hakoura.css (hk-* classes)
                  WEB-INF/tags/product-card.tag    (related products)
  Page script:    /js/product-details.js           (page text, quantity box, live total, stock text, date format)

  What the controller needs to provide:
    product          – Product       (must be listed: available, with a name and a price)
    relatedProducts  – List<Product> up to 4 other products (same category first)
    categories       – List<Category> for the footer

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
<c:set var="maxQty" value="${p.quantity != null ? p.quantity : 99}" />
<c:set var="cardCls" value="hk-panel" />
<c:set var="rowCls" value="flex flex-wrap gap-x-4 gap-y-1 border-t border-line py-3.5" />
<c:set var="dtCls" value="w-40 shrink-0 font-bold" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/product-details.js" defer></script>
</head>

<body class="min-h-screen bg-sand font-sans text-ink antialiased" data-product-name="<c:out value='${p.name}'/>">
<%@ include file="/WEB-INF/partials/header.jsp" %>

<main class="hk-container flex flex-col gap-10 pb-[clamp(64px,9vw,112px)] pt-6 lg:gap-16 lg:pt-8">
<%-- Error from POST /cart/add (e.g. not enough stock) after the redirect back to this page --%>
<%@ include file="/WEB-INF/partials/flash.jsp" %>

  <!-- ===================== BREADCRUMB ===================== -->
  <nav class="text-sm text-ink-2" data-i18n-aria="pd.breadcrumb" aria-label="Breadcrumb">
    <a href="${ctx}/" class="hover:text-green hover:underline" data-i18n="nav.home"></a>
    <span aria-hidden="true" class="mx-1">/</span>
    <a href="${ctx}/products" class="hover:text-green hover:underline" data-i18n="nav.products"></a>
    <span aria-hidden="true" class="mx-1">/</span>
    <a href="${ctx}/products?category=${p.category.id}" class="hover:text-green hover:underline"><c:out value="${p.category.name}" /></a>
    <span aria-hidden="true" class="mx-1">/</span>
    <span aria-current="page" class="font-medium text-ink"><c:out value="${p.name}" /></span>
  </nav>

  <!-- ===================== PRODUCT: PHOTO + INFO ===================== -->
  <section class="grid items-start gap-8 lg:grid-cols-2 lg:gap-14" aria-labelledby="productName">

    <!-- Photo -->
    <%-- Sand frame with the product name; the photo covers it (and is removed if it fails to load) --%>
    <div class="hk-frame aspect-square max-h-[600px] w-full !rounded-[22px]">
      <span class="hk-frame-fallback !text-[30px]"><c:out value="${p.name}" /></span>
      <c:if test="${not empty p.imageUrl}">
        <img src="<c:out value='${p.imageUrl}'/>" alt="<c:out value='${p.name}'/>" onerror="this.remove()">
      </c:if>
      <span class="hk-badge absolute start-4 top-4 ${stock == 'out' ? 'bg-red-100 text-red-800' : stock == 'low' ? 'bg-amber-100 text-amber-900' : 'bg-pale text-green-ink'}"
            data-i18n="products.stock.${stock}"></span>
    </div>

    <!-- Info -->
    <div class="flex min-w-0 flex-col gap-4">
      <a href="${ctx}/products?category=${p.category.id}" class="hk-eyebrow self-start hover:underline"><c:out value="${p.category.name}" /></a>

      <h1 id="productName" class="hk-h3 -mt-2"><c:out value="${p.name}" /></h1>

      <p class="flex items-center gap-1.5 text-[15px] text-ink-2">
        <svg class="h-4 w-4 shrink-0 text-green" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <c:choose>
            <c:when test="${seller.sellerType == 'HOME_PRODUCER'}"><path d="M3 11 12 4l9 7M5 10v10h14V10"/><path d="M10 20v-5h4v5"/></c:when>
            <c:otherwise><path d="M12 21v-8M12 13c0-4 3-7 7-7 0 4-3 7-7 7zM12 15c0-3-2.5-5.5-6-5.5 0 3.5 2.5 5.5 6 5.5z"/><path d="M5 21h14"/></c:otherwise>
          </c:choose>
        </svg>
        <span><c:out value="${seller.businessName}" /><c:if test="${not empty city}"> · <c:out value="${city}" /></c:if></span>
      </p>

      <p class="flex items-baseline gap-2 whitespace-nowrap">
        <span class="hk-price !text-[28px]"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
        <c:if test="${not empty p.unit}"><span class="hk-price-unit !text-[15px]">/ <c:out value="${p.unit}" /></span></c:if>
      </p>

      <%-- Text is filled by product-details.js (it contains the number and the unit) --%>
      <p class="flex items-center gap-2 text-sm font-semibold ${stock == 'out' ? 'text-danger' : stock == 'low' ? 'text-amber' : 'text-green'}">
        <span class="h-2.5 w-2.5 rounded-full ${stock == 'out' ? 'bg-danger' : stock == 'low' ? 'bg-amber' : 'bg-green'}" aria-hidden="true"></span>
        <span id="stockText" data-stock="${stock}" data-left="${p.quantity}" data-unit="<c:out value='${p.unit}'/>"></span>
      </p>

      <p class="whitespace-pre-line leading-loose text-ink-2"><c:out value="${p.description}" /></p>

      <!-- Quantity + add to cart -->
      <form id="buyForm" action="${ctx}/cart/add" method="post"
            data-price="${p.price}" data-max="${maxQty}" data-unit="<c:out value='${p.unit}'/>" data-soldout="${soldOut}"
            class="hk-panel flex flex-col gap-3 p-4 sm:p-5">
        <input type="hidden" name="productId" value="${p.id}">

        <div class="flex flex-wrap items-end gap-3">
          <div class="flex flex-col gap-1.5">
            <label for="quantity" class="text-[15px] font-bold"><span data-i18n="pd.qty"></span><c:if test="${not empty p.unit}"> (<c:out value="${p.unit}" />)</c:if></label>
            <%-- Quantity stepper: two round pill buttons around the number --%>
            <div class="flex h-[50px] items-center gap-1.5 rounded-full border border-line-strong bg-white px-1">
              <button type="button" id="qtyDec" data-i18n-aria="pd.dec" aria-label="Decrease"
                      class="grid h-10 w-10 place-items-center rounded-full text-[22px] font-semibold text-ink transition-colors hover:bg-sand-2 disabled:cursor-not-allowed disabled:text-line-strong disabled:hover:bg-transparent" ${soldOut ? 'disabled' : ''}>−</button>
              <input id="quantity" name="quantity" type="number" inputmode="numeric" min="1" max="${maxQty}" value="1" dir="ltr" ${soldOut ? 'disabled' : ''}
                     class="h-10 w-12 rounded-lg bg-transparent text-center text-[17px] font-bold tabular-nums focus:outline-none focus-visible:outline focus-visible:outline-2 focus-visible:outline-green disabled:text-ink-2">
              <button type="button" id="qtyInc" data-i18n-aria="pd.inc" aria-label="Increase"
                      class="grid h-10 w-10 place-items-center rounded-full text-[22px] font-semibold text-ink transition-colors hover:bg-sand-2 disabled:cursor-not-allowed disabled:text-line-strong disabled:hover:bg-transparent" ${soldOut ? 'disabled' : ''}>+</button>
            </div>
          </div>

          <button type="submit" ${soldOut ? 'disabled' : ''}
                  class="hk-btn hk-btn-primary min-w-48 flex-1">
            <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/></svg>
            <span data-i18n="${soldOut ? 'pd.unavailable' : 'pd.add'}"></span>
          </button>
        </div>

        <p id="totalText" class="text-sm text-ink-2"></p>
        <p id="limitMsg" class="text-[13px] font-semibold text-amber" role="status"></p>
      </form>

      <!-- How the buyer gets the order -->
      <c:if test="${seller.offersDelivery or seller.offersPickup}">
        <ul class="flex flex-wrap gap-x-5 gap-y-2 text-sm text-ink-2">
          <c:if test="${seller.offersDelivery}">
            <li class="flex items-center gap-1.5">
              <svg class="h-[18px] w-[18px] text-green" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 7h11v9H3zM14 10h4l3 3v3h-7M7 19a2 2 0 1 0 0-.01M17 19a2 2 0 1 0 0-.01"/></svg>
              <span data-i18n="pd.delivery"></span>
            </li>
          </c:if>
          <c:if test="${seller.offersPickup}">
            <li class="flex items-center gap-1.5">
              <svg class="h-[18px] w-[18px] text-green" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 9 5.5 4h13L20 9M5 9v11h14V9M10 20v-5h4v5"/></svg>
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
    </div>
  </section>

  <!-- ===================== DETAILS + SELLER ===================== -->
  <section class="grid items-stretch gap-6 lg:grid-cols-[minmax(0,2fr)_minmax(0,1fr)]">

    <div class="${cardCls} p-6 sm:p-8">
      <h2 class="mb-2 font-display text-[28px] font-bold" data-i18n="pd.detailsTitle"></h2>
      <dl class="flex flex-col">
        <div class="${rowCls} first:border-t-0">
          <dt class="${dtCls}" data-i18n="pd.category"></dt>
          <dd class="min-w-0 flex-1 text-ink-2"><a href="${ctx}/products?category=${p.category.id}" class="hover:text-green hover:underline"><c:out value="${p.category.name}" /></a></dd>
        </div>
        <div class="${rowCls}">
          <dt class="${dtCls}" data-i18n="pd.origin"></dt>
          <dd class="min-w-0 flex-1 text-ink-2"><c:if test="${not empty city}"><c:out value="${city}" /> · </c:if><c:out value="${seller.businessName}" /></dd>
        </div>
        <c:if test="${not empty p.unit}">
          <div class="${rowCls}">
            <dt class="${dtCls}" data-i18n="pd.unit"></dt>
            <dd class="min-w-0 flex-1 text-ink-2"><c:out value="${p.unit}" /></dd>
          </div>
        </c:if>
        <c:if test="${p.productionDate != null}">
          <div class="${rowCls}">
            <dt class="${dtCls}" data-i18n="pd.madeOn"></dt>
            <%-- product-details.js writes the date in the page language; the ISO date is the fallback --%>
            <dd class="min-w-0 flex-1 text-ink-2"><time datetime="${p.productionDate}" data-date dir="auto">${p.productionDate}</time></dd>
          </div>
        </c:if>
      </dl>
    </div>

    <aside class="${cardCls} flex flex-col overflow-hidden" aria-labelledby="sellerName">
      <div class="grid h-28 place-items-center bg-sand-2 text-green" aria-hidden="true">
        <svg class="h-14 w-14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round">
          <c:choose>
            <c:when test="${seller.sellerType == 'HOME_PRODUCER'}"><path d="M3 11 12 4l9 7M5 10v10h14V10"/><path d="M10 20v-5h4v5"/></c:when>
            <c:otherwise><path d="M12 21v-8M12 13c0-4 3-7 7-7 0 4-3 7-7 7zM12 15c0-3-2.5-5.5-6-5.5 0 3.5 2.5 5.5 6 5.5z"/><path d="M5 21h14"/></c:otherwise>
          </c:choose>
        </svg>
      </div>
      <div class="flex flex-1 flex-col gap-2 p-6">
        <span class="hk-eyebrow" data-i18n="pd.sellerTitle"></span>
        <h2 id="sellerName" class="font-display text-[26px] font-bold leading-snug"><c:out value="${seller.businessName}" /></h2>
        <div class="flex flex-wrap gap-2">
          <span class="hk-badge bg-pale text-green-ink" data-i18n="${seller.sellerType == 'HOME_PRODUCER' ? 'pd.type.home' : 'pd.type.farm'}"></span>
          <c:if test="${not empty city}"><span class="hk-badge bg-sand-2 text-ink-2"><c:out value="${city}" /></span></c:if>
        </div>
        <c:if test="${not empty seller.description}">
          <p class="mb-3 mt-1 text-[15px] leading-relaxed text-ink-2"><c:out value="${seller.description}" /></p>
        </c:if>
        <%-- The products page search also looks at the seller name, so this lists this seller's products --%>
        <c:url var="sellerUrl" value="/products"><c:param name="q" value="${seller.businessName}" /></c:url>
        <a href="${sellerUrl}" class="hk-btn hk-btn-secondary mt-auto" data-i18n="pd.sellerProducts"></a>
      </div>
    </aside>
  </section>

  <!-- ===================== RELATED ===================== -->
  <c:if test="${not empty relatedProducts}">
    <section class="flex flex-col gap-6" aria-labelledby="relatedTitle">
      <h2 id="relatedTitle" class="hk-h2 text-center" data-i18n="pd.related"></h2>
      <div class="hk-product-grid">
        <c:forEach var="r" items="${relatedProducts}"><hk:product-card product="${r}" /></c:forEach>
      </div>
    </section>
  </c:if>
</main>

<%@ include file="/WEB-INF/partials/footer.jsp" %>
</body>
</html>