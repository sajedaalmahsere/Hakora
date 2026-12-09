<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Hakora – Our Vision page (controller: HomeController, GET /vision)

  Shared pieces:  WEB-INF/partials/site-*.jsp   (head, navbar, footer)
  Page script:    /js/vision.js
    (page text only, Arabic + English)

  What the controller needs to provide (GET /vision):
    categories – List<Category>  used only for the footer links

  Photos: every "picture slot" is a coloured box with a caption.
  To use a real photo, replace the slot's inner <span> with:
      <img src="${ctx}/img/your-photo.jpg" alt="" class="h-full w-full object-cover">
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="رؤيتنا | حاكورة" />
<c:set var="activeNav" value="vision" />
<c:set var="container" value="mx-auto max-w-7xl px-5 lg:px-20" />
<c:set var="h2Cls" value="heading text-3xl font-bold leading-tight text-brand-700 lg:text-5xl" />
<c:set var="bodyCls" value="text-[17px] leading-loose text-brand-900 lg:text-[19px] lg:leading-[2]" />
<c:set var="slot" value="grid place-items-center overflow-hidden text-center text-sm" />
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<%@ include file="/WEB-INF/partials/site-head.jsp" %>
  <script src="${ctx}/js/vision.js" defer></script>
</head>

<body class="min-h-screen bg-white font-sans text-brand-900 antialiased" data-title-key="vision.pageTitle">
<%@ include file="/WEB-INF/partials/site-header.jsp" %>

