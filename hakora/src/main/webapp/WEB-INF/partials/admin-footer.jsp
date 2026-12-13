<%@ page pageEncoding="UTF-8" %>
<%-- Footer of the admin pages: «© 2026 حاكورة · لوحة المدير» + language button (no shop links). --%>
<footer class="mt-10 border-t border-hk-line">
  <div class="mx-auto flex max-w-7xl flex-wrap items-center justify-between gap-3 px-5 py-6 text-sm text-hk-muted lg:px-10">
    <p>© 2026 <span data-i18n="brand.name">حاكورة</span> · <span data-i18n="admin.footer">لوحة المدير</span></p>
    <button type="button" data-lang-toggle
            class="h-10 rounded-full border border-hk-strong bg-white px-4 text-sm font-medium text-hk-ink transition hover:bg-hk-soft"
            data-i18n-aria="lang.switchAria" aria-label="Switch to English">
      <span data-i18n="lang.switch">English</span>
    </button>
  </div>
</footer>
