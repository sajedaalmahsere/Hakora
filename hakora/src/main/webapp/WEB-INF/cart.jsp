<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Cart – step ١ of "Cart & checkout · Desktop" (GET /cart, CartController.cart)

  Model:
    buyer         – the signed-in User (role BUYER)
    groups        – List<CartSellerGroup>: one per seller (seller, lines, subtotal)
    cartTotal     – BigDecimal, sum of the sellers' subtotals
    hasProblems   – true when an item is over the stock / sold out / hidden: checkout button disabled
    pieceCount    – all quantities added together («N قطعة»)
    checkoutStep  – 1 (for the stepper and the summary)
    categories    – for the footer

  Shared pieces: partials/checkout-stepper.jsp, partials/checkout-summary.jsp
  Forms: POST /cart/update (productId, quantity) and POST /cart/remove (productId).
  Every amount on this page was calculated on the server from PRODUCT.price.

  Warm heritage design: sand page, cream panels (hk-panel), hairlines, pill quantity stepper.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="سلة التسوق | حاكورة" />
<c:set var="cardCls" value="hk-panel" />
<c:set var="headingCls" value="hk-h3" />
<%-- Round − / + buttons of the quantity stepper --%>
<c:set var="stepBtnCls" value="grid h-10 w-10 place-items-center rounded-full text-xl font-semibold text-ink transition-colors hover:bg-sand-2 disabled:cursor-not-allowed disabled:text-line-strong disabled:hover:bg-transparent" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-sand font-sans text-ink antialiased">
<%@ include file="/WEB-INF/partials/header.jsp" %>

<main class="hk-container flex flex-col gap-6 pb-[clamp(64px,9vw,112px)] pt-6 lg:gap-8 lg:pt-8">

  <!-- Breadcrumb -->
  <nav class="text-sm text-ink-2" aria-label="مسار التنقل">
    <a href="${ctx}/" class="hover:text-green hover:underline">الرئيسية</a>
    <span aria-hidden="true" class="mx-1">/</span>
    <span aria-current="page" class="font-medium text-ink">سلة التسوق</span>
  </nav>

  <c:choose>
    <%-- ===================== EMPTY CART (no stepper) ===================== --%>
    <c:when test="${empty groups}">
<%@ include file="/WEB-INF/partials/flash.jsp" %>
      <div class="${cardCls} mx-auto flex w-full max-w-xl flex-col items-center gap-4 px-6 py-14 text-center">
        <div class="hk-trio" aria-hidden="true">
          <svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg>
        </div>
        <h1 class="font-display text-[32px] font-bold leading-snug">سلتك فارغة</h1>
        <p class="max-w-md text-ink-2">أضف منتجات طازجة وبيتية من البائعين المحليين، وستظهر هنا.</p>
        <a href="${ctx}/products" class="hk-btn hk-btn-primary mt-2">تصفّح المنتجات</a>
      </div>
    </c:when>

    <%-- ===================== CART (step ١) ===================== --%>
    <c:otherwise>
