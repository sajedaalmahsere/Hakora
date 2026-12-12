<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Hakora – Home / Landing page (controller: HomeController, GET /)

  Shared pieces:  WEB-INF/partials/site-*.jsp   (head, navbar, footer)
                  WEB-INF/tags/product-card.tag (<hk:product-card>)
  Page script:    /js/home.js
    (page text only, Arabic + English)

  What the controller needs to provide (GET /):
    categories        – List<Category>  used to link each category tile to /products?category=<id>
                                         (matched by name, e.g. "الخضار") and for the footer
    featuredProducts  – List<Product>   up to 4 are shown in «من حاكورتنا»

  When featuredProducts is empty (no products yet), the section shows an empty-state message.
  While categories is empty, the category tiles link to /products (no filter).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="حاكورة | خيرات أرضنا، أقرب إلك" />
<c:set var="activeNav" value="home" />
<c:set var="container" value="mx-auto max-w-7xl px-5 lg:px-10" />
<c:set var="h2Cls" value="heading text-[26px] font-semibold leading-tight text-hk-ink lg:text-[34px]" />
<%-- Pastel tile colours, used in turn by the category tiles --%>
<c:set var="tints" value="${fn:split('bg-hk-pink,bg-hk-cream,bg-hk-sage,bg-hk-lav,bg-hk-lime', ',')}" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/home.js" defer></script>
</head>

