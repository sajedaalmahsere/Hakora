<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="hk" tagdir="/WEB-INF/tags" %>
<%--
  Hakora – Home / Landing page (controller: HomeController, GET /)

  Shared pieces:  WEB-INF/partials/site-head.jsp, header.jsp, footer.jsp
                  WEB-INF/tags/product-card.tag (<hk:product-card>)
                  css/hakoura.css (hk-* classes), #hk-cross symbol from partials/motifs.jsp
  Page script:    /js/home.js
    (page text only, Arabic + English)

  What the controller needs to provide (GET /):
    categories        – List<Category>  used to link each category tile to /products?category=<id>
                                         (matched by name, e.g. "الخضار") and for the footer
    featuredProducts  – List<Product>   up to 4 are shown in «من حاكورتنا»

  When featuredProducts is empty (no products yet), the section shows an empty-state message.
  While categories is empty, the category tiles link to /products (no filter).

  Photos: real photos from Palestine (Wikimedia Commons). Their licenses require the
  «مصادر الصور» credits at the end of the page – see /img/photos/CREDITS.md.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="حاكورة | خيرات أرضنا، أقرب إلك" />
<c:set var="activeNav" value="home" />
<c:set var="photos" value="${ctx}/img/photos" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/home.js" defer></script>
</head>

<body class="min-h-screen bg-sand font-sans text-ink antialiased" data-title-key="home.pageTitle">
<%@ include file="/WEB-INF/partials/header.jsp" %>

