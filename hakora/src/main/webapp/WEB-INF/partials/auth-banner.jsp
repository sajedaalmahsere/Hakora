<%@ page pageEncoding="UTF-8" %>
<%-- Mobile / tablet banner above the form (the green panel is desktop only).
     Uses ${promoKey} (e.g. "promo" or "promoReg") for its title. --%>
      <div class="hk-on-green mb-8 shrink-0 overflow-hidden rounded-[22px] lg:hidden">
        <div class="hk-band-green" aria-hidden="true"></div>
        <div class="flex flex-col items-center gap-3 px-5 py-6 text-center">
          <div class="hk-cross-row" aria-hidden="true">
            <svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg><svg class="hk-cross" focusable="false"><use href="#hk-cross"/></svg>
          </div>
          <p class="font-display text-[26px] font-bold leading-snug" data-i18n="${promoKey}.title"></p>
        </div>
      </div>