<body class="min-h-screen bg-hk-page font-sans text-hk-text antialiased" data-title-key="home.pageTitle">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main>
  <!-- ===================== HERO ===================== -->
  <section class="overflow-hidden bg-hk-hero">
    <div class="mx-auto flex max-w-7xl flex-col items-center px-5 pt-10 text-center lg:px-10 lg:pt-16">
      <span class="hk-chip gap-2 bg-white px-4 text-hk-green shadow-card">
        <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/>
        </svg>
        <span data-i18n="home.hero.badge"></span>
      </span>

      <h1 class="heading mt-6 max-w-4xl text-[40px] font-semibold leading-[1.15] text-hk-ink lg:text-[76px]" data-i18n="home.hero.title"></h1>
      <p class="mt-5 max-w-[620px] text-[17px] leading-relaxed text-hk-muted lg:text-lg" data-i18n="home.hero.text"></p>

      <div class="mt-8 flex w-full flex-col justify-center gap-3 sm:w-auto sm:flex-row">
        <a href="${ctx}/products" class="hk-btn hk-btn-primary px-8" data-i18n="home.hero.browse"></a>
        <c:if test="${not isSeller}">
          <a href="${ctx}/register?role=seller" class="hk-btn hk-btn-secondary px-8" data-i18n="home.hero.sell"></a>
        </c:if>
      </div>

      <%-- Trust badges --%>
      <ul class="mt-8 flex flex-wrap justify-center gap-2 sm:gap-3">
        <c:forEach var="i" begin="1" end="4">
          <li class="hk-chip h-9 gap-2 bg-white px-4 text-[14px] font-medium text-hk-ink">
            <svg class="h-4 w-4 text-hk-green2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
              <c:choose>
                <c:when test="${i == 1}"><path d="M17 21v-2a4 4 0 0 0-4-4H7a4 4 0 0 0-4 4v2"/><circle cx="10" cy="7" r="4"/><path d="m16 11 2 2 4-4"/></c:when>
                <c:when test="${i == 2}"><path d="M3 11 12 4l9 7"/><path d="M5 10v10h14V10"/><path d="M10 20v-5h4v5"/></c:when>
                <c:when test="${i == 3}"><path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/></c:when>
                <c:otherwise><rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/><path d="M6 12h.01M18 12h.01"/></c:otherwise>
              </c:choose>
            </svg>
            <span data-i18n="home.trust.${i}"></span>
          </li>
        </c:forEach>
      </ul>

      <%-- Hero photo: a market in Ramallah (Wikimedia Commons, CC BY 3.0). The license requires a credit:
           it is the «مصادر الصور» link in the footer (site-footer.jsp, see /img/photos/CREDITS.md).
           Login/register keep the illustration. --%>
      <figure class="mt-10 w-full max-w-[1040px] lg:mt-14">
        <div class="overflow-hidden rounded-t-[32px] bg-hk-soft">
          <img src="${ctx}/img/photos/home-market.jpg" alt="" data-i18n-alt="home.hero.alt"
               width="1137" height="853" fetchpriority="high"
               class="aspect-[4/3] w-full object-cover sm:aspect-[21/8]">
        </div>
      </figure>
    </div>
  </section>

  <!-- ===================== CATEGORIES ===================== -->
  <section class="bg-white" aria-labelledby="catsTitle">
    <div class="${container} py-12 lg:py-20">
      <div class="mb-8 flex flex-wrap items-center justify-between gap-3">
        <h2 id="catsTitle" class="${h2Cls}" data-i18n="home.cats.title"></h2>
        <a href="${ctx}/products" class="hk-btn hk-btn-sm hk-btn-secondary px-5 text-[14px]" data-i18n="home.cats.all"></a>
      </div>

      <ul class="grid grid-cols-2 gap-3 sm:grid-cols-3 sm:gap-4 lg:grid-cols-6">
        <%-- slug:Arabic name – the name is matched against the database categories to get the filter id --%>
        <c:forTokens var="entry" delims="," varStatus="st" items="vegetables:الخضار,fruits:الفواكه,oil:زيت الزيتون,pickles:المخللات والمونة,homemade:الأكلات البيتية,seasonal:المنتجات الموسمية">
          <c:set var="slug" value="${fn:substringBefore(entry, ':')}" />
          <c:set var="catName" value="${fn:substringAfter(entry, ':')}" />
          <c:set var="catHref" value="${ctx}/products" />
          <c:forEach var="cat" items="${categories}">
            <c:if test="${fn:trim(cat.name) == catName}">
              <c:set var="catHref" value="${ctx}/products?category=${cat.id}" />
            </c:if>
          </c:forEach>

          <li>
            <a href="${catHref}"
               class="group flex h-full min-h-[190px] flex-col items-center justify-between gap-3 rounded-[24px] ${tints[st.index % 5]} px-3 pb-5 pt-4 text-center transition duration-200 hover:-translate-y-0.5 hover:shadow-card">
              <span class="hk-chip h-6 bg-hk-ink px-3 text-[12px] font-medium text-white" data-i18n="home.cat.chip"></span>
              <span class="grid h-16 w-16 place-items-center rounded-full bg-white/70 text-hk-green transition group-hover:bg-white">
                <svg class="h-8 w-8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                  <c:choose>
                    <c:when test="${slug == 'vegetables'}"><path d="M14 10 4 20M14 10c-2-2-6 0-8 6l-2 4 4-2c6-2 8-6 6-8z"/><path d="M14 10c0-3 1-5 3-6M14 10c3 0 5-1 6-3M14 10l3-3"/></c:when>
                    <c:when test="${slug == 'fruits'}"><path d="M12 8c-2-1.5-6-1.5-7.5 1.5S4 17 7 19.5c1.5 1.3 3.5 1 5 .2 1.5.8 3.5 1.1 5-.2 3-2.5 4-7 2.5-10S14 6.5 12 8z"/><path d="M12 8c0-2 .5-3.5 2-5M12 6c-1-1.5-2.5-2-4-2"/></c:when>
                    <c:when test="${slug == 'oil'}"><path d="M10 3h4M10.5 3v3.5L8 10v9a2 2 0 0 0 2 2h4a2 2 0 0 0 2-2v-9l-2.5-3.5V3"/><path d="M12 12.5c-1.2 1.6-1.8 2.6-1.8 3.4a1.8 1.8 0 0 0 3.6 0c0-.8-.6-1.8-1.8-3.4z"/></c:when>
                    <c:when test="${slug == 'pickles'}"><path d="M8 3h8v3H8zM7 6h10l1 3v10a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2V9z"/><path d="M6 12h12"/><circle cx="10" cy="16" r="1.3"/><circle cx="14" cy="16.5" r="1.3"/></c:when>
                    <c:when test="${slug == 'homemade'}"><path d="M3 11h18M4 11a8 8 0 0 0 16 0"/><path d="M9 7c0-1.5 1-1.5 1-3M13 7c0-1.5 1-1.5 1-3"/><path d="M8 21h8"/></c:when>
                    <c:otherwise><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/></c:otherwise>
                  </c:choose>
                </svg>
              </span>
              <span class="text-[16px] font-semibold leading-snug text-hk-ink" data-i18n="home.cat.${slug}"><c:out value="${catName}" /></span>
            </a>
          </li>
        </c:forTokens>
      </ul>
    </div>
  </section>

  <!-- ===================== FEATURED PRODUCTS ===================== -->
  <section aria-labelledby="featuredTitle">
    <div class="${container} py-12 lg:py-20">
      <div class="mb-8 flex flex-wrap items-center justify-between gap-3">
        <h2 id="featuredTitle" class="${h2Cls}" data-i18n="home.featured.title"></h2>
        <a href="${ctx}/products" class="hk-btn hk-btn-sm hk-btn-secondary px-5 text-[14px]" data-i18n="home.featured.all"></a>
      </div>

      <c:choose>
        <%-- Real products from the backend --%>
        <c:when test="${not empty featuredProducts}">
          <div class="grid grid-cols-2 gap-3 sm:gap-5 lg:grid-cols-4">
            <c:forEach var="p" items="${featuredProducts}" end="3">
              <hk:product-card product="${p}" />
            </c:forEach>
          </div>
        </c:when>

        <%-- No products in the database yet --%>
        <c:otherwise>
          <div role="status" class="hk-card flex flex-col items-center gap-3 px-6 py-12 text-center">
            <span class="grid h-[72px] w-[72px] place-items-center rounded-full bg-hk-pale text-hk-green">
              <svg class="h-9 w-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/>
              </svg>
            </span>
            <h3 class="text-xl font-semibold text-hk-ink" data-i18n="home.featured.empty"></h3>
            <p class="max-w-md text-hk-muted" data-i18n="home.featured.emptyText"></p>
          </div>
        </c:otherwise>
      </c:choose>
    </div>
  </section>

  <!-- ===================== WHY HAKOURA ===================== -->
  <section class="bg-white" aria-labelledby="whyTitle">
    <div class="${container} py-12 lg:py-20">
      <h2 id="whyTitle" class="${h2Cls} mb-8 text-center" data-i18n="home.why.title"></h2>
      <ul class="grid gap-4 sm:grid-cols-2 lg:grid-cols-4 lg:gap-5">
        <c:forEach var="i" begin="1" end="4">
          <li class="flex flex-col items-start gap-4 rounded-[24px] bg-hk-soft p-6 text-[15px] leading-relaxed lg:text-base">
            <span class="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-hk-green text-white">
              <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg>
            </span>
            <span class="font-medium text-hk-ink" data-i18n="home.why.${i}"></span>
          </li>
        </c:forEach>
      </ul>
    </div>
  </section>

  <!-- ===================== FINAL CALL TO ACTION ===================== -->
  <section class="${container} py-12 lg:py-20">
    <div class="flex flex-col items-center gap-4 rounded-[28px] bg-hk-green px-6 py-12 text-center text-white lg:py-16">
      <h2 class="heading max-w-3xl text-[26px] font-semibold leading-tight lg:text-[40px]" data-i18n="home.cta.title"></h2>
      <p class="max-w-2xl text-[17px] leading-relaxed text-hk-foot" data-i18n="home.cta.text"></p>
      <div class="mt-2 flex w-full flex-col justify-center gap-3 sm:w-auto sm:flex-row">
        <a href="${ctx}/products" class="hk-btn bg-hk-honey px-8 text-hk-ink transition hover:bg-white" data-i18n="home.cta.shop"></a>
        <a href="${ctx}/register?role=seller" class="hk-btn border border-white/60 px-8 text-white transition hover:bg-white/10" data-i18n="home.hero.sell"></a>
      </div>
    </div>
  </section>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
