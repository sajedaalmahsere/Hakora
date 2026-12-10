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
<c:set var="h2Cls" value="heading text-2xl font-bold leading-tight text-brand-700 lg:text-3xl" />
<c:set var="btnPrimary" value="inline-flex h-12 items-center justify-center rounded-xl bg-brand-700 px-6 text-[15px] font-semibold text-white transition hover:bg-brand-800" />
<c:set var="btnSecondary" value="inline-flex h-12 items-center justify-center rounded-xl border border-brand-700 bg-white px-6 text-[15px] font-semibold text-brand-700 transition hover:bg-brand-50" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/home.js" defer></script>
</head>

<body class="min-h-screen bg-white font-sans text-brand-900 antialiased" data-title-key="home.pageTitle">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main>
  <!-- ===================== HERO ===================== -->
  <section class="bg-gradient-to-b from-brand-50 to-white">
    <div class="${container} grid items-center gap-8 pb-12 pt-8 lg:grid-cols-2 lg:gap-12 lg:pb-20 lg:pt-14">
      <div class="flex flex-col gap-4">
        <h1 class="heading text-4xl font-bold leading-tight text-brand-700 lg:text-5xl" data-i18n="home.hero.title"></h1>
        <p class="max-w-xl text-[17px] leading-relaxed text-brand-600/80 lg:text-lg" data-i18n="home.hero.text"></p>
        <div class="mt-2 flex flex-col gap-3 sm:flex-row">
    <a href="${ctx}/products" class="${btnPrimary}" data-i18n="home.hero.browse"></a>

    <c:if test="${not isSeller}">
        <a href="${ctx}/register" class="${btnSecondary}" data-i18n="home.hero.sell"></a>
    </c:if>
