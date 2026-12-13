<%@ tag pageEncoding="UTF-8" body-content="empty" description="Product card used in product grids" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Usage:  <hk:product-card product="${p}" />

  Reads these fields of com.axsos.hakora.model.Product:
    id, name, description, price, unit, quantity, imageUrl, availability,
    category.id, seller.businessName, seller.sellerType (FARMER | HOME_PRODUCER),
    seller.city                       (the seller's city, from SellerProfile)

  Stock badge (in words):  out  = availability false OR quantity <= 0   -> «نفد»
                           low  = quantity <= 5                         -> «باقي 3 فقط»
                           ok   = otherwise                             -> «متوفر»

  The data-* attributes (data-product, data-id, data-category, data-price, data-city, data-stock,
  data-name, data-desc, data-seller) are used by products.js for filtering / sorting / search: keep them.
  data-price-ils is used by currency.js.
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
         class="group flex flex-col gap-3 rounded-[22px] bg-white p-3 shadow-card transition duration-200 hover:-translate-y-0.5">

  <!-- Image (1:1) + stock badge -->
  <a href="${detailsUrl}" class="relative block aspect-square overflow-hidden rounded-2xl bg-hk-soft" tabindex="-1" aria-hidden="true">
    <c:choose>
      <c:when test="${not empty p.imageUrl}">
        <img src="<c:out value='${p.imageUrl}'/>" alt="" onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'" loading="lazy"
             class="h-full w-full object-cover transition duration-300 group-hover:scale-105">
      </c:when>
      <c:otherwise>
        <span class="grid h-full w-full place-items-center text-hk-mint">
          <svg class="h-16 w-16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/>
          </svg>
        </span>
      </c:otherwise>
    </c:choose>

    <span class="hk-chip absolute start-2.5 top-2.5 !min-h-[26px] !px-2.5 !text-xs
                 ${stock == 'out' ? 'bg-hk-pink text-hk-danger' : stock == 'low' ? 'bg-hk-honey text-hk-ink' : 'bg-white text-hk-green'}">
      <c:choose>
        <c:when test="${stock == 'low'}"><span data-i18n="stock.leftPre"></span> <bdi>${p.quantity}</bdi> <span data-i18n="stock.leftPost"></span></c:when>
        <c:otherwise><span data-i18n="stock.${stock}"></span></c:otherwise>
      </c:choose>
    </span>
  </a>

  <!-- Body -->
  <div class="flex flex-1 flex-col gap-1 px-1">
    <h3 class="text-[17px] font-semibold leading-snug text-hk-ink">
      <a href="${detailsUrl}" class="hover:text-hk-green" data-name><c:out value="${p.name}" /></a>
    </h3>

    <p class="flex items-center gap-1 text-[13px] text-hk-muted">
      <svg class="h-3.5 w-3.5 shrink-0 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <c:choose>
          <c:when test="${p.seller.sellerType == 'HOME_PRODUCER'}"><path d="M3 11 12 4l9 7M5 10v10h14V10"/><path d="M10 20v-5h4v5"/></c:when>
          <c:otherwise><path d="M12 21v-8M12 13c0-4 3-7 7-7 0 4-3 7-7 7zM12 15c0-3-2.5-5.5-6-5.5 0 3.5 2.5 5.5 6 5.5z"/><path d="M5 21h14"/></c:otherwise>
        </c:choose>
      </svg>
      <span class="truncate" data-seller><c:out value="${p.seller.businessName}" /><c:if test="${not empty city}"> · <c:out value="${city}" /></c:if></span>
    </p>

    <p class="line-clamp-2 text-[13px] leading-relaxed text-hk-muted" data-desc><c:out value="${p.description}" /></p>

    <p class="mb-2 mt-1 flex items-baseline gap-1.5 whitespace-nowrap text-hk-ink">
      <span class="text-xl font-semibold" data-price-ils="${p.price}"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
      <c:if test="${not empty p.unit}"><span class="text-[13px] text-hk-muted">/ <c:out value="${p.unit}" /></span></c:if>
    </p>

    <!-- Actions -->
    <div class="mt-auto grid gap-2 sm:grid-cols-2">
      <a href="${detailsUrl}" class="hk-btn hk-btn-secondary hk-btn-sm !px-3" data-i18n="products.details"></a>

      <%-- The admin account can't buy: a short line instead of «أضف إلى السلة» (buyers and sellers: unchanged) --%>
      <c:choose>
      <c:when test="${pageContext.request.isUserInRole('ADMIN')}">
        <p class="grid min-h-10 place-items-center rounded-full bg-hk-soft px-3 text-center text-xs font-medium text-hk-ink" data-i18n="admin.noBuy">حساب المدير لا يمكنه الشراء</p>
      </c:when>
      <c:otherwise>
      <form action="${ctx}/cart/add" method="post">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
        <input type="hidden" name="productId" value="${p.id}">
        <input type="hidden" name="quantity" value="1">
        <button type="submit" ${stock == 'out' ? 'disabled' : ''}
                class="hk-btn hk-btn-primary hk-btn-sm w-full !gap-1.5 !px-3 disabled:!bg-hk-soft disabled:!text-hk-muted">
          <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M5 8h14l-1 12H6z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>
          </svg>
          <span data-i18n="${stock == 'out' ? 'products.unavailable' : 'products.add'}"></span>
        </button>
      </form>
      </c:otherwise>
      </c:choose>
    </div>
  </div>
</article>
