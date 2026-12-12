<%@ page pageEncoding="UTF-8" %>
<%-- Hakoura pull-to-refresh hand (new design). Include right under the site header on the products page:
     <jsp:include page="/WEB-INF/partials/pull-refresh.jsp"/>
     Text comes from i18n.js keys ptr.hint / ptr.hintDesktop / ptr.done. Behaviour lives in /js/pull-refresh.js. --%>
<div class="hk-ptr" id="hkPtr" aria-live="polite">
  <svg class="hk-ptr__folds" viewBox="0 0 390 250" preserveAspectRatio="xMidYMin meet" aria-hidden="true">
      <g fill="none" stroke-linecap="round">
        <g stroke="#C3D8CB" stroke-width="3"><path d="M195 168Q150 205 50 250"/><path d="M195 168Q172 214 130 250"/><path d="M195 168Q220 214 262 250"/><path d="M195 168Q242 205 340 250"/><path d="M195 168Q140 150 40 166"/><path d="M195 168Q252 150 352 166"/></g>
        <g stroke="#FFFFFF" stroke-width="2" opacity=".9"><path d="M199 170Q156 208 58 250"/><path d="M199 170Q176 216 136 250"/><path d="M199 170Q224 216 268 250"/><path d="M199 170Q246 208 346 250"/></g>
      </g>
    </svg>
  <svg class="hk-ptr__hand" width="150" height="240" viewBox="0 0 150 240" aria-hidden="true">
      <defs>
        <linearGradient id="hk-skin" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#F9CDBF"/><stop offset=".55" stop-color="#EFA694"/><stop offset="1" stop-color="#D9806E"/></linearGradient>
        <linearGradient id="hk-skin2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F3B3A2"/><stop offset="1" stop-color="#E08C79"/></linearGradient>
      </defs>
      <rect x="48" y="-30" width="54" height="140" rx="27" fill="url(#hk-skin)"/>
      <ellipse cx="62" cy="40" rx="7" ry="44" fill="#FFFFFF" opacity=".28"/>
      <g class="hk-ptr__open">
        <rect x="32" y="90" width="86" height="74" rx="32" fill="url(#hk-skin)"/>
        <rect x="35" y="140" width="18" height="56" rx="9" fill="url(#hk-skin2)"/>
        <rect x="55" y="146" width="18" height="66" rx="9" fill="url(#hk-skin2)"/>
        <rect x="75" y="146" width="18" height="62" rx="9" fill="url(#hk-skin2)"/>
        <rect x="95" y="140" width="17" height="50" rx="8.5" fill="url(#hk-skin2)"/>
        <rect x="108" y="98" width="17" height="50" rx="8.5" transform="rotate(-28 116 104)" fill="url(#hk-skin)"/>
        <ellipse cx="58" cy="112" rx="14" ry="8" fill="#FFFFFF" opacity=".25"/>
      </g>
      <g class="hk-ptr__fist">
        <rect x="32" y="92" width="86" height="96" rx="36" fill="url(#hk-skin)"/>
        <circle cx="46" cy="180" r="12" fill="url(#hk-skin2)"/><circle cx="65" cy="184" r="12" fill="url(#hk-skin2)"/><circle cx="85" cy="184" r="12" fill="url(#hk-skin2)"/><circle cx="104" cy="178" r="11" fill="url(#hk-skin2)"/>
        <rect x="40" y="138" width="62" height="20" rx="10" fill="#E3917F"/>
        <ellipse cx="58" cy="112" rx="14" ry="8" fill="#FFFFFF" opacity=".25"/>
      </g>
    </svg>
  <p class="hk-ptr__done" data-i18n="ptr.done"></p>
</div>
<div class="flex justify-center px-5 pt-2">
  <button type="button" class="hk-ptr__btn" id="hkPtrBtn">
    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5v14M6 13l6 6 6-6"/></svg>
    <span class="lg:hidden" data-i18n="ptr.hint"></span><span class="hidden lg:inline" data-i18n="ptr.hintDesktop"></span>
  </button>
</div>