<main>

  <!-- ===================== 1. HERO (full-width photo) ===================== -->
  <section class="relative flex min-h-[600px] items-end overflow-hidden bg-brand-600 lg:min-h-[720px]" aria-labelledby="visionHero">
    <%-- Hero photo slot --%>
    <div class="${slot} absolute inset-0 content-start bg-brand-500 pt-24 text-brand-100 lg:pt-28">
      <span data-i18n="vision.ph.hero"></span>
    </div>
    <%-- Dark gradient so the white text stays readable --%>
    <div class="pointer-events-none absolute inset-0 bg-gradient-to-t from-brand-900/90 via-brand-900/50 to-transparent" aria-hidden="true"></div>

    <div class="relative mx-auto flex w-full max-w-7xl flex-col gap-4 px-5 pb-10 text-white lg:gap-5 lg:px-20 lg:pb-20">
      <span class="text-[15px] font-semibold text-amber-300" data-i18n="vision.hero.kicker"></span>
      <h1 id="visionHero" class="heading max-w-4xl text-[40px] font-bold leading-[1.15] lg:text-7xl" data-i18n="vision.hero.title"></h1>
      <p class="max-w-2xl text-[17px] leading-[1.9] text-brand-50 lg:text-xl" data-i18n="vision.hero.text"></p>
      <p class="heading text-[22px] font-bold text-amber-300 lg:text-3xl" data-i18n="vision.hero.idea"></p>
    </div>
  </section>

  <!-- ===================== 2. WHY HAKOURA ===================== -->
  <section class="${container} grid items-center gap-7 py-14 lg:grid-cols-[1.1fr_0.9fr] lg:gap-[72px] lg:py-[104px]" aria-labelledby="visionWhy">
    <div class="flex flex-col gap-5">
      <h2 id="visionWhy" class="${h2Cls}" data-i18n="vision.why.title"></h2>
      <p class="${bodyCls}" data-i18n="vision.why.p1"></p>
      <p class="text-[19px] font-semibold leading-[1.9] text-brand-700 lg:text-[22px]" data-i18n="vision.why.p2"></p>
    </div>
    <div class="${slot} aspect-[4/3] w-full rounded-[20px] bg-brand-200 text-brand-800 lg:aspect-[4/5]">
      <span data-i18n="vision.ph.farmer"></span>
    </div>
  </section>

  <!-- ===================== 3. HOW WE HELP ===================== -->
  <section class="border-t border-brand-100" aria-labelledby="visionHow">
    <div class="${container} grid items-start gap-7 py-14 lg:grid-cols-[0.9fr_1.1fr] lg:gap-[72px] lg:py-[104px]">
      <div class="${slot} aspect-[4/3] w-full rounded-[20px] bg-cream-200 text-amber-900 lg:aspect-[3/4]">
        <span data-i18n="vision.ph.stall"></span>
      </div>

      <div class="flex flex-col">
        <h2 id="visionHow" class="${h2Cls} mb-3" data-i18n="vision.how.title"></h2>
        <ul class="flex flex-col">
          <c:forEach var="i" begin="1" end="4">
            <li class="flex flex-col gap-1.5 border-t border-brand-200 py-5">
              <span class="heading text-[22px] font-bold leading-snug text-brand-700 lg:text-[26px]" data-i18n="vision.how.${i}.who"></span>
              <span class="${bodyCls}" data-i18n="vision.how.${i}.text"></span>
            </li>
          </c:forEach>
        </ul>
      </div>
    </div>
  </section>

  <!-- ===================== 4. LOCAL PRODUCTS (photo mosaic) ===================== -->
  <section class="bg-brand-50" aria-labelledby="visionLocal">
    <div class="${container} flex flex-col gap-9 py-14 lg:py-[104px]">
      <div class="flex max-w-3xl flex-col gap-4">
        <h2 id="visionLocal" class="${h2Cls}" data-i18n="vision.local.title"></h2>
        <p class="${bodyCls}" data-i18n="vision.local.text"></p>
      </div>

      <div class="grid auto-rows-[170px] grid-cols-2 gap-3 lg:auto-rows-[250px] lg:grid-cols-[2fr_1fr_1fr] lg:gap-4">
        <div class="${slot} col-span-2 rounded-[18px] bg-brand-200 text-brand-800 lg:col-span-1 lg:row-span-2">
          <span data-i18n="vision.ph.veg"></span>
        </div>
        <div class="${slot} rounded-[18px] bg-cream-200 text-amber-900">
          <span data-i18n="vision.ph.oil"></span>
        </div>
        <div class="${slot} rounded-[18px] bg-brand-100 text-brand-800">
          <span data-i18n="vision.ph.makdous"></span>
        </div>
        <div class="${slot} col-span-2 rounded-[18px] bg-cream-100 text-amber-900 lg:col-span-2 lg:col-start-2">
          <span data-i18n="vision.ph.jams"></span>
        </div>
      </div>
    </div>
  </section>

  <!-- ===================== 5. JOIN US ===================== -->
  <section class="bg-brand-700 text-white" aria-labelledby="visionJoin">
    <div class="${container} grid items-center gap-7 py-14 lg:grid-cols-[1.1fr_0.9fr] lg:gap-[72px] lg:py-[104px]">
      <div class="flex flex-col gap-5">
        <h2 id="visionJoin" class="heading text-3xl font-bold leading-tight lg:text-5xl" data-i18n="vision.join.title"></h2>
        <p class="max-w-xl text-[17px] leading-loose text-brand-100 lg:text-[19px] lg:leading-[2]" data-i18n="vision.join.text"></p>
        <div class="mt-2 flex flex-col gap-3 sm:flex-row">
          <a href="${ctx}/products"
             class="inline-flex h-[52px] items-center justify-center rounded-xl bg-amber-300 px-8 text-base font-bold text-brand-900 transition hover:bg-amber-400"
             data-i18n="vision.join.shop"></a>
          <a href="${ctx}/register"
             class="inline-flex h-[52px] items-center justify-center rounded-xl border border-brand-200 px-8 text-base font-semibold text-white transition hover:bg-brand-800"
             data-i18n="vision.join.sell"></a>
        </div>
      </div>
      <div class="${slot} aspect-[4/3] w-full rounded-[20px] bg-brand-500 text-brand-100 lg:aspect-[5/4]">
        <span data-i18n="vision.ph.hands"></span>
      </div>
    </div>
  </section>

</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>