<%@ page pageEncoding="UTF-8" %>
<%-- Footer of the admin pages: the same «© 2026 حاكورة. جميع الحقوق محفوظة.» line as every page (key site.footer.copy) + language button (no shop links). --%>
<footer class="mt-10 border-t border-hk-line">
  <div class="mx-auto flex max-w-7xl flex-wrap items-center justify-between gap-3 px-5 py-6 text-sm text-hk-muted lg:px-10">
    <p><span data-i18n="site.footer.copy">© 2026 حاكورة. جميع الحقوق محفوظة.</span></p>
    <button type="button" data-lang-toggle
            class="h-10 rounded-full border border-hk-strong bg-white px-4 text-sm font-medium text-hk-ink transition hover:bg-hk-soft"
            data-i18n-aria="lang.switchAria" aria-label="Switch to English">
      <span data-i18n="lang.switch">English</span>
    </button>
  </div>
</footer>
