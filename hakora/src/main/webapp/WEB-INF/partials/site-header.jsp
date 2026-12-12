<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Site navbar (all store pages) – "fresh market" design.
  [logo] [links] … [language] [currency] [search pill] [cart pill] [account / login + register]
  Below 1080px (Tailwind "nav" screen): logo + search icon + cart icon + menu button.

  Set before including:
    ${activeNav}  – which link is highlighted: home | products | vision
                    (sellers: sellerOverview | sellerProducts | sellerOrders | sellerStore | products)

  Reads (userName is saved by LoginSuccessHandler after login, for display only):
    pageContext.request.userPrincipal – not null when signed in (Spring Security)
    pageContext.request.isUserInRole('SELLER') – true for seller accounts (sets isSeller)
    sessionScope.userName   – shown in the account button
    sessionScope.cartCount  – number on the cart badge (0 if missing); kept up to date by CartService
    jodRate, usdRate, eurRate – today's rates (1 ₪ = ?), only on home / products / product page
                                (ExchangeRateService); null when the API is down -> no currency list

  The search pill is a GET form to /products with the existing "q" parameter, which products.js reads.
--%>
<c:set var="signedIn" value="${pageContext.request.userPrincipal != null}" />
<c:set var="showCurrency" value="${not empty jodRate and not empty usdRate and not empty eurRate}" scope="request" />
<c:set var="isSeller" value="${pageContext.request.isUserInRole('SELLER')}" />
<c:set var="cartCount" value="${empty sessionScope.cartCount ? 0 : sessionScope.cartCount}" />
<c:set var="navLink" value="whitespace-nowrap border-b-2 py-1.5 transition" />
<c:set var="navOn" value="border-hk-green font-semibold text-hk-green" />
<c:set var="navOff" value="border-transparent font-normal text-hk-text hover:text-hk-green" />
<c:set var="iconBtn" value="grid h-11 w-11 place-items-center rounded-full border border-hk-strong bg-white text-hk-ink transition hover:bg-hk-soft" />
<%-- Nav links as activeNav:path:i18n key. Sellers get their own links (and no cart); everyone else the store links. --%>
<c:choose>
  <c:when test="${isSeller}">
    <c:set var="navItems" value="sellerOverview:/seller/dashboard:nav.sellerOverview,sellerProducts:/seller/products:nav.myProducts,sellerOrders:/seller/orders:nav.sellerOrders,sellerStore:/seller/store:nav.store,products:/products:nav.products" />
  </c:when>
  <c:otherwise>
    <c:set var="navItems" value="home:/:nav.home,products:/products:nav.products,vision:/vision:nav.vision" />
  </c:otherwise>
</c:choose>

