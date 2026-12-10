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

  Design colours are written as exact values (bg-[#285943] …) so the rest of the site keeps its own palette.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="سلة التسوق | حاكورة" />
<c:set var="cardCls" value="rounded-2xl border border-[#D5E6DC] bg-white" />
<c:set var="headingCls" value="font-['El_Messiri'] font-bold text-[#285943]" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <%-- Headings font of the cart & checkout design --%>
  <link href="https://fonts.googleapis.com/css2?family=El+Messiri:wght@600;700&display=swap" rel="stylesheet">
</head>
<body class="min-h-screen bg-white font-sans text-[#292D27] antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-[1280px] flex-col gap-6 px-5 pb-16 pt-6 md:px-10 lg:px-20 lg:pt-8">

  <!-- Breadcrumb -->
  <nav class="text-sm text-[#5C6157]" aria-label="مسار التنقل">
    <a href="${ctx}/" class="text-[#285943] hover:underline">الرئيسية</a>
    <span aria-hidden="true" class="mx-1">/</span>
    <span aria-current="page" class="font-medium text-[#292D27]">سلة التسوق</span>
  </nav>

  <c:choose>
    <%-- ===================== EMPTY CART (no stepper) ===================== --%>
    <c:when test="${empty groups}">
<%@ include file="/WEB-INF/partials/flash.jsp" %>
      <div class="${cardCls} mx-auto flex w-full max-w-xl flex-col items-center gap-4 px-6 py-14 text-center">
        <span class="grid h-16 w-16 place-items-center rounded-full bg-[#EEF6F1] text-[#285943]">
          <svg class="h-8 w-8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/>
          </svg>
        </span>
        <h1 class="${headingCls} text-2xl">سلتك فارغة</h1>
        <p class="max-w-md text-[#5C6157]">أضف منتجات طازجة وبيتية من البائعين المحليين، وستظهر هنا.</p>
        <a href="${ctx}/products" class="grid h-12 place-items-center rounded-[10px] bg-[#285943] px-6 text-base font-semibold text-white transition hover:bg-[#1E4433]">تصفّح المنتجات</a>
      </div>
    </c:when>

    <%-- ===================== CART (step ١) ===================== --%>
    <c:otherwise>
<%@ include file="/WEB-INF/partials/checkout-stepper.jsp" %>

      <div class="flex flex-col gap-6 md:flex-row md:items-start">

        <!-- ========== Main column ========== -->
        <div class="flex min-w-0 flex-col gap-5 md:flex-[2] lg:min-w-[560px]">
          <header>
            <h1 class="${headingCls} text-3xl leading-tight">سلة التسوق</h1>
            <p class="mt-1.5 text-[#5C6157]">${pieceCount} قطعة من ${groups.size()} بائعين</p>
          </header>

<%@ include file="/WEB-INF/partials/flash.jsp" %>

          <c:forEach var="group" items="${groups}">
            <c:set var="seller" value="${group.seller}" />
            <section class="${cardCls} overflow-hidden" aria-label="منتجات <c:out value='${seller.businessName}'/>">

              <!-- Seller header: name · type · city · methods -->
              <header class="flex flex-wrap items-center justify-between gap-x-4 gap-y-1 border-b border-[#D5E6DC] bg-[#EEF6F1] px-4 py-3 sm:px-5">
                <div class="flex min-w-0 flex-col">
                  <h2 class="truncate text-lg font-bold text-[#292D27]"><c:out value="${seller.businessName}" /></h2>
                  <span class="text-sm text-[#5C6157]">
                    ${seller.sellerType == 'HOME_PRODUCER' ? 'منتج منزلي' : 'مزارع'}<c:if test="${not empty seller.city}"> · <c:out value="${seller.city}" /></c:if>
                  </span>
                </div>
                <c:if test="${seller.offersDelivery or seller.offersPickup}">
                  <span class="text-sm font-semibold text-[#285943]">
                    <c:if test="${seller.offersDelivery}">توصيل</c:if><c:if test="${seller.offersDelivery and seller.offersPickup}"> · </c:if><c:if test="${seller.offersPickup}">استلام</c:if>
                  </span>
                </c:if>
              </header>

              <!-- Item rows -->
              <ul class="divide-y divide-[#D5E6DC]">
                <c:forEach var="line" items="${group.lines}">
                  <c:set var="p" value="${line.product}" />
                  <c:set var="q" value="${line.quantity}" />
                  <c:set var="soldOut" value="${not p.availability or (p.quantity != null and p.quantity le 0)}" />
                  <c:set var="canChange" value="${not soldOut}" />
                  <li class="flex flex-col gap-3 px-4 py-4 sm:px-5">
                    <div class="flex flex-wrap items-center gap-x-4 gap-y-3 sm:flex-nowrap">

                      <!-- Image (links to the product) -->
                      <a href="${ctx}/products/${p.id}" class="grid h-20 w-20 shrink-0 place-items-center overflow-hidden rounded-xl bg-[#EEF6F1] text-[#C8E0D2]" tabindex="-1" aria-hidden="true">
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
                      <div class="flex min-w-0 flex-1 flex-col gap-0.5">
                        <a href="${ctx}/products/${p.id}" class="truncate text-base font-bold text-[#292D27] hover:text-[#285943] hover:underline"><c:out value="${p.name}" /></a>
                        <span class="text-sm text-[#5C6157]"><fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪<c:if test="${not empty p.unit}"> / <c:out value="${p.unit}" /></c:if></span>
                        <c:choose>
                          <c:when test="${soldOut}"><span class="text-[13px] font-semibold text-[#A63A2E]">غير متوفر</span></c:when>
                          <c:when test="${p.quantity != null and p.quantity le 5}"><span class="text-[13px] font-semibold text-[#292D27]">متبقٍ ${p.quantity} فقط</span></c:when>
                          <c:otherwise><span class="text-[13px] font-semibold text-[#285943]">متوفر</span></c:otherwise>
                        </c:choose>
                      </div>

                      <!-- Quantity control: − [number] +
                           Three small forms, so it also works without JavaScript.
                           Typing a number sends the form when the field changes (or with Enter). -->
                      <div class="flex h-11 items-stretch overflow-hidden rounded-[10px] border border-[#D5E6DC] ${canChange ? 'bg-white' : 'bg-[#EEF6F1]'}">
                        <form action="${ctx}/cart/update" method="post" class="flex">
                          <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                          <input type="hidden" name="productId" value="${p.id}">
                          <input type="hidden" name="quantity" value="${q - 1}">
                          <button type="submit" aria-label="إنقاص الكمية" ${canChange and q gt 1 ? '' : 'disabled'}
                                  class="w-11 text-xl font-semibold text-[#285943] transition hover:bg-[#EEF6F1] disabled:cursor-not-allowed disabled:text-[#C8E0D2] disabled:hover:bg-transparent">−</button>
                        </form>
                        <form action="${ctx}/cart/update" method="post" class="flex">
                          <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                          <input type="hidden" name="productId" value="${p.id}">
                          <label for="qty-${p.id}" class="sr-only">الكمية</label>
                          <input id="qty-${p.id}" name="quantity" type="number" inputmode="numeric" min="1" max="${line.maxQuantity}" value="${q}" dir="ltr" required
                                 onchange="this.form.submit()" ${canChange ? '' : 'disabled'}
                                 class="w-14 border-x border-[#D5E6DC] bg-transparent text-center text-base font-semibold focus:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-[#72A98F] disabled:text-[#5C6157]">
                          <button type="submit" class="sr-only">تحديث الكمية</button>
                        </form>
                        <form action="${ctx}/cart/update" method="post" class="flex">
                          <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                          <input type="hidden" name="productId" value="${p.id}">
                          <input type="hidden" name="quantity" value="${q + 1}">
                          <button type="submit" aria-label="زيادة الكمية" ${canChange and q lt line.maxQuantity ? '' : 'disabled'}
                                  class="w-11 text-xl font-semibold text-[#285943] transition hover:bg-[#EEF6F1] disabled:cursor-not-allowed disabled:text-[#C8E0D2] disabled:hover:bg-transparent">+</button>
                        </form>
                      </div>

                      <!-- Line subtotal -->
                      <span class="min-w-20 text-base font-bold text-[#292D27] sm:text-end">
                        <fmt:formatNumber value="${line.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪
                      </span>

                      <!-- Remove -->
                      <form action="${ctx}/cart/remove" method="post">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                        <input type="hidden" name="productId" value="${p.id}">
                        <button type="submit" aria-label="حذف <c:out value='${p.name}'/> من السلة"
                                class="grid h-11 w-11 place-items-center rounded-[10px] text-[#A63A2E] transition hover:bg-[#A63A2E]/10">
                          <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/></svg>
                        </button>
                      </form>
                    </div>

                    <!-- Warning: quantity over the stock, or product unavailable (honey, dark text) -->
                    <c:if test="${not line.ok}">
                      <p class="flex items-center gap-2 rounded-[10px] bg-[#F2C078] px-3 py-2 text-sm font-semibold text-[#292D27]" role="status">
                        <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
                        <c:out value="${line.problem}" />
                      </p>
                    </c:if>
                  </li>
                </c:forEach>
              </ul>

              <!-- Card footer -->
              <footer class="flex items-center justify-between gap-3 border-t border-[#D5E6DC] px-4 py-3 sm:px-5">
                <span class="text-sm font-semibold text-[#5C6157]">مجموع هذا البائع</span>
                <span class="text-lg font-bold text-[#285943]"><fmt:formatNumber value="${group.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
              </footer>
            </section>
          </c:forEach>

          <a href="${ctx}/products" class="self-start text-sm font-semibold text-[#285943] underline-offset-4 hover:underline">متابعة التسوق</a>
        </div>

        <!-- ========== Summary sidebar ========== -->
        <div class="md:flex-1 lg:min-w-[300px]">
<%@ include file="/WEB-INF/partials/checkout-summary.jsp" %>
        </div>
      </div>
    </c:otherwise>
  </c:choose>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