</div>
      </div>

      <%-- Hero photo: a market in Ramallah (Wikimedia Commons, CC BY 3.0 – the license requires the credit
           line under it; see /img/photos/CREDITS.md). Login/register keep the illustration. --%>
      <figure class="flex flex-col gap-2">
        <div class="overflow-hidden rounded-3xl border border-brand-100 bg-cream-100">
          <img src="${ctx}/img/photos/home-market.jpg" alt="" data-i18n-alt="home.hero.alt"
               width="1137" height="853" fetchpriority="high"
               class="aspect-[16/10] w-full object-cover lg:aspect-[4/3]">
        </div>
        <figcaption class="text-[12px] text-brand-900/60">
          <a href="https://commons.wikimedia.org/wiki/File:2010-08_Ramallah_57.jpg" class="underline underline-offset-2 hover:text-brand-700" data-i18n="home.hero.credit"></a>
          – Ralf Lotys (Sicherlich)، <a href="https://creativecommons.org/licenses/by/3.0/" class="underline underline-offset-2 hover:text-brand-700">CC BY 3.0</a>
        </figcaption>
      </figure>
    </div>
  </section>

  <!-- ===================== CATEGORIES ===================== -->
  <section class="${container} py-12 lg:py-16" aria-labelledby="catsTitle">
    <div class="mb-6 flex flex-wrap items-end justify-between gap-3">
      <h2 id="catsTitle" class="${h2Cls}" data-i18n="home.cats.title"></h2>
      <a href="${ctx}/products" class="text-[15px] font-semibold text-brand-700 underline-offset-4 hover:underline" data-i18n="home.cats.all"></a>
    </div>

    <ul class="grid grid-cols-2 gap-3 sm:grid-cols-3 sm:gap-5 lg:grid-cols-6">
      <%-- slug:Arabic name – the name is matched against the database categories to get the filter id --%>
      <c:forTokens var="entry" delims="," items="vegetables:الخضار,fruits:الفواكه,oil:زيت الزيتون,pickles:المخللات والمونة,homemade:الأكلات البيتية,seasonal:المنتجات الموسمية">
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
             class="group flex h-full flex-col items-center gap-3 rounded-2xl border border-brand-100 bg-white px-3 py-6 text-center transition duration-200 hover:-translate-y-0.5 hover:border-brand-500/60 hover:shadow-card">
            <span class="grid h-16 w-16 place-items-center rounded-full bg-brand-100 text-brand-700 transition group-hover:bg-brand-200">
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
            <span class="text-[15px] font-bold leading-snug group-hover:text-brand-700" data-i18n="home.cat.${slug}"><c:out value="${catName}" /></span>
          </a>
        </li>
      </c:forTokens>
    </ul>
  </section>

  <!-- ===================== FEATURED PRODUCTS ===================== -->
  <section class="bg-brand-50/60" aria-labelledby="featuredTitle">
    <div class="${container} py-12 lg:py-16">
      <div class="mb-6 flex flex-wrap items-end justify-between gap-3">
        <h2 id="featuredTitle" class="${h2Cls}" data-i18n="home.featured.title"></h2>
        <a href="${ctx}/products" class="text-[15px] font-semibold text-brand-700 underline-offset-4 hover:underline" data-i18n="home.featured.all"></a>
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
          <div role="status" class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-brand-200 bg-white px-6 py-12 text-center">
            <span class="grid h-[72px] w-[72px] place-items-center rounded-full bg-brand-100 text-brand-700">
              <svg class="h-9 w-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/>
              </svg>
            </span>
            <h3 class="text-xl font-bold text-brand-700" data-i18n="home.featured.empty"></h3>
            <p class="max-w-md text-brand-600/80" data-i18n="home.featured.emptyText"></p>
          </div>
        </c:otherwise>
      </c:choose>
    </div>
  </section>

  <!-- ===================== HOW IT WORKS ===================== -->
  <section class="${container} py-12 lg:py-20" aria-labelledby="howTitle">
    <h2 id="howTitle" class="${h2Cls} mb-8 text-center" data-i18n="home.how.title"></h2>

    <div class="grid gap-5 md:grid-cols-2 lg:gap-8">
      <c:forTokens var="who" delims="," items="buyer,seller">
        <c:set var="prefix" value="${who == 'buyer' ? 'b' : 's'}" />
        <div class="rounded-2xl border border-brand-100 bg-white p-6 lg:p-8">
          <h3 class="mb-5 flex items-center gap-3 text-xl font-bold text-brand-700">
            <span class="grid h-11 w-11 place-items-center rounded-xl bg-brand-100 text-brand-700">
              <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <c:choose>
                  <c:when test="${who == 'buyer'}"><path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/></c:when>
                  <c:otherwise><path d="M12 21v-8M12 13c0-4 3-7 7-7 0 4-3 7-7 7zM12 15c0-3-2.5-5.5-6-5.5 0 3.5 2.5 5.5 6 5.5z"/><path d="M5 21h14"/></c:otherwise>
                </c:choose>
              </svg>
            </span>
            <span data-i18n="home.how.${who}"></span>
          </h3>
          <ol class="flex flex-col gap-4">
            <c:forEach var="i" begin="1" end="4">
              <li class="flex items-start gap-3">
                <span class="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-brand-700 text-sm font-bold text-white">${i}</span>
                <span class="pt-1 text-[15px] leading-relaxed lg:text-base" data-i18n="home.how.${prefix}${i}"></span>
              </li>
            </c:forEach>
          </ol>
        </div>
      </c:forTokens>
    </div>
  </section>

  <!-- ===================== WHY HAKOURA ===================== -->
  <section class="bg-brand-50/60" aria-labelledby="whyTitle">
    <div class="${container} py-12 lg:py-16">
      <h2 id="whyTitle" class="${h2Cls} mb-8" data-i18n="home.why.title"></h2>
      <ul class="grid gap-4 sm:grid-cols-2 lg:gap-6">
        <c:forEach var="i" begin="1" end="4">
          <li class="flex items-start gap-3 text-[15px] leading-relaxed lg:text-base">
            <span class="mt-0.5 grid h-6 w-6 shrink-0 place-items-center rounded-full bg-brand-100 text-brand-700">
              <svg class="h-3.5 w-3.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" aria-hidden="true"><path d="m5 12 5 5 9-10"/></svg>
            </span>
            <span data-i18n="home.why.${i}"></span>
          </li>
        </c:forEach>
      </ul>
    </div>
  </section>

  <!-- ===================== OUR STORY (navbar "من نحن" -> /#about) ===================== -->
  <section id="about" class="scroll-mt-24 bg-cream-50" aria-labelledby="storyTitle">
    <div class="mx-auto flex max-w-3xl flex-col items-center gap-4 px-5 py-12 text-center lg:py-20">
      <h2 id="storyTitle" class="${h2Cls}" data-i18n="home.story.title"></h2>
      <p class="text-[17px] leading-loose text-brand-900/90" data-i18n="home.story.p1"></p>
      <p class="text-[17px] leading-loose text-brand-900/90" data-i18n="home.story.p2"></p>
      <%-- /vision is the same "رؤيتنا" link the navbar and footer use (page not built yet) --%>
      <a href="${ctx}/vision" class="${btnSecondary} mt-2" data-i18n="home.story.more"></a>
    </div>
  </section>

  <!-- ===================== FINAL CALL TO ACTION ===================== -->
  <section class="${container} py-12 lg:py-20">
    <div class="flex flex-col items-center gap-4 rounded-3xl bg-brand-800 px-6 py-12 text-center text-white lg:py-16">
      <h2 class="heading text-2xl font-bold leading-tight lg:text-4xl" data-i18n="home.cta.title"></h2>
      <p class="max-w-2xl text-[17px] leading-relaxed text-brand-200" data-i18n="home.cta.text"></p>
      <div class="mt-2 flex w-full flex-col justify-center gap-3 sm:w-auto sm:flex-row">
        <a href="${ctx}/products" class="inline-flex h-12 items-center justify-center rounded-xl bg-white px-6 text-[15px] font-semibold text-brand-800 transition hover:bg-brand-50" data-i18n="home.cta.shop"></a>
        <a href="${ctx}/register" class="inline-flex h-12 items-center justify-center rounded-xl border border-white px-6 text-[15px] font-semibold text-white transition hover:bg-brand-700" data-i18n="home.cta.join"></a>
      </div>
    </div>
  </section>
</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>