<header class="sticky top-0 z-30 border-b border-hk-line bg-[rgba(245,250,246,.9)] backdrop-blur">
  <div class="mx-auto flex max-w-7xl items-center gap-3 px-5 py-3 nav:gap-5 lg:px-10">

    <!-- Logo -->
    <a href="${ctx}/" class="flex shrink-0 items-center gap-2.5">
      <span class="grid h-10 w-10 place-items-center rounded-full bg-hk-green text-white">
        <svg class="h-[22px] w-[22px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M5 19c0-8 5-13 14-14-1 9-6 14-14 14Z"/><path d="M5 19 13 11"/>
        </svg>
      </span>
      <span class="text-[22px] font-semibold text-hk-ink" data-i18n="brand.name">حاكورة</span>
    </a>

    <!-- Desktop links (the same list is used by the mobile menu) -->
    <nav class="hidden items-center gap-4 text-[15px] nav:flex xl:gap-6" data-i18n-aria="nav.mainMenu" aria-label="Main menu">
      <c:forTokens var="navItem" delims="," items="${navItems}">
        <c:set var="navParts" value="${fn:split(navItem, ':')}" />
        <a href="${ctx}${navParts[1]}" class="${navLink} ${activeNav == navParts[0] ? navOn : navOff}" ${activeNav == navParts[0] ? 'aria-current="page"' : ''} data-i18n="${navParts[2]}"></a>
      </c:forTokens>
    </nav>

    <div class="ms-auto flex items-center gap-2">
      <!-- Language (desktop) -->
      <button type="button" data-lang-toggle
              class="hidden h-[46px] items-center rounded-full border border-hk-strong bg-white px-4 text-sm font-medium text-hk-ink transition hover:bg-hk-soft nav:flex"
              data-i18n-aria="lang.switchAria" aria-label="Switch to English">
        <span data-i18n="lang.switch">English</span>
      </button>

      <%-- Currency (desktop). Only on pages whose controller put today's rates in the model
           (home, products, product page) and only when the rates are known. Display only: see currency.js --%>
      <c:if test="${showCurrency}">
        <div class="relative hidden nav:block">
          <select data-currency-select data-jod="${jodRate}" data-usd="${usdRate}" data-eur="${eurRate}"
                  class="h-[46px] max-w-[150px] cursor-pointer xl:max-w-[190px] appearance-none truncate rounded-full border border-hk-strong bg-white ps-4 pe-9 text-sm font-medium text-hk-ink transition hover:bg-hk-soft"
                  data-i18n-aria="nav.currency" aria-label="العملة">
            <option value="ILS" data-i18n="currency.ILS">شيكل (₪)</option>
            <option value="JOD" data-i18n="currency.JOD">دينار أردني (JOD)</option>
            <option value="USD" data-i18n="currency.USD">دولار أمريكي ($)</option>
            <option value="EUR" data-i18n="currency.EUR">يورو (€)</option>
          </select>
          <svg class="pointer-events-none absolute end-3 top-1/2 h-4 w-4 -translate-y-1/2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
        </div>
      </c:if>

      <!-- Search pill (wide screens): opens the products page with ?q= -->
      <form action="${ctx}/products" method="get" role="search"
            class="hidden h-[46px] w-44 items-center gap-2 rounded-full border border-hk-line bg-white pe-1.5 ps-4 shadow-card xl:flex">
        <input type="search" name="q" autocomplete="off" data-i18n-placeholder="nav.searchPh" placeholder="ابحث…"
               data-i18n-aria="nav.search" aria-label="بحث"
               class="h-full min-w-0 flex-1 bg-transparent text-sm text-hk-text placeholder:text-hk-muted focus:outline-none">
        <button type="submit" class="grid h-9 w-9 shrink-0 place-items-center rounded-full text-hk-green transition hover:bg-hk-soft" data-i18n-aria="nav.search" aria-label="بحث">
          <svg class="h-[18px] w-[18px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>
        </button>
      </form>
      <!-- Search icon (smaller screens): links to the products page, which has the full search box -->
      <a href="${ctx}/products" class="${iconBtn} xl:hidden" data-i18n-aria="nav.search" aria-label="بحث">
        <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>
      </a>

      <!-- Cart pill: bag icon + «السلة» + count (desktop); icon + count (mobile). Not for sellers. -->
      <c:if test="${not isSeller}">
      <a href="${ctx}/cart" class="hidden h-[46px] items-center gap-2 rounded-full bg-hk-ink pe-2 ps-4 text-sm font-medium text-white transition hover:bg-hk-green nav:inline-flex">
        <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M5 8h14l-1 12H6z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>
        </svg>
        <span data-i18n="nav.cart"></span>
        <span id="cartCount" class="grid h-7 min-w-7 place-items-center rounded-full bg-hk-honey px-1.5 text-xs font-semibold text-hk-ink">${cartCount}</span>
      </a>
      <a href="${ctx}/cart" class="relative grid h-11 w-11 place-items-center rounded-full bg-hk-ink text-white nav:hidden">
        <svg class="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M5 8h14l-1 12H6z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>
        </svg>
        <span class="sr-only" data-i18n="nav.cart"></span>
        <span class="absolute -end-1 -top-1 grid h-5 min-w-5 place-items-center rounded-full bg-hk-honey px-1 text-[11px] font-semibold text-hk-ink">${cartCount}</span>
      </a>
      </c:if>

      <c:choose>
        <c:when test="${signedIn}">
          <!-- Account menu (desktop): opens «لوحة التحكم» + «تسجيل الخروج». <details> works without JavaScript. -->
          <details class="relative hidden nav:block">
            <summary class="flex h-[46px] cursor-pointer list-none items-center gap-2 whitespace-nowrap rounded-full border border-hk-strong bg-white pe-3 ps-1.5 text-sm font-medium text-hk-ink transition hover:bg-hk-soft [&::-webkit-details-marker]:hidden">
              <span class="grid h-8 w-8 place-items-center rounded-full bg-hk-pale text-[13px] font-semibold text-hk-ink" aria-hidden="true"><c:out value="${fn:substring(sessionScope.userName, 0, 1)}" /></span>
              <span class="hidden max-w-[9rem] truncate xl:inline"><c:out value="${sessionScope.userName}" /></span>
              <svg class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>
            </summary>
            <div class="hk-card absolute end-0 top-[54px] z-40 flex min-w-[210px] flex-col p-2">
              <a href="${ctx}/dashboard" class="flex h-11 items-center rounded-full px-4 text-[15px] font-medium text-hk-ink hover:bg-hk-soft" data-i18n="nav.dashboard"></a>
              <form action="${ctx}/logout" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                <button type="submit" class="flex h-11 w-full items-center rounded-full px-4 text-[15px] font-medium text-hk-danger hover:bg-hk-pink" data-i18n="nav.logout"></button>
              </form>
            </div>
          </details>
        </c:when>
        <c:otherwise>
          <!-- Login / Register (desktop) -->
          <div class="hidden items-center gap-2 nav:flex">
            <a href="${ctx}/login" class="hk-btn hk-btn-secondary !min-h-[46px] !px-5 !text-sm" data-i18n="nav.login"></a>
            <a href="${ctx}/register" class="hk-btn hk-btn-primary !min-h-[46px] !px-5 !text-sm" data-i18n="nav.register"></a>
          </div>
        </c:otherwise>
      </c:choose>

      <!-- Menu button (mobile) -->
      <button id="menuToggle" type="button" aria-expanded="false" aria-controls="mobileMenu"
              class="${iconBtn} nav:hidden"
              data-i18n-aria="nav.menu" aria-label="Menu">
        <svg class="h-[22px] w-[22px]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"/></svg>
      </button>
    </div>
  </div>

  <!-- Mobile menu (site.js shows / hides it) -->
  <nav id="mobileMenu" class="hidden flex-col gap-1 border-t border-hk-line px-5 pb-5 pt-2 text-[15px] nav:hidden" data-i18n-aria="nav.mainMenu" aria-label="Main menu">
    <c:forTokens var="navItem" delims="," items="${navItems}">
      <c:set var="navParts" value="${fn:split(navItem, ':')}" />
      <a href="${ctx}${navParts[1]}" class="rounded-full px-4 py-2.5 ${activeNav == navParts[0] ? 'bg-hk-soft font-semibold text-hk-green' : 'text-hk-text'}" ${activeNav == navParts[0] ? 'aria-current="page"' : ''} data-i18n="${navParts[2]}"></a>
    </c:forTokens>

    <div class="mt-2 grid grid-cols-2 gap-2.5">
      <c:choose>
        <c:when test="${signedIn}">
          <a href="${ctx}/dashboard" class="hk-btn hk-btn-secondary hk-btn-sm" data-i18n="nav.myAccount"></a>
          <form action="${ctx}/logout" method="post">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <button type="submit" class="hk-btn hk-btn-sm w-full border-hk-danger bg-white text-hk-danger" data-i18n="nav.logout"></button>
          </form>
        </c:when>
        <c:otherwise>
          <a href="${ctx}/login" class="hk-btn hk-btn-secondary hk-btn-sm" data-i18n="nav.login"></a>
          <a href="${ctx}/register" class="hk-btn hk-btn-primary hk-btn-sm" data-i18n="nav.register"></a>
        </c:otherwise>
      </c:choose>
    </div>
    <button type="button" data-lang-toggle class="hk-btn hk-btn-secondary hk-btn-sm mt-1.5">
      <span data-i18n="lang.switch">English</span>
    </button>
    <%-- Currency (mobile): same list as on desktop, currency.js keeps both in sync --%>
    <c:if test="${showCurrency}">
      <select data-currency-select data-jod="${jodRate}" data-usd="${usdRate}" data-eur="${eurRate}"
              class="mt-1.5 h-[42px] cursor-pointer rounded-full border border-hk-strong bg-white px-4 text-center text-sm text-hk-ink"
              data-i18n-aria="nav.currency" aria-label="العملة">
        <option value="ILS" data-i18n="currency.ILS">شيكل (₪)</option>
        <option value="JOD" data-i18n="currency.JOD">دينار أردني (JOD)</option>
        <option value="USD" data-i18n="currency.USD">دولار أمريكي ($)</option>
        <option value="EUR" data-i18n="currency.EUR">يورو (€)</option>
      </select>
    </c:if>
  </nav>
</header>
