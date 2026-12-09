<%@ page pageEncoding="UTF-8" %>
<%-- Mobile-only banner above the form. Uses ${promoKey} (e.g. "promo" or "promoReg") for its title. --%>
      <div class="relative mb-8 h-36 shrink-0 overflow-hidden rounded-2xl shadow-card lg:hidden">
        <img src="${ctx}/img/auth-illustration.svg" alt="" class="h-full w-full object-cover object-bottom">
        <span class="absolute bottom-3 start-3 flex items-center gap-2 rounded-full bg-white/95 px-3 py-1.5 text-sm font-semibold text-brand-800 shadow">
          <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path d="M3 10.5 12 4l9 6.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1v-9.5Z"/>
          </svg>
          <span data-i18n="${promoKey}.title"></span>
        </span>
      </div>
