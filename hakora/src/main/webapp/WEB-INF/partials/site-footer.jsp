<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Site footer (all store pages) – "fresh market" design: dark green, rounded top corners, 4 columns.
     Lists ${categories} when the page has them. --%>
<c:set var="footLink" value="text-hk-foot transition hover:text-white" />
<c:set var="footTitle" value="text-base font-semibold text-hk-honey" />
<footer class="mt-16 rounded-t-[32px] bg-hk-ink text-white">
  <div class="mx-auto flex max-w-7xl flex-col gap-8 px-5 pb-6 pt-14 lg:px-10">
    <div class="grid gap-10 sm:grid-cols-2 lg:grid-cols-4">

      <div class="flex flex-col gap-3">
        <span class="flex items-center gap-2.5">
          <span class="grid h-10 w-10 place-items-center rounded-full bg-white/10 text-hk-honey">
            <svg class="h-[22px] w-[22px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
              <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/>
            </svg>
          </span>
          <span class="text-2xl font-semibold" data-i18n="brand.name">حاكورة</span>
        </span>
        <p class="text-sm leading-7 text-hk-foot" data-i18n="site.footer.desc"></p>
        <div class="mt-1 flex flex-wrap items-center gap-2.5">
          <a href="#" aria-label="Facebook" class="grid h-10 w-10 place-items-center rounded-full border border-white/20 text-hk-foot transition hover:text-white">
            <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M14 8h3V4h-3a4 4 0 0 0-4 4v2H7v4h3v7h4v-7h3l1-4h-4V8z"/></svg>
          </a>
          <a href="#" aria-label="Instagram" class="grid h-10 w-10 place-items-center rounded-full border border-white/20 text-hk-foot transition hover:text-white">
            <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="1" fill="currentColor"/></svg>
          </a>
          <a href="#" aria-label="WhatsApp" class="grid h-10 w-10 place-items-center rounded-full border border-white/20 text-hk-foot transition hover:text-white">
            <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M4 20l1.3-4A8 8 0 1 1 8 18.7z"/><path d="M9 9c0 3 3 6 6 6l1-1.5-2-1-1 1c-1-.5-2-1.5-2.5-2.5l1-1-1-2z"/></svg>
          </a>
          <!-- Language: white pill -->
          <button type="button" data-lang-toggle
                  class="h-10 rounded-full bg-white px-4 text-sm font-medium text-hk-ink transition hover:bg-hk-pale"
                  data-i18n-aria="lang.switchAria" aria-label="Switch to English">
            <span data-i18n="lang.switch">English</span>
          </button>
        </div>
      </div>

      <nav class="flex flex-col gap-2.5 text-sm" data-i18n-aria="site.footer.quick" aria-label="Quick links">
        <span class="${footTitle}" data-i18n="site.footer.quick"></span>
        <a href="${ctx}/" class="${footLink}" data-i18n="nav.home"></a>
        <a href="${ctx}/products" class="${footLink}" data-i18n="nav.products"></a>
        <a href="${ctx}/vision" class="${footLink}" data-i18n="nav.vision"></a>
        <a href="${ctx}/login" class="${footLink}" data-i18n="nav.login"></a>
        <a href="${ctx}/register" class="${footLink}" data-i18n="nav.register"></a>
      </nav>

      <nav class="flex flex-col gap-2.5 text-sm" data-i18n-aria="nav.categories" aria-label="Categories">
        <span class="${footTitle}" data-i18n="nav.categories"></span>
        <c:forEach var="cat" items="${categories}">
          <a href="${ctx}/products?category=${cat.id}" class="${footLink}"><c:out value="${cat.name}" /></a>
        </c:forEach>
      </nav>

      <%-- TODO: put the real contact email / phone here --%>
      <div class="flex flex-col gap-2.5 text-sm text-hk-foot">
        <span class="${footTitle}" data-i18n="site.footer.contact"></span>
        <span><span data-i18n="site.footer.email"></span>: [EMAIL]</span>
        <span><span data-i18n="site.footer.phone"></span>: <span dir="ltr">[PHONE]</span></span>
        <span data-i18n="site.footer.location"></span>
      </div>
    </div>

    <div class="border-t border-white/15 pt-5 text-center text-[13px] text-hk-foot" data-i18n="site.footer.copy"></div>
    <%-- Only on pages with the currency list (showCurrency is set in site-header.jsp).
         The attribution link is required by the free exchange rate API. --%>
    <c:if test="${showCurrency}">
      <p class="-mt-6 text-center text-[13px] text-hk-foot">
        <span data-i18n="site.footer.ratesNote"></span> ·
        <a href="https://www.exchangerate-api.com" target="_blank" rel="noopener" dir="ltr" class="underline underline-offset-4 hover:text-white">Rates By Exchange Rate API</a>
      </p>
    </c:if>

    <%-- Photo credits for the Wikimedia Commons photos on «الرئيسية» and «رؤيتنا» (see /img/photos/CREDITS.md).
         Their Creative Commons licenses require a credit while the photos are used: keep this list.
         Closed by default; <details> opens it on click without JavaScript. --%>
    <c:set var="creditWiki" value="https://commons.wikimedia.org/wiki/File:" />
    <c:set var="creditBy3" value="https://creativecommons.org/licenses/by/3.0/" />
    <c:set var="creditBySa4" value="https://creativecommons.org/licenses/by-sa/4.0/" />
    <c:set var="creditLink" value="underline underline-offset-2 hover:text-white" />
    <details class="-mt-6 text-center text-[13px] text-hk-foot">
      <summary class="mx-auto w-fit cursor-pointer list-none underline underline-offset-4 hover:text-white [&::-webkit-details-marker]:hidden" data-i18n="credits.title"></summary>
      <ul class="mt-3 flex flex-wrap justify-center gap-x-4 gap-y-1">
        <li><a href="${creditWiki}2010-08_Ramallah_57.jpg" class="${creditLink}" data-i18n="credits.home"></a> – Ralf Lotys (Sicherlich)، <a href="${creditBy3}" class="${creditLink}">CC BY 3.0</a></li>
        <li><a href="${creditWiki}سوق_في_نابلس.jpg" class="${creditLink}" data-i18n="credits.hero"></a> – Moataz1997، <a href="${creditBySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${creditWiki}Sora_men_al3amal_alta3awnee.jpg" class="${creditLink}" data-i18n="credits.farmer"></a> – Ih5901san، <a href="${creditBySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${creditWiki}Nablus_souq_vegetables_113_-_Aug_2011.jpg" class="${creditLink}" data-i18n="credits.stall"></a> – Guillaume Paumier، <a href="${creditBy3}" class="${creditLink}">CC BY 3.0</a></li>
        <li><a href="${creditWiki}Hebron_grapes.jpg" class="${creditLink}" data-i18n="credits.veg"></a> – Suhaib Sarabta، <a href="${creditBySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${creditWiki}زيت_زيتون_فلسطيني_في_المعصرة.jpg" class="${creditLink}" data-i18n="credits.oil"></a> – M sh شراونة محمد، <a href="${creditBySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${creditWiki}زيتون_نبالي_بلدي_أو_رومي_معد_للكبيس_أو_رصيص.jpg" class="${creditLink}" data-i18n="credits.makdous"></a> – M sh شراونة محمد، <a href="${creditBySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${creditWiki}زعتر_مجفف.jpg" class="${creditLink}" data-i18n="credits.mouneh"></a> – M sh شراونة محمد، <a href="${creditBySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
        <li><a href="${creditWiki}زراعة_أشجار_زيتون.jpg" class="${creditLink}" data-i18n="credits.hands"></a> – M sh شراونة محمد، <a href="${creditBySa4}" class="${creditLink}">CC BY-SA 4.0</a></li>
      </ul>
      <p class="mt-2" data-i18n="credits.note"></p>
    </details>
  </div>
</footer>
