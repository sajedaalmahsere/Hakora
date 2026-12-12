<%@ page pageEncoding="UTF-8" %>
<%-- Logo + language switch (top of the form column). --%>
    <header class="flex items-center justify-between">
      <a href="${ctx}/" class="flex items-center gap-3">
        <span class="grid h-11 w-11 place-items-center rounded-full bg-hk-green text-white">
          <!-- leaf icon -->
          <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/>
            <path d="M5 19 13 11"/>
          </svg>
        </span>
        <span class="leading-tight">
          <span class="block text-[22px] font-semibold text-hk-ink" data-i18n="brand.name">حاكورة</span>
          <span class="block text-xs text-hk-muted" data-i18n="brand.tagline">سوق المنتجات البلدية</span>
        </span>
      </a>

      <button id="langToggle" type="button"
              class="flex h-[42px] items-center gap-2 rounded-full border border-hk-strong bg-white px-4 text-sm font-medium text-hk-ink transition hover:bg-hk-soft"
              data-i18n-aria="lang.switchAria" aria-label="Switch to English">
        <span data-i18n="lang.switch">English</span>
        <!-- globe icon -->
        <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
          <circle cx="12" cy="12" r="9"/>
          <path d="M3 12h18M12 3c2.5 2.7 3.8 5.7 3.8 9s-1.3 6.3-3.8 9c-2.5-2.7-3.8-5.7-3.8-9S9.5 5.7 12 3Z"/>
        </svg>
      </button>
    </header>