<main>
  <!-- ===================== HERO ===================== -->
  <section class="hk-hero" aria-labelledby="heroTitle">
    <svg class="hk-motif-bg" style="top: 56px; inset-inline-start: 6%; width: 120px; height: 120px;" aria-hidden="true" focusable="false"><use href="#hk-cross"/></svg>
    <svg class="hk-motif-bg" style="top: 300px; inset-inline-end: 4%; width: 90px; height: 90px;" aria-hidden="true" focusable="false"><use href="#hk-cross"/></svg>

    <div class="hk-container">
      <div class="hk-cross-row" aria-hidden="true">
        <c:forEach begin="1" end="7"><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg></c:forEach>
      </div>
      <p class="hk-eyebrow" data-i18n="home.hero.eyebrow"></p>
      <h1 id="heroTitle" class="hk-display" data-i18n="home.hero.title"></h1>
      <div class="hk-ornament" aria-hidden="true"><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg></div>
      <p class="hk-lead" data-i18n="home.hero.text"></p>

      <div class="hk-actions">
        <a href="${ctx}/products" class="hk-btn hk-btn-primary" data-i18n="home.hero.browse"></a>
        <c:if test="${not isSeller}">
          <a href="${ctx}/register" class="hk-btn hk-btn-secondary" data-i18n="home.hero.sell"></a>
        </c:if>
      </div>

      <%-- Ramallah market (CC BY 3.0) – credited in «مصادر الصور» at the end of the page --%>
      <div class="hk-frame hk-hero-photo">
        <img src="${photos}/home-market.jpg" alt="" data-i18n-alt="home.hero.alt"
             width="1137" height="853" fetchpriority="high" style="object-position: center 58%;">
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

  <div class="hk-band-green" aria-hidden="true"></div>

  <!-- ===================== CATEGORIES ===================== -->
  <section class="hk-section" aria-labelledby="catsTitle">
    <div class="hk-container">
      <div class="hk-section-head">
        <p class="hk-eyebrow" data-i18n="home.cats.eyebrow"></p>
        <h2 id="catsTitle" class="hk-h2" data-i18n="home.cats.title"></h2>
      </div>

      <ul class="hk-cat-grid">
        <%-- slug:Arabic name:photo – the name is matched against the database categories to get the filter id --%>
        <c:forTokens var="entry" delims="," items="vegetables:الخضار:vision-stall.jpg,fruits:الفواكه:vision-vegetables.jpg,oil:زيت الزيتون:vision-olive-oil.jpg,pickles:المخللات والمونة:vision-pickles.jpg,homemade:الأكلات البيتية:vision-mouneh.jpg,seasonal:المنتجات الموسمية:vision-farmer.jpg">
          <c:set var="parts" value="${fn:split(entry, ':')}" />
          <c:set var="slug" value="${parts[0]}" />
          <c:set var="catName" value="${parts[1]}" />
          <c:set var="catHref" value="${ctx}/products" />
          <c:forEach var="cat" items="${categories}">
            <c:if test="${fn:trim(cat.name) == catName}">
              <c:set var="catHref" value="${ctx}/products?category=${cat.id}" />
            </c:if>
          </c:forEach>

          <li>
            <a href="${catHref}" class="hk-cat-tile">
              <span class="hk-frame">
                <img src="${photos}/${parts[2]}" alt="" loading="lazy" onerror="this.remove()">
              </span>
              <span class="hk-cat-name" data-i18n="home.cat.${slug}"><c:out value="${catName}" /></span>
            </a>
          </li>
        </c:forTokens>
      </ul>

      <div class="hk-actions mt-10">
        <a href="${ctx}/products" class="hk-btn hk-btn-secondary" data-i18n="home.cats.all"></a>
      </div>
    </div>
  </section>

  <!-- ===================== HOW IT WORKS ===================== -->
  <section class="hk-section hk-on-green" aria-labelledby="howTitle">
    <div class="hk-container">
      <div class="hk-section-head">
        <p class="hk-eyebrow" data-i18n="home.how.eyebrow"></p>
        <h2 id="howTitle" class="hk-h2" data-i18n="home.how.title"></h2>
      </div>

      <div class="hk-steps-grid">
        <div class="hk-steps-col">
          <h3 class="hk-steps-label" data-i18n="home.how.buyer"></h3>
          <ol class="hk-steps">
            <c:forEach var="i" begin="1" end="4"><li data-i18n="home.how.b${i}"></li></c:forEach>
          </ol>
          <a href="${ctx}/products" class="hk-btn hk-btn-outline-light hk-btn-sm" data-i18n="home.hero.browse"></a>
        </div>

        <div class="hk-steps-divider" aria-hidden="true"><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg></div>

        <div class="hk-steps-col">
          <h3 class="hk-steps-label" data-i18n="home.how.seller"></h3>
          <ol class="hk-steps">
            <c:forEach var="i" begin="1" end="4"><li data-i18n="home.how.s${i}"></li></c:forEach>
          </ol>
          <c:if test="${not isSeller}">
            <a href="${ctx}/register" class="hk-btn hk-btn-light hk-btn-sm" data-i18n="home.hero.sell"></a>
          </c:if>
        </div>
      </div>
    </div>
  </section>

  <!-- ===================== FEATURED PRODUCTS ===================== -->
  <section class="hk-section" aria-labelledby="featuredTitle">
    <div class="hk-container">
      <div class="hk-section-head">
        <p class="hk-eyebrow" data-i18n="home.featured.eyebrow"></p>
        <h2 id="featuredTitle" class="hk-h2" data-i18n="home.featured.title"></h2>
      </div>

      <c:choose>
        <%-- Real products from the backend --%>
        <c:when test="${not empty featuredProducts}">
          <div class="hk-product-grid">
            <c:forEach var="p" items="${featuredProducts}" end="3">
              <hk:product-card product="${p}" />
            </c:forEach>
          </div>
        </c:when>

        <%-- No products in the database yet --%>
        <c:otherwise>
          <div role="status" class="hk-panel mx-auto flex max-w-xl flex-col items-center gap-3 px-6 py-12 text-center">
            <div class="hk-trio" aria-hidden="true">
              <svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg>
            </div>
            <h3 class="hk-h3 !text-[28px]" data-i18n="home.featured.empty"></h3>
            <p class="text-ink-2" data-i18n="home.featured.emptyText"></p>
          </div>
        </c:otherwise>
      </c:choose>

      <p class="mt-10 text-center">
        <a href="${ctx}/products" class="hk-link hk-link-arrow" data-i18n="home.featured.all"></a>
      </p>
    </div>
  </section>

  <!-- ===================== QUOTE ===================== -->
  <section class="hk-container pb-[clamp(64px,9vw,112px)]">
    <figure class="hk-quote">
      <div class="hk-trio" aria-hidden="true">
        <svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg>
      </div>
      <blockquote><p data-i18n="home.story.p2"></p></blockquote>
      <figcaption>— <span data-i18n="home.quote.source"></span></figcaption>
    </figure>
  </section>

  <!-- ===================== WHY HAKOURA + OUR STORY ===================== -->
  <section class="hk-container flex flex-col gap-6 pb-[clamp(64px,9vw,112px)]">
    <%-- Why Hakoura (dark card) --%>
    <article class="hk-feature-card is-dark" aria-labelledby="whyTitle">
      <div class="hk-feature-grid">
        <div>
          <p class="hk-eyebrow" data-i18n="home.why.eyebrow"></p>
          <h2 id="whyTitle" class="hk-h2" data-i18n="home.why.title"></h2>
          <ul class="hk-cross-list">
            <c:forEach var="i" begin="1" end="4">
              <li>
                <svg class="hk-cross" aria-hidden="true" focusable="false"><use href="#hk-cross"/></svg>
                <span data-i18n="home.why.${i}"></span>
              </li>
            </c:forEach>
          </ul>
        </div>
        <div class="hk-frame">
          <img src="${photos}/vision-hands.jpg" alt="" data-i18n-alt="home.alt.why" loading="lazy" onerror="this.remove()">
        </div>
      </div>
    </article>

    <%-- Our story (light card) – the navbar «من نحن» link goes to /#about --%>
    <article id="about" class="hk-feature-card is-light relative scroll-mt-24 overflow-hidden" aria-labelledby="storyTitle">
      <svg class="hk-motif-bg" style="bottom: 24px; inset-inline-end: 24px; width: 80px; height: 80px;" aria-hidden="true" focusable="false"><use href="#hk-cross"/></svg>
      <div class="hk-feature-grid">
        <div>
          <p class="hk-eyebrow" data-i18n="home.story.eyebrow"></p>
          <h2 id="storyTitle" class="hk-h2" data-i18n="home.story.title"></h2>
          <p class="mt-4 text-ink-2" data-i18n="home.story.p1"></p>
          <a href="${ctx}/vision" class="hk-btn hk-btn-primary hk-btn-sm mt-7" data-i18n="home.story.more"></a>
        </div>
        <div class="hk-frame">
          <img src="${photos}/vision-hisbeh.jpg" alt="" data-i18n-alt="home.alt.story" loading="lazy" onerror="this.remove()">
        </div>
      </div>
    </article>
  </section>

  <!-- ===================== CLOSING CALL TO ACTION ===================== -->
  <section class="hk-closing hk-section !pt-0">
    <svg class="hk-motif-bg" style="top: 10px; inset-inline-start: 5%; width: 150px; height: 150px;" aria-hidden="true" focusable="false"><use href="#hk-cross"/></svg>
    <div class="hk-container">
      <div class="hk-trio" aria-hidden="true">
        <svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg>
      </div>
      <p class="hk-eyebrow" data-i18n="home.cta.eyebrow"></p>
      <h2 class="hk-h2" data-i18n="home.cta.title"></h2>
      <p class="hk-lead" data-i18n="home.cta.text"></p>
      <div class="hk-actions">
        <a href="${ctx}/products" class="hk-btn hk-btn-primary" data-i18n="home.cta.shop"></a>
        <a href="${ctx}/register" class="hk-btn hk-btn-secondary" data-i18n="home.cta.join"></a>
      </div>
    </div>
  </section>

  <!-- ===================== PHOTO CREDITS (required by the photos' Creative Commons licenses) ===================== -->
  <c:set var="wiki" value="https://commons.wikimedia.org/wiki/File:" />
  <c:set var="by3" value="https://creativecommons.org/licenses/by/3.0/" />
  <c:set var="bySa4" value="https://creativecommons.org/licenses/by-sa/4.0/" />
  <section class="hk-container" aria-labelledby="photoCredits">
    <div class="hk-credits">
      <h2 id="photoCredits" class="inline font-bold text-ink" data-i18n="home.credits.title"></h2>:
      <a href="${wiki}2010-08_Ramallah_57.jpg" data-i18n="home.credits.hero"></a> – <bdi>Ralf Lotys (Sicherlich)</bdi>، <a href="${by3}">CC BY 3.0</a> ·
      <a href="${wiki}Nablus_souq_vegetables_113_-_Aug_2011.jpg" data-i18n="home.credits.stall"></a> – <bdi>Guillaume Paumier</bdi>، <a href="${by3}">CC BY 3.0</a> ·
      <a href="${wiki}Hebron_grapes.jpg" data-i18n="home.credits.grapes"></a> – <bdi>Suhaib Sarabta</bdi>، <a href="${bySa4}">CC BY-SA 4.0</a> ·
      <a href="${wiki}زيت_زيتون_فلسطيني_في_المعصرة.jpg" data-i18n="home.credits.oil"></a> – <bdi>M sh شراونة محمد</bdi>، <a href="${bySa4}">CC BY-SA 4.0</a> ·
      <a href="${wiki}زيتون_نبالي_بلدي_أو_رومي_معد_للكبيس_أو_رصيص.jpg" data-i18n="home.credits.olives"></a> – <bdi>M sh شراونة محمد</bdi>، <a href="${bySa4}">CC BY-SA 4.0</a> ·
      <a href="${wiki}زعتر_مجفف.jpg" data-i18n="home.credits.zaatar"></a> – <bdi>M sh شراونة محمد</bdi>، <a href="${bySa4}">CC BY-SA 4.0</a> ·
      <a href="${wiki}Sora_men_al3amal_alta3awnee.jpg" data-i18n="home.credits.harvest"></a> – <bdi>Ih5901san</bdi>، <a href="${bySa4}">CC BY-SA 4.0</a> ·
      <a href="${wiki}زراعة_أشجار_زيتون.jpg" data-i18n="home.credits.planting"></a> – <bdi>M sh شراونة محمد</bdi>، <a href="${bySa4}">CC BY-SA 4.0</a> ·
      <a href="${wiki}سوق_في_نابلس.jpg" data-i18n="home.credits.nablus"></a> – <bdi>Moataz1997</bdi>، <a href="${bySa4}">CC BY-SA 4.0</a>.
      <span data-i18n="home.credits.note"></span>
    </div>
  </section>
</main>

<%@ include file="/WEB-INF/partials/footer.jsp" %>
</body>
</html>
