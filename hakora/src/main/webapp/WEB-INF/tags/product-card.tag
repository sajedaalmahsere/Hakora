<%@ tag pageEncoding="UTF-8" body-content="empty" description="Product card used in product grids" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Usage:  <hk:product-card product="${p}" />

  Reads these fields of com.axsos.hakora.model.Product:
    id, name, description, price, unit, quantity, imageUrl, availability,
    category.id, seller.businessName, seller.sellerType (FARMER | HOME_PRODUCER),
    seller.city                       (the seller's city, from SellerProfile)

  Stock badge:  out  = availability false OR quantity <= 0
                low  = quantity <= 5
                ok   = otherwise

  The data-* attributes are used by products.js for filtering / sorting / searching.
  The description is not shown on the card (it is on the details page), but it stays
  in the markup so the search on the products page still finds words from it.

  Image: when there is no photo, or it fails to load, the sand frame shows the product name.
--%>
<%@ attribute name="product" required="true" type="java.lang.Object" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="p" value="${product}" />
<c:set var="city" value="${p.seller.city}" />
<c:set var="stock" value="${(not p.availability or (p.quantity != null and p.quantity le 0)) ? 'out' : (p.quantity != null and p.quantity le 5) ? 'low' : 'ok'}" />
<c:set var="detailsUrl" value="${ctx}/products/${p.id}" />

<article data-product
         data-id="${p.id}" data-category="${p.category.id}" data-price="${p.price}"
         data-city="<c:out value='${city}'/>" data-stock="${stock}"
         class="hk-product-card">

  <!-- Image -->
  <a href="${detailsUrl}" class="hk-frame block" tabindex="-1" aria-hidden="true">
    <span class="hk-frame-fallback"><c:out value="${p.name}" /></span>
    <c:if test="${not empty p.imageUrl}">
      <img src="<c:out value='${p.imageUrl}'/>" alt="" onerror="this.remove()" loading="lazy">
    </c:if>
    <span class="hk-badge absolute start-2.5 top-2.5 ${stock == 'out' ? 'bg-red-100 text-red-800' : stock == 'low' ? 'bg-amber-100 text-amber-900' : 'bg-pale text-green-ink'}"
          data-i18n="products.stock.${stock}"></span>
  </a>

  <!-- Body -->
  <div class="flex flex-1 flex-col pt-3.5">
    <h3 class="text-[17px] font-bold leading-snug">
      <a href="${detailsUrl}" class="transition-colors hover:text-green" data-name><c:out value="${p.name}" /></a>
    </h3>
    <p class="hidden" data-desc><c:out value="${p.description}" /></p>
    <p class="mt-0.5 truncate text-[13px] leading-6 text-ink-2" data-seller><c:out value="${p.seller.businessName}" /><c:if test="${not empty city}"> · <c:out value="${city}" /></c:if></p>

    <hr class="hk-hairline my-3">

    <!-- Price | details -->
    <div class="mt-auto flex flex-wrap items-baseline justify-between gap-x-3 gap-y-1">
      <p class="whitespace-nowrap">
        <span class="hk-price"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
        <c:if test="${not empty p.unit}"><span class="hk-price-unit">/ <c:out value="${p.unit}" /></span></c:if>
      </p>
      <a href="${detailsUrl}" class="hk-link hk-link-arrow text-[14px]" data-i18n="products.details"></a>
    </div>

    <!-- Add to cart -->
    <form action="${ctx}/cart/add" method="post" class="mt-3">
      <input type="hidden" name="productId" value="${p.id}">
      <input type="hidden" name="quantity" value="1">
      <button type="submit" ${stock == 'out' ? 'disabled' : ''} class="hk-btn hk-btn-primary hk-btn-sm w-full">
        <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/>
        </svg>
        <span data-i18n="${stock == 'out' ? 'products.unavailable' : 'products.add'}"></span>
      </button>
    </form>
  </div>
</article>
