<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Hakora – Our Vision page (controller: HomeController, GET /vision)

  Shared pieces:  WEB-INF/partials/site-*.jsp   (head, navbar, footer)
  Page script:    /js/vision.js
    (page text only, Arabic + English)

  What the controller needs to provide (GET /vision):
    categories – List<Category>  used only for the footer links

  Photos: /img/photos/vision-*.jpg – real photos from Palestine, from Wikimedia Commons
  (CC BY / CC BY-SA, see /img/photos/CREDITS.md). Their licenses require the visible
  «مصادر الصور» credits at the end of the page: keep them when a photo stays.
  Each photo's alt text is translated through data-i18n-alt (keys vision.alt.* in vision.js).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="رؤيتنا | حاكورة" />
<c:set var="activeNav" value="vision" />
<c:set var="container" value="mx-auto max-w-7xl px-5 lg:px-20" />
<c:set var="h2Cls" value="heading text-3xl font-bold leading-tight text-brand-700 lg:text-5xl" />
<c:set var="bodyCls" value="text-[17px] leading-loose text-brand-900 lg:text-[19px] lg:leading-[2]" />
<%-- Photo frame: clips the photo to the rounded corners; its colour shows while the photo loads. --%>
<c:set var="slot" value="overflow-hidden" />
<c:set var="photo" value="h-full w-full object-cover" />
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
    <%-- Hero photo --%>
    <img src="${ctx}/img/photos/vision-hisbeh.jpg" alt="" data-i18n-alt="vision.alt.hero"
         width="1920" height="1080" fetchpriority="high"
         class="absolute inset-0 h-full w-full object-cover">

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
    <div class="${slot} aspect-[4/3] w-full rounded-[20px] bg-brand-200 lg:aspect-[4/5]">
      <img src="${ctx}/img/photos/vision-farmer.jpg" alt="" data-i18n-alt="vision.alt.farmer"
           width="1000" height="1250" loading="lazy" decoding="async" class="${photo}">
    </div>
  </section>

  <!-- ===================== 3. HOW WE HELP ===================== -->
  <section class="border-t border-brand-100" aria-labelledby="visionHow">
    <div class="${container} grid items-start gap-7 py-14 lg:grid-cols-[0.9fr_1.1fr] lg:gap-[72px] lg:py-[104px]">
      <div class="${slot} aspect-[4/3] w-full rounded-[20px] bg-cream-200 lg:aspect-[3/4]">
        <%-- The vegetable crates are on the left of the photo: keep them in view when the tall slot crops it. --%>
        <img src="${ctx}/img/photos/vision-stall.jpg" alt="" data-i18n-alt="vision.alt.stall"
             width="1400" height="932" loading="lazy" decoding="async" class="${photo} object-[30%_50%]">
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
        <div class="${slot} col-span-2 rounded-[18px] bg-brand-200 lg:col-span-1 lg:row-span-2">
          <img src="${ctx}/img/photos/vision-vegetables.jpg" alt="" data-i18n-alt="vision.alt.veg"
               width="1000" height="1186" loading="lazy" decoding="async" class="${photo} object-[50%_40%]">
        </div>
        <div class="${slot} rounded-[18px] bg-cream-200">
          <img src="${ctx}/img/photos/vision-olive-oil.jpg" alt="" data-i18n-alt="vision.alt.oil"
               width="900" height="1200" loading="lazy" decoding="async" class="${photo}">
        </div>
        <div class="${slot} rounded-[18px] bg-brand-100">
          <img src="${ctx}/img/photos/vision-pickles.jpg" alt="" data-i18n-alt="vision.alt.makdous"
               width="900" height="1193" loading="lazy" decoding="async" class="${photo}">
        </div>
        <div class="${slot} col-span-2 rounded-[18px] bg-cream-100 lg:col-span-2 lg:col-start-2">
          <img src="${ctx}/img/photos/vision-mouneh.jpg" alt="" data-i18n-alt="vision.alt.mouneh"
               width="1400" height="700" loading="lazy" decoding="async" class="${photo}">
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
      <div class="${slot} aspect-[4/3] w-full rounded-[20px] bg-brand-500 lg:aspect-[5/4]">
        <img src="${ctx}/img/photos/vision-hands.jpg" alt="" data-i18n-alt="vision.alt.hands"
             width="1200" height="960" loading="lazy" decoding="async" class="${photo}">
      </div>
    </div>
  </section>

  <!-- ===================== Photo credits (required by the photos' Creative Commons licenses) ===================== -->
  <c:set var="wiki" value="https://commons.wikimedia.org/wiki/File:" />
  <c:set var="bySa4" value="https://creativecommons.org/licenses/by-sa/4.0/" />
  <c:set var="creditLink" value="underline underline-offset-2 hover:text-brand-700" />
  <section class="border-t border-brand-100" aria-labelledby="photoCredits">
    <div class="${container} flex flex-col gap-1.5 py-6 text-[13px] leading-relaxed text-brand-900/70">
      <h2 id="photoCredits" class="font-semibold text-brand-900" data-i18n="vision.credits.title"></h2>
      <ul class="flex flex-wrap gap-x-4 gap-y-1">
        <li><a href="${wiki}2010-08_Ramallah_57.jpg" class="${creditLink}" data-i18n="vision.credits.home"></a> – Ralf Lotys (Sicherlich)، <a href="https://creativecommons.org/licenses/by/3.0/" class="${creditLink}">CC BY 3.0</a></li>
        <li><a href="${wiki}سوق_في_نابلس.jpg" class="${creditLink}" data-i18n="vision.credits.hero"></a> – Moataz1997، <a href="${bySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${wiki}Sora_men_al3amal_alta3awnee.jpg" class="${creditLink}" data-i18n="vision.credits.farmer"></a> – Ih5901san، <a href="${bySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${wiki}Nablus_souq_vegetables_113_-_Aug_2011.jpg" class="${creditLink}" data-i18n="vision.credits.stall"></a> – Guillaume Paumier، <a href="https://creativecommons.org/licenses/by/3.0/" class="${creditLink}">CC BY 3.0</a></li>
        <li><a href="${wiki}Hebron_grapes.jpg" class="${creditLink}" data-i18n="vision.credits.veg"></a> – Suhaib Sarabta، <a href="${bySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${wiki}زيت_زيتون_فلسطيني_في_المعصرة.jpg" class="${creditLink}" data-i18n="vision.credits.oil"></a> – M sh شراونة محمد، <a href="${bySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${wiki}زيتون_نبالي_بلدي_أو_رومي_معد_للكبيس_أو_رصيص.jpg" class="${creditLink}" data-i18n="vision.credits.makdous"></a> – M sh شراونة محمد، <a href="${bySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${wiki}زعتر_مجفف.jpg" class="${creditLink}" data-i18n="vision.credits.mouneh"></a> – M sh شراونة محمد، <a href="${bySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${wiki}زراعة_أشجار_زيتون.jpg" class="${creditLink}" data-i18n="vision.credits.hands"></a> – M sh شراونة محمد، <a href="${bySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
      </ul>
      <p data-i18n="vision.credits.note"></p>
    </div>
  </section>

</main>

<%@ include file="/WEB-INF/partials/site-footer.jsp" %>
</body>
</html>