<%@ include file="/WEB-INF/partials/checkout-stepper.jsp" %>

      <div class="flex flex-col gap-6 lg:flex-row lg:items-start lg:gap-8">

        <!-- ========== Main column ========== -->
        <div class="flex min-w-0 flex-col gap-5 lg:flex-[2] lg:min-w-[560px]">
          <header>
            <h1 class="${headingCls}">سلة التسوق</h1>
            <p class="mt-1 text-ink-2">${pieceCount} قطعة من ${groups.size()} بائعين</p>
          </header>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

          <c:forEach var="group" items="${groups}">
            <c:set var="seller" value="${group.seller}" />
            <section class="${cardCls} overflow-hidden" aria-label="منتجات <c:out value='${seller.businessName}'/>">

              <!-- Seller header: name · type · city · methods -->
              <header class="flex flex-wrap items-center justify-between gap-x-4 gap-y-2 border-b border-line px-4 py-4 sm:px-6">
                <div class="flex min-w-0 flex-col">
                  <h2 class="truncate text-lg font-bold text-ink"><c:out value="${seller.businessName}" /></h2>
                  <span class="text-sm text-ink-2">
                    ${seller.sellerType == 'HOME_PRODUCER' ? 'منتج منزلي' : 'مزارع'}<c:if test="${not empty seller.city}"> · <c:out value="${seller.city}" /></c:if>
                  </span>
                </div>
                <c:if test="${seller.offersDelivery or seller.offersPickup}">
                  <span class="hk-badge bg-sand-2 text-ink">
                    <c:if test="${seller.offersDelivery}">توصيل</c:if><c:if test="${seller.offersDelivery and seller.offersPickup}"> · </c:if><c:if test="${seller.offersPickup}">استلام</c:if>
                  </span>
                </c:if>
              </header>

              <!-- Item rows -->
              <ul class="divide-y divide-line">
                <c:forEach var="line" items="${group.lines}">
                  <c:set var="p" value="${line.product}" />
                  <c:set var="q" value="${line.quantity}" />
                  <c:set var="soldOut" value="${not p.availability or (p.quantity != null and p.quantity le 0)}" />
                  <c:set var="canChange" value="${not soldOut}" />
                  <li class="flex flex-col gap-3 px-4 py-4 sm:px-6">
                    <div class="flex flex-wrap items-center gap-x-4 gap-y-3 sm:flex-nowrap">

                      <!-- Image (links to the product) -->
                      <a href="${ctx}/products/${p.id}" class="hk-frame grid h-20 w-20 shrink-0 place-items-center text-ink-2/40" tabindex="-1" aria-hidden="true">
                        <c:choose>
                          <c:when test="${not empty p.imageUrl}">
                            <img src="<c:out value='${p.imageUrl}'/>" alt="" onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'" class="h-full w-full object-cover">
                          </c:when>
                          <c:otherwise>
                            <svg class="h-9 w-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/></svg>
                          </c:otherwise>
                        </c:choose>
                      </a>

                      <!-- Name, price / unit, stock text -->
                      <div class="flex min-w-[9rem] flex-1 flex-col gap-0.5 sm:min-w-0">
                        <a href="${ctx}/products/${p.id}" class="truncate text-base font-bold text-ink hover:text-green hover:underline"><c:out value="${p.name}" /></a>
                        <span class="text-sm text-ink-2"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty p.unit}"> / <c:out value="${p.unit}" /></c:if></span>
                        <c:choose>
                          <c:when test="${soldOut}"><span class="text-[13px] font-bold text-danger">غير متوفر</span></c:when>
                          <c:when test="${p.quantity != null and p.quantity le 5}"><span class="text-[13px] font-bold text-amber">متبقٍ ${p.quantity} فقط</span></c:when>
                          <c:otherwise><span class="text-[13px] font-bold text-green">متوفر</span></c:otherwise>
                        </c:choose>
                      </div>

                      <!-- Quantity control: − [number] +
                           Three small forms, so it also works without JavaScript.
                           Typing a number sends the form when the field changes (or with Enter). -->
                      <div class="flex h-12 items-center gap-0.5 rounded-full border border-line-strong px-1 ${canChange ? 'bg-white' : 'bg-sand-2'}">
                        <form action="${ctx}/cart/update" method="post" class="flex">
                          <input type="hidden" name="productId" value="${p.id}">
                          <input type="hidden" name="quantity" value="${q - 1}">
                          <button type="submit" aria-label="إنقاص الكمية" ${canChange and q gt 1 ? '' : 'disabled'}
                                  class="${stepBtnCls}">−</button>
                        </form>
                        <form action="${ctx}/cart/update" method="post" class="flex">
                          <input type="hidden" name="productId" value="${p.id}">
                          <label for="qty-${p.id}" class="sr-only">الكمية</label>
                          <input id="qty-${p.id}" name="quantity" type="number" inputmode="numeric" min="1" max="${line.maxQuantity}" value="${q}" dir="ltr" required
                                 onchange="this.form.submit()" ${canChange ? '' : 'disabled'}
                                 class="h-10 w-12 rounded-lg bg-transparent text-center text-[17px] font-bold tabular-nums focus:outline-none focus-visible:outline focus-visible:outline-2 focus-visible:outline-green disabled:text-ink-2">
                          <button type="submit" class="sr-only">تحديث الكمية</button>
                        </form>
                        <form action="${ctx}/cart/update" method="post" class="flex">
                          <input type="hidden" name="productId" value="${p.id}">
                          <input type="hidden" name="quantity" value="${q + 1}">
                          <button type="submit" aria-label="زيادة الكمية" ${canChange and q lt line.maxQuantity ? '' : 'disabled'}
                                  class="${stepBtnCls}">+</button>
                        </form>
                      </div>

                      <!-- Line subtotal -->
                      <span class="min-w-20 text-[17px] font-bold tabular-nums text-ink sm:text-end">
                        <fmt:formatNumber value="${line.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪
                      </span>

                      <!-- Remove -->
                      <form action="${ctx}/cart/remove" method="post">
                        <input type="hidden" name="productId" value="${p.id}">
                        <button type="submit" aria-label="حذف <c:out value='${p.name}'/> من السلة"
                                class="grid h-11 w-11 place-items-center rounded-full text-danger transition-colors hover:bg-danger/10">
                          <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/></svg>
                        </button>
                      </form>
                    </div>

                    <!-- Warning: quantity over the stock, or product unavailable (amber on a light amber tint) -->
                    <c:if test="${not line.ok}">
                      <p class="flex items-center gap-2 rounded-xl border border-amber/25 bg-amber/10 px-3 py-2 text-sm font-semibold text-amber" role="status">
                        <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
                        <c:out value="${line.problem}" />
                      </p>
                    </c:if>
                  </li>
                </c:forEach>
              </ul>

              <!-- Card footer -->
              <footer class="flex items-center justify-between gap-3 border-t border-line px-4 py-4 sm:px-6">
                <span class="text-sm font-semibold text-ink-2">مجموع هذا البائع</span>
                <span class="text-lg font-bold tabular-nums text-green"><fmt:formatNumber value="${group.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
              </footer>
            </section>
          </c:forEach>

          <a href="${ctx}/products" class="hk-link self-start text-sm">متابعة التسوق</a>
        </div>

        <!-- ========== Summary sidebar ========== -->
        <div class="lg:flex-1 lg:min-w-[300px]">
<%@ include file="/WEB-INF/partials/checkout-summary.jsp" %>
        </div>
      </div>
    </c:otherwise>
  </c:choose>
</main>

<%@ include file="/WEB-INF/partials/footer.jsp" %>
</body>
</html>
