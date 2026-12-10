<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%--
  Shopping cart (GET /cart, CartController.cart)

  Model:
    buyer        – the signed-in User (role BUYER)
    groups       – List<CartSellerGroup>: one per seller, each with seller, lines (CartLine) and subtotal
    cartTotal    – BigDecimal, sum of the sellers' subtotals (lines with a problem are not counted)
    hasProblems  – true when a line is out of stock / hidden / over the stock: checkout is blocked
    categories   – for the footer

  Every price on this page was calculated on the server from PRODUCT.price.
  Forms: POST /cart/update (productId, quantity) and POST /cart/remove (productId).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="سلة المشتريات | حاكورة" />
<c:set var="cardCls" value="rounded-2xl border border-brand-100 bg-white" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
</head>
<body class="min-h-screen bg-white font-sans text-brand-900 antialiased">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main class="mx-auto flex max-w-7xl flex-col gap-6 px-5 pb-16 pt-6 lg:px-10 lg:pt-10">
<%@ include file="/WEB-INF/partials/flash.jsp" %>

  <header>
    <h1 class="heading text-3xl font-bold leading-tight text-brand-700">سلة المشتريات</h1>
    <p class="mt-1.5 text-brand-600/80">المنتجات مجمّعة حسب البائع. عند إتمام الشراء يصبح لكل بائع طلب مستقل.</p>
  </header>

  <c:choose>
    <%-- ===================== EMPTY CART ===================== --%>
    <c:when test="${empty groups}">
      <div class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-brand-200 bg-brand-50/60 px-6 py-14 text-center">
        <span class="grid h-16 w-16 place-items-center rounded-full bg-brand-100 text-brand-700">
          <svg class="h-8 w-8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/>
          </svg>
        </span>
        <h2 class="text-xl font-bold text-brand-700">سلتك فارغة</h2>
        <p class="max-w-md text-brand-600/80">تصفّح منتجات المزارعين والأسر المنتجة وأضف ما يعجبك إلى السلة.</p>
        <a href="${ctx}/products" class="grid h-11 place-items-center rounded-xl bg-brand-700 px-5 text-sm font-semibold text-white transition hover:bg-brand-800">تصفح المنتجات</a>
      </div>
    </c:when>

    <%-- ===================== CART WITH ITEMS ===================== --%>
    <c:otherwise>
      <div class="grid items-start gap-6 lg:grid-cols-[minmax(0,1fr)_340px]">

        <!-- One box per seller -->
        <div class="flex flex-col gap-5">
          <c:forEach var="group" items="${groups}">
            <c:set var="seller" value="${group.seller}" />
            <section class="${cardCls} overflow-hidden" aria-label="منتجات <c:out value='${seller.businessName}'/>">

              <!-- Seller header -->
              <header class="flex flex-wrap items-center gap-x-4 gap-y-2 border-b border-brand-100 bg-brand-50 px-4 py-3 sm:px-5">
                <span class="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-brand-700 text-white" aria-hidden="true">
                  <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 9 5.5 4h13L20 9M5 9v11h14V9M10 20v-5h4v5"/></svg>
                </span>
                <div class="flex min-w-0 flex-1 flex-col">
                  <h2 class="truncate text-lg font-bold"><c:out value="${seller.businessName}" /></h2>
                  <c:if test="${not empty seller.city}"><span class="text-sm text-brand-600/80"><c:out value="${seller.city}" /></span></c:if>
                </div>
                <ul class="flex flex-wrap gap-2 text-xs font-semibold">
                  <c:if test="${seller.offersDelivery}"><li class="rounded-full bg-white px-3 py-1 text-brand-700 ring-1 ring-brand-200">توصيل</li></c:if>
                  <c:if test="${seller.offersPickup}"><li class="rounded-full bg-white px-3 py-1 text-brand-700 ring-1 ring-brand-200">استلام من البائع</li></c:if>
                </ul>
              </header>

              <!-- Lines -->
              <ul class="divide-y divide-brand-100">
                <c:forEach var="line" items="${group.lines}">
                  <c:set var="p" value="${line.product}" />
                  <%-- The quantity can be changed while the product is still on sale and in stock. --%>
                  <c:set var="canChange" value="${p.availability and line.maxQuantity gt 0}" />
                  <li class="flex flex-wrap items-center gap-4 p-4 sm:flex-nowrap sm:px-5 ${line.ok ? '' : 'bg-red-50/50'}">

                    <!-- Image -->
                    <a href="${ctx}/products/${p.id}" class="grid h-20 w-20 shrink-0 place-items-center overflow-hidden rounded-xl bg-brand-50 text-brand-200" tabindex="-1" aria-hidden="true">
                      <c:choose>
                        <c:when test="${not empty p.imageUrl}">
                          <img src="<c:out value='${p.imageUrl}'/>" alt="" onerror="this.onerror=null;this.src='${ctx}/img/product-placeholder.svg'" class="h-full w-full object-cover">
                        </c:when>
                        <c:otherwise>
                          <svg class="h-9 w-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/></svg>
                        </c:otherwise>
                      </c:choose>
                    </a>

                    <!-- Name, unit price, problem -->
                    <div class="flex min-w-0 flex-1 flex-col gap-1">
                      <a href="${ctx}/products/${p.id}" class="truncate text-base font-bold hover:text-brand-700 hover:underline"><c:out value="${p.name}" /></a>
                      <span class="text-sm text-brand-600/80">
                        <fmt:formatNumber value="${p.price}" minFractionDigits="0" maxFractionDigits="2" /> ₪
                        <c:if test="${not empty p.unit}"> / <c:out value="${p.unit}" /></c:if>
                      </span>
                      <c:if test="${not line.ok}">
                        <span class="flex items-center gap-1.5 text-sm font-semibold text-red-700" role="status">
                          <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/></svg>
                          <c:out value="${line.problem}" />
                        </span>
                      </c:if>
                    </div>

                    <!-- Quantity -->
                    <c:if test="${canChange}">
                      <form action="${ctx}/cart/update" method="post" class="flex items-center gap-2">
                        <input type="hidden" name="productId" value="${p.id}">
                        <label for="qty-${p.id}" class="sr-only">الكمية</label>
                        <input id="qty-${p.id}" name="quantity" type="number" inputmode="numeric" min="1" max="${line.maxQuantity}" value="${line.quantity}" dir="ltr" required
                               class="h-11 w-20 rounded-xl border border-brand-200 bg-brand-50 text-center text-base font-semibold focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-4 focus:ring-brand-200">
                        <button type="submit" class="h-11 rounded-xl border border-brand-700 bg-white px-3 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">تحديث</button>
                      </form>
                    </c:if>
                    <c:if test="${not canChange}">
                      <span class="text-sm text-brand-600/80" dir="ltr">× ${line.quantity}</span>
                    </c:if>

                    <!-- Line subtotal -->
                    <span class="min-w-24 text-start text-base font-bold sm:text-end ${line.ok ? '' : 'text-brand-600/60 line-through'}">
                      <fmt:formatNumber value="${line.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪
                    </span>

                    <!-- Remove -->
                    <form action="${ctx}/cart/remove" method="post">
                      <input type="hidden" name="productId" value="${p.id}">
                      <button type="submit" aria-label="حذف <c:out value='${p.name}'/> من السلة"
                              class="grid h-11 w-11 place-items-center rounded-xl text-red-700 transition hover:bg-red-50">
                        <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/></svg>
                      </button>
                    </form>
                  </li>
                </c:forEach>
              </ul>

              <!-- Seller subtotal -->
              <footer class="flex items-center justify-between gap-3 border-t border-brand-100 px-4 py-3 sm:px-5">
                <span class="text-sm font-semibold text-brand-600/80">مجموع طلب هذا البائع</span>
                <span class="text-lg font-bold text-brand-700"><fmt:formatNumber value="${group.subtotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</span>
              </footer>
            </section>
          </c:forEach>
        </div>

        <!-- Summary -->
        <aside class="${cardCls} flex flex-col gap-4 p-5 lg:sticky lg:top-24" aria-labelledby="summaryTitle">
          <h2 id="summaryTitle" class="text-lg font-bold">ملخص السلة</h2>
          <dl class="flex flex-col gap-2 text-[15px]">
            <div class="flex justify-between gap-3">
              <dt class="text-brand-600/80">عدد البائعين (عدد الطلبات)</dt>
              <dd class="font-semibold">${groups.size()}</dd>
            </div>
            <div class="flex justify-between gap-3 border-t border-brand-100 pt-3 text-lg">
              <dt class="font-bold">المجموع الكلي</dt>
              <dd class="font-bold text-brand-700"><fmt:formatNumber value="${cartTotal}" minFractionDigits="0" maxFractionDigits="2" /> ₪</dd>
            </div>
          </dl>
          <p class="text-sm text-brand-600/80">الدفع نقداً عند التوصيل أو عند الاستلام من البائع.</p>

          <c:choose>
            <c:when test="${hasProblems}">
              <p class="rounded-xl bg-amber-50 px-3 py-2.5 text-sm font-semibold text-amber-900" role="status">
                بعض المنتجات تحتاج إلى تعديل (المعلّمة باللون الأحمر). عدّل الكمية أو احذفها لتتمكن من متابعة الشراء.
              </p>
              <button type="button" disabled class="h-12 cursor-not-allowed rounded-xl bg-brand-100 text-base font-semibold text-brand-600">متابعة الشراء</button>
            </c:when>
            <c:otherwise>
              <a href="${ctx}/checkout" class="grid h-12 place-items-center rounded-xl bg-brand-700 text-base font-semibold text-white transition hover:bg-brand-800">متابعة الشراء</a>
            </c:otherwise>
          </c:choose>
          <a href="${ctx}/products" class="grid h-11 place-items-center rounded-xl border border-brand-700 text-sm font-semibold text-brand-700 transition hover:bg-brand-50">متابعة التسوق</a>
        </aside>
      </div>
    </c:otherwise>
  </c:choose>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
