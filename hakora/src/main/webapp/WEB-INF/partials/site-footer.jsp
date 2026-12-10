<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Site footer (all store pages). Lists ${categories} when the page has them. --%>
<footer class="bg-brand-900 text-white">
  <div class="mx-auto flex max-w-7xl flex-col gap-8 px-5 pb-6 pt-14 lg:px-10">
    <div class="grid gap-8 sm:grid-cols-2 lg:grid-cols-4">

      <div class="flex flex-col gap-3">
        <span class="text-3xl font-bold" data-i18n="brand.name">حاكورة</span>
        <p class="text-sm leading-7 text-brand-200" data-i18n="site.footer.desc"></p>
        <div class="mt-1 flex gap-2.5">
          <a href="#" aria-label="Facebook" class="grid h-10 w-10 place-items-center rounded-full border border-brand-500 text-brand-200 transition hover:text-white">
            <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M14 8h3V4h-3a4 4 0 0 0-4 4v2H7v4h3v7h4v-7h3l1-4h-4V8z"/></svg>
          </a>
          <a href="#" aria-label="Instagram" class="grid h-10 w-10 place-items-center rounded-full border border-brand-500 text-brand-200 transition hover:text-white">
            <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="1" fill="currentColor"/></svg>
          </a>
          <a href="#" aria-label="WhatsApp" class="grid h-10 w-10 place-items-center rounded-full border border-brand-500 text-brand-200 transition hover:text-white">
            <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M4 20l1.3-4A8 8 0 1 1 8 18.7z"/><path d="M9 9c0 3 3 6 6 6l1-1.5-2-1-1 1c-1-.5-2-1.5-2.5-2.5l1-1-1-2z"/></svg>
          </a>
        </div>
      </div>

      <nav class="flex flex-col gap-2.5 text-sm text-brand-200" data-i18n-aria="site.footer.quick" aria-label="Quick links">
        <span class="text-base font-bold text-white" data-i18n="site.footer.quick"></span>
        <a href="${ctx}/" class="hover:text-white hover:underline" data-i18n="nav.home"></a>
        <a href="${ctx}/products" class="hover:text-white hover:underline" data-i18n="nav.products"></a>
        <a href="${ctx}/#about" class="hover:text-white hover:underline" data-i18n="nav.about"></a>
        <a href="${ctx}/vision" class="hover:text-white hover:underline" data-i18n="nav.vision"></a>
        <a href="${ctx}/login" class="hover:text-white hover:underline" data-i18n="nav.login"></a>
        <a href="${ctx}/register" class="hover:text-white hover:underline" data-i18n="nav.register"></a>
      </nav>

      <nav class="flex flex-col gap-2.5 text-sm text-brand-200" data-i18n-aria="nav.categories" aria-label="Categories">
        <span class="text-base font-bold text-white" data-i18n="nav.categories"></span>
        <c:forEach var="cat" items="${categories}">
          <a href="${ctx}/products?category=${cat.id}" class="hover:text-white hover:underline"><c:out value="${cat.name}" /></a>
        </c:forEach>
      </nav>

      <%-- TODO: put the real contact email / phone here --%>
      <div class="flex flex-col gap-2.5 text-sm text-brand-200">
        <span class="text-base font-bold text-white" data-i18n="site.footer.contact"></span>
        <span><span data-i18n="site.footer.email"></span>: [EMAIL]</span>
        <span><span data-i18n="site.footer.phone"></span>: <span dir="ltr">[PHONE]</span></span>
        <span data-i18n="site.footer.location"></span>
      </div>
    </div>

    <div class="border-t border-brand-700 pt-5 text-center text-[13px] text-brand-200" data-i18n="site.footer.copy"></div>
    <%-- Only on pages that show ≈ JOD / $ prices (the controller put both rates in the model).
         The attribution link is required by the free exchange rate API. --%>
    <c:if test="${not empty jodRate and not empty usdRate}">
      <p class="-mt-6 text-center text-[13px] text-brand-200">
        الأسعار بالدينار والدولار تقريبية، والدفع بالشيكل ·
        <a href="https://www.exchangerate-api.com" target="_blank" rel="noopener" dir="ltr" class="underline underline-offset-4 hover:text-white">Rates By Exchange Rate API</a>
      </p>
    </c:if>
  </div>
</footer>
