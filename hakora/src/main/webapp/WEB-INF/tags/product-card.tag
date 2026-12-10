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

  The data-* attributes are used by products.js for filtering / sorting.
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
         class="group flex flex-col overflow-hidden rounded-2xl border border-brand-100 bg-white transition duration-200 hover:-translate-y-0.5 hover:border-brand-500/60 hover:shadow-card">

  <!-- Image -->
  <a href="${detailsUrl}" class="relative block aspect-[4/3] overflow-hidden bg-brand-50" tabindex="-1" aria-hidden="true">
    <c:choose>
      <c:when test="${not empty p.imageUrl}">
        <img src="<c:out value='${p.imageUrl}'/>" alt="" onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'" loading="lazy"
             class="h-full w-full object-cover transition duration-300 group-hover:scale-105">
      </c:when>
      <c:otherwise>
        <span class="grid h-full w-full place-items-center text-brand-200">
          <svg class="h-16 w-16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/>
          </svg>
        </span>
      </c:otherwise>
    </c:choose>

    <span class="absolute start-2.5 top-2.5 rounded-md px-2.5 text-xs font-semibold leading-5
                 ${stock == 'out' ? 'bg-red-100 text-red-800' : stock == 'low' ? 'bg-amber-100 text-amber-900' : 'bg-brand-200 text-brand-900'}"
          data-i18n="products.stock.${stock}"></span>
  </a>

  <!-- Body -->
  <div class="flex flex-1 flex-col gap-1.5 p-3 sm:p-4">
    <h3 class="text-[15px] font-bold leading-snug sm:text-[17px]">
      <a href="${detailsUrl}" class="hover:text-brand-700" data-name><c:out value="${p.name}" /></a>
    </h3>
    <p class="line-clamp-2 text-[13px] leading-relaxed text-brand-600/80" data-desc><c:out value="${p.description}" /></p>

    <p class="flex items-center gap-1 text-[13px] font-medium text-brand-700">
      <svg class="h-3.5 w-3.5 shrink-0 text-brand-500" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <c:choose>
          <c:when test="${p.seller.sellerType == 'HOME_PRODUCER'}"><path d="M3 11 12 4l9 7M5 10v10h14V10"/><path d="M10 20v-5h4v5"/></c:when>
          <c:otherwise><path d="M12 21v-8M12 13c0-4 3-7 7-7 0 4-3 7-7 7zM12 15c0-3-2.5-5.5-6-5.5 0 3.5 2.5 5.5 6 5.5z"/><path d="M5 21h14"/></c:otherwise>
        </c:choose>
      </svg>
      <span class="truncate" data-seller><c:out value="${p.seller.businessName}" /><c:if test="${not empty city}"> · <c:out value="${city}" /></c:if></span>
    </p>

    <p class="mb-2 mt-1 flex items-baseline gap-1.5 whitespace-nowrap">
      <span class="text-xl font-bold"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
      <c:if test="${not empty p.unit}"><span class="text-[13px] text-brand-600/80">/ <c:out value="${p.unit}" /></span></c:if>
    </p>
    <%-- Approximate price in JOD and USD: display only, the real price is ₪. Hidden when the rates are unknown. --%>
    <c:if test="${not empty jodRate and not empty usdRate}">
      <p class="-mt-1.5 mb-2 text-[13px] text-brand-600/80"><span dir="ltr">≈ <fmt:formatNumber value="${p.price * jodRate}" minFractionDigits="2" maxFractionDigits="2" /> JOD · ≈ <fmt:formatNumber value="${p.price * usdRate}" minFractionDigits="2" maxFractionDigits="2" /> $</span></p>
    </c:if>

    <!-- Actions -->
    <div class="mt-auto grid gap-2 sm:grid-cols-2">
      <a href="${detailsUrl}"
         class="grid h-11 place-items-center rounded-xl border border-brand-700 text-sm font-semibold text-brand-700 transition hover:bg-brand-50"
         data-i18n="products.details"></a>

      <form action="${ctx}/cart/add" method="post">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
        <input type="hidden" name="productId" value="${p.id}">
        <input type="hidden" name="quantity" value="1">
        <button type="submit" ${stock == 'out' ? 'disabled' : ''}
                class="flex h-11 w-full items-center justify-center gap-1.5 rounded-xl bg-brand-700 text-sm font-semibold text-white transition hover:bg-brand-800 disabled:cursor-not-allowed disabled:bg-brand-100 disabled:text-brand-600">
          <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/>
          </svg>
          <span data-i18n="${stock == 'out' ? 'products.unavailable' : 'products.add'}"></span>
        </button>
      </form>
    </div>
  </div>
</article>
