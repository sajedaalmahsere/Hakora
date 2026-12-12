<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Site navbar (all store pages).

  Set before including:
    ${activeNav}  – which link is highlighted: home | products | vision

  Reads (userName is saved by LoginSuccessHandler after login, for display only):
    pageContext.request.userPrincipal – not null when signed in (Spring Security)
    pageContext.request.isUserInRole('SELLER') – true for seller accounts (sets isSeller)
    sessionScope.userName   – shown in the account button
    sessionScope.cartCount  – number on the cart badge (0 if missing); kept up to date by CartService
    jodRate, usdRate, eurRate – today's rates (1 ₪ = ?), only on home / products / product page
                                (ExchangeRateService); null when the API is down -> no currency list
--%>
<c:set var="signedIn" value="${pageContext.request.userPrincipal != null}" />
<c:set var="showCurrency" value="${not empty jodRate and not empty usdRate and not empty eurRate}" scope="request" />
<c:set var="isSeller" value="${pageContext.request.isUserInRole('SELLER')}" />
<c:set var="cartCount" value="${empty sessionScope.cartCount ? 0 : sessionScope.cartCount}" />
<c:set var="navLink" value="py-1.5 border-b-2 transition hover:text-brand-700" />
<c:set var="navOn" value="border-brand-700 text-brand-700" />
<c:set var="navOff" value="border-transparent text-brand-900" />

<header class="sticky top-0 z-30 border-b border-brand-100 bg-white/95 backdrop-blur">
  <div class="mx-auto flex max-w-7xl items-center gap-6 px-5 py-3 lg:px-10">

    <!-- Logo -->
    <a href="${ctx}/" class="flex shrink-0 items-center gap-2.5">
      <span class="grid h-10 w-10 place-items-center rounded-xl bg-brand-700 text-white">
        <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/>
        </svg>
      </span>
      <span class="text-2xl font-bold text-brand-800" data-i18n="brand.name">حاكورة</span>
    </a>

    <!-- Desktop links -->
    <nav class="hidden items-center gap-6 text-[15px] font-medium lg:flex" data-i18n-aria="nav.mainMenu" aria-label="Main menu">
      <a href="${ctx}/" class="${navLink} ${activeNav == 'home' ? navOn : navOff}" ${activeNav == 'home' ? 'aria-current="page"' : ''} data-i18n="nav.home"></a>
      <a href="${ctx}/products" class="${navLink} ${activeNav == 'products' ? navOn : navOff}" ${activeNav == 'products' ? 'aria-current="page"' : ''} data-i18n="nav.products"></a>
      
      <a href="${ctx}/vision" class="${navLink} ${activeNav == 'vision' ? navOn : navOff}" ${activeNav == 'vision' ? 'aria-current="page"' : ''} data-i18n="nav.vision"></a>
    </nav>

    <div class="ms-auto flex items-center gap-2">
      <!-- Language (desktop) -->
      <button type="button" data-lang-toggle
              class="hidden h-10 items-center rounded-full border border-brand-200 bg-white px-3 text-sm font-medium transition hover:bg-brand-50 lg:flex"
              data-i18n-aria="lang.switchAria" aria-label="Switch to English">
        <span data-i18n="lang.switch">English</span>
      </button>

      <%-- Currency (desktop). Only on pages whose controller put today's rates in the model
           (home, products, product page) and only when the rates are known. Display only: see currency.js --%>
       <c:if test="${showCurrency}">
        <div class="relative hidden lg:block">
          <select data-currency-select data-jod="${jodRate}" data-usd="${usdRate}" data-eur="${eurRate}"
                  class="h-10 cursor-pointer appearance-none rounded-full border border-brand-200 bg-white ps-4 pe-9 text-sm font-medium transition hover:bg-brand-50 focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-500"
                  data-i18n-aria="nav.currency" aria-label="العملة">
            <option value="ILS" data-i18n="currency.ILS">شيكل (₪)</option>
            <option value="JOD" data-i18n="currency.JOD">دينار أردني (JOD)</option>
            <option value="USD" data-i18n="currency.USD">دولار أمريكي ($)</option>
            <option value="EUR" data-i18n="currency.EUR">يورو (€)</option>
          </select>
          <svg class="pointer-events-none absolute end-3 top-1/2 h-4 w-4 -translate-y-1/2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
        </div>
      </c:if>

      <!-- Cart -->
      <a href="${ctx}/cart" class="relative grid h-11 w-11 place-items-center rounded-full text-brand-900 transition hover:bg-brand-50">
        <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M6 6h15l-1.5 9h-12z"/><path d="M6 6 5 3H2"/><circle cx="9" cy="20" r="1.2"/><circle cx="18" cy="20" r="1.2"/>
        </svg>
        <span class="sr-only" data-i18n="nav.cart"></span>
        <span id="cartCount" class="absolute -end-0.5 top-0.5 min-w-5 rounded-full bg-amber-300 px-1.5 text-center text-xs font-bold leading-5 text-brand-900">${cartCount}</span>
      </a>

      <c:choose>
        <c:when test="${signedIn}">
          <!-- Account menu (desktop): opens «لوحة التحكم» + «تسجيل الخروج». <details> works without JavaScript. -->
          <details class="relative hidden lg:block">
            <summary class="flex h-11 cursor-pointer list-none items-center gap-2 rounded-full border border-brand-200 bg-white pe-3 ps-1.5 text-sm font-semibold transition hover:bg-brand-50 [&::-webkit-details-marker]:hidden">
              <span class="grid h-8 w-8 place-items-center rounded-full bg-brand-700 text-[13px] font-bold text-white" aria-hidden="true"><c:out value="${fn:substring(sessionScope.userName, 0, 1)}" /></span>
              <c:out value="${sessionScope.userName}" />
              <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
            </summary>
            <div class="absolute end-0 top-[52px] z-40 flex min-w-[200px] flex-col rounded-2xl border border-brand-100 bg-white p-2 shadow-card">
              <a href="${ctx}/dashboard" class="flex h-11 items-center rounded-xl px-3.5 text-[15px] font-semibold text-brand-900 hover:bg-brand-50" data-i18n="nav.dashboard"></a>
              <form action="${ctx}/logout" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <button type="submit" class="w-full flex h-11 items-center rounded-xl px-3.5 text-[15px] font-semibold text-red-700 hover:bg-red-50" data-i18n="nav.logout"></button>
              </form>
            </div>
          </details>
        </c:when>
        <c:otherwise>
          <!-- Login / Register (desktop) -->
          <a href="${ctx}/login" class="hidden h-11 items-center rounded-xl border border-brand-700 px-4 text-[15px] font-semibold text-brand-700 transition hover:bg-brand-50 lg:flex" data-i18n="nav.login"></a>
          <a href="${ctx}/register" class="hidden h-11 items-center rounded-xl bg-brand-700 px-4 text-[15px] font-semibold text-white transition hover:bg-brand-800 lg:flex" data-i18n="nav.register"></a>
        </c:otherwise>
      </c:choose>

      <!-- Menu button (mobile) -->
      <button id="menuToggle" type="button" aria-expanded="false" aria-controls="mobileMenu"
              class="grid h-11 w-11 place-items-center rounded-xl border border-brand-200 bg-white text-brand-700 lg:hidden"
              data-i18n-aria="nav.menu" aria-label="Menu">
        <svg class="h-6 w-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"/></svg>
      </button>
    </div>
  </div>

  <!-- Mobile menu -->
  <nav id="mobileMenu" class="hidden flex-col gap-1 border-t border-brand-100 px-5 pb-5 pt-2 font-medium lg:hidden" data-i18n-aria="nav.mainMenu" aria-label="Main menu">
    <a href="${ctx}/" class="py-2.5 ${activeNav == 'home' ? 'text-brand-700' : ''}" data-i18n="nav.home"></a>
    <a href="${ctx}/products" class="py-2.5 ${activeNav == 'products' ? 'text-brand-700' : ''}" data-i18n="nav.products"></a>
  
    <a href="${ctx}/vision" class="py-2.5 ${activeNav == 'vision' ? 'text-brand-700' : ''}" data-i18n="nav.vision"></a>

    <div class="mt-2 grid grid-cols-2 gap-2.5">
      <c:choose>
        <c:when test="${signedIn}">
          <a href="${ctx}/dashboard" class="grid h-12 place-items-center rounded-xl border border-brand-700 font-semibold text-brand-700" data-i18n="nav.myAccount"></a>
          <form action="${ctx}/logout" method="post">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <button type="submit" class="w-full grid h-12 place-items-center rounded-xl border border-red-700 font-semibold text-red-700" data-i18n="nav.logout"></button>
          </form>
        </c:when>
        <c:otherwise>
          <a href="${ctx}/login" class="grid h-12 place-items-center rounded-xl border border-brand-700 font-semibold text-brand-700" data-i18n="nav.login"></a>
          <a href="${ctx}/register" class="grid h-12 place-items-center rounded-xl bg-brand-700 font-semibold text-white" data-i18n="nav.register"></a>
        </c:otherwise>
      </c:choose>
    </div>
    <button type="button" data-lang-toggle class="mt-1.5 h-11 rounded-xl border border-brand-200 bg-white text-[15px]">
      <span data-i18n="lang.switch">English</span>
    </button>
    <%-- Currency (mobile): same list as on desktop, currency.js keeps both in sync --%>
    <c:if test="${showCurrency}">
      <select data-currency-select data-jod="${jodRate}" data-usd="${usdRate}" data-eur="${eurRate}"
              class="mt-1.5 h-11 cursor-pointer rounded-xl border border-brand-200 bg-white px-3 text-center text-[15px]"
              data-i18n-aria="nav.currency" aria-label="العملة">
        <option value="ILS" data-i18n="currency.ILS">شيكل (₪)</option>
        <option value="JOD" data-i18n="currency.JOD">دينار أردني (JOD)</option>
        <option value="USD" data-i18n="currency.USD">دولار أمريكي ($)</option>
        <option value="EUR" data-i18n="currency.EUR">يورو (€)</option>
      </select>
    </c:if>
  </nav>
</header>
